--[[
	MAIN HUD — Roguelike de Cartas (estilo cartoon 3D)

	ONDE COLOCAR
	  LocalScript chamado "MainHUD" em  StarterPlayer > StarterPlayerScripts

	O QUE ELE CRIA (tudo por código, nada de asset externo obrigatório)
	  • Esquerda, em cima: painel de status (vida, nível, ouro, recorde de wave)
	  • Esquerda, no meio: botões CARTAS / INDEX / LOJA / PASSE-RANK (grade de 2 colunas)
	  • Embaixo, no centro: board com os slots de cartas (5 por padrão)

	COMO LIGAR NO JOGO  (tudo via BindableEvents em PlayerGui.MainHUD.Events)
	  ESCUTAR clique dos botões:
	      Events.ButtonClicked.Event:Connect(function(nome) end)
	      nomes: "Cartas", "Index", "Loja", "PasseRank"

	  DISPARAR para atualizar o visual:
	      Events.SetSlot:Fire(1, "Naruto", "Comum", "rbxassetid://123")  -- imagem é opcional
	      Events.SetSlot:Fire(4)                  -- esvazia o slot 4
	      Events.SetLevel:Fire(5)
	      Events.SetGold:Fire(1250)
	      Events.SetRecord:Fire(12)
	      Events.SetHealth:Fire(80, 100)          -- só se Config.USE_HUMANOID_HEALTH = false
	      Events.SetBadge:Fire("Cartas", true)    -- bolinha vermelha "!" no botão

	  Nível / Ouro / Recorde também são lidos sozinhos de Attributes do Player
	  ou de leaderstats (nomes aceitos em Config.BINDINGS).

	COMO ADICIONAR OUTRO BOTÃO DEPOIS
	  Basta colocar mais uma linha em Config.BUTTONS. A grade se ajusta sozinha.

	ÍCONES 3D (PNG na pasta icones/)
	  Suba cada PNG no Roblox (Creator Hub > Assets) e cole o ID no campo Image:
	    cartas.png -> botão Cartas      index.png -> botão Index
	    loja.png   -> botão Loja        passe.png -> botão PasseRank
	    vida.png   -> STATUS_ICONS.Heart   nivel.png -> STATUS_ICONS.Level
	    ouro.png   -> STATUS_ICONS.Gold    wave.png  -> STATUS_ICONS.Record
	  Formato: Image = "rbxassetid://123456789". Campo vazio = usa o emoji.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--------------------------------------------------------------------------------
-- CONFIG
--------------------------------------------------------------------------------
local Config = {
	DEMO_MODE = false, -- mostra 3 cartas de exemplo. Deixe false quando ligar no sistema de cartas
	USE_HUMANOID_HEALTH = true, -- lê a vida direto do Humanoid
	SLOT_COUNT = 5,
	FONT = Enum.Font.FredokaOne,

	BUTTONS = {
		{ Name = "Inventario", Text = "INVENTÁRIO", Emoji = "🃏", Image = "rbxassetid://105553252731525", Color = Color3.fromRGB(56, 189, 248) },
		{ Name = "Index", Text = "INDEX", Emoji = "📖", Image = "rbxassetid://124913974688159", Color = Color3.fromRGB(250, 204, 21) },
		{ Name = "Loja", Text = "LOJA", Emoji = "🛒", Image = "rbxassetid://137140634904217", Color = Color3.fromRGB(74, 222, 128) },
		{ Name = "Pacotes", Text = "PACOTES", Emoji = "", Image = "rbxassetid://119052064338764", Color = Color3.fromRGB(255, 174, 43) },
		{ Name = "Trocas", Text = "TROCAS", Emoji = "", Image = "rbxassetid://124669133533936", Color = Color3.fromRGB(51, 190, 180) },
		{ Name = "Base", Text = "BASE", Emoji = "⌂", Image = "", Color = Color3.fromRGB(56, 189, 248) },
		{ Name = "Praca", Text = "PRAÇA", Emoji = "⌖", Image = "", Color = Color3.fromRGB(74, 222, 128) },
		{ Name = "Missoes", Text = "MISSÕES", Emoji = "🏆", Image = "rbxassetid://103635295965382", Color = Color3.fromRGB(168, 85, 247) },
	},

	STATUS_ICONS = {
		Heart = { Emoji = "❤️", Image = "rbxassetid://127802114823977" },
		Level = { Emoji = "⭐", Image = "rbxassetid://121530753301000" },
		Gold = { Emoji = "💰", Image = "rbxassetid://95069506773237" },
		Record = { Emoji = "🌊", Image = "rbxassetid://122543354241554" },
	},

	-- nomes procurados em Attributes do Player e em leaderstats
	BINDINGS = {
		Level = { "Nivel", "Nível", "Level" },
		Gold = { "TotalGold", "Ouro", "OuroTotal", "Gold", "Coins" },
		Record = { "Recorde", "RecordeWave", "BestWave", "Record" },
	},

	RARITY = {
		["Comum"] = Color3.fromRGB(148, 163, 184),
		["Raro"] = Color3.fromRGB(59, 130, 246),
		["Épico"] = Color3.fromRGB(168, 85, 247),
		["Epico"] = Color3.fromRGB(168, 85, 247),
		["Lendário"] = Color3.fromRGB(250, 204, 21),
		["Lendario"] = Color3.fromRGB(250, 204, 21),
		["Mítico"] = Color3.fromRGB(248, 82, 82),
		["Mitico"] = Color3.fromRGB(248, 82, 82),
	},
}

local C = {
	INK = Color3.fromRGB(14, 18, 44), -- contorno escuro dos desenhos
	PANEL = Color3.fromRGB(52, 72, 150),
	PANEL_DARK = Color3.fromRGB(30, 40, 92),
	WHITE = Color3.new(1, 1, 1),
	GREEN = Color3.fromRGB(74, 222, 128),
	YELLOW = Color3.fromRGB(250, 204, 21),
	RED = Color3.fromRGB(248, 82, 82),
	LIGHT = Color3.fromRGB(190, 210, 255),
}

--------------------------------------------------------------------------------
-- HELPERS
--------------------------------------------------------------------------------
local function new(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent, thickness, color)
	return new("UIStroke", {
		Thickness = thickness or 4,
		Color = color or C.INK,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end

-- degradê branco -> cinza: multiplica a cor do objeto e dá volume (mais claro em cima, mais escuro embaixo)
local function gradient(parent)
	return new("UIGradient", {
		Color = ColorSequence.new(C.WHITE, Color3.fromRGB(170, 175, 192)),
		Rotation = 90,
	}, parent)
end

local function gloss(parent, radius, heightScale)
	local g = new("Frame", {
		Name = "Gloss",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 5),
		Size = UDim2.new(1, -14, heightScale, 0),
		BackgroundColor3 = C.WHITE,
		BackgroundTransparency = 0.78,
	}, parent)
	corner(g, radius)
	return g
end

-- texto cartoon: Fredoka + contorno grosso escuro. maxSize ativa auto-ajuste de tamanho.
local function label(parent, props, maxSize, strokeSize)
	local base = {
		BackgroundTransparency = 1,
		Font = Config.FONT,
		TextColor3 = C.WHITE,
		TextSize = maxSize or 18,
		Text = "",
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	if maxSize then
		base.TextScaled = true
	end
	local l = new("TextLabel", base, parent)
	if maxSize then
		new("UITextSizeConstraint", { MaxTextSize = maxSize, MinTextSize = 6 }, l)
	end
	new("UIStroke", {
		Thickness = strokeSize or 2.5,
		Color = C.INK,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, l)
	return l
end

-- ícone: ImageLabel se tiver Image, senão emoji
local function icon(parent, image, emoji, props)
	local base = {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
	}
	for k, v in pairs(props or {}) do
		base[k] = v
	end
	if image and image ~= "" then
		base.Image = image
		base.ScaleType = Enum.ScaleType.Fit
		return new("ImageLabel", base, parent)
	end
	base.Text = emoji
	base.TextScaled = true
	return new("TextLabel", base, parent)
end

-- "bloco" 3D: sombra escura embaixo + face por cima. Retorna holder, face, stroke da face
local function block(parent, p)
	local depth = p.Depth or 6
	local holder = new("Frame", {
		Name = p.Name,
		BackgroundTransparency = 1,
		AnchorPoint = p.AnchorPoint or Vector2.new(0, 0),
		Position = p.Position or UDim2.new(),
		Size = p.Size,
		LayoutOrder = p.LayoutOrder or 0,
	}, parent)

	local shadow = new("Frame", {
		Name = "Shadow",
		BackgroundColor3 = p.ShadowColor or C.INK,
		Position = UDim2.fromOffset(0, depth),
		Size = UDim2.new(1, 0, 1, -depth),
	}, holder)
	corner(shadow, p.Radius)
	stroke(shadow, p.StrokeSize or 4)

	local face = new(p.Class or "Frame", {
		Name = "Face",
		BackgroundColor3 = p.Color,
		Size = UDim2.new(1, 0, 1, -depth),
	}, holder)
	if face:IsA("TextButton") then
		face.AutoButtonColor = false
		face.Text = ""
	end
	corner(face, p.Radius)
	local st = stroke(face, p.StrokeSize or 4)
	gradient(face)
	return holder, face, st
end

local function tween(obj, time, props, style)
	local tw = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function bump(scaleObj)
	scaleObj.Scale = 1.18
	tween(scaleObj, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

local function fmt(n)
	n = math.floor(tonumber(n) or 0)
	local suffixes = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
	for _, s in ipairs(suffixes) do
		if n >= s[1] then
			local v = n / s[1]
			local str = v >= 100 and string.format("%d", math.floor(v)) or string.format("%.1f", v)
			str = str:gsub("%.0$", "")
			return str .. s[2]
		end
	end
	return tostring(n)
end

--------------------------------------------------------------------------------
-- ROOT + EVENTOS
--------------------------------------------------------------------------------
local oldGui = playerGui:FindFirstChild("MainHUD")
if oldGui then
	oldGui:Destroy()
end

local gui = new("ScreenGui", {
	Name = "MainHUD",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 10,
	IgnoreGuiInset = false,
}, nil)

local eventsFolder = new("Folder", { Name = "Events" }, gui)
local function makeEvent(name)
	return new("BindableEvent", { Name = name }, eventsFolder)
end
local E = {
	ButtonClicked = makeEvent("ButtonClicked"),
	SetSlot = makeEvent("SetSlot"),
	SetBadge = makeEvent("SetBadge"),
	SetHealth = makeEvent("SetHealth"),
	SetLevel = makeEvent("SetLevel"),
	SetGold = makeEvent("SetGold"),
	SetRecord = makeEvent("SetRecord"),
}

-- escala responsiva (celular / monitor grande)
local scales = {}
local function addScale(frame)
	local u = new("UIScale", {}, frame)
	table.insert(scales, u)
end

--------------------------------------------------------------------------------
-- PAINEL DE STATUS (esquerda, em cima)
--------------------------------------------------------------------------------
local statusHolder, statusFace = block(gui, {
	Name = "Status",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 14, 1, -12),
	Size = UDim2.fromOffset(328, 132),
	Color = C.PANEL,
	Radius = 24,
	Depth = 6,
})
addScale(statusHolder)

-- barra de vida
local hpBar = new("Frame", {
	Name = "HPBar",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromOffset(40, 30),
	Size = UDim2.fromOffset(277, 28),
	BackgroundColor3 = Color3.fromRGB(18, 24, 56),
	ClipsDescendants = true,
}, statusFace)
corner(hpBar, 14)
stroke(hpBar, 3)

local hpFill = new("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = C.GREEN,
}, hpBar)
corner(hpFill, 14)
gradient(hpFill)
local hpGloss = new("Frame", {
	Name = "Gloss",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 3),
	Size = UDim2.new(1, -12, 0.35, 0),
	BackgroundColor3 = C.WHITE,
	BackgroundTransparency = 0.65,
}, hpFill)
corner(hpGloss, 6)

local hpText = label(hpBar, {
	Name = "HPText",
	Size = UDim2.fromScale(1, 1),
	Text = "100 / 100",
	ZIndex = 3,
}, 16)

-- coração (por cima da barra, no canto esquerdo)
local heartHasImage = Config.STATUS_ICONS.Heart.Image ~= ""
local heart = new("Frame", {
	Name = "Heart",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromOffset(28, 30),
	Size = UDim2.fromOffset(46, 46),
	BackgroundColor3 = C.RED,
	BackgroundTransparency = heartHasImage and 1 or 0, -- com ícone 3D não precisa do círculo
}, statusFace)
corner(heart, 23)
if not heartHasImage then
	stroke(heart, 4)
	gradient(heart)
end
icon(heart, Config.STATUS_ICONS.Heart.Image, Config.STATUS_ICONS.Heart.Emoji, {
	Size = heartHasImage and UDim2.fromOffset(50, 50) or UDim2.fromOffset(26, 26),
})

-- chips: nível / ouro / recorde
local function makeChip(x, caption, iconCfg, initial)
	local chip = new("Frame", {
		Name = caption,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(x, 88),
		Size = UDim2.fromOffset(98, 52),
		BackgroundColor3 = C.PANEL_DARK,
	}, statusFace)
	corner(chip, 14)
	stroke(chip, 3)
	local pop = new("UIScale", {}, chip)
	icon(chip, iconCfg.Image, iconCfg.Emoji, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
	})
	label(chip, {
		Text = caption,
		TextColor3 = C.LIGHT,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(40, 5),
		Size = UDim2.new(1, -44, 0, 13),
	}, 11, 1.5)
	local value = label(chip, {
		Text = initial,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(40, 19),
		Size = UDim2.new(1, -44, 0, 28),
	}, 20)
	return value, pop
end

local levelValue, levelPop = makeChip(60, "NÍVEL", Config.STATUS_ICONS.Level, "1")
local goldValue, goldPop = makeChip(164, "OURO", Config.STATUS_ICONS.Gold, "0")
local recordValue, recordPop = makeChip(268, "RECORDE", Config.STATUS_ICONS.Record, "Wave 0")

--------------------------------------------------------------------------------
-- BOTÕES (esquerda, no meio)
--------------------------------------------------------------------------------
local CELL_W, CELL_H, GAP_X, GAP_Y = 92, 88, 10, 8
local rows = math.ceil(#Config.BUTTONS / 2)

local buttonsRoot = new("Frame", {
	Name = "Buttons",
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 14, 0.5, 40),
	Size = UDim2.fromOffset(CELL_W * 2 + GAP_X, rows * CELL_H + (rows - 1) * GAP_Y),
}, gui)
new("UIGridLayout", {
	CellSize = UDim2.fromOffset(CELL_W, CELL_H),
	CellPadding = UDim2.fromOffset(GAP_X, GAP_Y),
	FillDirection = Enum.FillDirection.Horizontal,
	FillDirectionMaxCells = 2,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, buttonsRoot)
addScale(buttonsRoot)


-- A aba fica fora da grade para continuar acessível com o menu recolhido.
local menuToggle = new("TextButton", {
    Name = "MenuToggle", Text = "≡  OCULTAR", Font = Config.FONT,
    TextSize = 14, TextColor3 = C.WHITE, BackgroundColor3 = C.PANEL,
    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, -160),
    Size = UDim2.fromOffset(150, 34), ZIndex = 8,
}, gui)
corner(menuToggle, 10)
stroke(menuToggle, 3)
addScale(menuToggle)
local menuExpanded = true
menuToggle.Activated:Connect(function()
    menuExpanded = not menuExpanded
    buttonsRoot.Visible = menuExpanded
    menuToggle.Text = if menuExpanded then "≡  OCULTAR" else "≡  MOSTRAR"
    gui:SetAttribute("MenuExpanded", menuExpanded)
end)
gui:SetAttribute("MenuExpanded", true)

local badges = {}

local function makeButton(spec, order)
	local depth = 7
	local _, face = block(buttonsRoot, {
		Name = spec.Name,
		Class = "TextButton",
		Size = UDim2.new(),
		LayoutOrder = order,
		Color = spec.Color,
		ShadowColor = spec.Color:Lerp(C.INK, 0.55),
		Radius = 20,
		Depth = depth,
	})

	gloss(face, 14, 0.36)

	if spec.Name == "Base" or spec.Name == "Praca" then
		local art = new("Frame", {Name = "TravelIcon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(58, 54)}, face)
		local function shape(x, y, w, h, color, radius)
			local item = new("Frame", {BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color}, art)
			corner(item, radius or 3) stroke(item, 2) return item
		end
		if spec.Name == "Base" then
			shape(13, 15, 32, 29, Color3.fromRGB(255, 225, 146), 3).Rotation = 45
			shape(10, 25, 38, 26, Color3.fromRGB(255, 244, 208), 3)
			shape(24, 34, 12, 17, Color3.fromRGB(54, 108, 188), 2)
		else
			shape(5, 37, 48, 15, Color3.fromRGB(115, 222, 255), 8)
			shape(26, 15, 6, 25, Color3.fromRGB(220, 250, 255), 3)
			shape(14, 23, 30, 10, Color3.fromRGB(115, 222, 255), 5)
			shape(25, 6, 8, 11, Color3.fromRGB(160, 237, 255), 4)
		end
	else
		icon(face, spec.Image, spec.Emoji, {
			Position = UDim2.new(0.5, 0, 0, 35),
			Size = UDim2.fromOffset(62, 62),
		})
	end

	label(face, {
		Name = "Text",
		Text = spec.Text,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -10, 0, 20),
	}, 16)

	-- bolinha de notificação
	local badge = new("Frame", {
		Name = "Badge",
		Visible = false,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 6, 0, -6),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = C.RED,
		ZIndex = 5,
	}, face)
	corner(badge, 13)
	stroke(badge, 3)
	label(badge, { Text = "!", Size = UDim2.fromScale(1, 1), ZIndex = 6 }, 18)
	local badgeScale = new("UIScale", {}, badge)
	TweenService:Create(
		badgeScale,
		TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.15 }
	):Play()
	badges[spec.Name] = badge

	-- animação: sobe no hover, afunda no clique
	local hovering = false
	face.MouseEnter:Connect(function()
		hovering = true
		tween(face, 0.12, { Position = UDim2.fromOffset(0, -3) })
	end)
	face.MouseLeave:Connect(function()
		hovering = false
		tween(face, 0.12, { Position = UDim2.fromOffset(0, 0) })
	end)
	face.MouseButton1Down:Connect(function()
		tween(face, 0.06, { Position = UDim2.fromOffset(0, depth - 2) })
	end)
	face.MouseButton1Up:Connect(function()
		tween(face, 0.14, { Position = UDim2.fromOffset(0, hovering and -3 or 0) }, Enum.EasingStyle.Back)
	end)
	face.Activated:Connect(function()
		E.ButtonClicked:Fire(spec.Name)
	end)
end

for i, spec in ipairs(Config.BUTTONS) do
	makeButton(spec, i)
end

--------------------------------------------------------------------------------
-- BOARD DE CARTAS (embaixo, no centro)
--------------------------------------------------------------------------------
local SLOT_W, SLOT_H, SLOT_GAP, BOARD_PAD, BOARD_DEPTH = 96, 122, 10, 14, 8
local boardW = Config.SLOT_COUNT * SLOT_W + (Config.SLOT_COUNT - 1) * SLOT_GAP + BOARD_PAD * 2

local boardHolder, boardFace = block(gui, {
	Name = "Board",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(boardW, SLOT_H + BOARD_PAD * 2 + BOARD_DEPTH),
	Color = C.PANEL,
	Radius = 26,
	Depth = BOARD_DEPTH,
})
addScale(boardHolder)

local slots = {}
for i = 1, Config.SLOT_COUNT do
	local _, face, st = block(boardFace, {
		Name = "Slot" .. i,
		Position = UDim2.fromOffset(BOARD_PAD + (i - 1) * (SLOT_W + SLOT_GAP), BOARD_PAD),
		Size = UDim2.fromOffset(SLOT_W, SLOT_H),
		Color = C.PANEL_DARK,
		Radius = 16,
		Depth = 5,
	})

	local art = new("Frame", {
		Name = "Art",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 37),
		Size = UDim2.fromOffset(58, 58),
		BackgroundColor3 = C.PANEL,
	}, face)
	corner(art, 14)
	stroke(art, 3)
	local pop = new("UIScale", {}, art)
	local letter = label(art, { Name = "Letter", Size = UDim2.fromScale(1, 1) }, 34)
	local img = new("ImageLabel", {
		Name = "Img",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(3, 3),
		Size = UDim2.new(1, -6, 1, -6),
		ScaleType = Enum.ScaleType.Crop,
		Visible = false,
	}, art)
	corner(img, 11)

	local nameLabel = label(face, {
		Name = "CardName",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 70),
		Size = UDim2.new(1, -8, 0, 20),
	}, 15)

	local pill = new("Frame", {
		Name = "Pill",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -7),
		Size = UDim2.new(1, -18, 0, 16),
		BackgroundColor3 = C.PANEL,
	}, face)
	corner(pill, 8)
	stroke(pill, 2)
	local pillText = label(pill, { Size = UDim2.fromScale(1, 1) }, 11, 1.5)

	slots[i] = {
		stroke = st,
		art = art,
		pop = pop,
		letter = letter,
		img = img,
		nameLabel = nameLabel,
		pill = pill,
		pillText = pillText,
	}
