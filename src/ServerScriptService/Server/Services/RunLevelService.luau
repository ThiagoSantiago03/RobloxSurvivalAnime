--!strict
-- RunLevelService.luau
-- Sistema de XP por abate e Level-Up Draft entre waves com fila de níveis e timer AFK (DEC-016)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local WaveConfig = require(Shared.Config.WaveConfig)
local StarterLoadoutProvider = require(Shared.Config.StarterLoadoutProvider)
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
	skillUpgradeSlots: { [string]: number },
	trunksGuardUntil: number?,
	yutaShieldUntil: number?,
	yutaShield: number?,
	yutaBroke: boolean?,
	markedEnemy: Model?,
	markUntil: number?,
	calmUntil: number?,
	minatoBoostUntil: number?,
	minatoMovingSince: number?,
	minatoPreviousPosition: Vector3?,
	minatoReadyAt: number?,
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
		-- Valida que buffId realmente está entre as 3 opções sorteadas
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
		skillUpgradeSlots = {},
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

function RunLevelService.ApplyEnemyHit(player: Player, humanoid: Humanoid, damage: number)
	local data = runDataByUserId[player.UserId]
	if data and (data.trunksGuardUntil or 0) > os.clock() then
		data.trunksGuardUntil = nil
		damage = math.max(1, math.round(damage * 0.5))
	end
	if data and (data.yutaShieldUntil or 0) > os.clock() and (data.yutaShield or 0) > 0 then
		local absorbed = math.min(damage, data.yutaShield or 0)
		data.yutaShield = (data.yutaShield or 0) - absorbed
		damage -= absorbed
		if data.yutaShield == 0 then data.yutaBroke = true end
	end
	if damage > 0 then humanoid:TakeDamage(damage) end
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
		local speedBonus = if (data.minatoBoostUntil or 0) > os.clock() then 0.2 else 0
		hum.WalkSpeed = GameConstants.DEFAULT_WALK_SPEED * (data.modifiers.MoveSpeedMult + speedBonus)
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

local PILOT_UPGRADES = {
	goku = { id = "kamehameha_pierce", title = "Atravessar · Kamehameha", description = "Alvos em linha: 1 → 2 nesta run." },
	kakashi = { id = "kakashi_mark_duration", title = "Marca duradoura · Kakashi", description = "Duração da Marca: 3 → 5 s nesta run." },
	gojo = { id = "gojo_pull_radius", title = "Atração ampla · Gojo", description = "Raio de puxão: +4 studs nesta run." },
	giyu = { id = "giyu_calm_duration", title = "Calmaria prolongada · Giyu", description = "Duração da Calmaria: 0,65 → 1 s nesta run." },
	minato = { id = "minato_boost_duration", title = "Passo longo · Minato", description = "Duração do impulso: 2 → 3 s nesta run." },
} :: { [string]: { id: string, title: string, description: string } }

local function pickThreeBuffs(player: Player, data: PlayerRunData): ({ any }, number?, string?)
	local pool = table.clone(WaveConfig.RUN_BUFF_POOL)
	local picked = {}
	local eligible = {}
	local seen: { [string]: boolean } = {}
	local slots = StarterLoadoutProvider.GetPlayerEquippedSlots(player)
	for slot = 1, math.min(GameConstants.MAX_EQUIPPED_CARDS, #slots) do
		local cardId = slots[slot].cardId
		local upgrade = PILOT_UPGRADES[cardId]
		if upgrade and not data.skillUpgradeSlots[upgrade.id] and not seen[cardId] then
			seen[cardId] = true
			table.insert(eligible, { slot = slot, cardId = cardId, option = upgrade })
		end
	end
	local selected = if #eligible > 0 then eligible[math.random(1, #eligible)] else nil
	if selected then
		table.insert(picked, selected.option)
	end
	for _ = 1, math.min(GameConstants.LEVEL_UP_OPTIONS_COUNT - #picked, #pool) do
		local idx = math.random(1, #pool)
		table.insert(picked, pool[idx])
		table.remove(pool, idx)
	end
	return picked, if selected then selected.slot else nil, if selected then selected.cardId else nil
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

-- Processa todos os níveis acumulados em sequência (DEC-016) com cooldown AFK
function RunLevelService.ProcessPendingLevelUps(player: Player, isStillInRun: () -> boolean)
	local data = runDataByUserId[player.UserId]
	if not data then
		return
	end

	while data.pendingLevelUps > 0 and isStillInRun() and player.Parent do
		data.pendingLevelUps -= 1
		local options, upgradeSlot, upgradeCardId = pickThreeBuffs(player, data)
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

		-- Timer AFK: escolhe aleatoriamente se o jogador não clicar a tempo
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
		if chosenId and isStillInRun() and runDataByUserId[player.UserId] == data then
			local upgrade = if upgradeCardId then PILOT_UPGRADES[upgradeCardId] else nil
			if upgrade and upgradeSlot and chosenId == upgrade.id then
				local slot = StarterLoadoutProvider.GetPlayerEquippedSlots(player)[upgradeSlot]
				if slot and slot.cardId == upgradeCardId then
					data.skillUpgradeSlots[chosenId] = upgradeSlot
				end
			else
				applyBuff(player, data, chosenId)
			end
		end
	end
end

return RunLevelService
