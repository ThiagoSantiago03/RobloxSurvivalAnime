local hub = workspace.Map.HubCentral
local plaza = hub.HubPlaza
local floor = plaza.HubFloor
local market = assert(plaza:FindFirstChild("MercadinhoCentral"))
assert(market:IsA("BasePart") and market:FindFirstChildOfClass("ProximityPrompt"))
local model = Instance.new("Model")
model.Name = "MountainVillage"
local wood = Color3.fromRGB(104, 55, 39)
local dark = Color3.fromRGB(53, 39, 34)
local plaster = Color3.fromRGB(199, 171, 128)
local stone = Color3.fromRGB(121, 115, 94)
local ochre = Color3.fromRGB(174, 157, 126)
local roof = Color3.fromRGB(60, 62, 56)

local function part(name, size, cf, material, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Material = material
	p.Color = color
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Parent = model
	return p
end

local function lantern(frame)
	local amber = Color3.fromRGB(255, 181, 98)
	local paper = part("LanternPaper", Vector3.new(1.25, 1.65, 1.25), frame, Enum.Material.SmoothPlastic, amber)
	local light = Instance.new("PointLight")
	light.Brightness = 1.25
	light.Range = 12
	light.Color = amber
	light.Parent = paper
	for _, y in {-0.9, 0.9} do
		part("LanternCap", Vector3.new(1.42,.16,1.42), frame * CFrame.new(0,y,0), Enum.Material.Wood, dark)
	end
end

local function pavilion(frame, width, depth, height, isMarket)
	for _, x in {-width/2, width/2} do
		for _, z in {-depth/2, depth/2} do
			part("StoneFoot", Vector3.new(2,1.2,2), frame*CFrame.new(x,.6,z), Enum.Material.Cobblestone, stone)
			part("TimberPost", Vector3.new(1.2,height,1.2), frame*CFrame.new(x,height/2+.6,z), Enum.Material.Wood, wood)
		end
	end
	part("BackPanel", Vector3.new(width, height-1,.6), frame*CFrame.new(0,height/2,-depth/2), Enum.Material.WoodPlanks, plaster)
	for _, z in {-depth/2, depth/2} do
		part("Beam", Vector3.new(width+3,.75,1.1), frame*CFrame.new(0,height,z), Enum.Material.Wood, dark)
	end
	local angle = math.rad(24)
	local run = depth/2 + 1.8
	local rise = run * math.tan(angle)
	local ridge = height + .55 + rise
	part("RoofRidge", Vector3.new(width+5,.65,1.2), frame*CFrame.new(0,ridge,0), Enum.Material.Slate, roof)
	for _, side in {-1,1} do
		local slope = frame*CFrame.new(0,ridge-rise/2,side*run/2)*CFrame.Angles(side*angle,0,0)
		local span = run / math.cos(angle)
		part("RoofSlope", Vector3.new(width+4,.4,span), slope, Enum.Material.Slate, roof)
		for x = -width/2-1, width/2+1, 1 do
			part("RoofTile", Vector3.new(.28,.18,span), slope*CFrame.new(x,.26,0), Enum.Material.Slate, roof)
		end
	end
	for _, x in {-width*.36,width*.36} do
		lantern(frame*CFrame.new(x,height-1.35,depth/2+.6))
	end
	if isMarket then
		local sign = part("MarketSign", Vector3.new(width*.62,1.65,.25), frame*CFrame.new(0,height-1.1,depth/2+.65), Enum.Material.Wood, dark)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Back
		gui.CanvasSize = Vector2.new(560,80)
		gui.Parent = sign
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1,1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255,228,180)
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.Text = "SELOS E RELÍQUIAS"
		label.Parent = gui
	end
end

local ground = floor.Position.Y + floor.Size.X/2
pavilion(CFrame.new(-17,ground,17)*CFrame.Angles(0,math.rad(135),0), 16,10,11,false)
pavilion(CFrame.new(market.Position.X,ground,market.Position.Z)*CFrame.Angles(0,math.rad(45),0), 22,16,9,true)
for index = 1,8 do
	local bridge = hub["HubBridge_"..index]
	local direction = Vector3.new(bridge.Position.X,0,bridge.Position.Z).Unit
	local approach = direction * 63 + Vector3.new(0,ground+.04,0)
	local frame = CFrame.lookAt(approach,approach+direction)
	for _, x in {-7.4,7.4} do
		part("PathMarker", Vector3.new(2,2,2), frame*CFrame.new(x,1,0), Enum.Material.Cobblestone, stone)
		lantern(frame*CFrame.new(x,2.8,0))
	end
	part("ApproachStone", Vector3.new(11,.08,8),frame,Enum.Material.Slate,ochre).CastShadow = false
end
for x = 9,65,8 do
	part("BaseOnePath", Vector3.new(7.7,.045,10),CFrame.new(x,ground+.023,0),Enum.Material.Slate,ochre).CastShadow = false
end

local previous = hub:FindFirstChild(model.Name)
if previous then previous:Destroy() end
model.Parent = hub
floor.Material = Enum.Material.Slate
floor.Color = Color3.fromRGB(151,139,113)
plaza.HubNeonRing.Transparency = 1
for index=1,8 do
	local bridge = hub["HubBridge_"..index]
	bridge.Material = Enum.Material.WoodPlanks
	bridge.Color = Color3.fromRGB(104,77,57)
end

return #model:GetChildren()
