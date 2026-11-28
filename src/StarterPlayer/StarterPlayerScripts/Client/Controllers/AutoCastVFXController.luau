--!strict
-- AutoCastVFXController.luau
-- Renderiza VFX leves de habilidades Auto-Cast (sem animações travadas no avatar), telegraphs e números de dano

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local AutoCastVFXController = {}

local vfxFolder: Folder

local function ensureVfxFolder(): Folder
	if vfxFolder and vfxFolder.Parent then
		return vfxFolder
	end
	local existing = Workspace:FindFirstChild("ClientVFX")
	if existing and existing:IsA("Folder") then
		vfxFolder = existing
	else
		local f = Instance.new("Folder")
		f.Name = "ClientVFX"
		f.Parent = Workspace
		vfxFolder = f
	end
	return vfxFolder
end

local function spawnBeam(origin: Vector3, target: Vector3, color: Color3)
	local dist = (target - origin).Magnitude
	if dist < 0.5 then
		return
	end
	local beam = Instance.new("Part")
	beam.Name = "AutoCastBeam"
	beam.Anchored = true
	beam.CanCollide = false
	beam.CastShadow = false
	beam.Material = Enum.Material.Neon
	beam.Color = color
	beam.Size = Vector3.new(1.1, 1.1, dist)
	beam.CFrame = CFrame.lookAt((origin + target) * 0.5, target)
	beam.Parent = ensureVfxFolder()

	local tween = TweenService:Create(beam, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
		Size = Vector3.new(0.2, 0.2, dist),
	})
	tween:Play()
	Debris:AddItem(beam, 0.25)
end

local function spawnRing(pos: Vector3, radius: number, color: Color3, duration: number)
	local ring = Instance.new("Part")
	ring.Name = "VFXRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CastShadow = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.45
	ring.Size = Vector3.new(0.25, radius * 2, radius * 2)
	ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	ring.Parent = ensureVfxFolder()

	local tween = TweenService:Create(ring, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Transparency = 1,
	})
	tween:Play()
	Debris:AddItem(ring, duration + 0.05)
end

local function spawnFloatingText(pos: Vector3, text: string, isCrit: boolean, isReward: boolean)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = pos
	anchor.Parent = ensureVfxFolder()

	local bg = Instance.new("BillboardGui")
	bg.Size = UDim2.fromOffset(140, 36)
	bg.AlwaysOnTop = true
	bg.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.TextStrokeTransparency = 0.2
	label.TextColor3 = if isReward then Color3.fromRGB(250, 204, 21) elseif isCrit then Color3.fromRGB(244, 63, 94) else Color3.fromRGB(248, 250, 252)
	label.Parent = bg

	local tween = TweenService:Create(anchor, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = pos + Vector3.new(0, 3.2, 0),
	})
	tween:Play()
	Debris:AddItem(anchor, 0.7)
end

function AutoCastVFXController.Init()
	Remotes.GetEvent("AutoCastVFX").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		local color = payload.color or Color3.fromRGB(56, 189, 248)
		if payload.style == "Ranged" then
			spawnBeam(payload.origin, payload.target, color)
			spawnRing(payload.target, 3.5, color, 0.25)
		elseif payload.style == "AoE" then
			spawnRing(payload.target, payload.aoeRadius or 10, color, 0.35)
		else
			spawnRing(payload.target, 4.5, color, 0.22)
		end
	end)

	Remotes.GetEvent("EnemyTelegraph").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		spawnRing(payload.position, payload.radius or 14, payload.color or Color3.fromRGB(244, 63, 94), payload.durationSec or 1.0)
	end)

	Remotes.GetEvent("DamageNumberVFX").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then
			return
		end
		spawnFloatingText(payload.position, payload.text or "", payload.isCrit == true, payload.isReward == true)
	end)
end

return AutoCastVFXController
