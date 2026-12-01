--!strict
-- HubMenusController.luau
-- Tela unificada para Missões Diárias, Passe de Batalha (Grátis + Pago), Roleta Sazonal e Ranking Global.
-- Conecta também aos ProximityPrompts de LeaderboardMonument e RoletaSazonal no HubCentral,
-- anima o giro contínuo da Roleta 3D no Hub e exibe a interface da Roleta com ponteiro verde.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BattlePassConfig = require(Shared.Config.BattlePassConfig)
local DailyMissionsConfig = require(Shared.Config.DailyMissionsConfig)
local SeasonalWheelConfig = require(Shared.Config.SeasonalWheelConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local ClientProfileState = require(script.Parent.ClientProfileState)
local UIController = require(script.Parent.UIController)
local UITheme = require(script.Parent.UITheme)

local HubMenusController = {}

local MODAL_ID = "HubMenus"
local initialized = false
local activeTab = "Missions"
local lastSnapshot: { [string]: any }? = nil
local cachedLeaderboard: any = nil
local cachedWheelStatus: any = nil
local wheelStatusFetchedAt = 0
local lastWheelPrizeMsg: string? = nil
local requestPending = false
local renderFn: (() -> ())? = nil
local worldWheelSubLabel: TextLabel? = nil

local function invokeSafely(fnName: string, ...: any): (boolean, any)
	if requestPending then
		return false, { success = false, message = "Aguarde..." }
	end
	requestPending = true
	local args = { ... }
	local ok, res = pcall(function()
		return TrilhaBRemotes.GetFunction(fnName):InvokeServer(table.unpack(args))
	end)
	requestPending = false
	if not ok then
		return false, { success = false, message = "Erro de comunicação." }
	end
	return true, res
end

local function clearContent(container: Instance)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function createListScroll(parent: Instance): ScrollingFrame
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 6
	scroll.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.Padding = UDim.new(0.025, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	UITheme.AddPadding(scroll, 0.015)
	return scroll
end

local function formatDuration(totalSec: number): string
	local sec = math.max(0, math.floor(totalSec))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local function getLiveWheelRemaining(): number
	if not cachedWheelStatus then
		return 0
	end
	local baseRem = cachedWheelStatus.remainingFreeSec or 0
	local elapsed = math.floor(os.clock() - wheelStatusFetchedAt)
	return math.max(0, baseRem - elapsed)
end

local function refreshWheelStatusAsync()
	task.spawn(function()
		local ok, data = pcall(function()
			return TrilhaBRemotes.GetFunction("GetSeasonalWheelStatus"):InvokeServer()
		end)
		if ok and type(data) == "table" then
			cachedWheelStatus = data
			wheelStatusFetchedAt = os.clock()
			if renderFn and activeTab == "Wheel" then
				renderFn()
			end
		end
	end)
end

local function getSliceShortToken(slice: SeasonalWheelConfig.WheelSlice): string
	if slice.rewardType == "Gold" then
		return "$" .. tostring(slice.amount)
	elseif slice.rewardType == "CommonPack" then
		return tostring(slice.amount) .. "x"
	elseif slice.rewardType == "PassXP" then
		return "XP"
	elseif slice.rewardType == "TradeToken" then
		return "TKN"
	elseif slice.cardId == "gojo" then
		return "GOJO"
	elseif slice.cardId == "goku" then
		return "GOKU"
	end
	return "★"
end

local function findSliceIndexById(slices: { SeasonalWheelConfig.WheelSlice }, sliceId: string?): number
	if sliceId then
		for idx, slice in ipairs(slices) do
			if slice.id == sliceId then
				return idx
			end
		end
	end
	return 1
end

local function addStroke(target: GuiObject, color: Color3, thickness: number, transparency: number?)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = target
	return s
end

local function addTextOutline(lbl: TextLabel | TextButton, thickness: number)
	lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
	lbl.TextStrokeTransparency = 0
	local s = Instance.new("UIStroke")
	s.Color = Color3.new(0, 0, 0)
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	s.Parent = lbl
end

local function createWheelPopupUI(backdrop: Frame, onOpenHubTabs: () -> (), onCloseAll: () -> ())
	local overlay = Instance.new("Frame")
	overlay.Name = "RoletaSazonalOverlay"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundTransparency = 1
	overlay.Visible = false
	overlay.ZIndex = 10
	overlay.Parent = backdrop

	-- Top Header
	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.fromScale(0.92, 0.10)
	topBar.Position = UDim2.fromScale(0.5, 0.03)
	topBar.AnchorPoint = Vector2.new(0.5, 0)
	topBar.BackgroundTransparency = 1
	topBar.Parent = overlay

	local oddsBtn = UITheme.CreateButton(topBar, "ODDS", UDim2.fromScale(0.14, 0.78), UDim2.fromScale(0.0, 0.5), Color3.fromRGB(23, 18, 38), 16, 999)
	oddsBtn.AnchorPoint = Vector2.new(0, 0.5)
	oddsBtn.TextScaled = true
	addStroke(oddsBtn, Color3.fromRGB(124, 58, 237), 2.5, 0)
	local oddsConstraint = Instance.new("UISizeConstraint")
	oddsConstraint.MinSize = Vector2.new(82, 34)
	oddsConstraint.MaxSize = Vector2.new(145, 50)
	oddsConstraint.Parent = oddsBtn
	local oddsPad = Instance.new("UIPadding")
	oddsPad.PaddingTop = UDim.new(0.16, 0)
	oddsPad.PaddingBottom = UDim.new(0.16, 0)
	oddsPad.Parent = oddsBtn

	local timerLbl = UITheme.CreateLabel(topBar, "Giro Grátis em --:--:--", UDim2.fromScale(0.56, 0.96), UDim2.fromScale(0.5, 0.5), Color3.new(1, 1, 1), 30, true)
	timerLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	timerLbl.TextScaled = true
	addTextOutline(timerLbl, 2.4)

	local tabsBtn = UITheme.CreateButton(topBar, "Menu Hub", UDim2.fromScale(0.13, 0.72), UDim2.fromScale(0.915, 0.5), Color3.fromRGB(30, 41, 59), 12, 8)
	tabsBtn.AnchorPoint = Vector2.new(1, 0.5)
	addStroke(tabsBtn, Color3.fromRGB(100, 116, 139), 1.5, 0.2)

	local closeBtn = UITheme.CreateButton(topBar, "X", UDim2.fromScale(0.075, 0.78), UDim2.fromScale(1.0, 0.5), Color3.fromRGB(220, 38, 38), 22, 10)
	closeBtn.AnchorPoint = Vector2.new(1, 0.5)
	closeBtn.TextScaled = true
	addTextOutline(closeBtn, 1.8)
	addStroke(closeBtn, Color3.new(1, 1, 1), 2.2, 0.1)
	local closeAspect = Instance.new("UIAspectRatioConstraint")
	closeAspect.AspectRatio = 1
	closeAspect.Parent = closeBtn

	-- Container quadrado central da Roleta
	local wheelStage = Instance.new("Frame")
	wheelStage.Size = UDim2.fromScale(0.56, 0.56)
	wheelStage.Position = UDim2.fromScale(0.5, 0.435)
	wheelStage.AnchorPoint = Vector2.new(0.5, 0.5)
	wheelStage.BackgroundTransparency = 1
	wheelStage.Parent = overlay
	local stageAspect = Instance.new("UIAspectRatioConstraint")
	stageAspect.AspectRatio = 1
	stageAspect.Parent = wheelStage
	local stageLimit = Instance.new("UISizeConstraint")
	stageLimit.MinSize = Vector2.new(190, 190)
	stageLimit.MaxSize = Vector2.new(460, 460)
	stageLimit.Parent = wheelStage

	-- Conjunto que gira (aro externo segmentado + disco + raios + fatias + miolo)
	local rotor = Instance.new("Frame")
	rotor.Name = "WheelRotorGui"
	rotor.Size = UDim2.fromScale(1, 1)
	rotor.Position = UDim2.fromScale(0.5, 0.5)
	rotor.AnchorPoint = Vector2.new(0.5, 0.5)
	rotor.BackgroundColor3 = Color3.fromRGB(28, 32, 45)
	rotor.BorderSizePixel = 0
	rotor.Parent = wheelStage
	local rotorCorner = Instance.new("UICorner")
	rotorCorner.CornerRadius = UDim.new(1, 0)
	rotorCorner.Parent = rotor
	addStroke(rotor, Color3.fromRGB(71, 85, 105), 3, 0.15)

	-- 16 LEDs vermelhos e rebites ao redor do aro metálico externo
	for i = 0, 15 do
		local deg = (i + 0.5) * (360 / 16)
		local ledHolder = Instance.new("Frame")
		ledHolder.Size = UDim2.fromScale(1, 1)
		ledHolder.Position = UDim2.fromScale(0.5, 0.5)
		ledHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		ledHolder.BackgroundTransparency = 1
		ledHolder.Rotation = deg
		ledHolder.Parent = rotor

		local led = Instance.new("Frame")
		led.Size = UDim2.fromScale(0.09, 0.022)
		led.Position = UDim2.fromScale(0.5, 0.042)
		led.AnchorPoint = Vector2.new(0.5, 0.5)
		led.BackgroundColor3 = Color3.fromRGB(255, 36, 50)
		led.BorderSizePixel = 0
		led.Parent = ledHolder
		local lc = Instance.new("UICorner")
		lc.CornerRadius = UDim.new(1, 0)
		lc.Parent = led

		local rivetHolder = Instance.new("Frame")
		rivetHolder.Size = UDim2.fromScale(1, 1)
		rivetHolder.Position = UDim2.fromScale(0.5, 0.5)
		rivetHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		rivetHolder.BackgroundTransparency = 1
		rivetHolder.Rotation = i * (360 / 16)
		rivetHolder.Parent = rotor

		local rivet = Instance.new("Frame")
		rivet.Size = UDim2.fromScale(0.022, 0.022)
		rivet.Position = UDim2.fromScale(0.5, 0.032)
		rivet.AnchorPoint = Vector2.new(0.5, 0.5)
		rivet.BackgroundColor3 = Color3.fromRGB(148, 163, 184)
		rivet.BorderSizePixel = 0
		rivet.Parent = rivetHolder
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(1, 0)
		rc.Parent = rivet
	end

	-- Disco interno rubi escuro + contorno neon vermelho grosso
	local innerDisc = Instance.new("Frame")
	innerDisc.Size = UDim2.fromScale(0.83, 0.83)
	innerDisc.Position = UDim2.fromScale(0.5, 0.5)
	innerDisc.AnchorPoint = Vector2.new(0.5, 0.5)
	innerDisc.BackgroundColor3 = Color3.fromRGB(58, 9, 15)
	innerDisc.BorderSizePixel = 0
	innerDisc.ZIndex = 2
	innerDisc.Parent = rotor
	local discCorner = Instance.new("UICorner")
	discCorner.CornerRadius = UDim.new(1, 0)
	discCorner.Parent = innerDisc
	addStroke(innerDisc, Color3.fromRGB(255, 34, 48), 4.5, 0)

	local discGrad = Instance.new("UIGradient")
	discGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 16, 24)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(36, 5, 9)),
	})
	discGrad.Rotation = 45
	discGrad.Parent = innerDisc

	-- Fatias e raios divisores neon vermelhos
	local slices = SeasonalWheelConfig.GetSlices()
	local nSlices = #slices
	for idx, slice in ipairs(slices) do
		local spokeHolder = Instance.new("Frame")
		spokeHolder.Size = UDim2.fromScale(1, 1)
		spokeHolder.Position = UDim2.fromScale(0.5, 0.5)
		spokeHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		spokeHolder.BackgroundTransparency = 1
		spokeHolder.Rotation = (idx - 1) * (360 / nSlices)
		spokeHolder.ZIndex = 4
		spokeHolder.Parent = innerDisc

		local spoke = Instance.new("Frame")
		spoke.Size = UDim2.new(0, 3, 0.39, 0)
		spoke.Position = UDim2.fromScale(0.5, 0.5)
		spoke.AnchorPoint = Vector2.new(0.5, 1)
		spoke.BackgroundColor3 = Color3.fromRGB(255, 40, 54)
		spoke.BorderSizePixel = 0
		spoke.ZIndex = 4
		spoke.Parent = spokeHolder

		-- Conteúdo radial da fatia
		local sliceHolder = Instance.new("Frame")
		sliceHolder.Size = UDim2.fromScale(1, 1)
		sliceHolder.Position = UDim2.fromScale(0.5, 0.5)
		sliceHolder.AnchorPoint = Vector2.new(0.5, 0.5)
		sliceHolder.BackgroundTransparency = 1
		sliceHolder.Rotation = (idx - 0.5) * (360 / nSlices)
		sliceHolder.ZIndex = 3
		sliceHolder.Parent = innerDisc

		local itemTitle = UITheme.CreateLabel(sliceHolder, slice.label, UDim2.fromScale(0.28, 0.085), UDim2.fromScale(0.5, 0.13), Color3.fromRGB(248, 250, 252), 11, true)
		itemTitle.AnchorPoint = Vector2.new(0.5, 0.5)
		itemTitle.ZIndex = 3
		addTextOutline(itemTitle, 1.4)

		local iconFrame = Instance.new("Frame")
		iconFrame.Size = UDim2.fromScale(0.14, 0.14)
		iconFrame.Position = UDim2.fromScale(0.5, 0.25)
		iconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		iconFrame.BackgroundColor3 = slice.accentColor
		iconFrame.BackgroundTransparency = 0.12
		iconFrame.ZIndex = 3
		iconFrame.Parent = sliceHolder
		local ic = Instance.new("UICorner")
		ic.CornerRadius = UDim.new(1, 0)
		ic.Parent = iconFrame
		addStroke(iconFrame, Color3.new(1, 1, 1), 1.8, 0.1)

		local iconAssetId = (slice :: any).iconAssetId
		if type(iconAssetId) == "string" and iconAssetId ~= "" then
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.fromScale(0.84, 0.84)
			img.Position = UDim2.fromScale(0.5, 0.5)
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.BackgroundTransparency = 1
			img.Image = iconAssetId
			img.ScaleType = Enum.ScaleType.Fit
			img.ZIndex = 4
			img.Parent = iconFrame
		else
			local tokenLbl = UITheme.CreateLabel(iconFrame, getSliceShortToken(slice), UDim2.fromScale(0.86, 0.72), UDim2.fromScale(0.5, 0.5), Color3.new(1, 1, 1), 13, true)
			tokenLbl.AnchorPoint = Vector2.new(0.5, 0.5)
			tokenLbl.ZIndex = 4
			addTextOutline(tokenLbl, 1.3)
		end

		local pctLbl = UITheme.CreateLabel(sliceHolder, SeasonalWheelConfig.FormatChancePercent(slice.bps), UDim2.fromScale(0.22, 0.068), UDim2.fromScale(0.5, 0.365), Color3.new(1, 1, 1), 11, true)
		pctLbl.AnchorPoint = Vector2.new(0.5, 0.5)
		pctLbl.ZIndex = 3
		addTextOutline(pctLbl, 1.4)
	end

	-- Miolo central mecânico com anéis neon duplos
	local centerCap = Instance.new("Frame")
	centerCap.Size = UDim2.fromScale(0.21, 0.21)
	centerCap.Position = UDim2.fromScale(0.5, 0.5)
	centerCap.AnchorPoint = Vector2.new(0.5, 0.5)
	centerCap.BackgroundColor3 = Color3.fromRGB(23, 26, 36)
	centerCap.ZIndex = 6
	centerCap.Parent = innerDisc
	local ccCorner = Instance.new("UICorner")
	ccCorner.CornerRadius = UDim.new(1, 0)
	ccCorner.Parent = centerCap
	addStroke(centerCap, Color3.fromRGB(255, 36, 50), 3.5, 0)

	local centerInnerRing = Instance.new("Frame")
	centerInnerRing.Size = UDim2.fromScale(0.48, 0.48)
	centerInnerRing.Position = UDim2.fromScale(0.5, 0.5)
	centerInnerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	centerInnerRing.BackgroundColor3 = Color3.fromRGB(23, 26, 36)
	centerInnerRing.ZIndex = 7
	centerInnerRing.Parent = centerCap
	local cirCorner = Instance.new("UICorner")
	cirCorner.CornerRadius = UDim.new(1, 0)
	cirCorner.Parent = centerInnerRing
	addStroke(centerInnerRing, Color3.fromRGB(255, 36, 50), 3, 0)

	-- SETINHA VERDE NO TOPO (12 horas, fixa sobre a roda)
	local pointerFrame = Instance.new("Frame")
	pointerFrame.Name = "GreenTopPointer"
	pointerFrame.Size = UDim2.fromScale(0.115, 0.115)
	pointerFrame.Position = UDim2.fromScale(0.5, 0.025)
	pointerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	pointerFrame.BackgroundColor3 = Color3.fromRGB(16, 26, 22)
	pointerFrame.ZIndex = 12
	pointerFrame.Parent = wheelStage
	local pfCorner = Instance.new("UICorner")
	pfCorner.CornerRadius = UDim.new(0.25, 0)
	pfCorner.Parent = pointerFrame
	addStroke(pointerFrame, Color3.fromRGB(34, 255, 85), 3.2, 0)

	local pointerArrow = UITheme.CreateLabel(pointerFrame, "▼", UDim2.fromScale(0.92, 0.92), UDim2.fromScale(0.5, 0.52), Color3.fromRGB(74, 255, 120), 28, true)
	pointerArrow.AnchorPoint = Vector2.new(0.5, 0.5)
	pointerArrow.TextScaled = true
	pointerArrow.ZIndex = 13

	-- Banner de status / prêmio sorteado
	local rewardToast = UITheme.CreateLabel(overlay, "", UDim2.fromScale(0.75, 0.06), UDim2.fromScale(0.5, 0.76), Color3.fromRGB(134, 239, 172), 16, true)
	rewardToast.AnchorPoint = Vector2.new(0.5, 0.5)
	rewardToast.ZIndex = 12
	addTextOutline(rewardToast, 1.8)

	-- Rodapé com 3 botões + 2 checkboxes
	local footer = Instance.new("Frame")
	footer.Size = UDim2.fromScale(0.68, 0.165)
	footer.Position = UDim2.fromScale(0.5, 0.895)
	footer.AnchorPoint = Vector2.new(0.5, 0.5)
	footer.BackgroundTransparency = 1
	footer.Parent = overlay
	local fLimit = Instance.new("UISizeConstraint")
	fLimit.MinSize = Vector2.new(280, 68)
	fLimit.MaxSize = Vector2.new(720, 126)
	fLimit.Parent = footer

	local btnRow = Instance.new("Frame")
	btnRow.Size = UDim2.fromScale(1, 0.62)
	btnRow.BackgroundTransparency = 1
	btnRow.Parent = footer

	local buy1Btn = UITheme.CreateButton(btnRow, "R 19\nComprar 1", UDim2.fromScale(0.30, 1), UDim2.fromScale(0.0, 0), Color3.fromRGB(250, 204, 21), 16, 10)
	buy1Btn.TextColor3 = Color3.new(1, 1, 1)
	buy1Btn.TextScaled = true
	addTextOutline(buy1Btn, 2.0)
	addStroke(buy1Btn, Color3.fromRGB(254, 240, 138), 2.2, 0.1)

	local spinBtn = UITheme.CreateButton(btnRow, "Girar", UDim2.fromScale(0.34, 1), UDim2.fromScale(0.33, 0), Color3.fromRGB(220, 38, 38), 22, 10)
	spinBtn.TextColor3 = Color3.new(1, 1, 1)
	spinBtn.TextScaled = true
	addTextOutline(spinBtn, 2.2)
	addStroke(spinBtn, Color3.fromRGB(252, 165, 165), 2.2, 0.2)

	local buy5Btn = UITheme.CreateButton(btnRow, "R 89\nComprar 5", UDim2.fromScale(0.30, 1), UDim2.fromScale(0.70, 0), Color3.fromRGB(250, 204, 21), 16, 10)
	buy5Btn.TextColor3 = Color3.new(1, 1, 1)
	buy5Btn.TextScaled = true
	addTextOutline(buy5Btn, 2.0)
	addStroke(buy5Btn, Color3.fromRGB(254, 240, 138), 2.2, 0.1)

	-- Checkboxes (Pular Animação começa DESMARCADO para mostrar a animação rápida logo de cara)
	local skipAnim = false
	local multi5x = false
	local spinningAnim = false

	local checkRow = Instance.new("Frame")
	checkRow.Size = UDim2.fromScale(1, 0.30)
	checkRow.Position = UDim2.fromScale(0, 0.70)
	checkRow.BackgroundTransparency = 1
	checkRow.Parent = footer

	local function createCheckbox(labelText: string, posX: number, initial: boolean, onToggle: (boolean) -> ())
		local holder = Instance.new("TextButton")
		holder.Size = UDim2.fromScale(0.36, 1)
		holder.Position = UDim2.fromScale(posX, 0.5)
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.BackgroundTransparency = 1
		holder.Text = ""
		holder.Parent = checkRow

		local box = Instance.new("Frame")
		box.Size = UDim2.fromScale(0.14, 0.85)
		box.Position = UDim2.fromScale(0.12, 0.5)
		box.AnchorPoint = Vector2.new(0.5, 0.5)
		box.BackgroundColor3 = if initial then Color3.fromRGB(34, 197, 94) else Color3.fromRGB(15, 23, 42)
		box.Parent = holder
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0.25, 0)
		bc.Parent = box
		local ba = Instance.new("UIAspectRatioConstraint")
		ba.AspectRatio = 1
		ba.Parent = box
		addStroke(box, Color3.new(1, 1, 1), 1.8, 0.1)

		local mark = UITheme.CreateLabel(box, if initial then "✓" else "", UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), Color3.new(1, 1, 1), 14, true)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)

		local lbl = UITheme.CreateLabel(holder, labelText, UDim2.fromScale(0.75, 1), UDim2.fromScale(0.60, 0.5), Color3.new(1, 1, 1), 14, true)
		lbl.AnchorPoint = Vector2.new(0.5, 0.5)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		addTextOutline(lbl, 1.5)

		local state = initial
		holder.MouseButton1Click:Connect(function()
			state = not state
			mark.Text = if state then "✓" else ""
			box.BackgroundColor3 = if state then Color3.fromRGB(34, 197, 94) else Color3.fromRGB(15, 23, 42)
			onToggle(state)
		end)
	end

	createCheckbox("5x Giro", 0.34, false, function(v) multi5x = v end)
	createCheckbox("Pular Animação", 0.68, false, function(v) skipAnim = v end)

	-- Modal de Probabilidades (ODDS)
	local oddsModal = Instance.new("Frame")
	oddsModal.Size = UDim2.fromScale(1, 1)
	oddsModal.BackgroundColor3 = Color3.fromRGB(2, 6, 18)
	oddsModal.BackgroundTransparency = 0.25
	oddsModal.Visible = false
	oddsModal.ZIndex = 20
	oddsModal.Parent = overlay

	local oddsPanel = UITheme.CreateFrame(oddsModal, UDim2.fromScale(0.56, 0.64), UDim2.fromScale(0.5, 0.5), Color3.fromRGB(18, 22, 36), 12)
	oddsPanel.AnchorPoint = Vector2.new(0.5, 0.5)
	oddsPanel.ZIndex = 21
	addStroke(oddsPanel, Color3.fromRGB(124, 58, 237), 2, 0)
	local oddsPanelLimit = Instance.new("UISizeConstraint")
	oddsPanelLimit.MinSize = Vector2.new(280, 240)
	oddsPanelLimit.MaxSize = Vector2.new(540, 480)
	oddsPanelLimit.Parent = oddsPanel

	local oddsTitle = UITheme.CreateLabel(oddsPanel, "PROBABILIDADES (ODDS)", UDim2.fromScale(0.72, 0.12), UDim2.fromScale(0.04, 0.03), Color3.fromRGB(196, 181, 253), 16, true)
	oddsTitle.TextXAlignment = Enum.TextXAlignment.Left
	oddsTitle.ZIndex = 22

	local closeOddsBtn = UITheme.CreateButton(oddsPanel, "Fechar", UDim2.fromScale(0.19, 0.10), UDim2.fromScale(0.78, 0.04), Color3.fromRGB(220, 38, 38), 13, 8)
	closeOddsBtn.ZIndex = 22

	local oddsScroll = createListScroll(oddsPanel)
	oddsScroll.Size = UDim2.fromScale(0.94, 0.80)
	oddsScroll.Position = UDim2.fromScale(0.03, 0.17)
	oddsScroll.ZIndex = 22

	for idx, slice in ipairs(slices) do
		local row = UITheme.CreateFrame(oddsScroll, UDim2.fromScale(0.98, 0.14), UDim2.fromScale(0, 0), Color3.fromRGB(30, 36, 56), 8)
		row.LayoutOrder = idx
		row.ZIndex = 23
		addStroke(row, slice.accentColor, 1.4, 0.15)
		local l1 = UITheme.CreateLabel(row, slice.label, UDim2.fromScale(0.66, 0.8), UDim2.fromScale(0.03, 0.1), Color3.new(1, 1, 1), 14, true)
		l1.TextXAlignment = Enum.TextXAlignment.Left
		l1.ZIndex = 24
		local l2 = UITheme.CreateLabel(row, SeasonalWheelConfig.FormatChancePercent(slice.bps), UDim2.fromScale(0.26, 0.8), UDim2.fromScale(0.71, 0.1), slice.accentColor, 14, true)
		l2.TextXAlignment = Enum.TextXAlignment.Right
		l2.ZIndex = 24
	end

	oddsBtn.MouseButton1Click:Connect(function()
		oddsModal.Visible = true
	end)
	closeOddsBtn.MouseButton1Click:Connect(function()
		oddsModal.Visible = false
	end)
	tabsBtn.MouseButton1Click:Connect(function()
		overlay.Visible = false
		oddsModal.Visible = false
		onOpenHubTabs()
	end)
	closeBtn.MouseButton1Click:Connect(onCloseAll)

	local function animateWheelToSlice(sliceIdx: number, onFinished: () -> ())
		local sliceDeg = 360 / nSlices
		local midDeg = (sliceIdx - 0.5) * sliceDeg
		local jitter = (math.random() - 0.5) * sliceDeg * 0.42
		local targetMod = ((-midDeg + jitter) % 360 + 360) % 360

		if skipAnim then
			rotor.Rotation = targetMod
			pointerFrame.Rotation = 0
			onFinished()
			return
		end

		spinningAnim = true
		local startRot = rotor.Rotation
		local curMod = ((startRot % 360) + 360) % 360
		local delta = targetMod - curMod
		if delta < 0 then
			delta += 360
		end
		-- Giro rápido: 8 voltas em 1.75s com clique visual na setinha verde
		local endRot = startRot + 360 * 8 + delta
		local t0 = os.clock()
		local duration = 1.75
		local lastSpokeTick = math.floor(startRot / sliceDeg)

		local conn: RBXScriptConnection
		conn = RunService.RenderStepped:Connect(function()
			local alpha = math.clamp((os.clock() - t0) / duration, 0, 1)
			local eased = 1 - math.pow(1 - alpha, 3.8)
			local curRot = startRot + (endRot - startRot) * eased
			rotor.Rotation = curRot

			local spokeTick = math.floor(curRot / sliceDeg)
			if spokeTick ~= lastSpokeTick then
				lastSpokeTick = spokeTick
				pointerFrame.Rotation = -14
			else
				pointerFrame.Rotation *= 0.80
			end

			if alpha >= 1 then
				conn:Disconnect()
				rotor.Rotation = endRot
				pointerFrame.Rotation = 0
				spinningAnim = false
				onFinished()
			end
		end)
	end

	local function updateOverlayState(snapshot: { [string]: any })
		local remSec = getLiveWheelRemaining()
		local canFree = if cachedWheelStatus then (remSec == 0) else false
		local paidSpins = snapshot.seasonalWheelPaidSpins or (if cachedWheelStatus then cachedWheelStatus.paidSpins else 0) or 0

		if not cachedWheelStatus then
			timerLbl.Text = "Consultando servidor..."
		elseif canFree then
			timerLbl.Text = "Giro Grátis PRONTO!"
		else
			timerLbl.Text = `Giro Grátis em {formatDuration(remSec)}`
		end

		if canFree then
			spinBtn.Text = "Girar Grátis!"
			spinBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
		elseif paidSpins > 0 then
			spinBtn.Text = `Girar ({paidSpins})`
			spinBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
		else
			spinBtn.Text = "Girar (0)"
			spinBtn.BackgroundColor3 = Color3.fromRGB(153, 27, 27)
		end

		if lastWheelPrizeMsg then
			rewardToast.Text = lastWheelPrizeMsg
		else
			rewardToast.Text = `Temporada {SeasonalWheelConfig.SEASON_ID} • Clique em Girar ou ODDS`
		end
	end

	spinBtn.MouseButton1Click:Connect(function()
		if spinningAnim or requestPending then
			return
		end
		local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
		local remSec = getLiveWheelRemaining()
		local canFree = if cachedWheelStatus then (remSec == 0) else false
		local paidSpins = snap.seasonalWheelPaidSpins or (if cachedWheelStatus then cachedWheelStatus.paidSpins else 0) or 0

		local spinsToRun = if multi5x then (if paidSpins >= 5 then 5 elseif (if canFree then 1 else 0) + paidSpins > 0 then math.min(5, (if canFree then 1 else 0) + paidSpins) else 1) else 1
		if multi5x and spinsToRun < 5 and ((if canFree then 1 else 0) + paidSpins) > 0 then
			rewardToast.Text = `5x Giro ativo: executando {spinsToRun} giro(s) disponível(is)...`
		end

		local rewardsCollected: { string } = {}
		local lastWonId: string? = nil
		local finalRes: any = nil

		for i = 1, spinsToRun do
			local _, res = invokeSafely("SpinSeasonalWheel")
			finalRes = res
			if type(res) == "table" and type(res.status) == "table" then
				cachedWheelStatus = res.status
				wheelStatusFetchedAt = os.clock()
			end
			if res and res.success then
				lastWonId = res.sliceId
				table.insert(rewardsCollected, tostring(res.rewardLabel or res.message))
			else
				if i == 1 then
					rewardToast.Text = (res and res.message) or "Não foi possível girar."
					rewardToast.TextColor3 = Color3.fromRGB(252, 165, 165)
					updateOverlayState(lastSnapshot or ClientProfileState.GetSnapshot() or {})
					return
				end
				break
			end
		end

		local winIdx = findSliceIndexById(slices, lastWonId)
		rewardToast.TextColor3 = Color3.fromRGB(253, 224, 71)
		rewardToast.Text = "Girando..."
		animateWheelToSlice(winIdx, function()
			local msg = if #rewardsCollected > 1
				then `5x Giro: {table.concat(rewardsCollected, " | ")}`
				elseif finalRes and finalRes.message then finalRes.message
				else "Prêmio entregue!"
			lastWheelPrizeMsg = msg
			rewardToast.TextColor3 = Color3.fromRGB(134, 239, 172)
			rewardToast.Text = msg
			updateOverlayState(lastSnapshot or ClientProfileState.GetSnapshot() or {})
		end)
	end)

	buy1Btn.MouseButton1Click:Connect(function()
		local ok, msg = UIController.PromptRobuxPurchase("wheel_spin_1x")
		rewardToast.TextColor3 = if ok then Color3.fromRGB(196, 181, 253) else Color3.fromRGB(253, 224, 71)
		rewardToast.Text = msg
	end)

	buy5Btn.MouseButton1Click:Connect(function()
		rewardToast.TextColor3 = Color3.fromRGB(253, 224, 71)
		rewardToast.Text = "Pacote 5 Giros — aguardando configuração do ID no Creator Hub."
	end)

	return {
		overlay = overlay,
		timerLbl = timerLbl,
		update = updateOverlayState,
		hideSubModals = function()
			oddsModal.Visible = false
		end,
	}
