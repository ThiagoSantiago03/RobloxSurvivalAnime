--!strict
-- AutoCastService.luau
-- Disparo automático estilo Brotato das até 5 cartas equipadas mirando o inimigo mais próximo (sem travar avatar)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local StarterLoadoutProvider = require(Shared.Config.StarterLoadoutProvider)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Network.Remotes)

local BaseAllocationService = require(script.Parent.BaseAllocationService)
local EnemyAIService = require(script.Parent.EnemyAIService)
local RunLevelService = require(script.Parent.RunLevelService)

local AutoCastService = {}

local activeRunners: { [Player]: boolean } = {}
local slotCooldowns: { [number]: { [number]: number } } = {}
local tickAccumulator = 0

local function findNearestEnemy(playerPos: Vector3, enemyModels: { Model }, maxRange: number): (Model?, BasePart?, Humanoid?)
	local bestDist = maxRange
	local bestModel: Model? = nil
	local bestRoot: BasePart? = nil
	local bestHum: Humanoid? = nil

	for _, m in ipairs(enemyModels) do
		local root = m:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hum = m:FindFirstChildOfClass("Humanoid")
		if root and hum and hum.Health > 0 then
			local d = (root.Position - playerPos).Magnitude
			if d <= bestDist then
				bestDist = d
				bestModel = m
				bestRoot = root
				bestHum = hum
			end
		end
	end
	return bestModel, bestRoot, bestHum
end

function AutoCastService.SetPlayerActive(player: Player, active: boolean)
	if active then
		activeRunners[player] = true
		slotCooldowns[player.UserId] = {}
	else
		activeRunners[player] = nil
		slotCooldowns[player.UserId] = nil
	end
end

function AutoCastService.Init()
	RunService.Heartbeat:Connect(function(dt: number)
		tickAccumulator += dt
		if tickAccumulator < 0.08 then
			return
		end
		tickAccumulator = 0

		local now = os.clock()
		for player, isActive in pairs(activeRunners) do
			if not isActive or not player.Parent then
				activeRunners[player] = nil
				continue
			end

			local char = player.Character
			local pRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			local pHum = if char then char:FindFirstChildOfClass("Humanoid") else nil
			local baseInfo = BaseAllocationService.GetPlayerBase(player)
			local runData = RunLevelService.GetRunData(player)

			if not pRoot or not pHum or pHum.Health <= 0 or not baseInfo or not runData then
				continue
			end

			local enemies = EnemyAIService.GetActiveEnemyModels(baseInfo.baseIndex)
			if #enemies == 0 then
				continue
			end

			local equipped = StarterLoadoutProvider.GetPlayerEquippedSlots(player)
			local cds = slotCooldowns[player.UserId] or {}
			slotCooldowns[player.UserId] = cds

			local maxSlots = math.min(GameConstants.MAX_EQUIPPED_CARDS, #equipped)
			for slotIdx = 1, maxSlots do
				local card = equipped[slotIdx]
				local multCooldown = card.cooldownSec * StarterLoadoutProvider.GetRarityCooldownFactor(card.rarityTier) / math.max(0.25, runData.modifiers.AttackSpeedMult)
				local nextReady = cds[slotIdx] or 0

				if now >= nextReady then
					local effectiveRange = card.rangeStuds * runData.modifiers.RangeMult
					local targetModel, targetRoot, targetHum = findNearestEnemy(pRoot.Position, enemies, effectiveRange)

					if targetModel and targetRoot and targetHum then
						cds[slotIdx] = now + multCooldown

						local rawDmg = card.baseDamage * StarterLoadoutProvider.GetRarityDamageMultiplier(card.rarityTier) * runData.modifiers.DamageMult
						local isCrit = math.random() < runData.modifiers.CritChance
						local finalDmg = math.round(if isCrit then rawDmg * 1.75 else rawDmg)

						if card.attackStyle == "AoE" and card.aoeRadius then
							local rad = card.aoeRadius * runData.modifiers.RangeMult
							for _, other in ipairs(enemies) do
								local oRoot = other:FindFirstChild("HumanoidRootPart") :: BasePart?
								local oHum = other:FindFirstChildOfClass("Humanoid")
								if oRoot and oHum and oHum.Health > 0 and (oRoot.Position - targetRoot.Position).Magnitude <= rad then
									oHum:TakeDamage(finalDmg)
								end
							end
						else
							targetHum:TakeDamage(finalDmg)
						end

						Remotes.GetEvent("AutoCastVFX"):FireAllClients({
							origin = pRoot.Position,
							target = targetRoot.Position,
							style = card.attackStyle,
							color = card.vfxColor,
							skillName = card.skillName,
							aoeRadius = card.aoeRadius,
						})

						Remotes.GetEvent("DamageNumberVFX"):FireClient(player, {
							position = targetRoot.Position + Vector3.new(0, 2.2, 0),
							text = if isCrit then `💥 {finalDmg}!` else `{finalDmg}`,
							isCrit = isCrit,
							isReward = false,
						})
					end
				end
			end
		end
	end)
end

return AutoCastService
