--!strict
-- Index visual; usa descobertas históricas, sem alterar inventário ou progressão.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Catalog = require(Shared.Config.CardCatalog)
local Rarity = require(Shared.Config.RarityConfig)
local Theme = require(script.Parent.UITheme)
local View = {}
local onlyUnlocked = false
local selectedId: string? = nil
local selectedTier = 1

function View.Render(parent: Frame, snapshot: any, feedback: (string, Color3) -> ())
	parent.Name = "CardMenuBody"
	local C = Theme.Colors
	local unlocked = snapshot.unlockedIndex or {}
	local cards = Catalog.GetAllCards()
	local chars, variations = 0, 0
	local counts = {}
	for _, card in ipairs(cards) do
		local n = 0
		for tier = 1, Rarity.MAX_TIER do if unlocked[card.id .. ":" .. tier] then n += 1 end end
		counts[card.id] = n
		if n > 0 then chars += 1 end
		variations += n
	end
	feedback(string.format("COLEÇÃO  •  %d/%d personagens  •  %d/%d variações", chars, #cards, variations, #cards * Rarity.MAX_TIER), C.AccentGold)
	local header = Theme.CreateFrame(parent, UDim2.fromScale(0.97, 0.13), UDim2.fromScale(0.015, 0.015), C.BgDeep, 12)
	header.Name = "CollectionFilters"
	local all = Theme.CreateButton(header, "TODOS", UDim2.fromScale(0.16, 0.60), UDim2.fromScale(0.015, 0.12), C.AccentGold, 14)
	local found = Theme.CreateButton(header, "DESCOBERTOS", UDim2.fromScale(0.24, 0.60), UDim2.fromScale(0.19, 0.12), C.BgCardHover, 14)
	all.Name = "AllCardsFilter"
	found.Name = "DiscoveredFilter"
	local search = Instance.new("TextBox")
	search.Name = "CollectionSearch"
	search.Size = UDim2.fromScale(0.53, 0.60)
	search.Position = UDim2.fromScale(0.45, 0.12)
	search.BackgroundColor3 = C.BgCard
	search.TextColor3 = C.TextMain
	search.PlaceholderColor3 = C.TextMuted
	search.PlaceholderText = "Buscar personagem ou anime..."
	search.Text = ""
	search.ClearTextOnFocus = false
	search.Font = Enum.Font.GothamMedium
	search.TextSize = 15
	search.Parent = header
	Theme.AddCorner(search, 10)
	local progress = Theme.CreateFrame(header, UDim2.fromScale(0.96, 0.06), UDim2.fromScale(0.02, 0.85), C.BgCard)
	Theme.CreateFrame(progress, UDim2.fromScale(chars / math.max(#cards, 1), 1), UDim2.fromScale(0, 0), C.AccentGreen)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "CollectionGrid"
	scroll.Size = UDim2.fromScale(0.645, 0.81)
	scroll.Position = UDim2.fromScale(0.015, 0.17)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = C.AccentCyan
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.Parent = parent
	local grid = Instance.new("UIGridLayout")
	grid.CellPadding = UDim2.fromOffset(10, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 5) pad.PaddingLeft = UDim.new(0, 5) pad.PaddingRight = UDim.new(0, 8) pad.PaddingBottom = UDim.new(0, 8) pad.Parent = scroll
	local function resize()
		local w = math.max(scroll.AbsoluteSize.X - 24, 1)
		local columns = math.max(2, math.floor(w / 132))
		local width = math.floor((w - (columns - 1) * 10) / columns)
		grid.CellSize = UDim2.fromOffset(width, math.floor(width * 1.19))
	end
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	local detail = Theme.CreateFrame(parent, UDim2.fromScale(0.31, 0.81), UDim2.fromScale(0.675, 0.17), C.BgCard, 16)
	detail.Name = "CollectionDetails"
	local function showDetails(card: any)
		for _, child in detail:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		Theme.CreateLabel(detail, card.displayName, UDim2.fromScale(0.90, 0.085), UDim2.fromScale(0.05, 0.03), C.TextMain, 24, true)
		Theme.CreateLabel(detail, card.anime, UDim2.fromScale(0.90, 0.055), UDim2.fromScale(0.05, 0.12), C.TextMuted, 13, false)
		Theme.CreateLabel(detail, card.skillName, UDim2.fromScale(0.90, 0.07), UDim2.fromScale(0.05, 0.19), card.vfxColor, 18, true)
		local tier = Rarity.GetTier(selectedTier)
		local damage, cooldown = Catalog.ComputeStats(card.id, selectedTier)
		Theme.CreateLabel(detail, string.format("%s  •  %s\nDano %s  |  Intervalo %ss", tier and tier.displayName or "", if unlocked[card.id .. ":" .. selectedTier] then "Descoberta" else "Não descoberta", tostring(damage), tostring(cooldown)), UDim2.fromScale(0.90, 0.13), UDim2.fromScale(0.05, 0.28), tier and tier.color or C.TextMain, 15, true)
		Theme.CreateLabel(detail, string.format("RARIDADES  •  %d/%d", counts[card.id], Rarity.MAX_TIER), UDim2.fromScale(0.9, 0.06), UDim2.fromScale(0.05, 0.43), C.AccentGold, 14, true)
		for n = 1, Rarity.MAX_TIER do
			local info = Rarity.GetTier(n)
			if info then
				local button = Theme.CreateButton(detail, (if unlocked[card.id .. ":" .. n] then "✓ " else "") .. info.displayName, UDim2.fromScale(0.28, 0.065), UDim2.fromScale(0.05 + ((n - 1) % 3) * 0.31, 0.51 + math.floor((n - 1) / 3) * 0.082), if selectedTier == n then info.color else C.BgDeep, 10)
				button.Name = "Tier_" .. n
				button.Activated:Connect(function() selectedTier = n showDetails(card) end)
			end
		end
		Theme.CreateLabel(detail, "As descobertas ficam salvas na coleção.", UDim2.fromScale(0.90, 0.07), UDim2.fromScale(0.05, 0.925), C.TextMuted, 11, false)
	end
	local function renderGrid()
		for _, child in scroll:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		all.BackgroundColor3 = if onlyUnlocked then C.BgCardHover else C.AccentGold
		found.BackgroundColor3 = if onlyUnlocked then C.AccentGreen else C.BgCardHover
		local shown = 0
		local first, selected = nil, nil
		local query = string.lower(search.Text)
		for order, card in ipairs(cards) do
			if selectedId == card.id then selected = card end
			local match = query == "" or string.find(string.lower(card.displayName .. " " .. card.anime), query, 1, true) ~= nil
			if match and (not onlyUnlocked or counts[card.id] > 0) then
				shown += 1 first = first or card
				local known = counts[card.id] > 0
				local tile = Theme.CreateFrame(scroll, UDim2.fromOffset(120, 150), UDim2.fromOffset(0, 0), if known then C.BgPanel else C.BgDeep, 14)
				tile.Name = "Collection_" .. card.id tile.LayoutOrder = order
				Theme.AddStroke(tile, if selectedId == card.id then C.AccentGold elseif known then card.vfxColor else C.StrokeSubtle, 3)
				Theme.CreateLabel(tile, string.format("#%02d", order), UDim2.fromScale(0.4, 0.13), UDim2.fromScale(0.05, 0.03), C.TextMuted, 11, true)
				local art = Theme.CreateFrame(tile, UDim2.fromScale(0.78, 0.46), UDim2.fromScale(0.11, 0.18), if known then card.vfxColor:Lerp(C.BgDeep, 0.6) else C.BgCard, 12)
				local image = card.imageId or card.portraitImage
				if known and type(image) == "string" and image ~= "" then
					local img = Instance.new("ImageLabel")
					img.BackgroundTransparency = 1 img.Size = UDim2.fromScale(1, 1) img.Image = image img.ScaleType = Enum.ScaleType.Fit img.Parent = art
				else
					Theme.CreateLabel(art, if known then string.sub(card.displayName, 1, 1) else "?", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), C.TextMuted, 38, true)
				end
				Theme.CreateLabel(tile, card.displayName, UDim2.fromScale(0.94, 0.15), UDim2.fromScale(0.03, 0.67), if known then C.TextMain else C.TextMuted, 14, true)
				Theme.CreateLabel(tile, tostring(counts[card.id]) .. "/" .. tostring(Rarity.MAX_TIER) .. " descobertas", UDim2.fromScale(0.94, 0.12), UDim2.fromScale(0.03, 0.84), if known then C.AccentGreen else C.TextMuted, 10, false)
				local hit = Instance.new("TextButton")
				hit.Name = "SelectCard" hit.Text = "" hit.BackgroundTransparency = 1 hit.Size = UDim2.fromScale(1, 1) hit.ZIndex = 8 hit.Parent = tile
				hit.Activated:Connect(function() selectedId = card.id renderGrid() end)
			end
		end
		if shown == 0 then Theme.CreateLabel(scroll, "Nenhuma carta encontrada.", UDim2.fromOffset(250, 70), UDim2.fromOffset(0, 0), C.TextMuted, 18, true) end
		if selected or first then showDetails(selected or first) end
	end
	all.Activated:Connect(function() onlyUnlocked = false scroll.CanvasPosition = Vector2.zero renderGrid() end)
	found.Activated:Connect(function() onlyUnlocked = true scroll.CanvasPosition = Vector2.zero renderGrid() end)
	search:GetPropertyChangedSignal("Text"):Connect(function() scroll.CanvasPosition = Vector2.zero renderGrid() end)
	renderGrid()
end

return View
