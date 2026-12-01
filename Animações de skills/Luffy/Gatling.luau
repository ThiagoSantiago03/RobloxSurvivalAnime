-- Visual local de 4 segundos. Dano e cooldown pertencem ao servidor do jogo.
local RunService = game:GetService("RunService")
local Gatling = {}
Gatling.SoundId = "" -- preencher com o ID do WAV enviado ao Roblox
local active = setmetatable({}, {__mode = "k"})
local skin = Color3.fromRGB(230, 164, 113)

local function part(parent, name, size, color, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color = name, size, color
	p.Shape = shape or Enum.PartType.Ball
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function makeFist(parent, color, template, scale)
	local m
	if template then
		assert(template:IsA("Model") or template:IsA("BasePart"), "FistTemplate precisa ser Model ou BasePart")
		m = template:Clone()
		m.Parent = parent
		if m:IsA("Model") then m:ScaleTo(m:GetScale() * scale) else m.Size = m.Size * scale end
	else
		m = Instance.new("Model")
		m.Name, m.Parent = "Fist_NativeFallback", parent
		local palm = part(m, "Palm", Vector3.new(.96,.78,.64)*scale, color)
		palm.CFrame = CFrame.new()
		m.PrimaryPart = palm
		for j = 0, 3 do
			local knuckle = part(m, "Knuckle"..j, Vector3.new(.5,.22,.44)*scale, color)
			knuckle.CFrame = CFrame.new(Vector3.new(.36,-.29+j*.19,.08)*scale)
		end
		local thumb = part(m, "Thumb", Vector3.new(.62,.29,.32)*scale, color)
		thumb.CFrame = CFrame.new(Vector3.new(.04,-.355,-.09)*scale)*CFrame.Angles(0,0,-.42)
	end
	local pieces = {}
	local function prepare(p)
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
			p.Color = color
			table.insert(pieces, {p, p.Transparency})
		end
	end
	prepare(m)
	for _, p in m:GetDescendants() do prepare(p) end
	return m, pieces
end

function Gatling.Play(character, options)
	assert(RunService:IsClient(), "Execute Gatling.Play em um LocalScript")
	options = options or {}
	local root = character:FindFirstChild("HumanoidRootPart")
	assert(root and root:IsA("BasePart"), "HumanoidRootPart ausente")
	if active[character] then active[character]:Cancel() end
	local scale = math.clamp(options.Scale or 1, .25, 3)
	local count = options.LowQuality and 6 or 12
	local color = options.Color or skin
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Gatling_LocalVFX", workspace
	local lanes, rings = {}, {}
	for i = 0, count-1 do
		local angle = 2*math.pi*i/count
		local hand, pieces = makeFist(folder, color, options.FistTemplate or script:FindFirstChild("FistTemplate"), scale)
		local arm = part(folder, "RubberArm", Vector3.one, color, Enum.PartType.Cylinder)
		local streak = part(folder, "AirStreak", Vector3.one, Color3.fromRGB(219,244,255), Enum.PartType.Block)
		streak.Material = Enum.Material.Neon
		table.insert(lanes, {hand=hand, pieces=pieces, arm=arm, streak=streak, angle=angle, phase=i%9})
	end
	-- Reused open compression arcs; no textures or published mesh IDs required.
	for i = 1, (options.LowQuality and 3 or 7) do
		local segments = {}
		for j=1,10 do
			local p=part(folder, "AirArc", Vector3.one, Color3.fromRGB(220,244,255), Enum.PartType.Block)
			p.Material=Enum.Material.Neon
			table.insert(segments,p)
		end
		table.insert(rings,segments)
	end
	local soundId = options.SoundId or Gatling.SoundId
	local sound
	if soundId ~= "" then
		sound=Instance.new("Sound")
		sound.Name, sound.SoundId = "Gatling_OriginalSFX", soundId
		sound.Volume, sound.RollOffMinDistance, sound.RollOffMaxDistance = .65, 8, 70
		sound.Parent=root
	end
	local handle = {Finished=false}
	local connection
	function handle:Cancel()
		if self.Finished then return end
		self.Finished=true
		if connection then connection:Disconnect() end
		if sound then sound:Destroy() end
		folder:Destroy()
		if active[character]==self then active[character]=nil end
	end
	active[character]=handle
	local elapsed=0
	local function update(dt)
		elapsed += dt
		if elapsed>=4 or not root.Parent or not character.Parent or not folder.Parent then handle:Cancel();return end
		-- Same phase schedule as the Blender preview: frame 14..112, 30 fps.
		local frame=elapsed*30+1
		local base=root.CFrame*CFrame.new(0,.65,-.35)
		for _,lane in lanes do
			local first=14+lane.phase
			local cycle=math.floor((frame-first)/10)
			local start=first+cycle*10
			local p=(frame-start)/10
			local visible=cycle>=0 and start<104 and p<.8
			local ext=.16
			if visible then
				if p<.3 then ext=.16+(.98-.16)*math.sin(p/.3*math.pi/2)
				elseif p<.4 then ext=1
				else ext=1-(p-.4)/.4*.98 end
			end
			local a=lane.angle
			local origin=base:PointToWorldSpace(Vector3.new(math.cos(a)>.0 and .32 or -.32,0,0)*scale)
			local target=base:PointToWorldSpace(Vector3.new(math.cos(a)*1.7,math.sin(a)*1.4,-6.7)*scale)
			local tip=origin+(target-origin)*ext
			local aim=CFrame.lookAt(tip,tip+(target-origin).Unit)
			-- Fist source has +X punch direction; rotate it onto the LookVector.
			lane.hand:PivotTo(aim*CFrame.Angles(0,math.pi/2,0))
			for _,entry in lane.pieces do entry[1].Transparency=visible and entry[2] or 1 end
			local length=(tip-origin).Magnitude
			lane.arm.Size=Vector3.new(math.max(.02,length),.32*scale,.32*scale)
			lane.arm.CFrame=CFrame.lookAt((origin+tip)/2,tip)*CFrame.Angles(0,math.pi/2,0)
			lane.arm.Transparency=visible and 0 or 1
			local offset=aim.RightVector*.38*scale
			lane.streak.Size=Vector3.new(.018*scale,.018*scale,math.max(.02,length*.8))
			lane.streak.CFrame=CFrame.lookAt((origin+tip)/2+offset,tip+offset)
			lane.streak.Transparency=visible and .4 or 1
		end
		for i,segments in rings do
			local t=(elapsed*.95+i/#rings)%1
			local a=i*2.4
			local center=base*CFrame.new(math.cos(a)*1.3*scale,math.sin(a)*scale,(-5.8-t)*scale)
			local radius=(.2+t*.65)*scale
			for j,p in segments do
				local a0=(j-1)/10*math.pi*1.65
				local a1=j/10*math.pi*1.65
				local v0=center:PointToWorldSpace(Vector3.new(math.cos(a0)*radius,math.sin(a0)*radius,0))
				local v1=center:PointToWorldSpace(Vector3.new(math.cos(a1)*radius,math.sin(a1)*radius,0))
				p.Size=Vector3.new(.018*scale,.018*scale,(v1-v0).Magnitude)
				p.CFrame=CFrame.lookAt((v0+v1)/2,v1)
				p.Transparency=(frame>=17 and frame<112) and (.25+t*.75) or 1
			end
		end
	end
	update(0)
	if sound then sound:Play() end
	connection=RunService.RenderStepped:Connect(update)
	return handle
end

return Gatling
