--!strict
-- Gatling.luau (Luffy — Gomu Gatling)
-- Módulo cliente de VFX 3D importado de "Animações de skills/Luffy/" (Blender: GATLING-ROBLOX.blend, 120 frames @ 30 fps).
--
-- ASSETS OFICIAIS PUBLICADOS E AUTORIZADOS NO UNIVERSE 10779473165 (2026-12-01, Open Cloud MCP):
--   - FistTemplate: `Fist.fbx` -> assetId `97249615665781` (MeshId `rbxassetid://72692898198628`, escala 0.01 = 1.275x0.634x0.912).
--   - ElasticArmTemplate: `ElasticArm.fbx` -> assetId `108394427193795` (MeshId `rbxassetid://70882345844829`, espessura 0.46*scale).
--   - SoundId: `GATLING-4s-ORIGINAL.wav` -> `rbxassetid://137190628816385` (4.0s).
--   - Orientação & leque: `BLENDER_FIST_ROTATION` mantém os nós dos dedos para frente/em pé após `PivotTo()`,
--     com faixas centrais socando reto pelo meio e laterais abrindo em arco curvo de Bézier na horizontal.
--
-- REGRAS DE SEGURANÇA (GDD DEC-006):
--   - Visual puramente client-side, sem colisão/toque/query e sem travar movimento ou rotação do avatar.
--   - Dano, alcance e cooldown continuam 100% autoritativos no servidor (AutoCastService).

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

export type GatlingOptions = {
	Scale: number?,
	LowQuality: boolean?,
	SoundId: string?,
	Color: Color3?,
	FistTemplate: Instance?,
	ArmTemplate: Instance?,
	TargetPosition: Vector3?,
	Duration: number?,
	SkipIntro: boolean?,
	LoopDuringDuration: boolean?,
	PlaySound: boolean?,
}

export type GatlingHandle = {
	Finished: boolean,
	Cancel: (self: GatlingHandle) -> (),
	RefreshTarget: (self: GatlingHandle, targetPosition: Vector3?, extendSec: number?) -> (),
}

local Gatling = {}
Gatling.SoundId = "rbxassetid://137190628816385"

local active: { [Instance]: GatlingHandle } = setmetatable({}, { __mode = "k" }) :: any
local DEFAULT_SKIN_COLOR = Color3.fromRGB(226, 154, 110)

-- Fallback procedural (Fist_NativeFallback) já aponta nós dos dedos em +X e polegar em -Y -> gira +90° em Y.
-- Já a malha importada do FBX (FistTemplate, meshId 72692898198628) veio com nós em -X e largura em Z:
-- girar -90° em Y alinha os nós para frente (-Z do aim) e -90° em X coloca os 4 nós em pé (igual ao render Blender).
local NATIVE_FIST_ROTATION = CFrame.Angles(0, math.pi / 2, 0)
local BLENDER_FIST_ROTATION = CFrame.Angles(0, -math.pi / 2, 0) * CFrame.Angles(-math.pi / 2, 0, 0)

