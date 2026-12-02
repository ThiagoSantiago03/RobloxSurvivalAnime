--!strict
-- RunHUDController.luau
-- HUD responsiva (PC + Mobile via Scale) para Trilha A: Base, Wave/Timer, HP, XP, Ouro e Level-Up Draft com Timer AFK

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local RunHUDController = {}

local player = Players.LocalPlayer
local screenGui: ScreenGui
local topLabel: TextLabel
local statsLabel: TextLabel
local xpBarFill: Frame
local healthLabel: TextLabel
local runBtn: TextButton
local draftModal: Frame
local draftHeader: TextLabel
local draftQueueLabel: TextLabel
local draftTimerLabel: TextLabel
local optionButtons: { TextButton } = {}
local draftConnections: { RBXScriptConnection } = {}
local draftSessionToken = 0
local inRun = false
local inEndgame = false
local currentBaseIndex: number? = nil

local function clearDraftConnections()
	for _, c in ipairs(draftConnections) do
		if c.Connected then
			c:Disconnect()
		end
	end
	table.clear(draftConnections)
end

local function buildUI()
	local playerGui = player:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("TrilhaAHUD")
	if existing then
		existing:Destroy()
	end

	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "TrilhaAHUD"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = false
	screenGui.Parent = playerGui

	local topFrame = Instance.new("Frame")
	topFrame.Size = UDim2.fromScale(0.44, 0.085)
	topFrame.Position = UDim2.fromScale(0.28, 0.02)
	topFrame.BackgroundColor3 = Color3.fromRGB(12, 18, 32)
	topFrame.BackgroundTransparency = 0.15
	topFrame.BorderSizePixel = 0
	topFrame.Parent = screenGui

	local topCorner = Instance.new("UICorner")
	topCorner.CornerRadius = UDim.new(0, 12)
	topCorner.Parent = topFrame

	local topStroke = Instance.new("UIStroke")
	topStroke.Color = Color3.fromRGB(56, 189, 248)
	topStroke.Thickness = 1.5
	topStroke.Parent = topFrame

	topLabel = Instance.new("TextLabel")
	topLabel.Size = UDim2.fromScale(0.96, 0.85)
	topLabel.Position = UDim2.fromScale(0.02, 0.08)
	topLabel.BackgroundTransparency = 1
	topLabel.Font = Enum.Font.GothamBold
	topLabel.TextScaled = true
	topLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
	topLabel.Text = "Base alocada • Pronto para iniciar a Run"
	topLabel.Parent = topFrame

	local bottomCard = Instance.new("Frame")
	bottomCard.Size = UDim2.fromScale(0.27, 0.16)
	bottomCard.Position = UDim2.fromScale(0.02, 0.81)
	bottomCard.BackgroundColor3 = Color3.fromRGB(12, 18, 32)
	bottomCard.BackgroundTransparency = 0.15
	bottomCard.BorderSizePixel = 0
	bottomCard.Parent = screenGui

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 12)
	bCorner.Parent = bottomCard

	statsLabel = Instance.new("TextLabel")
	statsLabel.Size = UDim2.fromScale(0.94, 0.36)
	statsLabel.Position = UDim2.fromScale(0.03, 0.06)
	statsLabel.BackgroundTransparency = 1
	statsLabel.Font = Enum.Font.GothamSemibold
	statsLabel.TextScaled = true
	statsLabel.TextXAlignment = Enum.TextXAlignment.Left
	statsLabel.TextColor3 = Color3.fromRGB(226, 232, 240)
	statsLabel.Text = "Nível 1 | Ouro: 0 | Recorde: Wave 0"
	statsLabel.Parent = bottomCard

	healthLabel = Instance.new("TextLabel")
	healthLabel.Name = "RunHealth"
	healthLabel.Size = UDim2.fromScale(0.94, 0.25)
	healthLabel.Position = UDim2.fromScale(0.03, -0.28)
	healthLabel.BackgroundColor3 = Color3.fromRGB(12, 18, 32)
	healthLabel.BackgroundTransparency = 0.15
	healthLabel.BorderSizePixel = 0
	healthLabel.TextColor3 = Color3.fromRGB(248, 250, 252)
	healthLabel.Font = Enum.Font.GothamBold
	healthLabel.TextScaled = true
	healthLabel.Text = "Vida —"
	healthLabel.Parent = bottomCard

	local xpBg = Instance.new("Frame")
	xpBg.Size = UDim2.fromScale(0.94, 0.12)
	xpBg.Position = UDim2.fromScale(0.03, 0.45)
	xpBg.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
	xpBg.BorderSizePixel = 0
	xpBg.Parent = bottomCard

	xpBarFill = Instance.new("Frame")
	xpBarFill.Size = UDim2.fromScale(0, 1)
	xpBarFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
	xpBarFill.BorderSizePixel = 0
	xpBarFill.Parent = xpBg

	runBtn = Instance.new("TextButton")
	runBtn.Size = UDim2.fromScale(0.94, 0.32)
	runBtn.Position = UDim2.fromScale(0.03, 0.62)
	runBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
	runBtn.Font = Enum.Font.GothamBold
	runBtn.TextScaled = true
	runBtn.TextColor3 = Color3.fromRGB(9, 16, 29)
	runBtn.Text = "INICIAR RUN (WAVE 1)"
	runBtn.BorderSizePixel = 0
	runBtn.Parent = bottomCard
	runBtn.Visible = false
	task.spawn(function()
		while screenGui.Parent do
			local bases = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Bases")
			local base = bases and bases:FindFirstChild("Base_" .. tostring(player:GetAttribute("BaseIndex")))
			local floor = base and base:FindFirstChild("ArenaFloor")
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local inside = false
			if floor and floor:IsA("BasePart") and root and root:IsA("BasePart") then
				local p = floor.CFrame:PointToObjectSpace(root.Position)
				inside = math.abs(p.X) <= floor.Size.X/2 and math.abs(p.Z) <= floor.Size.Z/2 and p.Y >= 0 and p.Y <= 16
			end
			runBtn.Visible = inRun or inEndgame or inside
			task.wait(0.15)
		end
	end)

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = runBtn

	runBtn.Activated:Connect(function()
		if inEndgame then
			Remotes.GetEvent("RequestLeaveEndgame"):FireServer()
		elseif inRun then
			Remotes.GetEvent("RequestStopRun"):FireServer()
		else
			Remotes.GetEvent("RequestStartRun"):FireServer()
		end
	end)

	draftModal = Instance.new("Frame")
	draftModal.Size = UDim2.fromScale(0.62, 0.46)
	draftModal.Position = UDim2.fromScale(0.19, 0.27)
	draftModal.BackgroundColor3 = Color3.fromRGB(12, 18, 32)
	draftModal.BorderSizePixel = 0
	draftModal.Visible = false
	draftModal.Parent = screenGui

	local mCorner = Instance.new("UICorner")
	mCorner.CornerRadius = UDim.new(0, 16)
	mCorner.Parent = draftModal

	local mStroke = Instance.new("UIStroke")
	mStroke.Color = Color3.fromRGB(250, 204, 21)
	mStroke.Thickness = 2
	mStroke.Parent = draftModal

	draftHeader = Instance.new("TextLabel")
	draftHeader.Size = UDim2.fromScale(0.94, 0.14)
	draftHeader.Position = UDim2.fromScale(0.03, 0.04)
	draftHeader.BackgroundTransparency = 1
	draftHeader.Font = Enum.Font.GothamBold
	draftHeader.TextScaled = true
	draftHeader.TextColor3 = Color3.fromRGB(250, 204, 21)
	draftHeader.Text = "SUBIU DE NÍVEL! ESCOLHA 1 BUFF DA RUN"
	draftHeader.Parent = draftModal

	draftQueueLabel = Instance.new("TextLabel")
	draftQueueLabel.Size = UDim2.fromScale(0.45, 0.09)
	draftQueueLabel.Position = UDim2.fromScale(0.03, 0.19)
	draftQueueLabel.BackgroundTransparency = 1
	draftQueueLabel.Font = Enum.Font.Gotham
	draftQueueLabel.TextScaled = true
	draftQueueLabel.TextXAlignment = Enum.TextXAlignment.Left
	draftQueueLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
	draftQueueLabel.Text = "Níveis na fila: 0"
	draftQueueLabel.Parent = draftModal

	draftTimerLabel = Instance.new("TextLabel")
	draftTimerLabel.Size = UDim2.fromScale(0.45, 0.09)
	draftTimerLabel.Position = UDim2.fromScale(0.52, 0.19)
	draftTimerLabel.BackgroundTransparency = 1
	draftTimerLabel.Font = Enum.Font.GothamBold
	draftTimerLabel.TextScaled = true
	draftTimerLabel.TextXAlignment = Enum.TextXAlignment.Right
	draftTimerLabel.TextColor3 = Color3.fromRGB(56, 189, 248)
	draftTimerLabel.Text = "AFK auto em 12s"
	draftTimerLabel.Parent = draftModal

	optionButtons = {}
	for i = 1, 3 do
		local optBtn = Instance.new("TextButton")
		optBtn.Size = UDim2.fromScale(0.3, 0.62)
		optBtn.Position = UDim2.fromScale(0.03 + (i - 1) * 0.32, 0.32)
		optBtn.BackgroundColor3 = Color3.fromRGB(26, 34, 52)
		optBtn.BorderSizePixel = 0
		optBtn.Font = Enum.Font.GothamBold
		optBtn.TextWrapped = true
		optBtn.TextScaled = true
		optBtn.TextColor3 = Color3.fromRGB(248, 250, 252)
		optBtn.Text = "Buff"
		optBtn.Parent = draftModal

		local oCorner = Instance.new("UICorner")
		oCorner.CornerRadius = UDim.new(0, 12)
		oCorner.Parent = optBtn

		local oStroke = Instance.new("UIStroke")
		oStroke.Color = Color3.fromRGB(56, 189, 248)
		oStroke.Thickness = 1.5
		oStroke.Parent = optBtn

		table.insert(optionButtons, optBtn)
	end
