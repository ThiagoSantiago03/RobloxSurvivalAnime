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

-- Weak run keys discard pilot state when a run ends.
local roomMarks = setmetatable({}, { __mode = "k" }) :: any
local kokusenCounts = setmetatable({}, { __mode = "k" }) :: any

local function dealDirectDamage(data: RunLevelService.PlayerRunData?, enemy: Model, humanoid: Humanoid, damage: number, now: number, allowMark: boolean): (number, boolean)
	local marks = if data then roomMarks[data] else nil
	local used = allowMark and data ~= nil and ((data.markedEnemy == enemy and (data.markUntil or 0) > now) or (marks ~= nil and (marks[enemy] or 0) > now))
	if used and data then
		if marks then marks[enemy] = nil end
		if data.markedEnemy == enemy then
		data.markedEnemy = nil
			data.markUntil = nil
		end
		damage = math.round(damage * 1.25)
	end
	humanoid:TakeDamage(damage)
	return damage, used
end

type Burn = { expires: number, nextPulse: number, damage: number }
type Chill = { expires: number, frozenUntil: number, speed: number }
type Effects = { lastHealth: number?, hurt: boolean?, healthConnection: RBXScriptConnection?, watched: Humanoid?, burns: { [Humanoid]: Burn }, chills: { [Humanoid]: Chill } }
local effectsByPlayer: { [Player]: Effects } = {}

local function clearEffects(player: Player)
	local effects = effectsByPlayer[player]
	if effects then
		if effects.healthConnection then effects.healthConnection:Disconnect() end
		for hum, chill in effects.chills do
			if hum.Parent then hum.WalkSpeed = chill.speed end
		end
	end
	effectsByPlayer[player] = nil
end

local function refreshEffects(effects: Effects, now: number)
	for hum, burn in effects.burns do
		if not hum.Parent or hum.Health <= 0 then
			effects.burns[hum] = nil
		else
			while burn.nextPulse <= math.min(now, burn.expires) and hum.Health > 0 do
				hum:TakeDamage(burn.damage)
				burn.nextPulse += 0.5
			end
			if now >= burn.expires then effects.burns[hum] = nil end
		end
	end
	for hum, chill in effects.chills do
		if not hum.Parent or now >= chill.expires or hum.Health <= 0 then
			if hum.Parent then hum.WalkSpeed = chill.speed end
			effects.chills[hum] = nil
		else
			hum.WalkSpeed = if now < chill.frozenUntil then 0 else chill.speed * 0.6
		end
	end
end

local function ignite(effects: Effects, hum: Humanoid, damage: number, now: number)
	local old = effects.burns[hum]
	effects.burns[hum] = {
		expires = now + 1.5,
		nextPulse = if old then old.nextPulse else now + 0.5,
		damage = if old then math.max(old.damage, damage) else damage,
	}
end

local function denseCenter(enemies: { Model }, origin: Vector3, fallback: Vector3, range: number, radius: number): Vector3
	local positions = {}
	for _, enemy in enemies do
		local root = enemy:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then table.insert(positions, root.Position) end
	end
	local best, count, nearest = fallback, 0, math.huge
	for _, position in positions do
		local distance = (position - origin).Magnitude
		if distance <= range then
			local total = 0
			for _, other in positions do
				if (other - position).Magnitude <= radius then total += 1 end
			end
			if total > count or (total == count and distance < nearest) then
				best, count, nearest = position, total, distance
			end
		end
	end
	return best
end

local function zoneCue(center: Vector3, radius: number, duration: number, color: Color3, floor: BasePart?)
	local cue = Instance.new("Part")
	cue.Name = "SkillZoneCue"
	cue.Shape = Enum.PartType.Cylinder
	cue.Size = Vector3.new(0.08, radius * 2, radius * 2)
	local y = if floor then floor.Position.Y + floor.Size.Y/2 + 0.12 else center.Y - 2
	cue.CFrame = CFrame.new(center.X, y, center.Z) * CFrame.Angles(0, 0, math.pi/2)
	cue.Color = color
	cue.Material = Enum.Material.Neon
	cue.Transparency = 0.78
	cue.Anchored = true
	cue.CastShadow = false
	cue.CanCollide = false
	cue.CanTouch = false
	cue.CanQuery = false
	cue.Parent = workspace
	game:GetService("Debris"):AddItem(cue, duration)