local function makeArm(parent: Instance, color: Color3, template: Instance?): BasePart
	if template and template:IsA("BasePart") then
		local cloned = template:Clone()
		cloned.Name = "RubberArm"
		cloned.Color = color
		cloned.Material = Enum.Material.SmoothPlastic
		cloned.Anchored = true
		cloned.CanCollide = false
		cloned.CanTouch = false
		cloned.CanQuery = false
		cloned.CastShadow = false
		cloned.Parent = parent
		return cloned
	end
	local p = Instance.new("Part")
	p.Name = "RubberArm"
	p.Size = Vector3.one
	p.Color = color
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function makePart(parent: Instance, name: string, size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Shape = shape or Enum.PartType.Ball
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = parent
	return p
end

local function makeFist(parent: Instance, color: Color3, template: Instance?, scale: number): (Model | BasePart, { { BasePart | number } })
	local modelOrPart: Model | BasePart
	if template then
		assert(template:IsA("Model") or template:IsA("BasePart"), "FistTemplate precisa ser Model ou BasePart")
		local cloned = template:Clone()
		cloned.Parent = parent
		if cloned:IsA("Model") then
			cloned:ScaleTo(cloned:GetScale() * scale)
			modelOrPart = cloned
		elseif cloned:IsA("BasePart") then
			cloned.Size = cloned.Size * scale
			modelOrPart = cloned
		else
			error("FistTemplate inválido")
		end
	else
		local m = Instance.new("Model")
		m.Name = "Fist_NativeFallback"
		m.Parent = parent
		local palm = makePart(m, "Palm", Vector3.new(0.96, 0.78, 0.64) * scale, color)
		palm.CFrame = CFrame.new()
		m.PrimaryPart = palm
		for j = 0, 3 do
			local knuckle = makePart(m, "Knuckle" .. tostring(j), Vector3.new(0.5, 0.22, 0.44) * scale, color)
			knuckle.CFrame = CFrame.new(Vector3.new(0.36, -0.29 + j * 0.19, 0.08) * scale)
		end
		local thumb = makePart(m, "Thumb", Vector3.new(0.62, 0.29, 0.32) * scale, color)
		thumb.CFrame = CFrame.new(Vector3.new(0.04, -0.355, -0.09) * scale) * CFrame.Angles(0, 0, -0.42)
		modelOrPart = m
	end

	local pieces: { { any } } = {}
	local function prepare(inst: Instance)
		if inst:IsA("BasePart") then
			inst.Anchored = true
			inst.CanCollide = false
			inst.CanTouch = false
			inst.CanQuery = false
			inst.CastShadow = false
			inst.Color = color
			table.insert(pieces, { inst, inst.Transparency })
		end
	end

	prepare(modelOrPart)
	for _, desc in ipairs(modelOrPart:GetDescendants()) do
		prepare(desc)
	end

	return modelOrPart, pieces :: any
end

function Gatling.Play(character: Model, options: GatlingOptions?): GatlingHandle
	assert(RunService:IsClient(), "Execute Gatling.Play em um LocalScript")
	local opts: GatlingOptions = options or {}

	local rootInst = character:FindFirstChild("HumanoidRootPart")
	assert(rootInst and rootInst:IsA("BasePart"), "HumanoidRootPart ausente")
	local root: BasePart = rootInst
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if active[character] then
		active[character]:Cancel()
	end

	local scale = math.clamp(opts.Scale or 1, 0.25, 3)
	local count = if opts.LowQuality then 6 else 12
	local color = opts.Color or DEFAULT_SKIN_COLOR
	local loopDuringDuration = opts.LoopDuringDuration == true
	local introOffsetSec = if opts.SkipIntro then (13 / 30) else 0

	local folder = Instance.new("Folder")
	folder.Name = "Gatling_LocalVFX"
	folder.Parent = Workspace

	local lanes: { { hand: Model | BasePart, pieces: { { any } }, arm: BasePart, streak: Part, angle: number, phase: number } } = {}
	local rings: { { Part } } = {}

	local fistTemplate = opts.FistTemplate or script:FindFirstChild("FistTemplate")
	local armTemplate = opts.ArmTemplate or script:FindFirstChild("ElasticArmTemplate")
	local usingBlenderFist = fistTemplate ~= nil
	local usingBlenderArm = armTemplate ~= nil and armTemplate:IsA("BasePart")
	local fistRotOffset = if usingBlenderFist then BLENDER_FIST_ROTATION else NATIVE_FIST_ROTATION

	for i = 0, count - 1 do
		local angle = 2 * math.pi * i / count
		local hand, pieces = makeFist(folder, color, fistTemplate, scale)
		local arm = makeArm(folder, color, armTemplate)
		local streak = makePart(folder, "AirStreak", Vector3.one, Color3.fromRGB(219, 244, 255), Enum.PartType.Block)
		streak.Material = Enum.Material.Neon
		table.insert(lanes, {
			hand = hand,
			pieces = pieces :: any,
			arm = arm,
			streak = streak,
			angle = angle,
			phase = i % 9,
		})
	end

	-- Arcos abertos de compressão de ar (sem dependência de textura externa)
	for _ = 1, (if opts.LowQuality then 3 else 7) do
		local segments: { Part } = {}
		for _ = 1, 10 do
			local p = makePart(folder, "AirArc", Vector3.one, Color3.fromRGB(220, 244, 255), Enum.PartType.Block)
			p.Material = Enum.Material.Neon
			table.insert(segments, p)
		end
		table.insert(rings, segments)
	end

	local soundId = opts.SoundId or Gatling.SoundId
	local shouldPlaySound = if opts.PlaySound ~= nil then opts.PlaySound else true
	local sound: Sound? = nil
	if shouldPlaySound and soundId ~= "" then
		local s = Instance.new("Sound")
		s.Name = "Gatling_OriginalSFX"
		s.SoundId = soundId
		s.Volume = 0.65
		s.RollOffMinDistance = 8
		s.RollOffMaxDistance = 70
		s.Parent = root
		sound = s
	end

	local activeElapsed = 0
	local endTime = math.max(0.25, opts.Duration or 4)
	local currentTargetPos: Vector3? = opts.TargetPosition

	local handle: GatlingHandle = {
		Finished = false,
		Cancel = function() end,
		RefreshTarget = function() end,
	}
	local renderConn: RBXScriptConnection? = nil
	local diedConn: RBXScriptConnection? = nil

	function handle:Cancel()
		if self.Finished then
			return
		end
		self.Finished = true
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		if diedConn then
			diedConn:Disconnect()
			diedConn = nil
		end
		if sound then
			-- Se o som já está tocando e foi encerramento normal não forçado por morte, não corta se preferir;
			-- em Cancel() explícito (morte/respawn/fim de run), destrói imediatamente para limpeza total.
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

	function handle:RefreshTarget(targetPosition: Vector3?, extendSec: number?)
		if self.Finished then
			return
		end
		if targetPosition then
			currentTargetPos = targetPosition
		end
		if extendSec then
			endTime = math.max(endTime, activeElapsed + extendSec)
		end
	end

	if humanoid then
		diedConn = humanoid.Died:Connect(function()
			handle:Cancel()
		end)
	end

	active[character] = handle

	local function update(dt: number)
		activeElapsed += dt
		if
			activeElapsed >= endTime
			or not root.Parent
			or not character.Parent
			or not folder.Parent
			or (humanoid and humanoid.Health <= 0)
		then
			handle:Cancel()
			return
		end

		local timelineElapsed = activeElapsed + introOffsetSec
		-- Mesma cadência do Blender: 30 fps (intro frames 1..13, socos ativos a partir de frame 14)
		local frame = timelineElapsed * 30 + 1

		-- Orienta o disparo na direção do monstro mais próximo (Auto-Cast) sem girar/travar o avatar do jogador
		local anchorCF = root.CFrame
		if currentTargetPos then
			local flatTarget = Vector3.new(currentTargetPos.X, root.Position.Y, currentTargetPos.Z)
			local delta = flatTarget - root.Position
			if delta.Magnitude > 0.1 then
				anchorCF = CFrame.lookAt(root.Position, flatTarget)
			end
		end
		local base = anchorCF * CFrame.new(0, 0.65, -0.35)

		for _, lane in ipairs(lanes) do
			local first = 14 + lane.phase
			local cycle = math.floor((frame - first) / 10)
			local start = first + cycle * 10
			local p = (frame - start) / 10
			local visible = if loopDuringDuration
				then (cycle >= 0 and p < 0.8 and activeElapsed < (endTime - 0.04))
				else (cycle >= 0 and start < 104 and p < 0.8)

			local ext = 0.16
			if visible then
				if p < 0.3 then
					ext = 0.16 + (0.98 - 0.16) * math.sin(p / 0.3 * math.pi / 2)
				elseif p < 0.4 then
					ext = 1
				else
					ext = 1 - (p - 0.4) / 0.4 * 0.98
				end
			end

			local a = lane.angle
			local cosA = math.cos(a)
			local sinA = math.sin(a)
			local absCos = math.abs(cosA)
			local side = if cosA > 0.01 or (absCos <= 0.01 and sinA >= 0) then 1 else -1

			-- Faixas centrais (absCos pequeno) saem perto do peito/ombro interno e socam direto pelo meio;
			-- faixas laterais saem abertas dos ombros e fazem arco curvo para os cantos horizontais.
			local isCenterLane = absCos < 0.2
			local origin = base:PointToWorldSpace(
				Vector3.new(
					side * (if isCenterLane then 0.55 else (0.90 + 0.45 * absCos)),
					if isCenterLane then (sinA * 0.20) else (sinA * 0.42),
					0.15
				) * scale
			)
			local ctrl = base:PointToWorldSpace(
				Vector3.new(
					if isCenterLane then (side * 0.45) else (side * (1.10 + 2.90 * absCos)),
					if isCenterLane then (sinA * 0.35) else (sinA * 0.95),
					-2.25
				) * scale
			)
			local targetX = if isCenterLane
				then (side * 0.28)
				else (cosA * (0.65 + 0.35 * absCos) * 4.10)
			local targetY = if isCenterLane then (sinA * 0.45) else (sinA * 1.40)
			local target = base:PointToWorldSpace(
				Vector3.new(targetX, targetY, -6.85 + 1.0 * (cosA * cosA)) * scale
			)

			local oneMinus = 1 - ext
			local tip = origin * (oneMinus * oneMinus) + ctrl * (2 * oneMinus * ext) + target * (ext * ext)
			local tangent = (ctrl - origin) * (2 * oneMinus) + (target - ctrl) * (2 * ext)
			local dir = if tangent.Magnitude > 1e-4 then tangent else (target - origin)
			local aim = if dir.Magnitude > 1e-4 then CFrame.lookAt(tip, tip + dir.Unit) else CFrame.new(tip)

			if lane.hand:IsA("Model") then
				lane.hand:PivotTo(aim * fistRotOffset)
			else
				lane.hand.CFrame = aim * fistRotOffset
			end

			for _, entry in ipairs(lane.pieces) do
				local partInst = entry[1] :: BasePart
				local baseTransp = entry[2] :: number
				partInst.Transparency = if visible then baseTransp else 1
			end

			local length = (tip - origin).Magnitude
			local armThickness = if usingBlenderArm then (0.46 * scale) else (0.32 * scale)
			local armRoll = if usingBlenderArm then (a - math.rad(131)) else 0
			lane.arm.Size = Vector3.new(math.max(0.02, length), armThickness, armThickness)
			lane.arm.CFrame = if length > 1e-4
				then CFrame.lookAt((origin + tip) * 0.5, tip) * CFrame.Angles(0, 0, armRoll) * CFrame.Angles(0, math.pi / 2, 0)
				else CFrame.new(tip)
			lane.arm.Transparency = if visible then 0 else 1

			local offset = aim.RightVector * 0.38 * scale
			lane.streak.Size = Vector3.new(0.018 * scale, 0.018 * scale, math.max(0.02, length * 0.8))
			lane.streak.CFrame = if length > 1e-4
				then CFrame.lookAt((origin + tip) * 0.5 + offset, tip + offset)
				else CFrame.new(tip + offset)
			lane.streak.Transparency = if visible then 0.4 else 1
		end

		local ringsActive = if loopDuringDuration
			then (activeElapsed < (endTime - 0.05))
			else (frame >= 17 and frame < 112)

		for i, segments in ipairs(rings) do
			local t = (timelineElapsed * 0.95 + i / #rings) % 1
			local a = i * 2.4
			local center = base * CFrame.new(math.cos(a) * 2.5 * scale, math.sin(a) * 1.05 * scale, (-5.8 - t) * scale)
			local radius = (0.28 + t * 0.78) * scale
			for j, segPart in ipairs(segments) do
				local a0 = (j - 1) / 10 * math.pi * 1.65
				local a1 = j / 10 * math.pi * 1.65
				local v0 = center:PointToWorldSpace(Vector3.new(math.cos(a0) * radius, math.sin(a0) * radius, 0))
				local v1 = center:PointToWorldSpace(Vector3.new(math.cos(a1) * radius, math.sin(a1) * radius, 0))
				local segDelta = v1 - v0
				segPart.Size = Vector3.new(0.018 * scale, 0.018 * scale, math.max(0.02, segDelta.Magnitude))
				segPart.CFrame = if segDelta.Magnitude > 1e-4
					then CFrame.lookAt((v0 + v1) * 0.5, v1)
					else CFrame.new(v0)
				segPart.Transparency = if ringsActive then (0.25 + t * 0.75) else 1
			end
		end
	end

	update(0)
	if sound then
		sound:Play()
		Debris:AddItem(sound, 4.5)
	end
	renderConn = RunService.RenderStepped:Connect(update)
	return handle
end

return Gatling