end

local function startWorldWheelAnimation(roletaPart: BasePart)
	local rotorModel = roletaPart:FindFirstChild("Roleta3DModel") and roletaPart.Roleta3DModel:FindFirstChild("WheelRotor")
	if not rotorModel or not rotorModel:IsA("Model") or not rotorModel.PrimaryPart then
		return
	end

	local basePivot = rotorModel.PrimaryPart.CFrame
	local offsets: { { part: BasePart, offset: CFrame } } = {}
	for _, desc in ipairs(rotorModel:GetDescendants()) do
		if desc:IsA("BasePart") then
			table.insert(offsets, {
				part = desc,
				offset = basePivot:ToObjectSpace(desc.CFrame),
			})
		end
	end

	local angle = 0
	RunService.RenderStepped:Connect(function(dt: number)
		angle = (angle - dt * 0.35) % (math.pi * 2)
		local targetPivot = basePivot * CFrame.Angles(0, 0, angle)
		for _, item in ipairs(offsets) do
			item.part.CFrame = targetPivot * item.offset
		end
	end)
end

function HubMenusController.OpenTab(tabName: string)
	activeTab = tabName
	UIController.OpenModal(MODAL_ID)
	if tabName == "Leaderboard" then
		task.spawn(function()
			local ok, data = pcall(function()
				return TrilhaBRemotes.GetFunction("GetLeaderboard"):InvokeServer()
			end)
			if ok and type(data) == "table" then
				cachedLeaderboard = data
				if renderFn and activeTab == "Leaderboard" then
					renderFn()
				end
			end
		end)
	elseif tabName == "Wheel" then
		refreshWheelStatusAsync()
	end
	if renderFn then
		renderFn()
	end
