--!strict
-- BossRaidService.luau
-- Milestone 5.2 (Trilha A): Boss Raid Cooperativa para até 5 jogadores em BossRaidArena

local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local Remotes = require(Shared.Network.Remotes)

local BaseAllocationService = require(script.Parent.BaseAllocationService)
local AutoCastService = require(script.Parent.AutoCastService)

local BossRaidService = {}

local queuePlayers: { Player } = {}
local activeParty: { Player } = {}
local raidActive = false
local lobbyCountdownActive = false
local raidToken = 0

local function getArenaParts()
	local raidFolder = Workspace:WaitForChild("Map"):WaitForChild("BossRaidArena")
	local arena = raidFolder:WaitForChild("ArenaBossRaid") :: Model
	local activeEnemies = arena:FindFirstChild("ActiveEnemies") :: Folder?
	if not activeEnemies then
		local f = Instance.new("Folder")
		f.Name = "ActiveEnemies"
		f.Parent = arena
		activeEnemies = f
	end
	return {
		arena = arena,
		floor = arena:WaitForChild("ArenaFloor") :: BasePart,
		playerSpawn = arena:WaitForChild("PlayerSpawn") :: BasePart,
		bossSpawn = arena:WaitForChild("BossSpawn") :: BasePart,
		activeEnemies = activeEnemies :: Folder,
	}
end

local function isInList(list: { Player }, p: Player): boolean
	return table.find(list, p) ~= nil
end

local function removeFromList(list: { Player }, p: Player)
	local idx = table.find(list, p)
	if idx then
		table.remove(list, idx)
	end
end

function BossRaidService.IsPlayerInRaid(player: Player): boolean
	return isInList(activeParty, player) or isInList(queuePlayers, player)
end

function BossRaidService.LeaveRaid(player: Player)
	removeFromList(queuePlayers, player)
	if isInList(activeParty, player) then
		removeFromList(activeParty, player)
		AutoCastService.SetPlayerActive(player, false)
		Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
			mode = "None",
			message = "Você saiu da Boss Raid.",
		})
		BaseAllocationService.TeleportPlayerToBase(player)

		if #activeParty == 0 and raidActive then
			raidActive = false
			raidToken += 1
			local parts = getArenaParts()
			parts.activeEnemies:ClearAllChildren()
		end
	end
end

