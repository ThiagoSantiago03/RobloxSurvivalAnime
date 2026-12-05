--!strict
-- EnemyAIService.luau
-- Spawner controlado com teto min/max por base + IA Melee e Ranged contida na arena

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local WaveConfig = require(Shared.Config.WaveConfig)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Network.Remotes)

local RunLevelService = require(script.Parent.RunLevelService)

local EnemyAIService = {}

type ActiveEnemy = {
	model: Model,
	root: BasePart,
	humanoid: Humanoid,
	owner: Player,
	baseInfo: GameTypes.BaseSlotInfo,
	style: string,
	damage: number,
	goldReward: number,
	xpReward: number,
	attackCooldown: number,
	lastAttackTime: number,
	isBoss: boolean,
}

type Projectile = {
	part: BasePart,
	owner: Player,
	baseInfo: GameTypes.BaseSlotInfo,
	velocity: Vector3,
	damage: number,
	expiresAt: number,
	isCommon: boolean,
}

local activeEnemiesByBase: { [number]: { ActiveEnemy } } = {}
local activeProjectiles: { Projectile } = {}
local aiAccumulator = 0

local function clampToBase(pos: Vector3, baseInfo: GameTypes.BaseSlotInfo): Vector3
	local c = baseInfo.arenaCenter
	local h = baseInfo.halfExtents
	return Vector3.new(
		math.clamp(pos.X, c.X - h.X, c.X + h.X),
		pos.Y,
		math.clamp(pos.Z, c.Z - h.Z, c.Z + h.Z)
	)
end

function EnemyAIService.Init()
	RunService.Heartbeat:Connect(function(dt: number)
		-- Atualiza projéteis suavemente a cada frame
		local now = os.clock()
		for i = #activeProjectiles, 1, -1 do
			local proj = activeProjectiles[i]
			if now >= proj.expiresAt or not proj.part.Parent then
				if proj.part.Parent then
					proj.part:Destroy()
				end
				table.remove(activeProjectiles, i)
			else
				local previous = proj.part.Position
				local step = proj.velocity * dt
				proj.part.Position += step
				local char = proj.owner.Character
				local targetRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
				local targetHum = if char then char:FindFirstChildOfClass("Humanoid") else nil
				if targetRoot and targetHum and targetHum.Health > 0 then
					local run = if proj.isCommon then RunLevelService.GetRunData(proj.owner) else nil
					local offset = targetRoot.Position - previous
					local t = if step.Magnitude > 0 then math.clamp(offset:Dot(step) / step:Dot(step), 0, 1) else 0
					local blocked = run ~= nil and (run.calmUntil or 0) > now and (offset - step * t).Magnitude <= 7
					if blocked or (proj.part.Position - targetRoot.Position).Magnitude <= 3.2 then
						if not blocked then
							RunLevelService.ApplyEnemyHit(proj.owner, targetHum, proj.damage)
						end
						proj.part:Destroy()
						table.remove(activeProjectiles, i)
					end
				end
			end
		end

		-- Throttle da IA para manter 8 bases leves
		aiAccumulator += dt
		if aiAccumulator < 0.16 then
			return
		end
		aiAccumulator = 0

		for baseIdx, list in pairs(activeEnemiesByBase) do
			for i = #list, 1, -1 do
				local entry = list[i]
				if not entry.model.Parent or entry.humanoid.Health <= 0 then
					table.remove(list, i)
				else
					local char = entry.owner.Character
					local pRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
					local pHum = if char then char:FindFirstChildOfClass("Humanoid") else nil
					if pRoot and pHum and pHum.Health > 0 then
						local diff = pRoot.Position - entry.root.Position
						local flatDist = Vector3.new(diff.X, 0, diff.Z).Magnitude

						if entry.style == "Ranged" then
							if flatDist > 30 then
								entry.humanoid:MoveTo(clampToBase(pRoot.Position, entry.baseInfo))
							elseif flatDist < 18 then
								local away = (entry.root.Position - pRoot.Position).Unit
								entry.humanoid:MoveTo(clampToBase(entry.root.Position + away * 12, entry.baseInfo))
							else
								entry.humanoid:MoveTo(entry.root.Position)
							end

							if flatDist <= 48 and (now - entry.lastAttackTime) >= entry.attackCooldown then
								entry.lastAttackTime = now
								EnemyAIService.FireEnemyProjectile(entry.owner, entry.baseInfo, entry.root.Position, pRoot.Position, entry.damage, Color3.fromRGB(192, 132, 252), not entry.isBoss)
							end
						else
							-- Melee e Boss perseguem dentro da base
							entry.humanoid:MoveTo(clampToBase(pRoot.Position, entry.baseInfo))
							if flatDist <= (if entry.isBoss then 6.5 else 4.2) and (now - entry.lastAttackTime) >= entry.attackCooldown then
								entry.lastAttackTime = now
								RunLevelService.ApplyEnemyHit(entry.owner, pHum, entry.damage)
							end
						end
					end
				end
			end
			if #list == 0 then
				activeEnemiesByBase[baseIdx] = nil
			end
		end
	end)
