--!strict
-- UITheme.luau
-- Fábrica e paleta compartilhada de UI responsiva (100% Scale) para PC e Mobile (Trilha B).

local Players = game:GetService("Players")

local UITheme = {}

UITheme.Colors = {
	BgDeep = Color3.fromRGB(9, 13, 24),
	BgPanel = Color3.fromRGB(15, 23, 42),
	BgCard = Color3.fromRGB(30, 41, 59),
	BgCardHover = Color3.fromRGB(51, 65, 85),
	AccentCyan = Color3.fromRGB(56, 189, 248),
	AccentGold = Color3.fromRGB(250, 204, 21),
	AccentGreen = Color3.fromRGB(74, 222, 128),
	AccentPurple = Color3.fromRGB(168, 85, 247),
	AccentRed = Color3.fromRGB(248, 113, 113),
	TextMain = Color3.fromRGB(248, 250, 252),
	TextMuted = Color3.fromRGB(148, 163, 184),
	StrokeSubtle = Color3.fromRGB(71, 85, 105),
}

function UITheme.GetPlayerGui(): PlayerGui
	local player = Players.LocalPlayer
	return player:WaitForChild("PlayerGui") :: PlayerGui
end

function UITheme.CreateScreenGui(name: string, displayOrder: number): ScreenGui
	local pg = UITheme.GetPlayerGui()
	local existing = pg:FindFirstChild(name)
	if existing and existing:IsA("ScreenGui") then
		existing:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = displayOrder
	gui.Parent = pg
	return gui
end

function UITheme.AddCorner(inst: GuiObject, px: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, px)
	corner.Parent = inst
end

function UITheme.AddStroke(inst: GuiObject, color: Color3, thickness: number, transparency: number?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = inst
	return stroke
end

function UITheme.AddPadding(inst: GuiObject, scalePad: number)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(scalePad, 0)
	pad.PaddingBottom = UDim.new(scalePad, 0)
	pad.PaddingLeft = UDim.new(scalePad, 0)
	pad.PaddingRight = UDim.new(scalePad, 0)
	pad.Parent = inst
end

function UITheme.CreateFrame(parent: Instance, size: UDim2, pos: UDim2, bgColor: Color3, cornerPx: number?): Frame
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = bgColor
	f.BorderSizePixel = 0
	if cornerPx then
		UITheme.AddCorner(f, cornerPx)
	end
	f.Parent = parent
	return f
end

function UITheme.CreateLabel(
	parent: Instance,
	text: string,
	size: UDim2,
	pos: UDim2,
	textColor: Color3?,
	maxTextSize: number?,
	bold: boolean?
): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Size = size
	lbl.Position = pos
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor or UITheme.Colors.TextMain
	lbl.Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium
	lbl.TextScaled = true
	lbl.TextWrapped = true

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 8
	constraint.MaxTextSize = maxTextSize or 20
	constraint.Parent = lbl

	lbl.Parent = parent
	return lbl
end

function UITheme.CreateButton(
	parent: Instance,
	text: string,
	size: UDim2,
	pos: UDim2,
	bgColor: Color3,
	maxTextSize: number?,
	cornerPx: number?
): TextButton
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = bgColor
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.TextColor3 = UITheme.Colors.TextMain
	btn.Font = Enum.Font.GothamBold
	btn.TextScaled = true
	btn.TextWrapped = true
	btn.AutoButtonColor = true

	UITheme.AddCorner(btn, cornerPx or 8)

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 9
	constraint.MaxTextSize = maxTextSize or 18
	constraint.Parent = btn

	btn.Parent = parent
	return btn
end

return UITheme
