--!strict
-- SunBreathing.luau (Tanjiro — Hinokami Kagura / Respiração do Sol 360°)
-- Módulo cliente de VFX 3D importado de "Animações de skills/Tanjiro/SOL-ROBLOX/" (150 frames @ 30 fps = 5.0s).
--
-- ASSETS OFICIAIS PUBLICADOS E AUTORIZADOS NO UNIVERSE 10779473165 (2026-12-01, Open Cloud MCP):
--   - SwordTemplate: `NICHIRIN-SWORD.fbx` -> assetId `94607344434813` (20 MeshParts coloridas estilo Blender + GripPivot em 0,0,0, ~4.7 studs).
--   - FlameTexture: `SUN-FLAME-RIBBON.png` -> `rbxassetid://116872523005487`.
--   - SoundId: `hinokami-kagura-made-with-Voicemod.mp3` -> `rbxassetid://115414779063492` (~2.26s).
--
-- REGRAS DE SEGURANÇA (GDD DEC-006):
--   - Visual puramente client-side, sem colisão/toque/query e sem travar movimento ou rotação do avatar.
--   - Dano, alcance e cooldown continuam 100% autoritativos no servidor (AutoCastService).

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Motion = require(script:WaitForChild("Motion"))

export type SunBreathingOptions = {
	Scale: number?,
	LowQuality: boolean?,
	SwordTemplate: Instance?,
	FlameTexture: string?,
	SoundId: string?,
	TargetPosition: Vector3?,
	PlaySound: boolean?,
}

export type SunBreathingHandle = {
	Finished: boolean,
	Cancel: (self: SunBreathingHandle) -> (),
}

local SunBreathing = {}
SunBreathing.FlameTexture = "rbxassetid://116872523005487"
SunBreathing.SoundId = "rbxassetid://115414779063492"

local active: { [Instance]: SunBreathingHandle } = setmetatable({}, { __mode = "k" }) :: any