end

function EnemyAIService.FireEnemyProjectile(owner: Player, baseInfo: GameTypes.BaseSlotInfo, fromPos: Vector3, toPos: Vector3, damage: number, color: Color3, isCommon: boolean?)
	local dir = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
	if dir.Magnitude < 0.1 then
		return
	end
	dir = dir.Unit

	local orb = Instance.new("Part")
	orb.Name = "EnemyProjectile"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(1.5, 1.5, 1.5)
	orb.Color = color
	orb.Material = Enum.Material.Neon
	orb.Anchored = true
	orb.CanCollide = false
	orb.CastShadow = false
	orb.Position = fromPos + Vector3.new(0, 1, 0) + dir * 2

	local container = baseInfo.model:FindFirstChild("ActiveEnemies") or baseInfo.model
	orb.Parent = container

	table.insert(activeProjectiles, {
		part = orb,
		owner = owner,
		baseInfo = baseInfo,
		velocity = dir * 36,
		damage = damage,
		expiresAt = os.clock() + 3.0,
		isCommon = isCommon == true,
	})
end

function EnemyAIService.GetActiveCount(baseIndex: number): number
	local list = activeEnemiesByBase[baseIndex]
	return if list then #list else 0
end

function EnemyAIService.GetActiveEnemyModels(baseIndex: number): { Model }
	local result = {}
	local list = activeEnemiesByBase[baseIndex]
	if list then
		for _, entry in ipairs(list) do
			if entry.model.Parent and entry.humanoid.Health > 0 then
				table.insert(result, entry.model)
			end
		end
	end
	return result
end

