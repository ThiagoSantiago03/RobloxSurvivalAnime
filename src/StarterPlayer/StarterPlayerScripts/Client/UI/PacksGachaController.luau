--!strict
-- PacksGachaController.luau
-- Tela de compra e abertura de pacotes (Inicial, Comum 1x/3x/10x, Ultimate), Pity e chances (%).
-- Integra com o botão Pacotes da dock e com MercadinhoCentral (Hub) + BaseShopStand (Base do jogador).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local PackConfig = require(Shared.Config.PackConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local ClientProfileState = require(script.Parent.ClientProfileState)
local UIController = require(script.Parent.UIController)
local UITheme = require(script.Parent.UITheme)

local PacksGachaController = {}

local function addPackIllustration(parent: Frame)
	local image = Instance.new("ImageLabel")
	image.Name = "PackIllustration"
	image.BackgroundTransparency = 1
	image.Image = "rbxassetid://119052064338764"
	image.ScaleType = Enum.ScaleType.Fit
	image.Size = UDim2.fromScale(0.18, 0.48)
	image.Position = UDim2.fromScale(0.025, 0.055)
	image.Parent = parent
end

local MODAL_ID = "PacksGacha"
local initialized = false
local requestPending = false
local showRates = false
local ratesPackId = "comum"
local lastResults: { any } = {}
local lastSnapshot: { [string]: any }? = nil

local function invokeSafely(fnName: string, ...: any): (boolean, any)
	if requestPending then
		return false, { success = false, message = "Abertura em andamento..." }
	end
	requestPending = true
	local args = { ... }
	local ok, res = pcall(function()
		return TrilhaBRemotes.GetFunction(fnName):InvokeServer(table.unpack(args))
	end)
	requestPending = false
	if not ok then
		return false, { success = false, message = "Erro ao comunicar com o servidor." }
	end
	return true, res
end

local function clearChildrenGui(container: Instance)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function PacksGachaController.Open()
	UIController.OpenModal(MODAL_ID)
end

function PacksGachaController.Init()
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("PacksGachaGui", 16)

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
	UITheme.AddStroke(modal, UITheme.Colors.AccentGold, 2, 0.1)

	local modalConstraint = Instance.new("UISizeConstraint")
	modalConstraint.MinSize = Vector2.new(300, 250)
	modalConstraint.MaxSize = Vector2.new(1040, 700)
	modalConstraint.Parent = modal

	-- Cabeçalho: Título, Ouro, Pity e Fechar
	local header = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.96, 0.115),
		UDim2.fromScale(0.02, 0.02),
		UITheme.Colors.BgDeep,
		10
	)

	local titleLbl = UITheme.CreateLabel(
		header,
		"Mercado de Pacotes",
		UDim2.fromScale(0.32, 0.78),
		UDim2.fromScale(0.02, 0.11),
		UITheme.Colors.AccentGold,
		18,
		true
	)
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left

	local goldLbl = UITheme.CreateLabel(
		header,
		"Ouro: 0",
		UDim2.fromScale(0.22, 0.78),
		UDim2.fromScale(0.35, 0.11),
		UITheme.Colors.TextMain,
		15,
		true
	)

	local pityLbl = UITheme.CreateLabel(
		header,
		"Pity: 0/25 (Elite+) | 0/100 (Mítico+)",
		UDim2.fromScale(0.26, 0.78),
		UDim2.fromScale(0.57, 0.11),
		UITheme.Colors.AccentCyan,
		12,
		true
	)

	local closeBtn = UITheme.CreateButton(
		header,
		"X Fechar",
		UDim2.fromScale(0.14, 0.74),
		UDim2.fromScale(0.845, 0.13),
		UITheme.Colors.AccentRed,
		14,
		8
	)

	local statusLbl = UITheme.CreateLabel(
		modal,
		"Escolha um pacote para abrir ou consulte as chances (%).",
		UDim2.fromScale(0.94, 0.06),
		UDim2.fromScale(0.03, 0.145),
		UITheme.Colors.TextMuted,
		13,
		true
	)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left

	-- Área dos Pacotes (Esquerda/Topo) e Resultados/Chances (Baixo)
	local packsRow = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.96, 0.34),
		UDim2.fromScale(0.02, 0.215),
		UITheme.Colors.BgDeep,
		10
	)
	packsRow.BackgroundTransparency = 1

	-- Card Pacote Comum (Ouro)
	local commonCard = UITheme.CreateFrame(
		packsRow,
		UDim2.fromScale(0.56, 1),
		UDim2.fromScale(0, 0),
		UITheme.Colors.BgCard,
		12
	)
	UITheme.AddStroke(commonCard, UITheme.Colors.AccentCyan, 1.5, 0.1)
	addPackIllustration(commonCard)

	UITheme.CreateLabel(
		commonCard,
		"Pacote Comum • 100 Ouro",
		UDim2.fromScale(0.48, 0.22),
		UDim2.fromScale(0.23, 0.06),
		UITheme.Colors.AccentCyan,
		16,
		true
	).TextXAlignment = Enum.TextXAlignment.Left

	local ratesToggleBtn = UITheme.CreateButton(
		commonCard,
		"Chances %",
		UDim2.fromScale(0.24, 0.22),
		UDim2.fromScale(0.73, 0.06),
		UITheme.Colors.BgPanel,
		11,
		6
	)

	UITheme.CreateLabel(
		commonCard,
		"Cartas Tier 1–15. Conta para Pity (25 Elite+ / 100 Mítico+).",
		UDim2.fromScale(0.70, 0.24),
		UDim2.fromScale(0.23, 0.30),
		UITheme.Colors.TextMuted,
		12,
		false
	).TextXAlignment = Enum.TextXAlignment.Left

	local open1Btn = UITheme.CreateButton(commonCard, "Abrir 1x\n(100)", UDim2.fromScale(0.295, 0.34), UDim2.fromScale(0.03, 0.60), UITheme.Colors.AccentGreen, 13, 8)
	open1Btn.TextColor3 = UITheme.Colors.BgDeep
	local open3Btn = UITheme.CreateButton(commonCard, "Abrir 3x\n(300)", UDim2.fromScale(0.295, 0.34), UDim2.fromScale(0.352, 0.60), UITheme.Colors.AccentCyan, 13, 8)
	open3Btn.TextColor3 = UITheme.Colors.BgDeep
	local open10Btn = UITheme.CreateButton(commonCard, "Abrir 10x\n(1000)", UDim2.fromScale(0.295, 0.34), UDim2.fromScale(0.675, 0.60), UITheme.Colors.AccentGold, 13, 8)
	open10Btn.TextColor3 = UITheme.Colors.BgDeep

	-- Card Pacote Ultimate (Robux)
	local ultimateCard = UITheme.CreateFrame(
		packsRow,
		UDim2.fromScale(0.42, 1),
		UDim2.fromScale(0.58, 0),
		UITheme.Colors.BgCard,
		12
	)
	UITheme.AddStroke(ultimateCard, UITheme.Colors.AccentPurple, 1.5, 0.1)
	addPackIllustration(ultimateCard)

	UITheme.CreateLabel(
		ultimateCard,
		"Pacote Ultimate • 149 Robux",
		UDim2.fromScale(0.72, 0.22),
		UDim2.fromScale(0.23, 0.06),
		UITheme.Colors.AccentPurple,
		16,
		true
	).TextXAlignment = Enum.TextXAlignment.Left

	UITheme.CreateLabel(
		ultimateCard,
		"Chances garantidas de Elite (Tier 5) até Transcendente (Tier 15).",
		UDim2.fromScale(0.72, 0.30),
		UDim2.fromScale(0.23, 0.30),
		UITheme.Colors.TextMuted,
		12,
		false
	).TextXAlignment = Enum.TextXAlignment.Left

	local ultPack = PackConfig.GetPack("ultimate")
	local ultPrice = if ultPack then ultPack.robuxPrice else 149
	local ultimateBuyBtn = UITheme.CreateButton(
		ultimateCard,
		`Comprar ({ultPrice} Robux)`,
		UDim2.fromScale(0.56, 0.32),
		UDim2.fromScale(0.04, 0.62),
		UITheme.Colors.AccentPurple,
		13,
		8
	)

	local ultimateBtn = UITheme.CreateButton(
		ultimateCard,
		"Chances %",
		UDim2.fromScale(0.32, 0.32),
		UDim2.fromScale(0.64, 0.62),
		UITheme.Colors.BgPanel,
		12,
		8
	)

	-- Área Inferior: Resultados da última abertura OU Chances (%)
	local bottomBox = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.96, 0.405),
		UDim2.fromScale(0.02, 0.575),
		UITheme.Colors.BgDeep,
		10
	)

	local bottomScroll = Instance.new("ScrollingFrame")
	bottomScroll.Size = UDim2.fromScale(1, 1)
	bottomScroll.BackgroundTransparency = 1
	bottomScroll.BorderSizePixel = 0
	bottomScroll.CanvasSize = UDim2.fromScale(0, 0)
	bottomScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	bottomScroll.ScrollBarThickness = 6
	bottomScroll.Parent = bottomBox

	local bottomGrid = Instance.new("UIGridLayout")
	bottomGrid.CellSize = UDim2.fromScale(0.184, 0.45)
	bottomGrid.CellPadding = UDim2.fromScale(0.015, 0.03)
	bottomGrid.SortOrder = Enum.SortOrder.LayoutOrder
	bottomGrid.Parent = bottomScroll
	UITheme.AddPadding(bottomScroll, 0.02)

	local function refreshHeader()
		local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
		local gold = snap.gold or 0
		local pity = (snap.pityCounters and snap.pityCounters.comum) or 0
		local softProgress = pity % PackConfig.SOFT_PITY_STEP
		goldLbl.Text = `Ouro: {gold}`
		pityLbl.Text = `Pity: {softProgress}/{PackConfig.SOFT_PITY_STEP} (Elite+) | {pity}/{PackConfig.HARD_PITY_STEP} (Mítico+)`
	end

	local function renderBottom()
		refreshHeader()
		clearChildrenGui(bottomScroll)

		if showRates then
			bottomGrid.CellSize = UDim2.fromScale(0.232, 0.28)
			local targetPack = PackConfig.GetPack(ratesPackId)
			if targetPack then
				for _, entry in ipairs(targetPack.dropTable) do
					local rarity = RarityConfig.GetTier(entry.tier)
					if rarity then
						local tile = UITheme.CreateFrame(bottomScroll, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 6)
						UITheme.AddStroke(tile, rarity.color, 1.2, 0.1)
						UITheme.CreateLabel(
							tile,
							`T{entry.tier} {rarity.displayName}\n{PackConfig.FormatChancePercent(entry.bps)}`,
							UDim2.fromScale(0.92, 0.88),
							UDim2.fromScale(0.04, 0.06),
							rarity.color,
							12,
							true
						)
					end
				end
			end
			return
		end

		bottomGrid.CellSize = UDim2.fromScale(0.184, 0.45)
		if #lastResults == 0 then
			UITheme.CreateLabel(
				bottomScroll,
				"Abra um pacote acima para ver suas cartas sorteadas aqui!",
				UDim2.fromScale(0.92, 0.45),
				UDim2.fromScale(0.04, 0.25),
				UITheme.Colors.TextMuted,
				14,
				false
			)
			return
		end

		for _, card in ipairs(lastResults) do
			local rarity = RarityConfig.GetTier(card.rarityTier)
			local def = CardCatalog.GetCard(card.cardId)
			local color = if rarity then rarity.color else UITheme.Colors.TextMain
			local tile = UITheme.CreateFrame(bottomScroll, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 8)
			UITheme.AddStroke(tile, color, if card.triggeredPity then 2.2 else 1.4, 0.05)

			local tags = ""
			if card.triggeredPity then
				tags = "[PITY!]\n"
			elseif card.isNewIndex then
				tags = "[NOVA!]\n"
			end

			UITheme.CreateLabel(
				tile,
				`{tags}{if def then def.displayName else card.cardId}\n{if rarity then rarity.displayName else card.rarityName}`,
				UDim2.fromScale(0.92, 0.88),
				UDim2.fromScale(0.04, 0.06),
				color,
				12,
				true
			)
		end
	end

	local function doOpenCommon(count: number)
		showRates = false
		ratesToggleBtn.Text = "Chances %"
		local _, res = invokeSafely("BuyAndOpenPack", "comum", count)
		if res and res.success and type(res.results) == "table" then
			lastResults = res.results
			statusLbl.Text = res.message or "Pacote aberto!"
			statusLbl.TextColor3 = UITheme.Colors.AccentGreen
		else
			statusLbl.Text = (res and res.message) or "Não foi possível abrir o pacote."
			statusLbl.TextColor3 = UITheme.Colors.AccentRed
		end
		renderBottom()
	end

	open1Btn.MouseButton1Click:Connect(function()
		doOpenCommon(1)
	end)
	open3Btn.MouseButton1Click:Connect(function()
		doOpenCommon(3)
	end)
	open10Btn.MouseButton1Click:Connect(function()
		doOpenCommon(10)
	end)

	ratesToggleBtn.MouseButton1Click:Connect(function()
		if showRates and ratesPackId == "comum" then
			showRates = false
		else
			ratesPackId = "comum"
			showRates = true
		end
		ratesToggleBtn.Text = if showRates then "Ver Cartas" else "Chances %"
		renderBottom()
	end)

	ultimateBuyBtn.MouseButton1Click:Connect(function()
		local ok, msg = UIController.PromptRobuxPurchase("ultimate_1x")
		statusLbl.Text = msg
		statusLbl.TextColor3 = if ok then UITheme.Colors.AccentPurple else UITheme.Colors.AccentGold
	end)

	ultimateBtn.MouseButton1Click:Connect(function()
		if showRates and ratesPackId == "ultimate" then
			showRates = false
			ratesToggleBtn.Text = "Chances %"
			statusLbl.Text = "Exibindo últimas cartas sorteadas."
			statusLbl.TextColor3 = UITheme.Colors.TextMuted
		else
			ratesPackId = "ultimate"
			showRates = true
			ratesToggleBtn.Text = "Ver Cartas"
			statusLbl.Text = "Chances do Pacote Ultimate exibidas abaixo (Tier 5 até Tier 15)."
			statusLbl.TextColor3 = UITheme.Colors.AccentPurple
		end
		renderBottom()
	end)

	task.spawn(function()
		TrilhaBRemotes.GetEvent("RobuxPurchaseCompleted").OnClientEvent:Connect(function(info: any)
			if type(info) ~= "table" or info.productKey ~= "ultimate_1x" then
				return
			end
			if type(info.payload) == "table" and type(info.payload.results) == "table" then
				lastResults = info.payload.results
				showRates = false
				ratesToggleBtn.Text = "Chances %"
			end
			statusLbl.Text = info.message or "Pacote Ultimate entregue!"
			statusLbl.TextColor3 = UITheme.Colors.AccentGreen
			renderBottom()
		end)
	end)

	closeBtn.MouseButton1Click:Connect(function()
		UIController.CloseModal(MODAL_ID)
	end)

	UIController.RegisterModal(MODAL_ID, gui, function()
		renderBottom()
	end)

	ClientProfileState.OnUpdated(function(snapshot)
		lastSnapshot = snapshot
		if gui.Enabled then
			refreshHeader()
		end
	end)

	-- Exibe banner rápido quando o Pacote Inicial grátis é entregue
	task.spawn(function()
		local ev = TrilhaBRemotes.GetEvent("StarterPackGranted")
		ev.OnClientEvent:Connect(function(cardRes: any)
			if type(cardRes) ~= "table" then
				return
			end
			lastResults = { cardRes }
			statusLbl.Text = `Pacote Inicial grátis: você ganhou {cardRes.displayName} ({cardRes.rarityName}) e ela foi equipada!`
			statusLbl.TextColor3 = UITheme.Colors.AccentGreen

			local toastGui = UITheme.CreateScreenGui("StarterPackToastGui", 25)
			local toast = UITheme.CreateFrame(
				toastGui,
				UDim2.fromScale(0.36, 0.09),
				UDim2.fromScale(0.5, 0.13),
				UITheme.Colors.BgPanel,
				12
			)
			toast.AnchorPoint = Vector2.new(0.5, 0)
			UITheme.AddStroke(toast, UITheme.Colors.AccentGreen, 2, 0)
			UITheme.CreateLabel(
				toast,
				`Pacote Inicial: {cardRes.displayName} ({cardRes.rarityName}) equipada!`,
				UDim2.fromScale(0.94, 0.84),
				UDim2.fromScale(0.03, 0.08),
				UITheme.Colors.AccentGreen,
				15,
				true
			)
			task.delay(4.5, function()
				if toastGui.Parent then
					toastGui:Destroy()
				end
			end)
		end)
	end)

	-- Conecta nos stands do mapa (MercadinhoCentral do Hub + BaseShopStand da Base do jogador)
	task.spawn(function()
		local localPlayer = Players.LocalPlayer
		local mapFolder = Workspace:WaitForChild("Map", 10)
		if not mapFolder then
			return
		end

		local hub = mapFolder:WaitForChild("HubCentral", 10)
		local plaza = if hub then hub:WaitForChild("HubPlaza", 10) else nil
		local mercadinho = if plaza then plaza:WaitForChild("MercadinhoCentral", 10) else nil
		local hubPrompt = if mercadinho then mercadinho:WaitForChild("ProximityPrompt", 10) else nil
		if hubPrompt and hubPrompt:IsA("ProximityPrompt") then
			hubPrompt.Triggered:Connect(function(triggerPlayer: Player)
				if triggerPlayer == localPlayer then
					PacksGachaController.Open()
				end
			end)
		end

		local connectedBaseIdx: number? = nil
		local function hookBaseShop()
			local baseIdx = localPlayer:GetAttribute("BaseIndex")
			if type(baseIdx) ~= "number" or baseIdx == connectedBaseIdx then
				return
			end
			task.spawn(function()
				local bases = mapFolder:WaitForChild("Bases", 10)
				local baseModel = if bases then bases:WaitForChild(`Base_{baseIdx}`, 10) else nil
				local stand = if baseModel then baseModel:WaitForChild("BaseShopStand", 10) else nil
				if stand and stand:IsA("BasePart") then
					connectedBaseIdx = baseIdx
					local prompt = stand:FindFirstChildOfClass("ProximityPrompt")
					if not prompt then
						local newPrompt = Instance.new("ProximityPrompt")
						newPrompt.Name = "OpenPackShopPrompt"
						newPrompt.ObjectText = "Mercado de Pacotes"
						newPrompt.ActionText = "Abrir Pacotes"
						newPrompt.HoldDuration = 0
						newPrompt.MaxActivationDistance = 14
						newPrompt.Parent = stand
						prompt = newPrompt
					end
					if prompt then
						prompt.Triggered:Connect(function(triggerPlayer: Player)
							if triggerPlayer == localPlayer then
								PacksGachaController.Open()
							end
						end)
					end
				end
			end)
		end

		hookBaseShop()
		localPlayer:GetAttributeChangedSignal("BaseIndex"):Connect(hookBaseShop)
	end)
end

return PacksGachaController