end

local function setSlot(i, name, rarity, image, rarityColor)
	local s = slots[i]
	if not s then
		return
	end

	-- slot vazio
	if name == nil or name == "" then
		s.stroke.Color = C.INK
		s.art.BackgroundColor3 = Color3.fromRGB(24, 32, 76)
		s.img.Visible = false
		s.letter.Visible = true
		s.letter.Text = "+"
		s.letter.TextColor3 = Color3.fromRGB(110, 125, 175)
		s.nameLabel.Text = "Vazio"
		s.nameLabel.TextColor3 = Color3.fromRGB(130, 145, 190)
		s.pill.Visible = false
		return
	end

	local rarityName = rarity or "Comum"
	local col = rarityColor or Config.RARITY[rarityName] or Config.RARITY["Comum"]
	s.stroke.Color = col
	s.art.BackgroundColor3 = col:Lerp(C.INK, 0.45)

	if image and image ~= "" then
		s.img.Image = image
		s.img.Visible = true
		s.letter.Visible = false
	else
		local nxt = utf8.offset(name, 2)
		local first = nxt and name:sub(1, nxt - 1) or name
		s.img.Visible = false
		s.letter.Visible = true
		s.letter.Text = string.upper(first)
		s.letter.TextColor3 = C.WHITE
	end

	s.nameLabel.Text = name
	s.nameLabel.TextColor3 = C.WHITE
	s.pill.Visible = true
	s.pill.BackgroundColor3 = col
	s.pillText.Text = rarityName

	s.pop.Scale = 0.7
	tween(s.pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

for i = 1, Config.SLOT_COUNT do
	setSlot(i)
end

--------------------------------------------------------------------------------
-- ATUALIZAÇÃO DOS STATUS
--------------------------------------------------------------------------------
local lastHp = nil

local function setHealth(cur, max)
	max = math.max(tonumber(max) or 100, 1)
	cur = math.clamp(tonumber(cur) or 0, 0, max)
	local ratio = cur / max
	local col = ratio > 0.6 and C.GREEN or (ratio > 0.3 and C.YELLOW or C.RED)

	if lastHp and cur < lastHp then
		hpFill.BackgroundColor3 = C.WHITE -- piscada ao levar dano
	end
	lastHp = cur

	tween(hpFill, 0.25, { Size = UDim2.fromScale(ratio, 1), BackgroundColor3 = col })
	hpText.Text = string.format("%d / %d", math.ceil(cur), math.floor(max))
end

local function setLevel(n)
	local text = tostring(math.floor(tonumber(n) or 1))
	if levelValue.Text ~= text then
		levelValue.Text = text
		bump(levelPop)
	end
end

local function setGold(n)
	local text = fmt(n)
	if goldValue.Text ~= text then
		goldValue.Text = text
		bump(goldPop)
	end
end

local function setRecord(n)
	local text = "Wave " .. tostring(math.floor(tonumber(n) or 0))
	if recordValue.Text ~= text then
		recordValue.Text = text
		bump(recordPop)
	end
end

local function setBadge(name, visible)
	local b = badges[name]
	if b then
		b.Visible = visible ~= false
	end
end

E.SetSlot.Event:Connect(setSlot)
E.SetHealth.Event:Connect(setHealth)
E.SetLevel.Event:Connect(setLevel)
E.SetGold.Event:Connect(setGold)
E.SetRecord.Event:Connect(setRecord)
E.SetBadge.Event:Connect(setBadge)

setHealth(100, 100)

--------------------------------------------------------------------------------
-- LIGAÇÕES AUTOMÁTICAS (Humanoid, Attributes, leaderstats)
--------------------------------------------------------------------------------
local hpConns = {}
local function bindCharacter(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then
		return
	end
	for _, c in ipairs(hpConns) do
		c:Disconnect()
	end
	hpConns = {}
	lastHp = nil
	setHealth(hum.Health, hum.MaxHealth)
	table.insert(hpConns, hum.HealthChanged:Connect(function()
		setHealth(hum.Health, hum.MaxHealth)
	end))
	table.insert(hpConns, hum:GetPropertyChangedSignal("MaxHealth"):Connect(function()
		setHealth(hum.Health, hum.MaxHealth)
	end))
end

if Config.USE_HUMANOID_HEALTH then
	if player.Character then
		task.spawn(bindCharacter, player.Character)
	end
	player.CharacterAdded:Connect(bindCharacter)
end

local function bindStat(candidates, onChange)
	local function read()
		for _, n in ipairs(candidates) do
			local a = player:GetAttribute(n)
			if a ~= nil then
				return a
			end
			local ls = player:FindFirstChild("leaderstats")
			local v = ls and ls:FindFirstChild(n)
			if v and v:IsA("ValueBase") then
				return v.Value
			end
		end
		return nil
	end

	local function refresh()
		local v = read()
		if v ~= nil then
			onChange(v)
		end
	end

	for _, n in ipairs(candidates) do
		player:GetAttributeChangedSignal(n):Connect(refresh)
	end

	local function hookLeaderstats(ls)
		for _, c in ipairs(ls:GetChildren()) do
			if c:IsA("ValueBase") then
				c.Changed:Connect(refresh)
			end
		end
		ls.ChildAdded:Connect(function(c)
			if c:IsA("ValueBase") then
				c.Changed:Connect(refresh)
				refresh()
			end
		end)
	end

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		hookLeaderstats(ls)
	end
	player.ChildAdded:Connect(function(c)
		if c.Name == "leaderstats" then
			hookLeaderstats(c)
			refresh()
		end
	end)

	refresh()
end

bindStat(Config.BINDINGS.Level, setLevel)
bindStat(Config.BINDINGS.Gold, setGold)
bindStat(Config.BINDINGS.Record, setRecord)

--------------------------------------------------------------------------------
-- ESCALA RESPONSIVA
--------------------------------------------------------------------------------
local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local s = math.clamp(math.min(cam.ViewportSize.Y / 850, cam.ViewportSize.X / 1280), 0.4, 1.15)
	menuToggle.Position = UDim2.new(0, 14, 0.5, 40 - (rows * CELL_H + (rows - 1) * GAP_Y) * s * 0.85 / 2 - 24 * s)
	for _, u in ipairs(scales) do
		u.Scale = (u.Parent == buttonsRoot or u.Parent == menuToggle) and s * 0.85 or s
	end
end

local camConn
local function hookCamera()
	if camConn then
		camConn:Disconnect()
	end
	local cam = workspace.CurrentCamera
	if cam then
		camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
	updateScale()
end
hookCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCamera)

--------------------------------------------------------------------------------
-- DEMO + ENTREGA
--------------------------------------------------------------------------------
if Config.DEMO_MODE then
	setSlot(1, "Naruto", "Comum")
	setSlot(2, "Luffy", "Raro")
	setSlot(3, "Tanjiro", "Épico")
end

gui.Parent = playerGui

-- Integração com os sistemas reais, sem substituir módulos da Trilha A.
require(script.Parent:WaitForChild("UI"):WaitForChild("MainHUDIntegration")).Init(gui)
