--!strict
-- UITheme.luau
-- Fábrica e paleta compartilhada de UI responsiva (100% Scale) para PC e Mobile (Trilha B).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local UITheme = {}

UITheme.Colors = {
	BgDeep = Color3.fromRGB(25, 31, 72),
	BgPanel = Color3.fromRGB(52, 72, 150),
	BgCard = Color3.fromRGB(35, 46, 102),
	BgCardHover = Color3.fromRGB(76, 94, 175),
	AccentCyan = Color3.fromRGB(56, 189, 248),
	AccentGold = Color3.fromRGB(250, 204, 21),
	AccentGreen = Color3.fromRGB(74, 222, 128),
	AccentPurple = Color3.fromRGB(168, 85, 247),
	AccentRed = Color3.fromRGB(248, 113, 113),
	TextMain = Color3.fromRGB(248, 250, 252),
	TextMuted = Color3.fromRGB(190, 210, 255),
	StrokeSubtle = Color3.fromRGB(14, 18, 44),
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
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = displayOrder
	gui.Parent = pg
	return gui
end

function UITheme.AddCorner(inst: GuiObject, px: number)
	local corner = inst:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, px)
	corner.Parent = inst
end

function UITheme.AddStroke(inst: GuiObject, color: Color3, thickness: number, transparency: number?)
	local stroke = inst:FindFirstChild("PanelOutline") :: UIStroke?
	if not stroke then stroke = Instance.new("UIStroke") stroke.Name = "PanelOutline" end
	stroke.Color = color
	stroke.Thickness = math.max(thickness, if inst:IsA("TextButton") then 3 else 2)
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
		UITheme.AddCorner(f, math.max(cornerPx, 12))
		UITheme.AddStroke(f, UITheme.Colors.StrokeSubtle, 2, 0.1)
		if cornerPx >= 10 then
			local gradient = Instance.new("UIGradient")
			gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 179, 211))
			gradient.Rotation = 90
			gradient.Parent = f
		end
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
	lbl.Font = if bold then Enum.Font.FredokaOne else Enum.Font.GothamMedium
	lbl.TextScaled = true
	lbl.TextWrapped = true

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 8
	constraint.MaxTextSize = math.floor((maxTextSize or 20) * 1.15)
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
	btn.Font = Enum.Font.FredokaOne
	btn.TextScaled = true
	btn.TextWrapped = true
	btn.AutoButtonColor = false

	UITheme.AddCorner(btn, math.max(cornerPx or 12, 12))
	UITheme.AddStroke(btn, UITheme.Colors.StrokeSubtle, 3, 0)
	local textStroke = Instance.new("UIStroke")
	textStroke.Color = UITheme.Colors.StrokeSubtle
	textStroke.Thickness = 1.5
	textStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	textStroke.Parent = btn
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 179, 211))
	gradient.Rotation = 90
	gradient.Parent = btn
	local hover = Instance.new("UIScale")
	hover.Parent = btn
	local function animate(value: number)
		TweenService:Create(hover, TweenInfo.new(0.12), { Scale = value }):Play()
	end
	btn.MouseEnter:Connect(function() animate(1.025) end)
	btn.MouseLeave:Connect(function() animate(1) end)
	btn.MouseButton1Down:Connect(function() animate(0.97) end)
	btn.MouseButton1Up:Connect(function() animate(1) end)
	btn:GetPropertyChangedSignal("TextColor3"):Connect(function()
		if btn.TextColor3 == UITheme.Colors.BgDeep then btn.TextColor3 = UITheme.Colors.TextMain end
	end)

	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 9
	constraint.MaxTextSize = math.floor((maxTextSize or 18) * 1.15)
	constraint.Parent = btn

	btn.Parent = parent
	return btn
end

return UITheme
