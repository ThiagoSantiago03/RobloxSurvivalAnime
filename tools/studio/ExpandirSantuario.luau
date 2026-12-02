local map = workspace.Map
local function buildShrine(base)
	local floor = base.ArenaFloor
	local origin = floor.CFrame * CFrame.new(0, floor.Size.Y / 2, 0)
	assert(floor.Size.X == 120 and floor.Size.Z == 120, "Arena dimensions changed")
	local model = Instance.new("Model")
	model.Name = "MountainShrinePrototype"
	local rng = Random.new(1212)
	local stone = Color3.fromRGB(130, 123, 108)
	local wood = Color3.fromRGB(84, 47, 37)
	local roof = Color3.fromRGB(55, 52, 47)
	local function part(name, size, frame, material, color, shape)
		local object = Instance.new("Part")
		object.Name = name
		object.Size = size
		object.CFrame = origin * frame
		object.Material = material
		object.Color = color
		if shape then object.Shape = shape end
		object.Anchored = true
		object.CanCollide = false
		object.CanTouch = false
		object.CanQuery = false
		object.Parent = model
		return object
	end

	for row = 0, 9 do
		for col = 0, 9 do
			local shade = rng:NextInteger(-8, 8)
			local tile = part("Paving", Vector3.new(11.9, .06, 11.9),
				CFrame.new(-54 + col * 12, -.01, -54 + row * 12), Enum.Material.Slate,
				Color3.fromRGB(160 + shade, 150 + shade, 131 + shade))
			tile.CastShadow = false
		end
	end

	for _, radius in {9, 13} do
		for segment = 0, 23 do
			local angle = segment * math.pi / 12
			local frame = CFrame.Angles(0, angle, 0) * CFrame.new(0, .024, radius)
			local mark = part("Seal", Vector3.new(2 * radius * math.tan(math.pi / 24), .015, .27),
				frame, Enum.Material.SmoothPlastic, Color3.fromRGB(118, 105, 89))
			mark.CastShadow = false
		end
	end
	for i = 0, 3 do
		local frame = CFrame.Angles(0, math.pi / 4 + i * math.pi / 2, 0) * CFrame.new(0,.024,4)
		part("SealMotif", Vector3.new(.48,.015,5.65), frame, Enum.Material.SmoothPlastic, stone).CastShadow = false
	end

	local gateZ = -62
	for _, x in {-13, 13} do
		part("GateFoot", Vector3.new(4.4, 1.6, 4.4), CFrame.new(x,.8,gateZ), Enum.Material.Cobblestone, stone)
		part("GatePost", Vector3.new(2.5, 14, 2.5), CFrame.new(x,7.8,gateZ), Enum.Material.Wood, wood)
		part("GateBrace", Vector3.new(1.4, 5, 2), CFrame.new(x-math.sign(x)*1.6,11,gateZ) *
			CFrame.Angles(0,0,math.sign(x)*math.rad(42)), Enum.Material.Wood, wood)
		local lantern = part("AmberLantern", Vector3.new(1.4,2,1.4), CFrame.new(x*.73,10.5,gateZ), Enum.Material.SmoothPlastic, Color3.fromRGB(248,176,90))
		local light = Instance.new("PointLight")
		light.Color = lantern.Color
		light.Brightness = 1.5
		light.Range = 12
		light.Parent = lantern
		for _, y in {9.43, 11.57} do
			part("LanternCap", Vector3.new(1.65,.14,1.65), CFrame.new(x*.73,y,gateZ), Enum.Material.Wood, wood)
		end
	end
	for _, y in {12.5, 15.3} do
		part("GateLintel", Vector3.new(33,1.2,2.8), CFrame.new(0,y,gateZ), Enum.Material.Wood, wood)
	end
	part("RoofRidge", Vector3.new(37,.85,1.2), CFrame.new(0,18.55,gateZ), Enum.Material.Slate, roof)
	for _, side in {-1, 1} do
		local slope = CFrame.new(0,16.9,gateZ+side*2.7) * CFrame.Angles(side*math.rad(28),0,0)
		part("RoofSlope", Vector3.new(36,.5,6), slope, Enum.Material.Slate, roof)
		for x = -17, 17, 1 do
			part("RoofTile", Vector3.new(6,.24,.36), slope * CFrame.new(x,.32,0) *
				CFrame.Angles(0,math.pi/2,0), Enum.Material.Slate, roof, Enum.PartType.Cylinder)
		end
	end

	for _, side in {-1, 1} do
		for _, z in {-46, -34, -22, 19, 31, 43, 55} do
			local courses = rng:NextInteger(1, 3)
			for course = 1, courses do
				local shift = course % 2 == 0 and 1.1 or 0
				part("BrokenWall", Vector3.new(3.8,1.8, rng:NextNumber(7,11)),
					CFrame.new(side*62,(course-.5)*1.85,z+shift), Enum.Material.Cobblestone, stone)
			end
		end
	end
	for _, x in {-51,-40,-29,29,40,51} do
		local height = rng:NextNumber(2, 5)
		part("RearRuins", Vector3.new(9,height,3.5), CFrame.new(x,height/2,62), Enum.Material.Cobblestone, stone)
	end

	for _, position in {Vector2.new(-68, 46), Vector2.new(66, 55), Vector2.new(51, 68), Vector2.new(-42, 66)} do
		local x, z = position.X, position.Y
		local height = rng:NextNumber(12, 19)
		part("PineTrunk", Vector3.new(1.5,height,1.5), CFrame.new(x,height/2,z), Enum.Material.Wood, wood)
		for layer = 1, 3 do
			local width = 15-layer*2.5
			part("PineCrown", Vector3.new(width,5,width*.9), CFrame.new(x,height-9+layer*3,z),
				Enum.Material.Grass, Color3.fromRGB(44 + layer*5, 60 + layer*6, 42 + layer*4), Enum.PartType.Ball)
		end
		part("MossRock", Vector3.new(16,5,13), CFrame.new(x,-1.5,z), Enum.Material.Rock, Color3.fromRGB(89,96,75), Enum.PartType.Ball)
	end

	local previous = base:FindFirstChild(model.Name)
	if previous then previous:Destroy() end
	model.Parent = base
	base.ArenaBorderGlow.Transparency = 1
	for _, object in base.ArenaTrim:GetChildren() do
		if object:IsA("BasePart") then object.Transparency = 1 end
	end
	for _, wall in base.ArenaBounds:GetChildren() do
		if wall:IsA("BasePart") then wall.Transparency = 1 end
	end
	local hologram = floor.OwnerHologram
	hologram.Portrait.BackgroundColor3 = wood
	local stroke = hologram.Portrait:FindFirstChildOfClass("UIStroke")
	if stroke then stroke.Color = Color3.fromRGB(205,165,110) end
	hologram.Owner.TextColor3 = Color3.fromRGB(253,232,200)
	return #model:GetChildren()
end

-- All bridges must face the local negative Z edge before changing any arena.
for index = 1, 8 do
	local base = map.Bases["Base_" .. index]
	local floor = base.ArenaFloor
	local bridge = map.HubCentral["HubBridge_" .. index]
	local approach = floor.CFrame:PointToObjectSpace(bridge.Position)
	assert(math.abs(approach.X) < 1 and approach.Z < -60, base.Name .. " has an unexpected approach")
	assert(floor.Size.X == 120 and floor.Size.Z == 120, base.Name .. " has unexpected dimensions")
	assert(floor.OwnerHologram.StudsOffsetWorldSpace == Vector3.new(0, 50, 0), base.Name .. " has an unexpected hologram offset")
end

local results = {}
for index = 2, 8 do
	local base = map.Bases["Base_" .. index]
	table.insert(results, base.Name .. ": " .. buildShrine(base) .. " peças")
	task.wait()
end
return table.concat(results, "\n")
