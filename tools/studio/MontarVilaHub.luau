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
local walkwayRadius = 88
local plazaRadius = 59
local ringInnerRadius = 72
local bridgeStart = 86
local center = Vector3.new(floor.Position.X,ground,floor.Position.Z)
local bridges = {}
for index = 1, 8 do
	local bridge = hub["HubBridge_" .. index]
	local direction = Vector3.new(bridge.Position.X-center.X,0,bridge.Position.Z-center.Z).Unit
	local farEdge = (bridge.Position-center):Dot(direction) + bridge.Size.Z/2
	assert(farEdge > walkwayRadius and math.abs(bridge.CFrame.LookVector:Dot(direction)) > .99)
	bridges[index] = {part=bridge, direction=direction, farEdge=farEdge}
end

local inner = part("InnerPlaza", Vector3.new(.08,plazaRadius*2,plazaRadius*2),
	CFrame.new(center+Vector3.new(0,.045,0))*CFrame.Angles(0,0,math.pi/2),
	Enum.Material.Cobblestone, ochre)
inner.Shape = Enum.PartType.Cylinder
inner.CastShadow = false

pavilion(CFrame.new(-15,ground,21)*CFrame.Angles(0,math.rad(145),0), 19,12,13,false)
pavilion(CFrame.new(market.Position.X,ground,market.Position.Z)*CFrame.Angles(0,math.rad(45),0), 22,16,9,true)

for index, entry in ipairs(bridges) do
	local direction = entry.direction
	local approach = center + direction*((plazaRadius+ringInnerRadius)/2)
	local frame = CFrame.lookAt(approach,approach+direction)
	part("PlazaCrossing", Vector3.new(14,.055,ringInnerRadius-plazaRadius+2),
		frame*CFrame.new(0,.038,0),Enum.Material.Cobblestone,ochre).CastShadow = false

	local nextEntry = bridges[index%#bridges+1]
	local middle = (direction+nextEntry.direction).Unit
	local position = center + middle*65
	local garden = CFrame.lookAt(position,position+middle)
	part("PlanterStone",Vector3.new(29,1.2,9),garden*CFrame.new(0,.6,0),Enum.Material.Cobblestone,stone)
	part("MossBed",Vector3.new(27.5,.3,7.5),garden*CFrame.new(0,1.26,0),Enum.Material.Grass,Color3.fromRGB(83,100,62))
	for _, x in {-9,9} do
		local rock = part("GardenRock",Vector3.new(4.6,2.5,3.5),garden*CFrame.new(x,1.6,0),
			Enum.Material.Rock,Color3.fromRGB(103,103,89))
		rock.Shape = Enum.PartType.Ball
	end
	local tree = garden*CFrame.new(-2,1.35,0)
	part("TreeTrunk",Vector3.new(1.1,5.8,1.1),tree*CFrame.new(0,2.9,0),Enum.Material.Wood,dark)
	local leaf = if index%2==0 then Color3.fromRGB(210,132,149) else Color3.fromRGB(69,101,62)
	for _, offset in {Vector3.new(-1.8,5.7,0),Vector3.new(1.7,6,0),Vector3.new(0,7.5,0)} do
		local crown = part("TreeCanopy",Vector3.new(4.5,3,4.1),tree*CFrame.new(offset),Enum.Material.Grass,leaf)
		crown.Shape = Enum.PartType.Ball
	end
	lantern(garden*CFrame.new(10,2.2,0))
end

-- Keep the ring and the bridge approaches free of visible building and planter geometry.
for _, object in model:GetChildren() do
	if object:IsA("BasePart") and object ~= inner and object.Name ~= "PlazaCrossing" then
		for _, x in {-1,1} do
			for _, z in {-1,1} do
				local edge = object.CFrame:PointToWorldSpace(Vector3.new(x*object.Size.X/2,0,z*object.Size.Z/2))
				local flat = Vector3.new(edge.X-center.X,0,edge.Z-center.Z)
				assert(flat.Magnitude < ringInnerRadius, object.Name .. " reaches the ring")
				if flat.Magnitude >= plazaRadius then
					for _, entry in bridges do
						local along = flat:Dot(entry.direction)
						if along >= plazaRadius-1 then
							assert((flat-entry.direction*along).Magnitude > 7, object.Name .. " reaches a crossing")
						end
					end
				end
			end
		end
	end
end

local previous = hub:FindFirstChild(model.Name)
if previous then previous:Destroy() end
model.Parent = hub
floor.Size = Vector3.new(floor.Size.X,walkwayRadius*2,walkwayRadius*2)
floor.Material = Enum.Material.Slate
floor.Color = Color3.fromRGB(151,139,113)
plaza.HubNeonRing.Transparency = 1
for _, entry in bridges do
	local bridge = entry.part
	local length = entry.farEdge-bridgeStart
	local position = center + entry.direction*(bridgeStart + length/2)
	bridge.Size = Vector3.new(bridge.Size.X,bridge.Size.Y,length)
	bridge.CFrame = bridge.CFrame.Rotation + Vector3.new(position.X,bridge.Position.Y,position.Z)
	bridge.Material = Enum.Material.WoodPlanks
	bridge.Color = Color3.fromRGB(104,77,57)
end
return #model:GetChildren()
