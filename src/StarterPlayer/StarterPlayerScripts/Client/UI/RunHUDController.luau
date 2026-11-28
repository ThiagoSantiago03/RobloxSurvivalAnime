--!strict
-- RunHUDController.luau
-- Dock inferior direito da Trilha B (5 Slots Equipados + botões Cartas / Pacotes / Fusão 3->1 / Index).
-- Posicionado em X=0.31..0.98, Y=0.84..0.97 para complementar o TrilhaAHUD sem nenhuma sobreposição.

local Players = game:GetService("Players")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local GameConstants = require(Shared.Config.GameConstants)
local RarityConfig = require(Shared.Config.RarityConfig)

local ClientProfileState = require(script.Parent.ClientProfileState)
local UITheme = require(script.Parent.UITheme)

local RunHUDController = {}

local initialized = false

local function findInstanceByUid(inventory: { any }, uid: string): any?
	for _, inst in ipairs(inventory) do
		if inst.uid == uid then
			return inst
		end
	end
	return nil
end

function RunHUDController.Init(onAction: (string) -> ())
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("TrilhaBCardsDock", 6)

	-- Dock Inferior Direito (complementa TrilhaAHUD que fica em X=0.02..0.29)
	local bottomDock = UITheme.CreateFrame(
		gui,
		UDim2.fromScale(0.67, 0.13),
		UDim2.fromScale(0.31, 0.84),
		UITheme.Colors.BgPanel,
		12
	)
	bottomDock.BackgroundTransparency = 0.08
	UITheme.AddStroke(bottomDock, UITheme.Colors.StrokeSubtle, 1.5, 0.2)

	local dockConstraint = Instance.new("UISizeConstraint")
	dockConstraint.MinSize = Vector2.new(280, 58)
	dockConstraint.MaxSize = Vector2.new(940, 112)
	dockConstraint.Parent = bottomDock

	-- 5 Slots equipados à esquerda do Dock
	local slotsContainer = UITheme.CreateFrame(
		bottomDock,
		UDim2.fromScale(0.55, 0.84),
		UDim2.fromScale(0.015, 0.08),
		UITheme.Colors.BgDeep,
		8
	)
	slotsContainer.BackgroundTransparency = 1

	local slotsLayout = Instance.new("UIListLayout")
	slotsLayout.FillDirection = Enum.FillDirection.Horizontal
	slotsLayout.Padding = UDim.new(0.014, 0)
	slotsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	slotsLayout.Parent = slotsContainer

	local slotFrames: { { frame: Frame, nameLbl: TextLabel, tierLbl: TextLabel, stroke: UIStroke } } = {}
	for i = 1, GameConstants.MAX_EQUIPPED_CARDS do
		local slotFrame = UITheme.CreateFrame(
			slotsContainer,
			UDim2.fromScale(0.188, 0.96),
			UDim2.fromScale(0, 0),
			UITheme.Colors.BgCard,
			8
		)
		local stroke = UITheme.AddStroke(slotFrame, UITheme.Colors.StrokeSubtle, 1.5, 0.2)
		local nameLbl = UITheme.CreateLabel(
			slotFrame,
			`Slot {i}`,
			UDim2.fromScale(0.92, 0.52),
			UDim2.fromScale(0.04, 0.08),
			UITheme.Colors.TextMuted,
			13,
			true
		)
		local tierLbl = UITheme.CreateLabel(
			slotFrame,
			"Vazio",
			UDim2.fromScale(0.92, 0.34),
			UDim2.fromScale(0.04, 0.58),
			UITheme.Colors.TextMuted,
			11,
			false
		)
		slotFrames[i] = {
			frame = slotFrame,
			nameLbl = nameLbl,
			tierLbl = tierLbl,
			stroke = stroke,
		}
	end

	-- Botões de Cartas, Pacotes, Fusão e Index à direita do Dock
	local actionsContainer = UITheme.CreateFrame(
		bottomDock,
		UDim2.fromScale(0.415, 0.84),
		UDim2.fromScale(0.575, 0.08),
		UITheme.Colors.BgDeep,
		8
	)
	actionsContainer.BackgroundTransparency = 1

	local actionsLayout = Instance.new("UIListLayout")
	actionsLayout.FillDirection = Enum.FillDirection.Horizontal
	actionsLayout.Padding = UDim.new(0.02, 0)
	actionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	actionsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	actionsLayout.Parent = actionsContainer

	local cardsBtn = UITheme.CreateButton(
		actionsContainer,
		"Cartas",
		UDim2.fromScale(0.22, 0.90),
		UDim2.fromScale(0, 0),
		UITheme.Colors.AccentCyan,
		13,
		8
	)
	cardsBtn.TextColor3 = UITheme.Colors.BgDeep

	local packsBtn = UITheme.CreateButton(
		actionsContainer,
		"Pacotes",
		UDim2.fromScale(0.24, 0.90),
		UDim2.fromScale(0, 0),
		UITheme.Colors.AccentGreen,
		13,
		8
	)
	packsBtn.TextColor3 = UITheme.Colors.BgDeep

	local fusionBtn = UITheme.CreateButton(
		actionsContainer,
		"Fusão 3→1",
		UDim2.fromScale(0.27, 0.90),
		UDim2.fromScale(0, 0),
		UITheme.Colors.AccentPurple,
		13,
		8
	)

	local indexBtn = UITheme.CreateButton(
		actionsContainer,
		"Index",
		UDim2.fromScale(0.21, 0.90),
		UDim2.fromScale(0, 0),
		UITheme.Colors.AccentGold,
		13,
		8
	)
	indexBtn.TextColor3 = UITheme.Colors.BgDeep

	cardsBtn.MouseButton1Click:Connect(function()
		onAction("Loadout")
	end)
	packsBtn.MouseButton1Click:Connect(function()
		onAction("Packs")
	end)
	fusionBtn.MouseButton1Click:Connect(function()
		onAction("Fusion")
	end)
	indexBtn.MouseButton1Click:Connect(function()
		onAction("Index")
	end)

	-- Limpa eventual RunHUD antigo se existir
	local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		local old = pg:FindFirstChild("RunHUD")
		if old then
			old:Destroy()
		end
	end

	-- Atualiza os 5 slots com base no perfil sincronizado da Trilha B
	ClientProfileState.OnUpdated(function(snapshot)
		local inv = snapshot.cardsInventory or {}
		local equipped = snapshot.equippedLoadout or {}

		for i = 1, GameConstants.MAX_EQUIPPED_CARDS do
			local slot = slotFrames[i]
			local uid = equipped[i]
			local inst = if uid then findInstanceByUid(inv, uid) else nil
			local def = if inst then CardCatalog.GetCard(inst.cardId) else nil
			local rarity = if inst then RarityConfig.GetTier(inst.rarityTier) else nil

			if def and rarity then
				slot.nameLbl.Text = def.displayName
				slot.nameLbl.TextColor3 = UITheme.Colors.TextMain
				slot.tierLbl.Text = rarity.displayName
				slot.tierLbl.TextColor3 = rarity.color
				slot.stroke.Color = rarity.color
			elseif i == 1 and #equipped == 0 then
				slot.nameLbl.Text = "Goku"
				slot.nameLbl.TextColor3 = UITheme.Colors.TextMain
				slot.tierLbl.Text = "Inicial"
				slot.tierLbl.TextColor3 = UITheme.Colors.AccentCyan
				slot.stroke.Color = UITheme.Colors.AccentCyan
			else
				slot.nameLbl.Text = `Slot {i}`
				slot.nameLbl.TextColor3 = UITheme.Colors.TextMuted
				slot.tierLbl.Text = "Vazio"
				slot.tierLbl.TextColor3 = UITheme.Colors.TextMuted
				slot.stroke.Color = UITheme.Colors.StrokeSubtle
			end
		end
	end)
end

return RunHUDController