function EnemyAIService.SpawnEnemy(owner: Player, baseInfo: GameTypes.BaseSlotInfo, waveParams: WaveConfig.WaveParams, forceStyle: string?): Model?
	local activeCount = EnemyAIService.GetActiveCount(baseInfo.baseIndex)
	if not forceStyle and activeCount >= waveParams.maxActiveEnemies then
		return nil
	end

	local enemiesRoot = ServerStorage:WaitForChild("Enemies")
	local isBoss = (forceStyle == "Boss")
	local style = forceStyle or (if math.random() < waveParams.rangedRatio then "Ranged" else "Melee")

	local template: Model? = nil
	if isBoss then
		template = ServerStorage:WaitForChild("Bosses"):WaitForChild("WaveBosses"):FindFirstChild("OverlordBoss") :: Model?
	elseif style == "Ranged" then
		template = enemiesRoot:WaitForChild("Ranged"):FindFirstChild("VoidCasterRanged") :: Model?
	else
		template = enemiesRoot:WaitForChild("Melee"):FindFirstChild("ShadowOniMelee") :: Model?
	end

	if not template then
		return nil
	end

	local floor = baseInfo.arenaFloor
	local half = floor.Size / 2
	local edge = math.random(1, 4)
	local function perimeterPoint(side: number): Vector3
		local t = math.random() * 2 - 1
		local x = if side <= 2 then (if side == 1 then -1 else 1) else t
		local z = if side > 2 then (if side == 3 then -1 else 1) else t
		return floor.CFrame:PointToWorldSpace(Vector3.new(x * (half.X - 4), half.Y, z * (half.Z - 4)))
	end
	local point = perimeterPoint(edge)
	local char = owner.Character
	if char and (point - char:GetPivot().Position).Magnitude < 24 then
		point = perimeterPoint(if edge % 2 == 1 then edge + 1 else edge - 1)
	end
	local spawnCFrame = CFrame.new(point)

	local clone = template:Clone()
	local root = clone:WaitForChild("HumanoidRootPart") :: BasePart
	local hum = clone:WaitForChild("Humanoid") :: Humanoid

	local maxHp = if isBoss then math.round(waveParams.enemyHealth * 11) else waveParams.enemyHealth
	local dmg = if isBoss then math.round(waveParams.enemyDamage * 2.2) else waveParams.enemyDamage
	local spd = if isBoss then math.min(17, waveParams.enemySpeed * 0.95) else waveParams.enemySpeed
	local gold = if isBoss then waveParams.goldPerKill * 10 else waveParams.goldPerKill
	local xp = if isBoss then waveParams.xpPerKill * 8 else waveParams.xpPerKill

	hum.MaxHealth = maxHp
	hum.Health = maxHp
	hum.WalkSpeed = spd

	clone:SetAttribute("BaseIndex", baseInfo.baseIndex)
	clone:SetAttribute("EnemyStyle", style)
	clone:PivotTo(spawnCFrame + Vector3.new(0, 3, 0))

	local container = baseInfo.model:FindFirstChild("ActiveEnemies") :: Folder?
	clone.Parent = container or baseInfo.model

	local entry: ActiveEnemy = {
		model = clone,
		root = root,
		humanoid = hum,
		owner = owner,
		baseInfo = baseInfo,
		style = style,
		damage = dmg,
		goldReward = gold,
		xpReward = xp,
		attackCooldown = if style == "Ranged" then 2.1 else 0.9,
		lastAttackTime = 0,
		isBoss = isBoss,
	}

	activeEnemiesByBase[baseInfo.baseIndex] = activeEnemiesByBase[baseInfo.baseIndex] or {}
	table.insert(activeEnemiesByBase[baseInfo.baseIndex], entry)

	local rewarded = false
	hum.Died:Connect(function()
		if not rewarded then
			rewarded = true
			RunLevelService.AddKillRewards(owner, entry.goldReward, entry.xpReward)
			Remotes.GetEvent("DamageNumberVFX"):FireClient(owner, {
				position = root.Position + Vector3.new(0, 2.5, 0),
				text = `+{entry.goldReward} Ouro | +{entry.xpReward} XP`,
				isCrit = false,
				isReward = true,
			})
		end
		task.delay(0.35, function()
			if clone.Parent then
				clone:Destroy()
			end
		end)
	end)

	return clone
end

function EnemyAIService.ClearBaseEnemies(baseInfo: GameTypes.BaseSlotInfo)
	activeEnemiesByBase[baseInfo.baseIndex] = nil
	for i = #activeProjectiles, 1, -1 do
		if activeProjectiles[i].baseInfo.baseIndex == baseInfo.baseIndex then
			if activeProjectiles[i].part.Parent then
				activeProjectiles[i].part:Destroy()
			end
			table.remove(activeProjectiles, i)
		end
	end
	local container = baseInfo.model:FindFirstChild("ActiveEnemies")
	if container then
		container:ClearAllChildren()
	end
end

return EnemyAIService