end

function HubMenusController.Init()
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("HubMenusGui", 25)

	local backdrop = UITheme.CreateFrame(
		gui,
		UDim2.fromScale(1, 1),
		UDim2.fromScale(0, 0),
		Color3.fromRGB(2, 6, 23)
	)
	backdrop.BackgroundTransparency = 0.38

	local modal = UITheme.CreateFrame(
		backdrop,
		UDim2.fromScale(0.88, 0.82),
		UDim2.fromScale(0.5, 0.5),
		UITheme.Colors.BgPanel,
		14
	)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	UITheme.AddStroke(modal, UITheme.Colors.AccentPurple, 2, 0.1)

	local modalConstraint = Instance.new("UISizeConstraint")
	modalConstraint.MinSize = Vector2.new(300, 250)
	modalConstraint.MaxSize = Vector2.new(1060, 720)
	modalConstraint.Parent = modal

	local header = UITheme.CreateFrame(modal, UDim2.fromScale(0.96, 0.11), UDim2.fromScale(0.02, 0.02), UITheme.Colors.BgDeep, 10)
	local missionsTabBtn = UITheme.CreateButton(header, "Missões", UDim2.fromScale(0.195, 0.76), UDim2.fromScale(0.015, 0.12), UITheme.Colors.AccentGreen, 13, 8)
	local passTabBtn = UITheme.CreateButton(header, "Passe", UDim2.fromScale(0.195, 0.76), UDim2.fromScale(0.22, 0.12), UITheme.Colors.BgCard, 13, 8)
	local wheelTabBtn = UITheme.CreateButton(header, "Roleta", UDim2.fromScale(0.195, 0.76), UDim2.fromScale(0.425, 0.12), UITheme.Colors.BgCard, 13, 8)
	local rankTabBtn = UITheme.CreateButton(header, "Ranking", UDim2.fromScale(0.195, 0.76), UDim2.fromScale(0.63, 0.12), UITheme.Colors.BgCard, 13, 8)
	local closeBtn = UITheme.CreateButton(header, "X Fechar", UDim2.fromScale(0.145, 0.76), UDim2.fromScale(0.84, 0.12), UITheme.Colors.AccentRed, 13, 8)

	local statusLbl = UITheme.CreateLabel(
		modal,
		"Complete missões diárias para subir de nível no Passe Sazonal!",
		UDim2.fromScale(0.94, 0.06),
		UDim2.fromScale(0.03, 0.145),
		UITheme.Colors.TextMuted,
		13,
		true
	)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left

	local bodyFrame = UITheme.CreateFrame(modal, UDim2.fromScale(0.96, 0.755), UDim2.fromScale(0.02, 0.22), UITheme.Colors.BgDeep, 10)

	local wheelUI = createWheelPopupUI(backdrop, function()
		activeTab = "Missions"
		modal.Visible = true
		if renderFn then
			renderFn()
		end
	end, function()
		UIController.CloseModal(MODAL_ID)
	end)

	local function setStatus(msg: string, color: Color3)
		statusLbl.Text = msg
		statusLbl.TextColor3 = color
	end

	local function styleTabs()
		local tabs = {
			{ name = "Missions", btn = missionsTabBtn, color = UITheme.Colors.AccentGreen },
			{ name = "BattlePass", btn = passTabBtn, color = UITheme.Colors.AccentPurple },
			{ name = "Wheel", btn = wheelTabBtn, color = Color3.fromRGB(236, 72, 153) },
			{ name = "Leaderboard", btn = rankTabBtn, color = UITheme.Colors.AccentGold },
		}
		for _, t in ipairs(tabs) do
			local sel = (activeTab == t.name)
			t.btn.BackgroundColor3 = if sel then t.color else UITheme.Colors.BgCard
			t.btn.TextColor3 = if sel and t.name ~= "BattlePass" and t.name ~= "Wheel" then UITheme.Colors.BgDeep else UITheme.Colors.TextMain
		end
	end

	local function renderMissions(snapshot: { [string]: any })
		local dm = snapshot.dailyMissions or {}
		local progMap = dm.progress or {}
		local claimedMap = dm.claimed or {}

		local scroll = createListScroll(bodyFrame)
		for _, m in ipairs(DailyMissionsConfig.GetAllMissions()) do
			local prog = math.min(m.target, progMap[m.id] or 0)
			local isClaimed = claimedMap[m.id] == true
			local ready = (prog >= m.target) and not isClaimed

			local row = UITheme.CreateFrame(scroll, UDim2.fromScale(0.98, 0.28), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 10)
			UITheme.AddStroke(row, if isClaimed then UITheme.Colors.StrokeSubtle elseif ready then UITheme.Colors.AccentGreen else UITheme.Colors.AccentCyan, 1.5, 0.1)

			UITheme.CreateLabel(row, `{m.title} ({prog} / {m.target})`, UDim2.fromScale(0.68, 0.36), UDim2.fromScale(0.03, 0.10), UITheme.Colors.TextMain, 16, true).TextXAlignment = Enum.TextXAlignment.Left
			UITheme.CreateLabel(row, `{m.description}\nPrêmio: +{m.goldReward} Ouro | +{m.passXpReward} XP Passe`, UDim2.fromScale(0.68, 0.44), UDim2.fromScale(0.03, 0.48), UITheme.Colors.TextMuted, 12, false).TextXAlignment = Enum.TextXAlignment.Left

			local btnText = if isClaimed then "Resgatada" elseif ready then "Resgatar" else `{prog}/{m.target}`
			local btnColor = if isClaimed then UITheme.Colors.BgPanel elseif ready then UITheme.Colors.AccentGreen else UITheme.Colors.BgPanel
			local btn = UITheme.CreateButton(row, btnText, UDim2.fromScale(0.24, 0.64), UDim2.fromScale(0.73, 0.18), btnColor, 14, 8)
			if ready then
				btn.TextColor3 = UITheme.Colors.BgDeep
				btn.MouseButton1Click:Connect(function()
					local _, res = invokeSafely("ClaimDailyMission", m.id)
					setStatus(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
				end)
			end
		end
	end

	local function renderBattlePass(snapshot: { [string]: any })
		local bp = snapshot.battlePassData or {}
		local xp = bp.xp or 0
		local currentTier = BattlePassConfig.GetTierForXP(xp)
		local isPrem = bp.isPremium == true
		local cFree = bp.claimedFree or {}
		local cPrem = bp.claimedPremium or {}

		setStatus(`{BattlePassConfig.SEASON_NAME} • Nível {currentTier}/{BattlePassConfig.MAX_TIER} ({xp} XP) • Status: {if isPrem then "PREMIUM" else "Grátis"}`, UITheme.Colors.AccentPurple)

		local scroll = createListScroll(bodyFrame)

		local hasDoubleGold = Players.LocalPlayer:GetAttribute("HasDoubleGoldPass") == true
		local shopRow = UITheme.CreateFrame(scroll, UDim2.fromScale(0.98, 0.19), UDim2.fromScale(0, 0), UITheme.Colors.BgPanel, 10)
		shopRow.LayoutOrder = 0
		UITheme.AddStroke(shopRow, UITheme.Colors.AccentGold, 1.3, 0.2)

		local premBuyBtn = UITheme.CreateButton(
			shopRow,
			if isPrem then "Passe Sazonal PREMIUM ATIVO" else "Desbloquear Passe Premium (Robux)",
			UDim2.fromScale(0.47, 0.74),
			UDim2.fromScale(0.02, 0.13),
			if isPrem then UITheme.Colors.AccentGreen else UITheme.Colors.AccentPurple,
			12,
			8
		)
		if isPrem then
			premBuyBtn.TextColor3 = UITheme.Colors.BgDeep
		else
			premBuyBtn.MouseButton1Click:Connect(function()
				local ok, msg = UIController.PromptRobuxPurchase("battlepass_premium")
				setStatus(msg, if ok then UITheme.Colors.AccentPurple else UITheme.Colors.AccentGold)
			end)
		end

		local dgBuyBtn = UITheme.CreateButton(
			shopRow,
			if hasDoubleGold then "Gamepass 2x Ouro ATIVO (+100%)" else "Gamepass 2x Ouro (+100% Robux)",
			UDim2.fromScale(0.47, 0.74),
			UDim2.fromScale(0.51, 0.13),
			if hasDoubleGold then UITheme.Colors.AccentGreen else UITheme.Colors.AccentGold,
			12,
			8
		)
		dgBuyBtn.TextColor3 = UITheme.Colors.BgDeep
		if not hasDoubleGold then
			dgBuyBtn.MouseButton1Click:Connect(function()
				local ok, msg = UIController.PromptRobuxPurchase("double_gold_pass")
				setStatus(msg, if ok then UITheme.Colors.AccentGold else UITheme.Colors.AccentCyan)
			end)
		end

		for _, def in ipairs(BattlePassConfig.GetAllTiers()) do
			local unlocked = (def.tier <= currentTier)
			local key = tostring(def.tier)

			local row = UITheme.CreateFrame(scroll, UDim2.fromScale(0.98, 0.22), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 10)
			row.LayoutOrder = def.tier
			UITheme.AddStroke(row, if unlocked then UITheme.Colors.AccentPurple else UITheme.Colors.StrokeSubtle, 1.4, 0.1)

			UITheme.CreateLabel(row, `Nível {def.tier}`, UDim2.fromScale(0.14, 0.72), UDim2.fromScale(0.02, 0.14), if unlocked then UITheme.Colors.AccentGold else UITheme.Colors.TextMuted, 16, true)

			if def.freeReward then
				local freeDone = cFree[key] == true
				local canFree = unlocked and not freeDone
				local freeBtn = UITheme.CreateButton(
					row,
					`Grátis: {def.freeReward.label}` .. (if freeDone then "\n[OK]" elseif canFree then "\n[Resgatar]" else "\n[Bloq.]"),
					UDim2.fromScale(0.38, 0.76),
					UDim2.fromScale(0.18, 0.12),
					if canFree then UITheme.Colors.AccentGreen else UITheme.Colors.BgPanel,
					12,
					8
				)
				if canFree then
					freeBtn.TextColor3 = UITheme.Colors.BgDeep
					freeBtn.MouseButton1Click:Connect(function()
						local _, res = invokeSafely("ClaimBattlePassReward", def.tier, "Free")
						setStatus(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
					end)
				end
			end

			if def.premiumReward then
				local premDone = cPrem[key] == true
				local canPrem = unlocked and isPrem and not premDone
				local premBtn = UITheme.CreateButton(
					row,
					`Pago: {def.premiumReward.label}` .. (if premDone then "\n[OK]" elseif canPrem then "\n[Resgatar]" elseif not isPrem then "\n[Premium]" else "\n[Bloq.]"),
					UDim2.fromScale(0.39, 0.76),
					UDim2.fromScale(0.58, 0.12),
					if canPrem then UITheme.Colors.AccentGold else UITheme.Colors.BgPanel,
					12,
					8
				)
				if canPrem then
					premBtn.TextColor3 = UITheme.Colors.BgDeep
					premBtn.MouseButton1Click:Connect(function()
						local _, res = invokeSafely("ClaimBattlePassReward", def.tier, "Premium")
						setStatus(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
					end)
				end
			end
		end
	end

	local function renderLeaderboard()
		local data = cachedLeaderboard
		if not data then
			setStatus("Carregando Ranking Global de Waves...", UITheme.Colors.AccentGold)
			return
		end

		local rankTxt = if data.myRank then `#{data.myRank}` else "Fora do Top 10"
		setStatus(`Seu Recorde: Wave {data.myBestWave or 0} ({rankTxt}) • Prêmios Top 3–5 na reta final [DEC-019]`, UITheme.Colors.AccentGold)

		local scroll = createListScroll(bodyFrame)
		local entries = data.entries or {}
		if #entries == 0 then
			UITheme.CreateLabel(scroll, "Nenhum recorde registrado ainda. Complete waves para entrar no placar!", UDim2.fromScale(0.94, 0.25), UDim2.fromScale(0.03, 0.1), UITheme.Colors.TextMuted, 15, false)
			return
		end

		for _, entry in ipairs(entries) do
			local color = if entry.rank == 1 then UITheme.Colors.AccentGold elseif entry.rank <= 3 then UITheme.Colors.AccentCyan else UITheme.Colors.TextMain
			local row = UITheme.CreateFrame(scroll, UDim2.fromScale(0.98, 0.16), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 8)
			UITheme.AddStroke(row, color, 1.3, 0.15)
			UITheme.CreateLabel(row, `#{entry.rank} — {entry.displayName}`, UDim2.fromScale(0.64, 0.78), UDim2.fromScale(0.03, 0.11), color, 15, true).TextXAlignment = Enum.TextXAlignment.Left
			UITheme.CreateLabel(row, `Wave {entry.bestWave}`, UDim2.fromScale(0.28, 0.78), UDim2.fromScale(0.69, 0.11), color, 15, true).TextXAlignment = Enum.TextXAlignment.Right
		end
	end

	renderFn = function()
		local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
		if activeTab == "Wheel" then
			backdrop.BackgroundTransparency = 0.16
			modal.Visible = false
			wheelUI.overlay.Visible = true
			wheelUI.update(snap)
			return
		end

		backdrop.BackgroundTransparency = 0.38
		wheelUI.overlay.Visible = false
		wheelUI.hideSubModals()
		modal.Visible = true
		styleTabs()
		clearContent(bodyFrame)

		if activeTab == "Missions" then
			setStatus("Missões Diárias (reset 00:00 UTC) — Recompensa Ouro + XP do Passe.", UITheme.Colors.TextMuted)
			renderMissions(snap)
		elseif activeTab == "BattlePass" then
			renderBattlePass(snap)
		else
			renderLeaderboard()
		end
	end

	missionsTabBtn.MouseButton1Click:Connect(function()
		HubMenusController.OpenTab("Missions")
	end)
	passTabBtn.MouseButton1Click:Connect(function()
		HubMenusController.OpenTab("BattlePass")
	end)
	wheelTabBtn.MouseButton1Click:Connect(function()
		HubMenusController.OpenTab("Wheel")
	end)
	rankTabBtn.MouseButton1Click:Connect(function()
		HubMenusController.OpenTab("Leaderboard")
	end)
	closeBtn.MouseButton1Click:Connect(function()
		UIController.CloseModal(MODAL_ID)
	end)

	UIController.RegisterModal(MODAL_ID, gui, function()
		if renderFn then
			renderFn()
		end
	end, function()
		wheelUI.overlay.Visible = false
		wheelUI.hideSubModals()
	end)

	ClientProfileState.OnUpdated(function(snapshot)
		lastSnapshot = snapshot
		if gui.Enabled and renderFn then
			renderFn()
		end
	end)

	-- Atualiza regressivo da Roleta ao vivo tanto no menu quanto na placa 3D do Hub
	task.spawn(function()
		refreshWheelStatusAsync()
		while true do
			task.wait(1)
			if cachedWheelStatus then
				local rem = getLiveWheelRemaining()
				if worldWheelSubLabel then
					worldWheelSubLabel.Text = if rem > 0 then `Giro Grátis em {formatDuration(rem)}` else "Giro Grátis PRONTO!"
				end
				if gui.Enabled and activeTab == "Wheel" then
					if rem > 0 then
						wheelUI.timerLbl.Text = `Giro Grátis em {formatDuration(rem)}`
					elseif not cachedWheelStatus.canFreeSpin then
						cachedWheelStatus.canFreeSpin = true
						if renderFn then
							renderFn()
						end
					end
				end
			end
		end
	end)

	task.spawn(function()
		TrilhaBRemotes.GetEvent("RobuxPurchaseCompleted").OnClientEvent:Connect(function(info: any)
			if type(info) ~= "table" then
				return
			end
			if info.productKey == "wheel_spin_1x" then
				refreshWheelStatusAsync()
			end
			if gui.Enabled and renderFn then
				renderFn()
			end
			setStatus(info.message or "Compra Robux aplicada!", UITheme.Colors.AccentGreen)
		end)
	end)

	task.spawn(function()
		TrilhaBRemotes.GetEvent("LeaderboardUpdated").OnClientEvent:Connect(function(entries: any)
			if type(entries) == "table" and cachedLeaderboard then
				cachedLeaderboard.entries = entries
				if gui.Enabled and activeTab == "Leaderboard" and renderFn then
					renderFn()
				end
			end
		end)
	end)

	-- Conecta aos monumentos LeaderboardMonument e RoletaSazonal no Hub Central + anima Roleta 3D
	task.spawn(function()
		local localPlayer = Players.LocalPlayer
		local mapFolder = Workspace:WaitForChild("Map", 10)
		if not mapFolder then
			return
		end
		local hub = mapFolder:WaitForChild("HubCentral", 10)
		local plaza = if hub then hub:WaitForChild("HubPlaza", 10) else nil
		if not plaza then
			return
		end

		local monument = plaza:WaitForChild("LeaderboardMonument", 10)
		local rankPrompt = if monument then monument:WaitForChild("ProximityPrompt", 10) else nil
		if rankPrompt and rankPrompt:IsA("ProximityPrompt") then
			rankPrompt.Triggered:Connect(function(triggerPlayer: Player)
				if triggerPlayer == localPlayer then
					HubMenusController.OpenTab("Leaderboard")
				end
			end)
		end

		local wheelPart = plaza:WaitForChild("RoletaSazonal", 10)
		if wheelPart and wheelPart:IsA("BasePart") then
			local station = wheelPart:FindFirstChild("StationLabel")
			local sFrame = station and station:FindFirstChild("Frame")
			local sub = sFrame and sFrame:FindFirstChild("Subtitle")
			if sub and sub:IsA("TextLabel") then
				worldWheelSubLabel = sub
			end

			startWorldWheelAnimation(wheelPart)

			local wheelPrompt = wheelPart:WaitForChild("ProximityPrompt", 10)
			if wheelPrompt and wheelPrompt:IsA("ProximityPrompt") then
				wheelPrompt.Triggered:Connect(function(triggerPlayer: Player)
					if triggerPlayer == localPlayer then
						HubMenusController.OpenTab("Wheel")
					end
				end)
			end
		end
	end)
end

return HubMenusController
