--!strict
-- RunLevelService.luau
-- Sistema de XP por abate e Level-Up Draft entre waves com fila de níveis e timer AFK (DEC-016)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local WaveConfig = require(Shared.Config.WaveConfig)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Network.Remotes)

local RunLevelService = {}

export type PlayerRunData = {
	level: number,
	xp: number,
	xpNeeded: number,
	pendingLevelUps: number,
	goldInRun: number,
	killsInRun: number,
	modifiers: GameTypes.RunBuffModifiers,
	activeChoiceResolve: ((string) -> ())?,
	currentOptions: { any }?,
}

local runDataByUserId: { [number]: PlayerRunData } = {}

local function defaultModifiers(): GameTypes.RunBuffModifiers
	return {
		DamageMult = 1.0,
		AttackSpeedMult = 1.0,
		MaxHealthBonus = 0,
		MoveSpeedMult = 1.0,
		RangeMult = 1.0,
		CritChance = 0.05,
		HealthRegen = 0,
		XpMult = 1.0,
	}
end

function RunLevelService.Init()
	Remotes.GetEvent("LevelUpChoiceSelected").OnServerEvent:Connect(function(player: Player, buffId: any)
		local data = runDataByUserId[player.UserId]
		if not data or not data.activeChoiceResolve or typeof(buffId) ~= "string" then
			return
		end
		if data.currentOptions then
			for _, opt in ipairs(data.currentOptions) do
				if opt.id == buffId then
					local cb = data.activeChoiceResolve
					data.activeChoiceResolve = nil
					cb(buffId)
					return
				end
			end
		end
	end)
end

function RunLevelService.StartNewRun(player: Player): PlayerRunData
	local data: PlayerRunData = {
		level = 1,
		xp = 0,
		xpNeeded = WaveConfig.GetXPForNextLevel(1),
		pendingLevelUps = 0,
		goldInRun = 0,
		killsInRun = 0,
		modifiers = defaultModifiers(),
		activeChoiceResolve = nil,
		currentOptions = nil,
	}
	runDataByUserId[player.UserId] = data
	RunLevelService.ApplyCharacterStats(player)
	RunLevelService.SyncStatsToClient(player)
	return data
end

function RunLevelService.ClearRun(player: Player)
	local data = runDataByUserId[player.UserId]
	if data and data.activeChoiceResolve then
		data.activeChoiceResolve = nil
	end
	runDataByUserId[player.UserId] = nil
end

function RunLevelService.GetRunData(player: Player): PlayerRunData?
	return runDataByUserId[player.UserId]
end

function RunLevelService.SyncStatsToClient(player: Player)
	local data = runDataByUserId[player.UserId]
	if not data then
		return
	end
	Remotes.GetEvent("PlayerRunStatsUpdated"):FireClient(player, {
		level = data.level,
		xp = data.xp,
		xpNeeded = data.xpNeeded,
		pendingLevelUps = data.pendingLevelUps,
		goldInRun = data.goldInRun,
		totalGold = player:GetAttribute("TotalGold") or 0,
		bestWave = player:GetAttribute("BestWave") or 0,
		killsInRun = data.killsInRun,
		modifiers = data.modifiers,
	})
end

function RunLevelService.ApplyCharacterStats(player: Player)
	local data = runDataByUserId[player.UserId]
	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hum then
		return
	end
	if data then
		local newMax = GameConstants.PLAYER_BASE_MAX_HEALTH + data.modifiers.MaxHealthBonus
		local oldMax = hum.MaxHealth
		hum.MaxHealth = newMax
		if newMax > oldMax then
			hum.Health = math.min(newMax, hum.Health + (newMax - oldMax))
		end
		hum.WalkSpeed = GameConstants.DEFAULT_WALK_SPEED * data.modifiers.MoveSpeedMult
	else
		hum.MaxHealth = GameConstants.PLAYER_BASE_MAX_HEALTH
		hum.WalkSpeed = GameConstants.DEFAULT_WALK_SPEED
	end
end

function RunLevelService.AddKillRewards(player: Player, goldAmount: number, xpAmount: number)
	local data = runDataByUserId[player.UserId]
	if not data then
		return
	end
	data.killsInRun += 1
	data.goldInRun += goldAmount

	local prevTotal = (player:GetAttribute("TotalGold") or 0) :: number
	player:SetAttribute("TotalGold", prevTotal + goldAmount)

	local gainedXp = math.round(xpAmount * data.modifiers.XpMult)
	data.xp += gainedXp
	while data.xp >= data.xpNeeded do
		data.xp -= data.xpNeeded
		data.level += 1
		data.pendingLevelUps += 1
		data.xpNeeded = WaveConfig.GetXPForNextLevel(data.level)
	end

	RunLevelService.SyncStatsToClient(player)
end

local function pickThreeBuffs(): { any }
	local pool = table.clone(WaveConfig.RUN_BUFF_POOL)
	local picked = {}
	for _ = 1, math.min(GameConstants.LEVEL_UP_OPTIONS_COUNT, #pool) do
		local idx = math.random(1, #pool)
		table.insert(picked, pool[idx])
		table.remove(pool, idx)
	end
	return picked
end

local function applyBuff(player: Player, data: PlayerRunData, buffId: string)
	for _, opt in ipairs(WaveConfig.RUN_BUFF_POOL) do
		if opt.id == buffId then
			local mods = data.modifiers :: any
			mods[opt.stat] = (mods[opt.stat] or 0) + opt.delta
			RunLevelService.ApplyCharacterStats(player)
			RunLevelService.SyncStatsToClient(player)
			return
		end
	end
end

function RunLevelService.ProcessPendingLevelUps(player: Player, isStillInRun: () -> boolean)
	local data = runDataByUserId[player.UserId]
	if not data then
		return
	end

	while data.pendingLevelUps > 0 and isStillInRun() and player.Parent do
		data.pendingLevelUps -= 1
		local options = pickThreeBuffs()
		data.currentOptions = options

		local chosenId: string? = nil
		local thread = coroutine.running()
		local resolved = false

		data.activeChoiceResolve = function(selectedId: string)
			if not resolved then
				resolved = true
				chosenId = selectedId
				task.spawn(thread)
			end
		end

		Remotes.GetEvent("LevelUpPrompt"):FireClient(player, {
			level = data.level,
			remainingQueue = data.pendingLevelUps,
			timeoutSec = GameConstants.LEVEL_UP_AFK_TIMEOUT_SEC,
			options = options,
		})

		local timeoutThread = task.delay(GameConstants.LEVEL_UP_AFK_TIMEOUT_SEC, function()
			if not resolved then
				resolved = true
				data.activeChoiceResolve = nil
				local randomOpt = options[math.random(1, #options)]
				chosenId = randomOpt.id
				task.spawn(thread)
			end
		end)

		if not resolved then
			coroutine.yield()
		end
		pcall(task.cancel, timeoutThread)

		data.currentOptions = nil
		data.activeChoiceResolve = nil
		if chosenId and isStillInRun() then
			applyBuff(player, data, chosenId)
		end
	end
end

return RunLevelService