local function vec(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

function SunBreathing.Play(character: Model, options: SunBreathingOptions?): SunBreathingHandle
	assert(RunService:IsClient(), "Use SunBreathing.Play em LocalScript")
	local opts: SunBreathingOptions = options or {}

	local rootInst = character:FindFirstChild("HumanoidRootPart")
	assert(rootInst and rootInst:IsA("BasePart"), "HumanoidRootPart ausente")
	local root: BasePart = rootInst

	local template = opts.SwordTemplate or script:FindFirstChild("SwordTemplate")
	assert(template and (template:IsA("Model") or template:IsA("BasePart")), "SwordTemplate ausente dentro de SunBreathing")

	local texture = opts.FlameTexture or SunBreathing.FlameTexture
	assert(type(texture) == "string" and texture ~= "", "FlameTexture inválida")

	local scale = math.clamp(opts.Scale or 1, 0.25, 3)
	if active[character] then
		active[character]:Cancel()
	end

	local folder = Instance.new("Folder")
	folder.Name = "SunBreathing_LocalVFX"

	local sword = template:Clone()
	sword.Name = "AnimatedNichirin"
	sword.Parent = folder
	if sword:IsA("Model") then
		sword:ScaleTo(sword:GetScale() * scale)
	elseif sword:IsA("BasePart") then
		sword.Size *= scale
	end

	local pieces: { { any } } = {}
	local function prepare(instance: Instance)
		if instance:IsA("BasePart") then
			instance.Anchored = true
			instance.CanCollide = false
			instance.CanTouch = false
			instance.CanQuery = false
			instance.CastShadow = false
			table.insert(pieces, { instance, instance.Transparency })
		end
	end
	prepare(sword)
	for _, instance in ipairs(sword:GetDescendants()) do
		prepare(instance)
	end

	local carrier = Instance.new("Part")
	carrier.Name = "FlameAttachments"
	carrier.Size = Vector3.one * 0.05
	carrier.Transparency = 1
	carrier.Anchored = true
	carrier.CanCollide = false
	carrier.CanTouch = false
	carrier.CanQuery = false
	carrier.CastShadow = false
	carrier.Parent = folder

	local a = Instance.new("Attachment")
	a.Name = "BladeInner"
	a.Position = Vector3.new(0, 1.1, 0) * scale
	a.Parent = carrier

	local b = Instance.new("Attachment")
	b.Name = "BladeTip"
	b.Position = Vector3.new(0.2, 3.53, 0) * scale
	b.Parent = carrier

	local trail = Instance.new("Trail")
	trail.Name = "SunfirePaintedTrail"
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Texture = texture
	trail.TextureMode = Enum.TextureMode.Stretch
	trail.FaceCamera = true
	trail.Lifetime = if opts.LowQuality then 0.65 else 0.95
	trail.MinLength = 0.025
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.75, 0.94),
		NumberSequenceKeypoint.new(1, 0.02),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.78, 0.1),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Enabled = false
	trail.Parent = carrier

	local glow: PointLight? = nil
	if not opts.LowQuality then
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 111, 24)
		l.Range = 12 * scale
		l.Brightness = 0
		l.Shadows = false
		l.Parent = carrier
		glow = l
	end

	local soundId = opts.SoundId or SunBreathing.SoundId
	local shouldPlaySound = if opts.PlaySound ~= nil then opts.PlaySound else true
	local sound: Sound? = nil
	if shouldPlaySound and soundId ~= "" then
		local s = Instance.new("Sound")
		s.Name = "SunBreathing_SFX"
		s.SoundId = soundId
		s.Volume = 0.65
		s.RollOffMinDistance = 8
		s.RollOffMaxDistance = 65
		s.Parent = root
		sound = s
	end

	-- Orienta o início do corte de 350° na direção do alvo mais próximo, acompanhando a posição do jogador sem travar sua rotação
	local initialHeading = root.CFrame.Rotation
	if opts.TargetPosition then
		local flatTarget = Vector3.new(opts.TargetPosition.X, root.Position.Y, opts.TargetPosition.Z)
		local delta = flatTarget - root.Position
		if delta.Magnitude > 0.1 then
			initialHeading = CFrame.lookAt(root.Position, flatTarget).Rotation
		end
	end

	local handle: SunBreathingHandle = {
		Finished = false,
		Cancel = function() end,
	}
	local connection: RBXScriptConnection? = nil
	local deathConnection: RBXScriptConnection? = nil

	function handle:Cancel()
		if self.Finished then
			return
		end
		self.Finished = true
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if deathConnection then
			deathConnection:Disconnect()
			deathConnection = nil
		end
		if sound then
			sound:Destroy()
			sound = nil
		end
		if folder.Parent then
			folder:Destroy()
		end
		if active[character] == self then
			active[character] = nil
		end
	end

	active[character] = handle
	local elapsed = 0
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	local function update(dt: number)
		elapsed += dt
		if
			elapsed >= 5
			or not root.Parent
			or not character.Parent
			or not folder.Parent
			or (humanoid and humanoid.Health <= 0)
		then
			handle:Cancel()
			return
		end

		local index = math.clamp(math.floor(elapsed * 30) + 1, 1, #Motion)
		local nextIndex = math.min(index + 1, #Motion)
		local alpha = (elapsed * 30) % 1
		local frame, nextFrame = Motion[index], Motion[nextIndex]

		local rawDir = vec(frame.direction):Lerp(vec(nextFrame.direction), alpha)
		local direction = if rawDir.Magnitude > 1e-4 then rawDir.Unit else Vector3.new(0, 0, -1)
		local rawNorm = vec(frame.normal):Lerp(vec(nextFrame.normal), alpha)
		local normal = if rawNorm.Magnitude > 1e-4 then rawNorm.Unit else Vector3.new(0, 1, 0)
		local rawRight = direction:Cross(normal)
		local right = if rawRight.Magnitude > 1e-4 then rawRight.Unit else Vector3.new(1, 0, 0)

		local grip = vec(frame.grip):Lerp(vec(nextFrame.grip), alpha) * scale
		local localPose = CFrame.fromMatrix(grip, right, direction, normal)
		local anchorCF = CFrame.new(root.Position) * initialHeading
		local pose = anchorCF * localPose

		if sword:IsA("Model") then
			sword:PivotTo(pose)
		elseif sword:IsA("BasePart") then
			sword.CFrame = pose
		end
		carrier.CFrame = pose

		local visibility = frame.visible + (nextFrame.visible - frame.visible) * alpha
		for _, entry in ipairs(pieces) do
			local inst = entry[1] :: BasePart
			local baseTransp = entry[2] :: number
			inst.Transparency = 1 - (1 - baseTransp) * visibility
		end

		-- Espada aparece antes; Trail emite apenas na passagem horizontal de 350° (0.73s..3.35s)
		trail.Enabled = elapsed >= 0.73 and elapsed < 3.35
		if glow then
			glow.Brightness = if trail.Enabled then 1.4 else 0
		end
	end

	folder.Parent = Workspace
	update(0)
	if sound then
		sound:Play()
		Debris:AddItem(sound, 3.0)
	end
	if humanoid then
		deathConnection = humanoid.Died:Connect(function()
			handle:Cancel()
		end)
	end
	connection = RunService.RenderStepped:Connect(update)
	return handle
end

return SunBreathing
