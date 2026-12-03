--!strict
-- Retrato real quando disponível; silhueta ilustrativa provisória quando o catálogo não tem arte.
local Portrait = {}
local INK = Color3.fromRGB(12, 16, 33)

local function shape(parent: Instance, name: string, x: number, y: number, w: number, h: number, color: Color3, round: number?, rotation: number?): Frame
	local f = Instance.new("Frame")
	f.Name = name f.Position = UDim2.fromScale(x, y) f.Size = UDim2.fromScale(w, h)
	f.BackgroundColor3 = color f.BorderSizePixel = 0 f.Rotation = rotation or 0 f.Parent = parent
	if round then local c = Instance.new("UICorner") c.CornerRadius = UDim.new(round, 0) c.Parent = f end
	return f
end

function Portrait.Draw(parent: Frame, card: any, discovered: boolean)
	local asset = card.portraitImage or card.imageId
	if type(asset) == "string" and asset ~= "" then
		local image = Instance.new("ImageLabel")
		image.Name = "CharacterPortrait" image.BackgroundTransparency = 1 image.Size = UDim2.fromScale(1, 1)
		image.Image = asset image.ScaleType = Enum.ScaleType.Fit
		image.ImageColor3 = if discovered then Color3.new(1, 1, 1) else INK
		image.Parent = parent
	else
		local silhouette = Instance.new("Frame")
		silhouette.Name = "PortraitPlaceholder" silhouette.BackgroundTransparency = 1
		silhouette.Size = UDim2.fromScale(0.90, 0.95) silhouette.Position = UDim2.fromScale(0.05, 0.025) silhouette.Parent = parent
		silhouette:SetAttribute("Placeholder", true)
		local outfit = if discovered then card.vfxColor:Lerp(INK, 0.2) else INK
		local skin = if discovered then Color3.fromRGB(238, 202, 163) else INK
		local hair = if discovered then INK:Lerp(card.vfxColor, 0.12) else INK
		shape(silhouette, "LeftArm", 0.10, 0.39, 0.17, 0.31, outfit, 0.12, 14)
		shape(silhouette, "RightArm", 0.73, 0.39, 0.17, 0.31, outfit, 0.12, -14)
		shape(silhouette, "LeftLeg", 0.29, 0.66, 0.19, 0.28, outfit, 0.08)
		shape(silhouette, "RightLeg", 0.52, 0.66, 0.19, 0.28, outfit, 0.08)
		shape(silhouette, "Torso", 0.27, 0.36, 0.46, 0.36, outfit, 0.12)
		shape(silhouette, "Head", 0.32, 0.12, 0.36, 0.27, skin, 0.22)
		shape(silhouette, "Hair", 0.30, 0.08, 0.40, 0.15, hair, 0.18)
		for i = 0, 4 do shape(silhouette, "HairSpike", 0.30 + i * 0.068, 0.045, 0.12, 0.12, hair, 0.08, (i - 2) * 15) end
		if discovered then
			shape(silhouette, "Eye", 0.39, 0.265, 0.045, 0.025, INK, 0.2)
			shape(silhouette, "Eye", 0.565, 0.265, 0.045, 0.025, INK, 0.2)
		end
	end
	if not discovered then
		local lock = Instance.new("Frame")
		lock.Name = "DiscoveryLock" lock.BackgroundTransparency = 1 lock.Size = UDim2.fromScale(0.42, 0.40)
		lock.AnchorPoint = Vector2.new(0.5, 0.5) lock.Position = UDim2.fromScale(0.5, 0.62) lock.ZIndex = 5 lock.Parent = parent
		local shackle = shape(lock, "Shackle", 0.22, 0, 0.56, 0.64, Color3.fromRGB(210, 221, 236), 0.45)
		shackle.ZIndex = 5
		local cut = shape(lock, "ShackleHole", 0.35, 0.15, 0.30, 0.37, INK, 0.4) cut.ZIndex = 6
		local body = shape(lock, "Body", 0.04, 0.40, 0.92, 0.58, Color3.fromRGB(255, 185, 37), 0.16) body.ZIndex = 7
		local outline = Instance.new("UIStroke") outline.Color = INK outline.Thickness = 3 outline.Parent = body
		local hole = shape(lock, "Keyhole", 0.43, 0.56, 0.15, 0.16, INK, 0.5) hole.ZIndex = 8
		local stem = shape(lock, "KeyholeStem", 0.46, 0.65, 0.09, 0.16, INK, 0.05) stem.ZIndex = 8
	end
end

return Portrait