end

local function inArc(offset: Vector3, facing: Vector3, range: number, cosine: number): boolean
	return offset.Magnitude <= range and (offset.Magnitude < 0.01 or offset.Unit:Dot(facing) >= cosine)
end

local function updateMinato(player: Player, data: RunLevelService.PlayerRunData, position: Vector3, equipped: boolean, hasUpgrade: boolean, now: number)
	if data.minatoBoostUntil and (now >= data.minatoBoostUntil or not equipped) then
		data.minatoBoostUntil = nil
		RunLevelService.ApplyCharacterStats(player)
	end
	local previous = data.minatoPreviousPosition
	data.minatoPreviousPosition = if equipped then position else nil
	local distance = if previous then ((position - previous) * Vector3.new(1, 0, 1)).Magnitude else 0
	if not equipped or distance < 0.1 or distance > 8 then
		data.minatoMovingSince = nil
		return
	end
	local movingSince = data.minatoMovingSince or now
	data.minatoMovingSince = movingSince
	if now - movingSince >= 2 and now >= (data.minatoReadyAt or 0) then
		data.minatoBoostUntil = now + (if hasUpgrade then 3 else 2)
		data.minatoReadyAt = now + 7
		data.minatoMovingSince = nil
		RunLevelService.ApplyCharacterStats(player)
	end
end

function AutoCastService.SetPlayerTargetFolder(player: Player, folder: Folder?)
	customTargetFolders[player] = folder
end

