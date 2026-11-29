--!strict
-- ServerMain.server.luau
-- Ponto de entrada único da Trilha A no servidor (Sobrevivência de Anime)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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

print("[ServerMain] Sobrevivencia de Anime (Trilha A) inicializado com sucesso.")
