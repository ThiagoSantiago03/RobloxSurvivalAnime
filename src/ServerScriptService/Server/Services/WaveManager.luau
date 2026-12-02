--!strict
-- WaveManager.luau
-- Loop principal de waves infinitas, cap min/max para 8 bases, Boss a cada 10 ondas e Level-Up entre waves

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WaveConfig = require(Shared.Config.WaveConfig)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Network.Remotes)

local BaseAllocationService = require(script.Parent.BaseAllocationService)
local RunLevelService = require(script.Parent.RunLevelService)
local EnemyAIService = require(script.Parent.EnemyAIService)
local BossService = require(script.Parent.BossService)
local AutoCastService = require(script.Parent.AutoCastService)

local WaveManager = {}

type ActiveRunSession = {
	player: Player,
	baseInfo: GameTypes.BaseSlotInfo,
	state: GameTypes.RunStateName,
	currentWave: number,
	cancelled: boolean,
}

local sessionsByUserId: { [number]: ActiveRunSession } = {}

local function setRunPadPrompt(baseInfo: GameTypes.BaseSlotInfo, actionText: string)
	local prompt = baseInfo.runPad:FindFirstChild("StartRunPrompt")
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.ActionText = actionText
	end
end

function WaveManager.Init()
	Remotes.GetEvent("RequestStartRun").OnServerEvent:Connect(function(player: Player)
		WaveManager.ToggleOrStartRun(player)
	end)
	Remotes.GetEvent("RequestStopRun").OnServerEvent:Connect(function(player: Player)
		WaveManager.EndRun(player, false)
	end)
end

function WaveManager.IsPlayerInRun(player: Player): boolean
	return sessionsByUserId[player.UserId] ~= nil
end

function WaveManager.ToggleOrStartRun(player: Player)
	if sessionsByUserId[player.UserId] then
		WaveManager.EndRun(player, false)
	else
		WaveManager.StartRun(player)
	end
end

function WaveManager.EndRun(player: Player, wasDeath: boolean, failureMessage: string?)
	local session = sessionsByUserId[player.UserId]
	if not session then
		return
	end
	session.cancelled = true
	session.state = "RunEnded"
	sessionsByUserId[player.UserId] = nil

	AutoCastService.SetPlayerActive(player, false)
	EnemyAIService.ClearBaseEnemies(session.baseInfo)
	setRunPadPrompt(session.baseInfo, "Iniciar Run")

	local runData = RunLevelService.GetRunData(player)
	local prevBest = (player:GetAttribute("BestWave") or 0) :: number
	local reached = if wasDeath then math.max(1, session.currentWave) else session.currentWave
	if reached > prevBest then
		player:SetAttribute("BestWave", reached)
	end

	Remotes.GetEvent("RunStateChanged"):FireClient(player, {
		state = "RunEnded",
		wasDeath = wasDeath,
		failureMessage = failureMessage,
		waveReached = reached,
		bestWave = math.max(prevBest, reached),
		goldInRun = if runData then runData.goldInRun else 0,
		killsInRun = if runData then runData.killsInRun else 0,
	})

	RunLevelService.ClearRun(player)
	RunLevelService.ApplyCharacterStats(player)

	if not wasDeath then
		BaseAllocationService.TeleportPlayerToBase(player)
	end
end