function AutoCastService.SetPlayerActive(player: Player, active: boolean)
	clearEffects(player)
	if active then
		effectsByPlayer[player] = { burns = {}, chills = {} }
		activeRunners[player] = true
		slotCooldowns[player.UserId] = {}
	else
		activeRunners[player] = nil
		local data = RunLevelService.GetRunData(player)
		if data then
			data.trunksGuardUntil = nil
			data.yutaShieldUntil = nil
			data.yutaShield = nil
			data.yutaBroke = nil
			data.markedEnemy = nil
			data.markUntil = nil
			data.calmUntil = nil
			data.minatoBoostUntil = nil
			data.minatoMovingSince = nil
			data.minatoPreviousPosition = nil
			RunLevelService.ApplyCharacterStats(player)
		end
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
				clearEffects(player)
				activeRunners[player] = nil
				continue
			end

			local effects = effectsByPlayer[player]
			if not effects then continue end
			refreshEffects(effects, now)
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

			local mods = if runData then runData.modifiers else {
				DamageMult = 1.0,
				AttackSpeedMult = 1.0,
				RangeMult = 1.0,
				CritChance = 0.05,
			}

			if effects.watched ~= pHum then
				if effects.healthConnection then effects.healthConnection:Disconnect() end
				effects.watched = pHum
				effects.lastHealth = pHum.Health
				effects.healthConnection = pHum.HealthChanged:Connect(function(health)
					if effects.lastHealth and health < effects.lastHealth then effects.hurt = true end
					effects.lastHealth = health
				end)
			end
			local wasHurt = effects.hurt
			effects.hurt = false
			local function currentEnemies()
				return if customFolder then getFolderEnemies(customFolder)
					elseif baseInfo then EnemyAIService.GetActiveEnemyModels(baseInfo.baseIndex) else {}
			end
			local equipped = StarterLoadoutProvider.GetPlayerEquippedSlots(player)
			local cds = slotCooldowns[player.UserId] or {}
			slotCooldowns[player.UserId] = cds

			local maxSlots = math.min(GameConstants.MAX_EQUIPPED_CARDS, #equipped)
			if runData then
				local minatoSlot: number? = nil
				for i = 1, maxSlots do
					if equipped[i].cardId == "minato" then
						minatoSlot = i
						break
					end
				end
				updateMinato(player, runData, pRoot.Position, minatoSlot ~= nil, minatoSlot ~= nil and runData.skillUpgradeSlots.minato_boost_duration == minatoSlot, now)
			end
			for slotIdx = 1, maxSlots do
				local card = equipped[slotIdx]
				local multCooldown = card.cooldownSec * StarterLoadoutProvider.GetRarityCooldownFactor(card.rarityTier) / math.max(0.25, mods.AttackSpeedMult)
				local nextReady = cds[slotIdx] or 0

				if card.cardId == "gohan" and not wasHurt then continue end
				if card.cardId == "minato" and runData then
					continue
				end
				if card.cardId == "yuta" and runData then
					if runData.yutaBroke then
						runData.yutaBroke = nil
						local target, root, hum = findNearestEnemy(pRoot.Position, enemies, 16)
						if target and root and hum then
							dealDirectDamage(runData, target, hum, math.round(card.baseDamage * StarterLoadoutProvider.GetRarityDamageMultiplier(card.rarityTier) * mods.DamageMult), now, true)
							Remotes.GetEvent("AutoCastVFX"):FireAllClients({origin = pRoot.Position, target = root.Position, style = "Ranged", color = card.vfxColor, skillName = card.skillName})
						end
					end
					if #enemies > 0 and now >= nextReady and now >= (runData.yutaShieldUntil or 0) then
						runData.yutaShield = 18
						runData.yutaShieldUntil = now + 1.5
						cds[slotIdx] = now + math.max(5, multCooldown)
					end
					continue
				end
				if card.cardId == "nezuko" and runData then
					if now >= nextReady and pHum.Health <= pHum.MaxHealth * 0.35 then
						pHum.Health += (pHum.MaxHealth - pHum.Health) * 0.25
						cds[slotIdx] = now + 12
						for _, enemy in enemies do
							local root = enemy:FindFirstChild("HumanoidRootPart")
							local hum = enemy:FindFirstChildOfClass("Humanoid")
							if root and root:IsA("BasePart") and hum and hum.Health > 0 and (root.Position-pRoot.Position).Magnitude <= 9 then
								hum:TakeDamage(card.baseDamage)
								if enemy:GetAttribute("EnemyStyle") ~= "Boss" then
									hum:MoveTo(root.Position)
									local offset = (root.Position-pRoot.Position) * Vector3.new(1,0,1)
									if offset.Magnitude > 0.01 then root:ApplyImpulse(offset.Unit * root.AssemblyMass * 15) end
								end
							end
						end
						Remotes.GetEvent("AutoCastVFX"):FireAllClients({origin = pRoot.Position, target = pRoot.Position, style = "AoE", aoeRadius = 9, color = card.vfxColor, skillName = card.skillName})
					end
					continue
				end
				if now >= nextReady then
					if card.cardId == "giyu" and runData then
						if #enemies > 0 and now >= (runData.calmUntil or 0) then
							runData.calmUntil = now + (if runData.skillUpgradeSlots.giyu_calm_duration == slotIdx then 1 else 0.65)
							cds[slotIdx] = now + math.max(2, multCooldown)
							Remotes.GetEvent("AutoCastVFX"):FireAllClients({
								origin = pRoot.Position, target = pRoot.Position, style = "AoE",
								color = card.vfxColor, skillName = card.skillName, aoeRadius = 7,
							})
						end
						continue
					end
					local effectiveRange = card.rangeStuds * mods.RangeMult
					if card.cardId == "gohan" then effectiveRange = math.min(effectiveRange, 16) end
					local targetModel, targetRoot, targetHum = findNearestEnemy(pRoot.Position, enemies, effectiveRange)

					if targetModel and targetRoot and targetHum then
						cds[slotIdx] = now + multCooldown

						local rawDmg = card.baseDamage * StarterLoadoutProvider.GetRarityDamageMultiplier(card.rarityTier) * mods.DamageMult
						local isCrit = math.random() < mods.CritChance
						local finalDmg = math.round(if isCrit then rawDmg * 1.75 else rawDmg)

						local castOrigin = pRoot.Position
						local castEnd = targetRoot.Position
						local secondHitPosition: Vector3? = nil
						local secondDamage = finalDmg
						local mainDamage = finalDmg
						local hitLabel: string? = nil
						local consumedMark = false
						local function applyPilotDamage(data: RunLevelService.PlayerRunData?, enemy: Model, hum: Humanoid, amount: number, time: number): number
							local result, used = dealDirectDamage(data, enemy, hum, amount, time, not consumedMark)
							consumedMark = consumedMark or used
							return result
						end
						if card.cardId == "kakashi" and runData then
							runData.markedEnemy = targetModel
							runData.markUntil = now + (if runData.skillUpgradeSlots.kakashi_mark_duration == slotIdx then 5 else 3)
							Remotes.GetEvent("AutoCastVFX"):FireAllClients({
								origin = castOrigin, target = castEnd, style = card.attackStyle,
								color = card.vfxColor, skillName = card.skillName,
							})
							continue
						end
						if card.cardId == "nobara" then
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, finalDmg, now)
							if consumedMark then
								for _, enemy in enemies do
									local root = enemy:FindFirstChild("HumanoidRootPart")
									local hum = enemy:FindFirstChildOfClass("Humanoid")
									if enemy ~= targetModel and root and root:IsA("BasePart") and hum and hum.Health > 0 and (root.Position-castEnd).Magnitude <= 8 then
										hum:TakeDamage(math.round(finalDmg * 0.5))
									end
								end
							end
						elseif card.cardId == "sukuna" or card.cardId == "zenitsu" then
							local isZone = card.cardId == "sukuna"
							local delta = castEnd - castOrigin
							local facing = if delta.Magnitude > 0.01 then delta.Unit else pRoot.CFrame.LookVector
							local radius = (card.aoeRadius or 12) * mods.RangeMult
							for pulse = 1, 3 do
								task.delay((pulse-1) * (if isZone then 0.4 else 0.10), function()
									if effectsByPlayer[player] ~= effects or not pRoot.Parent or pHum.Health <= 0 then return end
									local center = if isZone then pRoot.Position else castOrigin
									for _, enemy in currentEnemies() do
										local root = enemy:FindFirstChild("HumanoidRootPart")
										local hum = enemy:FindFirstChildOfClass("Humanoid")
										if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then continue end
										local offset = root.Position - center
										local depth = offset:Dot(facing)
										local hits = if isZone then offset.Magnitude <= radius else depth >= 0 and depth <= effectiveRange and (offset-facing*depth).Magnitude <= 2.5
										if hits then
											local portion = math.floor(finalDmg/3)
											applyPilotDamage(runData, enemy, hum, if pulse == 1 then finalDmg-2*portion else portion, os.clock())
										end
									end
									Remotes.GetEvent("AutoCastVFX"):FireAllClients({origin = center, target = if isZone then center else center + facing * effectiveRange, style = if isZone then "AoE" else "Ranged", aoeRadius = radius, color = card.vfxColor, skillName = card.skillName})
								end)
							end
							continue
						elseif card.cardId == "law" and runData then
							local candidates = {}
							local radius = (card.aoeRadius or 15) * mods.RangeMult
							for _, enemy in enemies do
								local root = enemy:FindFirstChild("HumanoidRootPart")
								if root and root:IsA("BasePart") then
									local distance = (root.Position - castEnd).Magnitude
									if distance <= radius then table.insert(candidates, {enemy = enemy, distance = distance}) end
								end
							end
							table.sort(candidates, function(left, right) return left.distance < right.distance end)
							local marks = roomMarks[runData] or setmetatable({}, { __mode = "k" })
							roomMarks[runData] = marks
							for i = 1, math.min(3, #candidates) do marks[candidates[i].enemy] = now + 3 end
							Remotes.GetEvent("AutoCastVFX"):FireAllClients({origin = castOrigin, target = castEnd, style = "AoE", color = card.vfxColor, skillName = card.skillName, aoeRadius = radius})
							continue
						elseif card.cardId == "ace" or card.cardId == "shanks" then
							local delta = castEnd - castOrigin
							local facing = if delta.Magnitude > 0.01 then delta.Unit else pRoot.CFrame.LookVector
							local function inCorridor(position: Vector3): boolean
								local offset = position - castOrigin
								local depth = offset:Dot(facing)
								return depth >= 0 and depth <= effectiveRange and (offset - facing * depth).Magnitude <= 3
							end
							castEnd = castOrigin + facing * effectiveRange
							for _, enemy in enemies do
								local root = enemy:FindFirstChild("HumanoidRootPart")
								local hum = enemy:FindFirstChildOfClass("Humanoid")
								if root and root:IsA("BasePart") and hum and hum.Health > 0 and inCorridor(root.Position) then
									local chill = effects.chills[hum]
									local boosted = card.cardId == "shanks" and chill and chill.expires > now
									local damage = applyPilotDamage(runData, enemy, hum, if boosted then math.round(finalDmg * 1.3) else finalDmg, now)
									if enemy == targetModel then mainDamage = damage end
								end
							end
							if card.cardId == "ace" then
								task.spawn(function()
									repeat
										if effectsByPlayer[player] ~= effects or pHum.Health <= 0 then return end
										for _, enemy in currentEnemies() do
											local root = enemy:FindFirstChild("HumanoidRootPart")
											local hum = enemy:FindFirstChildOfClass("Humanoid")
											if root and root:IsA("BasePart") and hum and hum.Health > 0 and inCorridor(root.Position) then
												ignite(effects, hum, math.max(1, math.round(finalDmg * 0.15)), os.clock())
											end
										end
										task.wait(0.15)
									until os.clock() >= now + 1
								end)
							end
						elseif card.cardId == "yuji" and runData then
							local counts = kokusenCounts[runData] or {}
							kokusenCounts[runData] = counts
							local count = (counts[slotIdx] or 0) + 1
							counts[slotIdx] = count % 3
							hitLabel = "Kokusen " .. count .. "/3"
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, if count == 3 then math.round(finalDmg * 1.5) else finalDmg, now)
							if count == 3 then
								for _, enemy in enemies do
									local root = enemy:FindFirstChild("HumanoidRootPart")
									local hum = enemy:FindFirstChildOfClass("Humanoid")
									if enemy ~= targetModel and root and root:IsA("BasePart") and hum and hum.Health > 0 and (root.Position-castEnd).Magnitude <= (card.aoeRadius or 7) * mods.RangeMult then
										hum:TakeDamage(math.round(finalDmg * 0.5))
									end
								end
							end
						elseif card.cardId == "megumi" then
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, finalDmg, now)
							local visited = { [targetModel] = true }
							local previous = castEnd
							for jump = 1, 2 do
								local bestDistance = 14 * mods.RangeMult
								local nextEnemy: Model? = nil
								local nextHum: Humanoid? = nil
								local endpoint = previous
								for _, enemy in enemies do
									local root = enemy:FindFirstChild("HumanoidRootPart")
									local hum = enemy:FindFirstChildOfClass("Humanoid")
									if not visited[enemy] and root and root:IsA("BasePart") and hum and hum.Health > 0 then
										local distance = (root.Position - previous).Magnitude
										if distance <= bestDistance then
											bestDistance, nextEnemy, nextHum, endpoint = distance, enemy, hum, root.Position
										end
									end
								end
								if not nextEnemy or not nextHum then break end
								visited[nextEnemy] = true
								applyPilotDamage(runData, nextEnemy, nextHum, math.round(finalDmg * 0.7^jump), now)
								Remotes.GetEvent("AutoCastVFX"):FireAllClients({origin = previous, target = endpoint, style = "Ranged", color = card.vfxColor, skillName = card.skillName})
								previous = endpoint
							end
						elseif card.cardId == "sasuke" then
							local damage = if targetHum.Health <= targetHum.MaxHealth * 0.30 then math.round(finalDmg * 1.5) else finalDmg
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, damage, now)
						elseif card.cardId == "itachi" then
							local radius = (card.aoeRadius or 10) * mods.RangeMult
							zoneCue(castEnd, radius, 2, card.vfxColor, if baseInfo then baseInfo.arenaFloor else nil)
							task.spawn(function()
								local endsAt = now + 2
								repeat
									if effectsByPlayer[player] ~= effects or not pRoot.Parent or pHum.Health <= 0 then return end
									local timeNow = os.clock()
									for _, enemy in currentEnemies() do
										local root = enemy:FindFirstChild("HumanoidRootPart")
										local hum = enemy:FindFirstChildOfClass("Humanoid")
										if root and root:IsA("BasePart") and hum and hum.Health > 0 and (root.Position - castEnd).Magnitude <= radius then
											ignite(effects, hum, math.max(1, math.round(finalDmg / 4)), timeNow)
										end
									end
									task.wait(0.15)
								until os.clock() >= endsAt
							end)
							continue
						elseif card.cardId == "frieza" or card.cardId == "vegeta" or card.cardId == "madara" then
							local isBeam = card.cardId == "vegeta"
							local delta = castEnd - castOrigin
							local facing = if delta.Magnitude > 0.01 then delta.Unit else pRoot.CFrame.LookVector
							local radius = (card.aoeRadius or 12) * mods.RangeMult
							local delayTime = if isBeam then 0.55 elseif card.cardId == "madara" then 1 else 0.8
							if card.cardId == "madara" then
								castEnd = denseCenter(enemies, castOrigin, castEnd, effectiveRange, radius)
								zoneCue(castEnd, radius, delayTime, card.vfxColor, if baseInfo then baseInfo.arenaFloor else nil)
							end
							-- Temporary cast cue; the avatar remains free to move.
							Remotes.GetEvent("AutoCastVFX"):FireAllClients({
								origin = castOrigin, target = if isBeam then castOrigin else castEnd,
								style = "AoE", aoeRadius = if isBeam then 2 else radius, color = card.vfxColor, skillName = card.skillName,
							})
							task.delay(delayTime, function()
								if effectsByPlayer[player] ~= effects or not pRoot.Parent or pHum.Health <= 0 then return end
								local hits = {}
								for _, enemy in currentEnemies() do
									local root = enemy:FindFirstChild("HumanoidRootPart")
									local hum = enemy:FindFirstChildOfClass("Humanoid")
									if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then continue end
									local offset = root.Position - castOrigin
									local depth = offset:Dot(facing)
									local inside = if isBeam then depth >= 0 and depth <= effectiveRange and (offset - facing * depth).Magnitude <= 2
										else (root.Position - castEnd).Magnitude <= radius
									if inside then table.insert(hits, {enemy = enemy, hum = hum, depth = depth}) end
								end
								if isBeam then table.sort(hits, function(left, right) return left.depth < right.depth end) end
								for i, hit in hits do
									local damage = if isBeam and i > 1 then math.round(finalDmg * 0.6) else finalDmg
									applyPilotDamage(runData, hit.enemy, hit.hum, damage, os.clock())
								end
								Remotes.GetEvent("AutoCastVFX"):FireAllClients({
									origin = castOrigin, target = if isBeam then castOrigin + facing * effectiveRange else castEnd,
									style = card.attackStyle, aoeRadius = radius, color = card.vfxColor, skillName = card.skillName,
								})
							end)
							continue
						elseif card.cardId == "trunks" then
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, finalDmg, now)
							if runData then runData.trunksGuardUntil = now + 0.75 end
						elseif card.cardId == "naruto" or card.cardId == "gohan" then
							local center = if card.cardId == "gohan" then castOrigin else castEnd
							local radius = if card.cardId == "gohan" then effectiveRange else (card.aoeRadius or 8) * mods.RangeMult
							for _, enemy in enemies do
								local root = enemy:FindFirstChild("HumanoidRootPart")
								local hum = enemy:FindFirstChildOfClass("Humanoid")
								if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 or (root.Position-center).Magnitude > radius then continue end
								local damage = applyPilotDamage(runData, enemy, hum, finalDmg, now)
								if enemy == targetModel then mainDamage = damage end
								local away = (root.Position - castOrigin) * Vector3.new(1,0,1)
								if away.Magnitude > 0.01 and enemy:GetAttribute("EnemyStyle") ~= "Boss" then
									local destination = root.Position + away.Unit * 5
									if baseInfo and not customFolder then
										local floor = baseInfo.arenaFloor
										local pos = floor.CFrame:PointToObjectSpace(destination)
										destination = floor.CFrame:PointToWorldSpace(Vector3.new(math.clamp(pos.X, -floor.Size.X/2+2, floor.Size.X/2-2),pos.Y,math.clamp(pos.Z,-floor.Size.Z/2+2,floor.Size.Z/2-2)))
									end
									enemy:PivotTo(enemy:GetPivot() + destination - root.Position)
								end
							end
						elseif card.cardId == "luffy" or card.cardId == "sanji" then
							local direction = castEnd - castOrigin
							local facing = if direction.Magnitude > 0.01 then direction.Unit else pRoot.CFrame.LookVector
							local portion = math.floor(finalDmg / 3)
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, finalDmg - 2 * portion, now)
							for punch = 1, 2 do
								task.delay(punch * 0.12, function()
									if effectsByPlayer[player] ~= effects or not pRoot.Parent or pHum.Health <= 0 then return end
									if targetRoot.Parent == targetModel and targetHum.Health > 0
										and inArc(targetRoot.Position - pRoot.Position, facing, effectiveRange, 0.65) then
										targetHum:TakeDamage(portion)
										if card.cardId == "sanji" and punch == 2 and targetHum.Health > 0 then
											ignite(effects, targetHum, math.max(1, math.round(finalDmg * 0.15)), os.clock())
										end
									end
								end)
							end
						elseif card.cardId == "tanjiro" or card.cardId == "zoro" then
							local delta = castEnd - castOrigin
							local facing = if delta.Magnitude > 0.01 then delta.Unit else pRoot.CFrame.LookVector
							for _, enemy in enemies do
								local root = enemy:FindFirstChild("HumanoidRootPart")
								local hum = enemy:FindFirstChildOfClass("Humanoid")
								if root and root:IsA("BasePart") and hum and hum.Health > 0
									and inArc(root.Position - castOrigin, facing, effectiveRange, if card.cardId == "zoro" then 0 else 0.35) then
									local hit = applyPilotDamage(runData, enemy, hum, finalDmg, now)
									if enemy == targetModel then mainDamage = hit end
									if card.cardId == "tanjiro" then
										ignite(effects, hum, math.max(1, math.round(finalDmg * 0.15)), now)
									end
								end
							end
						elseif card.cardId == "goku" or card.cardId == "piccolo" then
							if card.cardId == "piccolo" or (runData and runData.skillUpgradeSlots.kamehameha_pierce == slotIdx) then
								local secondRoot, secondHumanoid = findSecondBeamTarget(castOrigin, targetRoot, enemies, effectiveRange)
								local offset = castEnd - castOrigin
								if offset.Magnitude > 0.001 then
									local direction = offset.Unit
									if secondRoot and secondHumanoid then
										secondHitPosition = secondRoot.Position
										castEnd = castOrigin + direction * (secondHitPosition - castOrigin):Dot(direction)
										local secondModel = secondRoot.Parent
										if secondModel and secondModel:IsA("Model") then
											secondDamage = applyPilotDamage(runData, secondModel, secondHumanoid, finalDmg, now)
										end
									else
										castEnd = castOrigin + direction * effectiveRange
									end
								end
							end
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, finalDmg, now)
						elseif card.attackStyle == "AoE" and card.aoeRadius then
							local rad = card.aoeRadius * mods.RangeMult
							for _, other in ipairs(enemies) do
								local oRoot = other:FindFirstChild("HumanoidRootPart") :: BasePart?
								local oHum = other:FindFirstChildOfClass("Humanoid")
								if oRoot and oHum and oHum.Health > 0 then
									local distance = (oRoot.Position - castEnd).Magnitude
									if card.cardId == "gojo" and runData and other ~= targetModel
										and other:GetAttribute("EnemyStyle") ~= "Boss"
										and distance <= rad + (if runData.skillUpgradeSlots.gojo_pull_radius == slotIdx then 4 else 0) then
										local inward = (castEnd - oRoot.Position) * Vector3.new(1, 0, 1)
										if inward.Magnitude > 2 then
											other:PivotTo(other:GetPivot() + inward.Unit * math.min(5, inward.Magnitude - 2))
										end
									end
									if distance <= rad then
										local damage = finalDmg
										if card.cardId == "rengoku" and effects.burns[oHum] then
											damage += math.round(finalDmg * 0.25)
										elseif card.cardId == "rukia" and other:GetAttribute("EnemyStyle") ~= "Boss" then
											local old = effects.chills[oHum]
											local chill = { expires = now + 1.5, frozenUntil = if distance <= 4 then now + 0.4 else now, speed = if old then old.speed else oHum.WalkSpeed }
											effects.chills[oHum] = chill
											oHum.WalkSpeed = if distance <= 4 then 0 else chill.speed * 0.6
										end
										damage = applyPilotDamage(runData, other, oHum, damage, now)
										if other == targetModel then
											mainDamage = damage
										end
									end
								end
							end
						else
							mainDamage = applyPilotDamage(runData, targetModel, targetHum, finalDmg, now)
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
								text = if isCrit then `💥 {secondDamage}!` else `{secondDamage}`,
								isCrit = isCrit,
								isReward = false,
							})
						end
						Remotes.GetEvent("DamageNumberVFX"):FireClient(player, {
							position = targetRoot.Position + Vector3.new(0, 2.2, 0),
							text = if hitLabel then `{hitLabel} · {mainDamage}` elseif isCrit then `💥 {mainDamage}!` else `{mainDamage}`,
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
