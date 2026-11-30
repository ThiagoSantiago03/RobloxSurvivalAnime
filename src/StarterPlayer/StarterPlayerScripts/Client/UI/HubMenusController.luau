--!strict
-- HubMenusController.luau
-- Tela unificada para Missões Diárias, Passe de Batalha (Grátis + Pago), Roleta Sazonal e Ranking Global.
-- Conecta também aos ProximityPrompts de LeaderboardMonument e RoletaSazonal no HubCentral.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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

	local gui = UITheme.CreateScreenGui("HubMenusGui", 15)

	local backdrop = UITheme.CreateFrame(
		gui,
		UDim2.fromScale(1, 1),
		UDim2.fromScale(0, 0),
		Color3.fromRGB(2, 6, 23)
	)
	backdrop.BackgroundTransparency = 0.45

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

	local wheelTimerLabel: TextLabel? = nil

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

	local function getLiveWheelRemaining(): number
		if not cachedWheelStatus then
			return 0
		end
		local baseRem = cachedWheelStatus.remainingFreeSec or 0
		local elapsed = math.floor(os.clock() - wheelStatusFetchedAt)
		return math.max(0, baseRem - elapsed)
	end

	local function renderWheel(snapshot: { [string]: any })
		local remSec = getLiveWheelRemaining()
		local canFree = if cachedWheelStatus then (remSec == 0) else false
		local paidSpins = snapshot.seasonalWheelPaidSpins or (if cachedWheelStatus then cachedWheelStatus.paidSpins else 0) or 0

		if lastWheelPrizeMsg then
			setStatus(lastWheelPrizeMsg, UITheme.Colors.AccentGreen)
		else
			setStatus(`Roleta Sazonal (Temporada {SeasonalWheelConfig.SEASON_ID}) — 1 giro grátis a cada 24h + giros extras com Robux.`, Color3.fromRGB(236, 72, 153))
		end

		local actionBar = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.97, 0.21), UDim2.fromScale(0.015, 0.025), UITheme.Colors.BgPanel, 10)
		UITheme.AddStroke(actionBar, Color3.fromRGB(236, 72, 153), 1.4, 0.15)

		local timerTxt = if not cachedWheelStatus then "Consultando servidor..."
			elseif canFree then `Giro Grátis PRONTO!  •  Giros Extras: {paidSpins}`
			else `Próximo Grátis em {formatDuration(remSec)}  •  Giros Extras: {paidSpins}`

		local wLbl = UITheme.CreateLabel(actionBar, timerTxt, UDim2.fromScale(0.46, 0.78), UDim2.fromScale(0.02, 0.11), if canFree then UITheme.Colors.AccentGreen else UITheme.Colors.TextMain, 14, true)
		wLbl.TextXAlignment = Enum.TextXAlignment.Left
		wheelTimerLabel = wLbl

		local spinBtnText = if canFree then "Girar Grátis!" elseif paidSpins > 0 then `Usar Giro Extra ({paidSpins})` else "Aguardar Cooldown"
		local spinBtnColor = if canFree then UITheme.Colors.AccentGreen elseif paidSpins > 0 then UITheme.Colors.AccentCyan else UITheme.Colors.BgCard
		local spinBtn = UITheme.CreateButton(actionBar, spinBtnText, UDim2.fromScale(0.24, 0.72), UDim2.fromScale(0.495, 0.14), spinBtnColor, 13, 8)
		if canFree or paidSpins > 0 then
			spinBtn.TextColor3 = UITheme.Colors.BgDeep
		end

		spinBtn.MouseButton1Click:Connect(function()
			local _, res = invokeSafely("SpinSeasonalWheel")
			if type(res) == "table" and type(res.status) == "table" then
				cachedWheelStatus = res.status
				wheelStatusFetchedAt = os.clock()
			end
			if res and res.success then
				lastWheelPrizeMsg = res.message
				setStatus(res.message, UITheme.Colors.AccentGreen)
			else
				setStatus((res and res.message) or "Não foi possível girar.", UITheme.Colors.AccentRed)
			end
			if renderFn then
				renderFn()
			end
		end)

		local buySpinBtn = UITheme.CreateButton(actionBar, "Giro Extra (Robux)", UDim2.fromScale(0.23, 0.72), UDim2.fromScale(0.75, 0.14), UITheme.Colors.AccentPurple, 12, 8)
		buySpinBtn.MouseButton1Click:Connect(function()
			local ok, msg = UIController.PromptRobuxPurchase("wheel_spin_1x")
			setStatus(msg, if ok then UITheme.Colors.AccentPurple else UITheme.Colors.AccentGold)
		end)

		local gridHolder = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.97, 0.72), UDim2.fromScale(0.015, 0.26), UITheme.Colors.BgPanel, 10)
		local scroll = Instance.new("ScrollingFrame")
		scroll.Size = UDim2.fromScale(1, 1)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.CanvasSize = UDim2.fromScale(0, 0)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.ScrollBarThickness = 6
		scroll.Parent = gridHolder

		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromScale(0.232, 0.44)
		grid.CellPadding = UDim2.fromScale(0.018, 0.04)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll
		UITheme.AddPadding(scroll, 0.02)

		for idx, slice in ipairs(SeasonalWheelConfig.GetSlices()) do
			local card = UITheme.CreateFrame(scroll, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 8)
			card.LayoutOrder = idx
			UITheme.AddStroke(card, slice.accentColor, 1.5, 0.1)
			UITheme.CreateLabel(card, slice.label, UDim2.fromScale(0.92, 0.50), UDim2.fromScale(0.04, 0.10), slice.accentColor, 14, true)
			UITheme.CreateLabel(card, `Chance: {SeasonalWheelConfig.FormatChancePercent(slice.bps)}`, UDim2.fromScale(0.92, 0.28), UDim2.fromScale(0.04, 0.64), UITheme.Colors.TextMuted, 11, false)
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
		wheelTimerLabel = nil
		styleTabs()
		clearContent(bodyFrame)
		local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
		if activeTab == "Missions" then
			setStatus("Missões Diárias (reset 00:00 UTC) — Recompensa Ouro + XP do Passe.", UITheme.Colors.TextMuted)
			renderMissions(snap)
		elseif activeTab == "BattlePass" then
			renderBattlePass(snap)
		elseif activeTab == "Wheel" then
			renderWheel(snap)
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
	end)

	ClientProfileState.OnUpdated(function(snapshot)
		lastSnapshot = snapshot
		if gui.Enabled and renderFn then
			renderFn()
		end
	end)

	-- Atualiza regressivo da Roleta ao vivo enquanto aberta
	task.spawn(function()
		while true do
			task.wait(1)
			if gui.Enabled and activeTab == "Wheel" and wheelTimerLabel and cachedWheelStatus then
				local rem = getLiveWheelRemaining()
				local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
				local paid = snap.seasonalWheelPaidSpins or cachedWheelStatus.paidSpins or 0
				if rem > 0 then
					wheelTimerLabel.Text = `Próximo Grátis em {formatDuration(rem)}  •  Giros Extras: {paid}`
				elseif not cachedWheelStatus.canFreeSpin then
					cachedWheelStatus.canFreeSpin = true
					if renderFn then
						renderFn()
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

	-- Conecta aos monumentos LeaderboardMonument e RoletaSazonal no Hub Central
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
		local wheelPrompt = if wheelPart then wheelPart:WaitForChild("ProximityPrompt", 10) else nil
		if wheelPrompt and wheelPrompt:IsA("ProximityPrompt") then
			wheelPrompt.Triggered:Connect(function(triggerPlayer: Player)
				if triggerPlayer == localPlayer then
					HubMenusController.OpenTab("Wheel")
				end
			end)
		end
	end)
end

return HubMenusController