function WaveManager.StartRun(player: Player, studioOptions: { startWave: number?, durationOverride: number? }?)
	if sessionsByUserId[player.UserId] then
		return
	end

	local baseInfo = BaseAllocationService.GetPlayerBase(player) or BaseAllocationService.AssignBase(player)
	if not baseInfo then
		return
	end

	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not char or not hum or hum.Health <= 0 then
		return
	end

	BaseAllocationService.TeleportPlayerToBase(player, char)
	RunLevelService.StartNewRun(player)

	local initialWave = if RunService:IsStudio() and studioOptions and studioOptions.startWave
		then math.max(1, math.floor(studioOptions.startWave))
		else 1
	local durationOverride = if RunService:IsStudio() and studioOptions and studioOptions.durationOverride
		then math.max(1, studioOptions.durationOverride)
		else nil

	local session: ActiveRunSession = {
		player = player,
		baseInfo = baseInfo,
		state = "WaveActive",
		currentWave = initialWave,
		cancelled = false,
	}
	sessionsByUserId[player.UserId] = session
	setRunPadPrompt(baseInfo, "Encerrar Run")

	local diedConn: RBXScriptConnection
	diedConn = hum.Died:Connect(function()
		diedConn:Disconnect()
		WaveManager.EndRun(player, true)
	end)

	task.spawn(function()
		local function isAliveAndActive(): boolean
			if session.cancelled or not player.Parent then
				return false
			end
			local c = player.Character
			local h = if c then c:FindFirstChildOfClass("Humanoid") else nil
			return h ~= nil and h.Health > 0
		end

		while isAliveAndActive() do
			local w = session.currentWave
			local params = WaveConfig.GetWaveParams(w)
			session.state = "WaveActive"

			Remotes.GetEvent("RunStateChanged"):FireClient(player, {
				state = "WaveActive",
				waveNumber = w,
				isBossWave = params.isBossWave,
			})

			AutoCastService.SetPlayerActive(player, true)

			local bossModel: Model? = nil
			local bossHumanoid: Humanoid? = nil
			if params.isBossWave then
				local container = baseInfo.model:FindFirstChild("ActiveEnemies") or baseInfo.model
				BossService.SpawnWaveBoss(player, baseInfo, params, isAliveAndActive)
				for _, enemy in container:GetChildren() do
					if enemy:IsA("Model") and enemy:GetAttribute("EnemyStyle") == "Boss" then
						bossModel = enemy
						bossHumanoid = enemy:FindFirstChildOfClass("Humanoid")
						break
					end
				end
				if not bossHumanoid then
					warn("[WaveManager] Chefe da onda indisponível:", w)
					WaveManager.EndRun(player, false, "O chefe não pôde entrar na arena.")
					break
				end
			end

			for _ = 1, params.minActiveEnemies do
				if not isAliveAndActive() then
					break
				end
				EnemyAIService.SpawnEnemy(player, baseInfo, params)
			end

			local timeLeft = durationOverride or params.durationSec
			durationOverride = nil -- Apenas na primeira onda de teste no Studio
			local spawnTimer = 0
			local regenTimer = 0
			local uiSyncTimer = 0

			while isAliveAndActive() do
				if bossHumanoid then
					if bossHumanoid.Health <= 0 then
						break
					end
					if not bossModel or not bossModel.Parent or bossHumanoid.Parent ~= bossModel then
						warn("[WaveManager] Chefe removido antes da derrota:", w)
						WaveManager.EndRun(player, false, "O chefe saiu da arena.")
						break
					end
				elseif timeLeft <= 0 then
					break
				end

				local step = task.wait(0.25)
				if not isAliveAndActive() or (bossHumanoid and bossHumanoid.Health <= 0) then
					break
				end
				if not bossHumanoid then
					timeLeft -= step
				end
				spawnTimer += step
				regenTimer += step
				uiSyncTimer += step

				if spawnTimer >= params.spawnIntervalSec then
					spawnTimer = 0
					local activeCount = EnemyAIService.GetActiveCount(baseInfo.baseIndex)
					if activeCount < params.maxActiveEnemies then
						EnemyAIService.SpawnEnemy(player, baseInfo, params)
					end
				end

				if regenTimer >= 1.0 then
					regenTimer = 0
					local rData = RunLevelService.GetRunData(player)
					local c = player.Character
					local h = if c then c:FindFirstChildOfClass("Humanoid") else nil
					if rData and h and h.Health > 0 and rData.modifiers.HealthRegen > 0 then
						h.Health = math.min(h.MaxHealth, h.Health + rData.modifiers.HealthRegen)
					end
				end

				if uiSyncTimer >= 0.5 then
					uiSyncTimer = 0
					Remotes.GetEvent("WaveUpdated"):FireClient(player, {
						waveNumber = w,
						timeLeft = if bossHumanoid then nil else math.max(0, math.ceil(timeLeft)),
						bossHealth = if bossHumanoid then math.ceil(bossHumanoid.Health) else nil,
						bossMaxHealth = if bossHumanoid then math.ceil(bossHumanoid.MaxHealth) else nil,
						isBossWave = params.isBossWave,
						activeEnemies = EnemyAIService.GetActiveCount(baseInfo.baseIndex),
						maxEnemies = params.maxActiveEnemies,
					})
				end
			end

			if not isAliveAndActive() then
				break
			end

			AutoCastService.SetPlayerActive(player, false)
			EnemyAIService.ClearBaseEnemies(baseInfo)

			local rData = RunLevelService.GetRunData(player)
			if rData and rData.pendingLevelUps > 0 then
				session.state = "LevelUpDraft"
				Remotes.GetEvent("RunStateChanged"):FireClient(player, {
					state = "LevelUpDraft",
					waveNumber = w,
				})
				RunLevelService.ProcessPendingLevelUps(player, isAliveAndActive)
			else
				task.wait(1.0)
			end

			if isAliveAndActive() then
				session.currentWave += 1
			end
		end

		if diedConn.Connected then
			diedConn:Disconnect()
		end
	end)
end

return WaveManager
