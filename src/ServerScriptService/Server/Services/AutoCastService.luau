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
local customTargetFolders: { [Player]: Folder } = {}
local customDamageMults: { [Player]: number } = {}
local slotCooldowns: { [number]: { [number]: number } } = {}
local tickAccumulator = 0

local function getFolderEnemies(folder: Folder): { Model }
	local result = {}
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("Model") then
			local hum = child:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				table.insert(result, child)
			end
		end
	end
	return result
end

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

-- Half-width of the pilot beam in studs, measured against enemy root positions.
local KAMEHAMEHA_HALF_WIDTH = 3

local function findSecondBeamTarget(origin: Vector3, firstRoot: BasePart, enemies: { Model }, maxRange: number): (BasePart?, Humanoid?)
	local firstOffset = firstRoot.Position - origin
	local firstDistance = firstOffset.Magnitude
	if firstDistance <= 0.001 then
		return nil, nil
	end
	local direction = firstOffset / firstDistance
	local closestDepth = maxRange
	local secondRoot: BasePart? = nil
	local secondHumanoid: Humanoid? = nil
	for _, enemy in ipairs(enemies) do
		local root = enemy:FindFirstChild("HumanoidRootPart")
		local humanoid = enemy:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and root ~= firstRoot and humanoid and humanoid.Health > 0 then
			local offset = root.Position - origin
			local depth = offset:Dot(direction)
			if depth > firstDistance and depth <= closestDepth
				and (offset - direction * depth).Magnitude <= KAMEHAMEHA_HALF_WIDTH then
				closestDepth = depth
				secondRoot = root
				secondHumanoid = humanoid
			end
		end
	end
	return secondRoot, secondHumanoid
end

function AutoCastService.SetPlayerTargetFolder(player: Player, folder: Folder?)
	customTargetFolders[player] = folder
end

function AutoCastService.SetPlayerActive(player: Player, active: boolean)
	if active then
		activeRunners[player] = true
		slotCooldowns[player.UserId] = {}
	else
		activeRunners[player] = nil
		customTargetFolders[player] = nil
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
			local customFolder = customTargetFolders[player]

			if not pRoot or not pHum or pHum.Health <= 0 or (not baseInfo and not customFolder) then
				continue
			end

			local enemies = if customFolder
				then getFolderEnemies(customFolder)
				elseif baseInfo then EnemyAIService.GetActiveEnemyModels(baseInfo.baseIndex)
				else {}
			if #enemies == 0 then
				continue
			end

			local mods = if runData then runData.modifiers else {
				DamageMult = 1.0,
				AttackSpeedMult = 1.0,
				RangeMult = 1.0,
				CritChance = 0.05,
			}

			local equipped = StarterLoadoutProvider.GetPlayerEquippedSlots(player)
			local cds = slotCooldowns[player.UserId] or {}
			slotCooldowns[player.UserId] = cds

			local maxSlots = math.min(GameConstants.MAX_EQUIPPED_CARDS, #equipped)
			for slotIdx = 1, maxSlots do
				local card = equipped[slotIdx]
				local multCooldown = card.cooldownSec * StarterLoadoutProvider.GetRarityCooldownFactor(card.rarityTier) / math.max(0.25, mods.AttackSpeedMult)
				local nextReady = cds[slotIdx] or 0

				if now >= nextReady then
					local effectiveRange = card.rangeStuds * mods.RangeMult
					local targetModel, targetRoot, targetHum = findNearestEnemy(pRoot.Position, enemies, effectiveRange)

					if targetModel and targetRoot and targetHum then
						cds[slotIdx] = now + multCooldown

						local rawDmg = card.baseDamage * StarterLoadoutProvider.GetRarityDamageMultiplier(card.rarityTier) * mods.DamageMult
						local isCrit = math.random() < mods.CritChance
						local finalDmg = math.round(if isCrit then rawDmg * 1.75 else rawDmg)

						local castOrigin = pRoot.Position
						local castEnd = targetRoot.Position
						local secondHitPosition: Vector3? = nil
						if card.cardId == "goku" then
							if runData and runData.kamehamehaPierceSlot == slotIdx then
								local secondRoot, secondHumanoid = findSecondBeamTarget(castOrigin, targetRoot, enemies, effectiveRange)
								local offset = castEnd - castOrigin
								if offset.Magnitude > 0.001 then
									local direction = offset.Unit
									if secondRoot and secondHumanoid then
										secondHitPosition = secondRoot.Position
										castEnd = castOrigin + direction * (secondHitPosition - castOrigin):Dot(direction)
										secondHumanoid:TakeDamage(finalDmg)
									else
										castEnd = castOrigin + direction * effectiveRange
									end
								end
							end
							targetHum:TakeDamage(finalDmg)
						elseif card.attackStyle == "AoE" and card.aoeRadius then
							local rad = card.aoeRadius * mods.RangeMult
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

						-- Notifica VFX no cliente (sem travar animação do avatar)
						Remotes.GetEvent("AutoCastVFX"):FireAllClients({
							origin = castOrigin,
							target = castEnd,
							style = card.attackStyle,
							color = card.vfxColor,
							skillName = card.skillName,
							aoeRadius = card.aoeRadius,
						})

						if secondHitPosition then
							Remotes.GetEvent("DamageNumberVFX"):FireClient(player, {
								position = secondHitPosition + Vector3.new(0, 2.2, 0),
								text = if isCrit then `💥 {finalDmg}!` else `{finalDmg}`,
								isCrit = isCrit,
								isReward = false,
							})
						end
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
