--!strict
-- CardMenuController.luau
-- Tela modal unificada da Trilha B com abas: Loadout (5 Slots), Fusão (3 -> 1 + Auto-Fusão QoL) e Index (50x15 Coleção).
-- 100% Scale para PC e Mobile; nunca permite lógica client-side autoritativa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local GameConstants = require(Shared.Config.GameConstants)
local RarityConfig = require(Shared.Config.RarityConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local ClientProfileState = require(script.Parent.ClientProfileState)
local UIController = require(script.Parent.UIController)
local UITheme = require(script.Parent.UITheme)

local CardMenuController = {}

local MODAL_ID = "CardMenu"
local initialized = false
local activeTab = "Loadout"
local indexOnlyUnlocked = false
local lastSnapshot: { [string]: any }? = nil
local renderFn: (() -> ())? = nil
local requestPending = false

local function invokeSafely(fnName: string, ...: any): (boolean, any)
	if requestPending then
		return false, { success = false, message = "Aguarde a ação anterior..." }
	end
	requestPending = true
	local args = { ... }
	local ok, res = pcall(function()
		return TrilhaBRemotes.GetFunction(fnName):InvokeServer(table.unpack(args))
	end)
	requestPending = false
	if not ok then
		return false, { success = false, message = "Erro de comunicação com o servidor." }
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

local function createGridContainer(parent: Instance, cellSize: UDim2): ScrollingFrame
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.Position = UDim2.fromScale(0, 0)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.CanvasSize = UDim2.fromScale(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 6
	scroll.Parent = parent

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = cellSize
	grid.CellPadding = UDim2.fromScale(0.018, 0.024)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	UITheme.AddPadding(scroll, 0.015)
	return scroll
end

function CardMenuController.OpenTab(tabName: string)
	activeTab = tabName
	UIController.OpenModal(MODAL_ID)
	if renderFn then
		renderFn()
	end
end

function CardMenuController.Init()
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("CardMenuGui", 15)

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
	UITheme.AddStroke(modal, UITheme.Colors.AccentCyan, 2, 0.1)

	local modalConstraint = Instance.new("UISizeConstraint")
	modalConstraint.MinSize = Vector2.new(300, 250)
	modalConstraint.MaxSize = Vector2.new(1060, 720)
	modalConstraint.Parent = modal

	-- Cabeçalho + Abas + Fechar
	local header = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.96, 0.11),
		UDim2.fromScale(0.02, 0.02),
		UITheme.Colors.BgDeep,
		10
	)

	local loadoutTabBtn = UITheme.CreateButton(header, "Loadout (5 Slots)", UDim2.fromScale(0.24, 0.76), UDim2.fromScale(0.015, 0.12), UITheme.Colors.AccentCyan, 14, 8)
	local fusionTabBtn = UITheme.CreateButton(header, "Fusão 3→1", UDim2.fromScale(0.22, 0.76), UDim2.fromScale(0.27, 0.12), UITheme.Colors.BgCard, 14, 8)
	local indexTabBtn = UITheme.CreateButton(header, "Index (50×15)", UDim2.fromScale(0.24, 0.76), UDim2.fromScale(0.505, 0.12), UITheme.Colors.BgCard, 14, 8)
	local closeBtn = UITheme.CreateButton(header, "X Fechar", UDim2.fromScale(0.16, 0.76), UDim2.fromScale(0.825, 0.12), UITheme.Colors.AccentRed, 14, 8)

	local feedbackLbl = UITheme.CreateLabel(
		modal,
		"Selecione uma carta para gerenciar.",
		UDim2.fromScale(0.94, 0.065),
		UDim2.fromScale(0.03, 0.145),
		UITheme.Colors.TextMuted,
		14,
		true
	)
	feedbackLbl.TextXAlignment = Enum.TextXAlignment.Left

	local bodyFrame = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.96, 0.755),
		UDim2.fromScale(0.02, 0.22),
		UITheme.Colors.BgDeep,
		10
	)

	local function setFeedback(msg: string, color: Color3)
		feedbackLbl.Text = msg
		feedbackLbl.TextColor3 = color
	end

	local function styleTabs()
		local tabs = {
			{ name = "Loadout", btn = loadoutTabBtn, color = UITheme.Colors.AccentCyan },
			{ name = "Fusion", btn = fusionTabBtn, color = UITheme.Colors.AccentPurple },
			{ name = "Index", btn = indexTabBtn, color = UITheme.Colors.AccentGold },
		}
		for _, t in ipairs(tabs) do
			local selected = (activeTab == t.name)
			t.btn.BackgroundColor3 = if selected then t.color else UITheme.Colors.BgCard
			t.btn.TextColor3 = if selected and t.name ~= "Fusion" then UITheme.Colors.BgDeep else UITheme.Colors.TextMain
		end
	end

	local function renderLoadout(snapshot: { [string]: any })
		local inv = snapshot.cardsInventory or {}
		local equipped = snapshot.equippedLoadout or {}

		local equippedLookup: { [string]: number } = {}
		for slotIdx, uid in ipairs(equipped) do
			equippedLookup[uid] = slotIdx
		end

		local instLookup: { [string]: any } = {}
		for _, inst in ipairs(inv) do
			instLookup[inst.uid] = inst
		end

		-- Faixa superior: 5 slots equipados
		local slotsBar = UITheme.CreateFrame(
			bodyFrame,
			UDim2.fromScale(0.97, 0.24),
			UDim2.fromScale(0.015, 0.02),
			UITheme.Colors.BgPanel,
			8
		)
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.Padding = UDim.new(0.015, 0)
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.Parent = slotsBar

		for i = 1, GameConstants.MAX_EQUIPPED_CARDS do
			local uid = equipped[i]
			local inst = if uid then instLookup[uid] else nil
			local def = if inst then CardCatalog.GetCard(inst.cardId) else nil
			local rarity = if inst then RarityConfig.GetTier(inst.rarityTier) else nil

			local slotBtn = UITheme.CreateButton(
				slotsBar,
				if def and rarity then `{def.displayName}\n[{rarity.displayName}]\n(Desequipar)` else `Slot {i}\n(Vazio)`,
				UDim2.fromScale(0.184, 0.86),
				UDim2.fromScale(0, 0),
				if def then UITheme.Colors.BgCard else UITheme.Colors.BgDeep,
				12,
				8
			)
			UITheme.AddStroke(slotBtn, if rarity then rarity.color else UITheme.Colors.StrokeSubtle, 1.5, 0.1)

			if uid then
				slotBtn.MouseButton1Click:Connect(function()
					local _, res = invokeSafely("UnequipSlot", i)
					setFeedback(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
				end)
			end
		end

		-- Inventário ordenado por maior raridade (e cartas equipadas no topo)
		local invHolder = UITheme.CreateFrame(
			bodyFrame,
			UDim2.fromScale(0.97, 0.70),
			UDim2.fromScale(0.015, 0.28),
			UITheme.Colors.BgPanel,
			8
		)
		local scroll = createGridContainer(invHolder, UDim2.fromScale(0.228, 0.36))

		if #inv == 0 then
			UITheme.CreateLabel(
				invHolder,
				"Seu inventário ainda está vazio. Abra o Pacote Inicial ou Pacotes Comuns!",
				UDim2.fromScale(0.9, 0.4),
				UDim2.fromScale(0.05, 0.3),
				UITheme.Colors.TextMuted,
				15,
				false
			)
			return
		end

		local sortedInv = table.clone(inv)
		table.sort(sortedInv, function(a, b)
			local ea = if equippedLookup[a.uid] then 1 else 0
			local eb = if equippedLookup[b.uid] then 1 else 0
			if ea ~= eb then
				return ea > eb
			end
			if a.rarityTier ~= b.rarityTier then
				return a.rarityTier > b.rarityTier
			end
			return a.cardId < b.cardId
		end)

		for idx, inst in ipairs(sortedInv) do
			local def = CardCatalog.GetCard(inst.cardId)
			local rarity = RarityConfig.GetTier(inst.rarityTier)
			if def and rarity then
				local dmg, cd = CardCatalog.ComputeStats(inst.cardId, inst.rarityTier)
				local slotNum = equippedLookup[inst.uid]
				local btn = UITheme.CreateButton(
					scroll,
					`{def.displayName} ({rarity.displayName})\n{def.skillName}\nDano: {dmg} | CD: {cd}s` .. (if slotNum then `\n[EQUIPADA S{slotNum}]` else "\n[Equipar]"),
					UDim2.fromScale(1, 1),
					UDim2.fromScale(0, 0),
					UITheme.Colors.BgCard,
					11,
					8
				)
				btn.LayoutOrder = idx
				UITheme.AddStroke(btn, rarity.color, 1.5, 0.1)
				btn.MouseButton1Click:Connect(function()
					local _, res = invokeSafely("EquipCard", inst.uid)
					setFeedback(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
				end)
			end
		end
	end

	local function renderFusion(snapshot: { [string]: any })
		local topBar = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.97, 0.13), UDim2.fromScale(0.015, 0.02), UITheme.Colors.BgPanel, 8)
		UITheme.CreateLabel(topBar, "Combine 3 cópias iguais da mesma raridade ou use Auto-Fusão:", UDim2.fromScale(0.62, 0.78), UDim2.fromScale(0.02, 0.11), UITheme.Colors.TextMuted, 13, false).TextXAlignment = Enum.TextXAlignment.Left

		local autoFuseBtn = UITheme.CreateButton(topBar, "Auto-Fundir Tudo (3→1)", UDim2.fromScale(0.32, 0.74), UDim2.fromScale(0.66, 0.13), UITheme.Colors.AccentPurple, 12, 8)
		autoFuseBtn.MouseButton1Click:Connect(function()
			local _, res = invokeSafely("AutoFuseAll")
			setFeedback((res and res.message) or "Auto-Fusão", if res and res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentGold)
		end)

		local gridHolder = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.97, 0.81), UDim2.fromScale(0.015, 0.17), UITheme.Colors.BgPanel, 8)
		local inv = snapshot.cardsInventory or {}
		local groupsMap: { [string]: { cardId: string, rarityTier: number, count: number } } = {}

		for _, inst in ipairs(inv) do
			local key = `{inst.cardId}:{inst.rarityTier}`
			if not groupsMap[key] then
				groupsMap[key] = { cardId = inst.cardId, rarityTier = inst.rarityTier, count = 0 }
			end
			groupsMap[key].count += 1
		end

		local groupList: { { cardId: string, rarityTier: number, count: number } } = {}
		for _, g in pairs(groupsMap) do
			table.insert(groupList, g)
		end
		table.sort(groupList, function(a, b)
			local aReady = if a.count >= 3 and a.rarityTier < RarityConfig.MAX_TIER then 1 else 0
			local bReady = if b.count >= 3 and b.rarityTier < RarityConfig.MAX_TIER then 1 else 0
			if aReady ~= bReady then
				return aReady > bReady
			end
			if a.rarityTier ~= b.rarityTier then
				return a.rarityTier > b.rarityTier
			end
			return a.cardId < b.cardId
		end)

		local scroll = createGridContainer(gridHolder, UDim2.fromScale(0.31, 0.42))

		for idx, g in ipairs(groupList) do
			local def = CardCatalog.GetCard(g.cardId)
			local rarity = RarityConfig.GetTier(g.rarityTier)
			local nextTier = RarityConfig.GetNextTier(g.rarityTier)
			local nextRarity = if nextTier then RarityConfig.GetTier(nextTier) else nil
			if def and rarity then
				local canFuse = (g.count >= 3) and (nextRarity ~= nil)
				local targetText = if nextRarity then `→ {nextRarity.displayName}` else "(Máxima)"
				local btn = UITheme.CreateButton(
					scroll,
					`{def.displayName} • {rarity.displayName}\nCópias: {g.count} / 3\n{targetText}`,
					UDim2.fromScale(1, 1),
					UDim2.fromScale(0, 0),
					if canFuse then UITheme.Colors.BgCardHover else UITheme.Colors.BgCard,
					13,
					8
				)
				btn.LayoutOrder = idx
				UITheme.AddStroke(btn, if canFuse then UITheme.Colors.AccentPurple else rarity.color, if canFuse then 2 else 1.2, 0.1)

				btn.MouseButton1Click:Connect(function()
					local _, res = invokeSafely("FuseCards", g.cardId, g.rarityTier)
					setFeedback(res.message or "Fusão", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
				end)
			end
		end

		if #groupList == 0 then
			UITheme.CreateLabel(
				gridHolder,
				"Junte 3 cartas iguais da mesma raridade para fundir em 1 carta da raridade seguinte.",
				UDim2.fromScale(0.86, 0.3),
				UDim2.fromScale(0.07, 0.35),
				UITheme.Colors.TextMuted,
				15,
				false
			)
		end
	end

	local function renderIndex(snapshot: { [string]: any })
		local unlockedMap = snapshot.unlockedIndex or {}
		local allCards = CardCatalog.GetAllCards()
		local totalPossible = #allCards * RarityConfig.MAX_TIER
		local unlockedVariations = 0
		local unlockedChars = 0

		for _, def in ipairs(allCards) do
			local charHasAny = false
			for tier = 1, RarityConfig.MAX_TIER do
				if unlockedMap[`{def.id}:{tier}`] then
					unlockedVariations += 1
					charHasAny = true
				end
			end
			if charHasAny then
				unlockedChars += 1
			end
		end

		setFeedback(`Index da Coleção: {unlockedVariations}/{totalPossible} variações • {unlockedChars}/{#allCards} personagens`, UITheme.Colors.AccentGold)

		local topBar = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.97, 0.12), UDim2.fromScale(0.015, 0.02), UITheme.Colors.BgPanel, 8)
		local filterAllBtn = UITheme.CreateButton(topBar, `Todos ({#allCards})`, UDim2.fromScale(0.28, 0.76), UDim2.fromScale(0.02, 0.12), if not indexOnlyUnlocked then UITheme.Colors.AccentGold else UITheme.Colors.BgCard, 12, 8)
		if not indexOnlyUnlocked then
			filterAllBtn.TextColor3 = UITheme.Colors.BgDeep
		end
		local filterUnlBtn = UITheme.CreateButton(topBar, `Desbloqueados ({unlockedChars})`, UDim2.fromScale(0.36, 0.76), UDim2.fromScale(0.32, 0.12), if indexOnlyUnlocked then UITheme.Colors.AccentGreen else UITheme.Colors.BgCard, 12, 8)
		if indexOnlyUnlocked then
			filterUnlBtn.TextColor3 = UITheme.Colors.BgDeep
		end

		filterAllBtn.MouseButton1Click:Connect(function()
			indexOnlyUnlocked = false
			if renderFn then
				renderFn()
			end
		end)
		filterUnlBtn.MouseButton1Click:Connect(function()
			indexOnlyUnlocked = true
			if renderFn then
				renderFn()
			end
		end)

		local gridHolder = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.97, 0.82), UDim2.fromScale(0.015, 0.16), UITheme.Colors.BgPanel, 8)
		local scroll = createGridContainer(gridHolder, UDim2.fromScale(0.31, 0.44))

		local orderIdx = 0
		for _, def in ipairs(allCards) do
			local cardUnlockedTiers = 0
			for tier = 1, RarityConfig.MAX_TIER do
				if unlockedMap[`{def.id}:{tier}`] then
					cardUnlockedTiers += 1
				end
			end

			if not indexOnlyUnlocked or cardUnlockedTiers > 0 then
				orderIdx += 1
				local t1Dmg, t1Cd = CardCatalog.ComputeStats(def.id, 1)
				local tMaxDmg, tMaxCd = CardCatalog.ComputeStats(def.id, RarityConfig.MAX_TIER)
				local tile = UITheme.CreateFrame(scroll, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 8)
				tile.LayoutOrder = orderIdx
				UITheme.AddStroke(tile, if cardUnlockedTiers > 0 then def.vfxColor else UITheme.Colors.StrokeSubtle, if cardUnlockedTiers > 0 then 1.6 else 1, 0.15)

				UITheme.CreateLabel(tile, `{def.displayName} ({def.anime})`, UDim2.fromScale(0.92, 0.24), UDim2.fromScale(0.04, 0.06), if cardUnlockedTiers > 0 then UITheme.Colors.TextMain else UITheme.Colors.TextMuted, 13, true)
				UITheme.CreateLabel(tile, `{def.skillName} • {def.attackStyle}`, UDim2.fromScale(0.92, 0.20), UDim2.fromScale(0.04, 0.31), def.vfxColor, 12, true)
				UITheme.CreateLabel(
					tile,
					`T1: {t1Dmg} dmg / {t1Cd}s\nT{RarityConfig.MAX_TIER}: {tMaxDmg} dmg / {tMaxCd}s\nDesbloqueadas: {cardUnlockedTiers}/{RarityConfig.MAX_TIER}`,
					UDim2.fromScale(0.92, 0.42),
					UDim2.fromScale(0.04, 0.53),
					UITheme.Colors.TextMuted,
					11,
					false
				)
			end
		end
	end

	renderFn = function()
		styleTabs()
		clearContent(bodyFrame)
		local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
		if activeTab == "Loadout" then
			setFeedback("Monte sua mão livremente (até 5 cartas, sem bônus travado por franquia).", UITheme.Colors.TextMuted)
			renderLoadout(snap)
		elseif activeTab == "Fusion" then
			setFeedback("Fusão 3 → 1 ou Auto-Fusão completa do inventário.", UITheme.Colors.TextMuted)
			renderFusion(snap)
		else
			renderIndex(snap)
		end
	end

	loadoutTabBtn.MouseButton1Click:Connect(function()
		activeTab = "Loadout"
		if renderFn then
			renderFn()
		end
	end)
	fusionTabBtn.MouseButton1Click:Connect(function()
		activeTab = "Fusion"
		if renderFn then
			renderFn()
		end
	end)
	indexTabBtn.MouseButton1Click:Connect(function()
		activeTab = "Index"
		if renderFn then
			renderFn()
		end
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
end

return CardMenuController