end

function RunHUDController.Init()
	buildUI()

	local healthChanged: RBXScriptConnection? = nil
	local maxHealthChanged: RBXScriptConnection? = nil
	local function trackHealth(character: Model)
		local humanoid = character:WaitForChild("Humanoid") :: Humanoid
		if player.Character ~= character then
			return
		end
		if healthChanged then
			healthChanged:Disconnect()
		end
		if maxHealthChanged then
			maxHealthChanged:Disconnect()
		end

		local function updateHealth()
			healthLabel.Text = `Vida {math.ceil(humanoid.Health)} / {math.ceil(humanoid.MaxHealth)}`
		end
		healthChanged = humanoid.HealthChanged:Connect(updateHealth)
		maxHealthChanged = humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
		updateHealth()
	end
	player.CharacterAdded:Connect(trackHealth)
	if player.Character then
		task.spawn(trackHealth, player.Character)
	end

	task.spawn(function()
		local ok, initial = pcall(function()
			return Remotes.GetFunction("GetInitialState"):InvokeServer()
		end)
		if ok and typeof(initial) == "table" then
			currentBaseIndex = initial.baseIndex
			inRun = initial.inRun == true
			topLabel.Text = `Base {currentBaseIndex or "?"} • Pronta para Wave 1`
			statsLabel.Text = `Nível 1 | Ouro Total: {initial.totalGold or 0} | Recorde: Wave {initial.bestWave or 0}`
		end
	end)

	Remotes.GetEvent("BaseAllocated").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) == "table" then
			currentBaseIndex = payload.baseIndex
			if not inRun then
				topLabel.Text = `Base {currentBaseIndex} alocada • Entre na arena para iniciar`
			end
		end
	end)

	Remotes.GetEvent("RunStateChanged").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		if payload.state == "WaveActive" then
			inRun = true
			clearDraftConnections()
			draftModal.Visible = false
			runBtn.BackgroundColor3 = Color3.fromRGB(244, 63, 94)
			runBtn.Text = "ENCERRAR RUN"
			local tag = if payload.isBossWave then "⚠️ BOSS WAVE" else "Wave"
			topLabel.Text = `Base {currentBaseIndex or "?"} • {tag} {payload.waveNumber}`
		elseif payload.state == "LevelUpDraft" then
			topLabel.Text = `Wave {payload.waveNumber} concluída • Escolha seus Buffs!`
		elseif payload.state == "RunEnded" then
			inRun = false
			clearDraftConnections()
			draftModal.Visible = false
			runBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
			runBtn.Text = "INICIAR RUN (WAVE 1)"
			local result = if payload.wasDeath then "Derrota" else "Run encerrada"
			topLabel.Text = payload.failureMessage or `{result} na Wave {payload.waveReached} • +{payload.goldInRun} Ouro`
			local bestWave = math.max(payload.bestWave or 0, player:GetAttribute("BestWave") or 0)
			statsLabel.Text = `Ouro da run: {payload.goldInRun} | Recorde: W{bestWave}`
			xpBarFill.Size = UDim2.fromScale(0, 1)
		end
	end)

	Remotes.GetEvent("EndgameStatusUpdated").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		if payload.mode == "BossRush" or payload.mode == "BossRaid" then
			inEndgame = true
			runBtn.BackgroundColor3 = Color3.fromRGB(244, 63, 94)
			runBtn.Text = "SAIR DO ENDGAME"
		elseif payload.mode == "None" then
			inEndgame = false
			runBtn.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
			runBtn.Text = "INICIAR RUN (WAVE 1)"
		end
		if payload.message then
			topLabel.Text = payload.message
		end
	end)

	Remotes.GetEvent("WaveUpdated").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or not inRun then
			return
		end
		if payload.isBossWave then
			topLabel.Text = `Wave {payload.waveNumber} • Derrote o chefe | HP {payload.bossHealth or "?"}/{payload.bossMaxHealth or "?"}`
		else
			topLabel.Text = `Wave {payload.waveNumber} • Sobreviva | {payload.timeLeft}s | Ativos: {payload.activeEnemies}/{payload.maxEnemies}`
		end
	end)

	Remotes.GetEvent("PlayerRunStatsUpdated").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local ratio = math.clamp((payload.xp or 0) / math.max(1, payload.xpNeeded or 1), 0, 1)
		xpBarFill.Size = UDim2.fromScale(ratio, 1)
		statsLabel.Text = `Nv.{payload.level} | Ouro Run: {payload.goldInRun} (Total: {payload.totalGold}) | Recorde: W{payload.bestWave}`
	end)

	Remotes.GetEvent("LevelUpPrompt").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" or typeof(payload.options) ~= "table" then
			return
		end
		clearDraftConnections()
		draftSessionToken += 1
		local myToken = draftSessionToken

		draftHeader.Text = `SUBIU PARA O NÍVEL {payload.level}! ESCOLHA 1 BUFF`
		draftQueueLabel.Text = `Próximos níveis na fila: {payload.remainingQueue or 0}`
		draftModal.Visible = true

		for idx, btn in ipairs(optionButtons) do
			local opt = payload.options[idx]
			if opt then
				btn.Visible = true
				btn.Text = `{opt.title}\n\n{opt.description}`
				local conn = btn.Activated:Connect(function()
					if myToken ~= draftSessionToken then
						return
					end
					clearDraftConnections()
					draftModal.Visible = false
					Remotes.GetEvent("LevelUpChoiceSelected"):FireServer(opt.id)
				end)
				table.insert(draftConnections, conn)
			else
				btn.Visible = false
			end
		end

		local remainingSec = payload.timeoutSec or 12
		task.spawn(function()
			while remainingSec > 0 and myToken == draftSessionToken and draftModal.Visible do
				draftTimerLabel.Text = `AFK auto em {remainingSec}s`
				task.wait(1)
				remainingSec -= 1
			end
			if myToken == draftSessionToken then
				draftModal.Visible = false
			end
		end)
	end)
end

return RunHUDController
