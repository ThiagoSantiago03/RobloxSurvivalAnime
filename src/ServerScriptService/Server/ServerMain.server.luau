--!strict
-- ServerMain.server.luau
-- Ponto de entrada único da Trilha A no servidor (Sobrevivência de Anime)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local Remotes = require(Shared.Network.Remotes)

Remotes.Init()

-- Câmera em 3ª pessoa padrão conforme DEC-017
StarterPlayer.CameraMode = GameConstants.CAMERA_MODE

local Services = script.Parent:WaitForChild("Services")
local BaseAllocationService = require(Services.BaseAllocationService)
local RunLevelService = require(Services.RunLevelService)
local EnemyAIService = require(Services.EnemyAIService)
local AutoCastService = require(Services.AutoCastService)
local WaveManager = require(Services.WaveManager)
local BossRushService = require(Services.BossRushService)
local BossRaidService = require(Services.BossRaidService)
local WaveConfig = require(Shared.Config.WaveConfig)

BaseAllocationService.Init(function(player: Player)
	WaveManager.ToggleOrStartRun(player)
end)
RunLevelService.Init()
EnemyAIService.Init()
AutoCastService.Init()
WaveManager.Init()

local function canEnterEndgame(player: Player): boolean
	return not WaveManager.IsPlayerInRun(player)
		and not BossRushService.IsPlayerInRush(player)
		and not BossRaidService.IsPlayerInRaid(player)
end

BossRushService.Init(canEnterEndgame)
BossRaidService.Init(canEnterEndgame)

Remotes.GetEvent("RequestLeaveEndgame").OnServerEvent:Connect(function(player: Player)
	BossRushService.LeaveRush(player)
	BossRaidService.LeaveRaid(player)
end)

local getInitialFn = Remotes.GetFunction("GetInitialState")
getInitialFn.OnServerInvoke = function(player: Player)
	local baseInfo = BaseAllocationService.GetPlayerBase(player)
	return {
		baseIndex = if baseInfo then baseInfo.baseIndex else nil,
		totalGold = player:GetAttribute("TotalGold") or 0,
		bestWave = player:GetAttribute("BestWave") or 0,
		inRun = WaveManager.IsPlayerInRun(player),
	}
end

local function onPlayerAdded(player: Player)
	player:SetAttribute("TotalGold", player:GetAttribute("TotalGold") or 0)
	player:SetAttribute("BestWave", player:GetAttribute("BestWave") or 0)

	player.CharacterAdded:Connect(function(character: Model)
		task.wait(0.15)
		if not WaveManager.IsPlayerInRun(player) then
			BaseAllocationService.TeleportPlayerToBase(player, character)
		end
		RunLevelService.ApplyCharacterStats(player)
	end)

	BaseAllocationService.AssignBase(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

Players.PlayerRemoving:Connect(function(player: Player)
	WaveManager.EndRun(player, false)
	BossRushService.LeaveRush(player)
	BossRaidService.LeaveRaid(player)
	BaseAllocationService.ReleaseBase(player)
end)

-- Ponte QA exclusiva de Studio (nunca ativa em servidores publicados)
if RunService:IsStudio() then
	local qaBridge = script.Parent:FindFirstChild("QA_Bridge") :: BindableFunction?
	if not qaBridge then
		local bf = Instance.new("BindableFunction")
		bf.Name = "QA_Bridge"
		bf.Parent = script.Parent
		qaBridge = bf
	end

	(qaBridge :: BindableFunction).OnInvoke = function(action: string, arg1: any, arg2: any)
		local player = Players:GetPlayers()[1]
		if action == "StartWave" and player then
			WaveManager.EndRun(player, false)
			task.wait(0.1)
			WaveManager.StartRun(player, { startWave = arg1, durationOverride = arg2 })
			return true
		elseif action == "EndRun" and player then
			WaveManager.EndRun(player, false)
			return true
		elseif action == "GrantXP" and player then
			RunLevelService.AddKillRewards(player, arg1 or 0, arg2 or 120)
			return true
		elseif action == "GetRunStatus" and player then
			local baseInfo = BaseAllocationService.GetPlayerBase(player)
			local runData = RunLevelService.GetRunData(player)
			return {
				inRun = WaveManager.IsPlayerInRun(player),
				baseIndex = if baseInfo then baseInfo.baseIndex else -1,
				activeEnemies = if baseInfo then EnemyAIService.GetActiveCount(baseInfo.baseIndex) else -1,
				level = if runData then runData.level else 0,
				pendingLevelUps = if runData then runData.pendingLevelUps else 0,
				goldInRun = if runData then runData.goldInRun else 0,
				damageMult = if runData then runData.modifiers.DamageMult else 1,
				atkSpdMult = if runData then runData.modifiers.AttackSpeedMult else 1,
				maxHpBonus = if runData then runData.modifiers.MaxHealthBonus else 0,
			}
		elseif action == "StressSpawnAllBases" and player then
			local params = WaveConfig.GetWaveParams(25)
			local totalSpawned = 0
			for idx = 1, 8 do
				local b = BaseAllocationService.GetBaseByIndex(idx)
				if b then
					EnemyAIService.ClearBaseEnemies(b)
					for _ = 1, params.maxActiveEnemies do
						if EnemyAIService.SpawnEnemy(player, b, params) then
							totalSpawned += 1
						end
					end
				end
			end
			return totalSpawned
		elseif action == "ClearAllBases" then
			local remaining = 0
			for idx = 1, 8 do
				local b = BaseAllocationService.GetBaseByIndex(idx)
				if b then
					EnemyAIService.ClearBaseEnemies(b)
					remaining += EnemyAIService.GetActiveCount(idx)
				end
			end
			return remaining
		end
		return nil
	end
end

print("[ServerMain] Sobrevivencia de Anime (Trilha A) inicializado com sucesso.")
