--!strict
-- Grade com scroll e raridades laterais. Descoberta calculada separadamente por personagem/tier.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Catalog = require(Shared.Config.CardCatalog)
local Rarity = require(Shared.Config.RarityConfig)
local Theme = require(script.Parent.UITheme)
local Portrait = require(script.Parent.CollectionPortrait)
local View = {}
local selectedTier = 1
local onlyUnlocked = false

function View.Render(parent: Frame, snapshot: any, feedback: (string, Color3) -> ())
	parent.Name = "CardMenuBody"
	local C = Theme.Colors
	local cards = Catalog.GetAllCards()
	local unlocked = snapshot.unlockedIndex or {}
	local total = #cards * Rarity.MAX_TIER
	local discovered = 0
	for _, card in ipairs(cards) do
		for tier = 1, Rarity.MAX_TIER do if unlocked[card.id .. ":" .. tier] then discovered += 1 end end
	end
	local top = Theme.CreateFrame(parent, UDim2.fromScale(0.97, 0.11), UDim2.fromScale(0.015, 0.015), C.BgDeep, 12)
	top.Name = "CollectionFilters"
	local search = Instance.new("TextBox")
	search.Name = "CollectionSearch" search.Size = UDim2.fromScale(0.51, 0.65) search.Position = UDim2.fromScale(0.02, 0.12)
	search.BackgroundColor3 = C.BgCard search.TextColor3 = C.TextMain search.PlaceholderColor3 = C.TextMuted
	search.PlaceholderText = "Buscar personagem ou anime..." search.Text = "" search.ClearTextOnFocus = false
	search.Font = Enum.Font.GothamMedium search.TextSize = 15 search.Parent = top Theme.AddCorner(search, 10)
	local all = Theme.CreateButton(top, "TODOS", UDim2.fromScale(0.17, 0.65), UDim2.fromScale(0.55, 0.12), C.AccentGold, 13)
	all.Name = "AllCardsFilter"
	local found = Theme.CreateButton(top, "DESCOBERTOS", UDim2.fromScale(0.24, 0.65), UDim2.fromScale(0.74, 0.12), C.BgCardHover, 12)
	found.Name = "DiscoveredFilter"
	local progress = Theme.CreateFrame(top, UDim2.fromScale(0.96, 0.055), UDim2.fromScale(0.02, 0.89), C.BgCard)
	Theme.CreateFrame(progress, UDim2.fromScale(discovered / math.max(total, 1), 1), UDim2.fromScale(0, 0), C.AccentGreen)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "CollectionGrid" scroll.Size = UDim2.fromScale(0.745, 0.84) scroll.Position = UDim2.fromScale(0.015, 0.15)
	scroll.BackgroundTransparency = 1 scroll.BorderSizePixel = 0 scroll.ScrollBarThickness = 5 scroll.ScrollBarImageColor3 = C.AccentCyan
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y scroll.CanvasSize = UDim2.fromOffset(0, 0) scroll.Parent = parent
	local grid = Instance.new("UIGridLayout") grid.CellPadding = UDim2.fromOffset(10, 10) grid.SortOrder = Enum.SortOrder.LayoutOrder grid.Parent = scroll
	local pad = Instance.new("UIPadding") pad.PaddingTop = UDim.new(0, 5) pad.PaddingLeft = UDim.new(0, 5) pad.PaddingBottom = UDim.new(0, 8) pad.Parent = scroll
	local function resize()
		local width = math.max(scroll.AbsoluteSize.X - 20, 1)
		local columns = math.clamp(math.floor(width / 156), 2, 4)
		local cell = math.floor((width - (columns - 1) * 10) / columns)
		grid.CellSize = UDim2.fromOffset(cell, math.floor(cell * 1.38))
	end
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize) resize()
	local side = Theme.CreateFrame(parent, UDim2.fromScale(0.215, 0.84), UDim2.fromScale(0.775, 0.15), C.BgDeep, 14)
	side.Name = "RaritySidebar"
	Theme.CreateLabel(side, "RARIDADES", UDim2.fromScale(0.92, 0.07), UDim2.fromScale(0.04, 0.015), C.AccentGold, 15, true)
	local rarityScroll = Instance.new("ScrollingFrame")
	rarityScroll.Name = "RarityList" rarityScroll.Size = UDim2.new(1, -16, 0.89, 0) rarityScroll.Position = UDim2.new(0, 8, 0.10, 0)
	rarityScroll.BackgroundTransparency = 1 rarityScroll.BorderSizePixel = 0 rarityScroll.ScrollBarThickness = 4
	rarityScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y rarityScroll.CanvasSize = UDim2.fromOffset(0, 0) rarityScroll.Parent = side
	local list = Instance.new("UIListLayout") list.Padding = UDim.new(0, 8) list.SortOrder = Enum.SortOrder.LayoutOrder list.Parent = rarityScroll
	local tierButtons = {}
	local function renderGrid()
		for _, child in scroll:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		local rarity = Rarity.GetTier(selectedTier)
		if not rarity then return end
		local tierCount, visible = 0, 0
		for _, card in ipairs(cards) do if unlocked[card.id .. ":" .. selectedTier] then tierCount += 1 end end
		feedback(string.format("ÍNDICE  •  %.1f%% completo (%d/%d)  •  %s: %d/%d", discovered / math.max(total, 1) * 100, discovered, total, rarity.displayName, tierCount, #cards), C.AccentGold)
		all.BackgroundColor3 = if onlyUnlocked then C.BgCardHover else C.AccentGold
		found.BackgroundColor3 = if onlyUnlocked then C.AccentGreen else C.BgCardHover
		for tier, button in pairs(tierButtons) do
			button.BackgroundTransparency = if selectedTier == tier then 0 else 0.25
			local stroke = button:FindFirstChild("PanelOutline") :: UIStroke?
			if stroke then stroke.Color = if selectedTier == tier then C.TextMain else C.StrokeSubtle end
		end
		local query = string.lower(search.Text)
		for order, card in ipairs(cards) do
			local known = unlocked[card.id .. ":" .. selectedTier] == true
			local match = query == "" or string.find(string.lower(card.displayName .. " " .. card.anime), query, 1, true) ~= nil
			if match and (not onlyUnlocked or known) then
				visible += 1
				local tile = Theme.CreateFrame(scroll, UDim2.fromOffset(150, 210), UDim2.fromOffset(0, 0), C.BgDeep, 14)
				tile.Name = "Collection_" .. card.id tile.LayoutOrder = order tile.ClipsDescendants = true
				tile:SetAttribute("Discovered", known) tile:SetAttribute("RarityTier", selectedTier)
				Theme.AddStroke(tile, rarity.color, 2.5, if known then 0 else 0.35)
				Theme.CreateLabel(tile, card.displayName, UDim2.fromScale(0.94, 0.13), UDim2.fromScale(0.03, 0.025), if known then C.TextMain else C.TextMuted, 19, true)
				local art = Instance.new("Frame")
				art.Name = "PortraitArea" art.BackgroundTransparency = 1 art.Size = UDim2.fromScale(0.94, 0.60) art.Position = UDim2.fromScale(0.03, 0.16) art.Parent = tile
				Portrait.Draw(art, card, known)
				Theme.CreateLabel(tile, rarity.displayName, UDim2.fromScale(0.94, 0.09), UDim2.fromScale(0.03, 0.77), rarity.color, 14, true)
				local damage, cooldown = Catalog.ComputeStats(card.id, selectedTier)
				Theme.CreateLabel(tile, if known then string.format("Dano %s  •  %ss", tostring(damage), tostring(cooldown)) else "Não descoberta", UDim2.fromScale(0.94, 0.09), UDim2.fromScale(0.03, 0.875), if known then C.AccentGreen else C.TextMuted, 11, false)
			end
		end
		if visible == 0 then Theme.CreateLabel(scroll, "Nenhuma carta encontrada nesta raridade.", UDim2.fromOffset(300, 80), UDim2.fromOffset(0, 0), C.TextMuted, 18, true) end
	end
	for tier = 1, Rarity.MAX_TIER do
		local info = Rarity.GetTier(tier)
		if info then
			local button = Theme.CreateButton(rarityScroll, info.displayName, UDim2.new(1, -8, 0, 38), UDim2.fromOffset(0, 0), info.color, 14)
			button.Name = "Tier_" .. tier button.LayoutOrder = tier tierButtons[tier] = button
			button.Activated:Connect(function() selectedTier = tier scroll.CanvasPosition = Vector2.zero renderGrid() end)
		end
	end
	all.Activated:Connect(function() onlyUnlocked = false scroll.CanvasPosition = Vector2.zero renderGrid() end)
	found.Activated:Connect(function() onlyUnlocked = true scroll.CanvasPosition = Vector2.zero renderGrid() end)
	search:GetPropertyChangedSignal("Text"):Connect(function() scroll.CanvasPosition = Vector2.zero renderGrid() end)
	renderGrid()
end

return View
