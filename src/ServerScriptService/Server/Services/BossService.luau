--!strict
-- BossService.luau
-- Controla Boss Waves (a cada 10 ondas) com combos telegráficos e barragem radial

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WaveConfig = require(Shared.Config.WaveConfig)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Network.Remotes)

local EnemyAIService = require(script.Parent.EnemyAIService)

local BossService = {}

function BossService.SpawnWaveBoss(owner: Player, baseInfo: GameTypes.BaseSlotInfo, waveParams: WaveConfig.WaveParams, isStillActive: () -> boolean)
	local bossModel = EnemyAIService.SpawnEnemy(owner, baseInfo, waveParams, "Boss")
	if not bossModel then
		return
	end

	local root = bossModel:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = bossModel:FindFirstChildOfClass("Humanoid")
	if not root or not hum then
		return
	end

	task.spawn(function()
		while bossModel.Parent and hum.Health > 0 and isStillActive() do
			task.wait(4.5)
			if not bossModel.Parent or hum.Health <= 0 or not isStillActive() then
				break
			end

			local slamCenter = root.Position
			local slamRadius = 18
			Remotes.GetEvent("EnemyTelegraph"):FireClient(owner, {
				position = Vector3.new(slamCenter.X, baseInfo.arenaCenter.Y + 1.1, slamCenter.Z),
				radius = slamRadius,
				durationSec = 1.1,
				color = Color3.fromRGB(244, 63, 94),
			})

			task.wait(1.1)
			if not bossModel.Parent or hum.Health <= 0 or not isStillActive() then
				break
			end

			local char = owner.Character
			local pRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			local pHum = if char then char:FindFirstChildOfClass("Humanoid") else nil
			if pRoot and pHum and pHum.Health > 0 then
				local dist = Vector3.new(pRoot.Position.X - slamCenter.X, 0, pRoot.Position.Z - slamCenter.Z).Magnitude
				if dist <= slamRadius then
					pHum:TakeDamage(math.round(waveParams.enemyDamage * 2.5))
				end
			end

			local origin = root.Position
			for k = 1, 8 do
				local ang = (k - 1) * (math.pi * 2 / 8)
				local target = origin + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 20
				EnemyAIService.FireEnemyProjectile(owner, baseInfo, origin, target, math.round(waveParams.enemyDamage * 1.4), Color3.fromRGB(250, 204, 21))
			end
		end
	end)
end

return BossService