local function startRaidFight()
	if raidActive or #queuePlayers == 0 then
		return
	end
	raidActive = true
	raidToken += 1
	local myToken = raidToken

	activeParty = table.clone(queuePlayers)
	table.clear(queuePlayers)

	local parts = getArenaParts()
	parts.activeEnemies:ClearAllChildren()

	for idx, p in ipairs(activeParty) do
		local char = p.Character
		local pRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		if pRoot then
			local offset = Vector3.new((idx - 3) * 7, 4, 0)
			pRoot.CFrame = parts.playerSpawn.CFrame + offset
		end
		AutoCastService.SetPlayerActive(p, true)
		AutoCastService.SetPlayerTargetFolder(p, parts.activeEnemies)
		Remotes.GetEvent("EndgameStatusUpdated"):FireClient(p, {
			mode = "BossRaid",
			partySize = #activeParty,
			message = `Boss Raid iniciada ({#activeParty}/{GameConstants.BOSS_RAID_MAX_PLAYERS} jogadores)!`,
		})
	end

	task.spawn(function()
		local template = ServerStorage:WaitForChild("Bosses"):WaitForChild("WaveBosses"):FindFirstChild("OverlordBoss") :: Model?
		if not template then
			for _, p in ipairs(table.clone(activeParty)) do
				BossRaidService.LeaveRaid(p)
			end
			return
		end

		local boss = template:Clone()
		local bRoot = boss:WaitForChild("HumanoidRootPart") :: BasePart
		local bHum = boss:WaitForChild("Humanoid") :: Humanoid
		local partyScale = math.max(1, #activeParty)
		bHum.MaxHealth = 3500 * partyScale
		bHum.Health = bHum.MaxHealth
		bHum.WalkSpeed = 14
		boss:PivotTo(parts.bossSpawn.CFrame + Vector3.new(0, 5, 0))
		boss.Parent = parts.activeEnemies

		local raidDamage = 24
		local lastCombo = os.clock()

		while raidActive and myToken == raidToken and boss.Parent and bHum.Health > 0 do
			task.wait(0.25)

			for i = #activeParty, 1, -1 do
				local p = activeParty[i]
				local c = p.Character
				local h = if c then c:FindFirstChildOfClass("Humanoid") else nil
				if not p.Parent or not h or h.Health <= 0 then
					AutoCastService.SetPlayerActive(p, false)
					table.remove(activeParty, i)
				end
			end

			if #activeParty == 0 then
				break
			end

			local nearestRoot: BasePart? = nil
			local bestDist = math.huge
			for _, p in ipairs(activeParty) do
				local c = p.Character
				local r = if c then c:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
				if r then
					local d = (r.Position - bRoot.Position).Magnitude
					if d < bestDist then
						bestDist = d
						nearestRoot = r
					end
				end
			end

			if nearestRoot then
				bHum:MoveTo(nearestRoot.Position)
			end

			local now = os.clock()
			if (now - lastCombo) >= 4.2 then
				lastCombo = now
				local slamCenter = bRoot.Position
				for _, p in ipairs(activeParty) do
					Remotes.GetEvent("EnemyTelegraph"):FireClient(p, {
						position = Vector3.new(slamCenter.X, parts.floor.Position.Y + 0.8, slamCenter.Z),
						radius = 22,
						durationSec = 1.15,
						color = Color3.fromRGB(168, 85, 247),
					})
				end
				task.delay(1.15, function()
					if raidActive and myToken == raidToken and boss.Parent and bHum.Health > 0 then
						for _, p in ipairs(activeParty) do
							local c = p.Character
							local r = if c then c:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
							local h = if c then c:FindFirstChildOfClass("Humanoid") else nil
							if r and h and h.Health > 0 and (r.Position - slamCenter).Magnitude <= 22 then
								h:TakeDamage(raidDamage)
							end
						end
					end
				end)
			end
		end

		if raidActive and myToken == raidToken and bHum.Health <= 0 then
			-- TODO [OPEN-004]: Calibrar premiação final da Boss Raid (Ouro/Pacotes/Cartas) com o Administrador
			local tempReward = 500
			for _, p in ipairs(activeParty) do
				local prevTotal = (p:GetAttribute("TotalGold") or 0) :: number
				p:SetAttribute("TotalGold", prevTotal + tempReward)
				Remotes.GetEvent("EndgameStatusUpdated"):FireClient(p, {
					mode = "BossRaid",
					message = `BOSS RAID DERROTADO! +{tempReward} Ouro (prêmio provisório)`,
				})
			end
			Debris:AddItem(boss, 0.5)
			task.wait(3.0)
		elseif boss.Parent then
			boss:Destroy()
		end

		for _, p in ipairs(table.clone(activeParty)) do
			BossRaidService.LeaveRaid(p)
		end
		raidActive = false
	end)
end

function BossRaidService.JoinQueue(player: Player, canEnterCheck: (Player) -> boolean)
	if raidActive then
		Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
			mode = "Notice",
			message = "Uma Boss Raid já está em andamento. Aguarde concluir.",
		})
		return
	end
	if isInList(queuePlayers, player) then
		return
	end
	if #queuePlayers >= GameConstants.BOSS_RAID_MAX_PLAYERS then
		Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
			mode = "Notice",
			message = "Fila da Raid cheia (5/5 jogadores).",
		})
		return
	end
	if not canEnterCheck(player) then
		return
	end

	table.insert(queuePlayers, player)
	Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
		mode = "RaidQueue",
		partySize = #queuePlayers,
		message = `Na fila da Boss Raid ({#queuePlayers}/{GameConstants.BOSS_RAID_MAX_PLAYERS}) — iniciando em breve...`,
	})

	if #queuePlayers >= GameConstants.BOSS_RAID_MAX_PLAYERS then
		startRaidFight()
	elseif not lobbyCountdownActive then
		lobbyCountdownActive = true
		task.delay(6.0, function()
			lobbyCountdownActive = false
			if #queuePlayers > 0 and not raidActive then
				startRaidFight()
			end
		end)
	end
end

function BossRaidService.Init(canEnterCheck: (Player) -> boolean)
	local hub = Workspace:WaitForChild("Map"):WaitForChild("HubCentral"):WaitForChild("HubPlaza")
	local portal = hub:WaitForChild("PortalBossRaid") :: BasePart
	local prompt = portal:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.ActionText = "Entrar na Boss Raid (5P)"
		prompt.Triggered:Connect(function(player: Player)
			BossRaidService.JoinQueue(player, canEnterCheck)
		end)
	end

	Remotes.GetEvent("RequestJoinBossRaid").OnServerEvent:Connect(function(player: Player)
		BossRaidService.JoinQueue(player, canEnterCheck)
	end)
end

return BossRaidService
