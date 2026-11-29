--!strict
-- BossRushService.luau
-- Milestone 5.1 (Trilha A): Endgame Solo com sequência contínua de Bosses na ArenaBossRush

local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local BaseAllocationService = require(script.Parent.BaseAllocationService)
local AutoCastService = require(script.Parent.AutoCastService)

local BossRushService = {}

local activePlayer: Player? = nil
local sessionToken = 0

local function getArenaParts()
	local rushFolder = Workspace:WaitForChild("Map"):WaitForChild("BossRushArena")
	local arena = rushFolder:WaitForChild("ArenaBossRush") :: Model
	local activeEnemies = arena:FindFirstChild("ActiveEnemies") :: Folder?
	if not activeEnemies then
		local f = Instance.new("Folder")
		f.Name = "ActiveEnemies"
		f.Parent = arena
		activeEnemies = f
	end
	return {
		arena = arena,
		floor = arena:WaitForChild("ArenaFloor") :: BasePart,
		playerSpawn = arena:WaitForChild("PlayerSpawn") :: BasePart,
		bossSpawn = arena:WaitForChild("BossSpawn") :: BasePart,
		activeEnemies = activeEnemies :: Folder,
	}
end

local function spawnBossProjectile(container: Folder, fromPos: Vector3, toPos: Vector3, targetPlayer: Player, damage: number, color: Color3)
	local dir = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
	if dir.Magnitude < 0.1 then
		return
	end
	dir = dir.Unit

	local orb = Instance.new("Part")
	orb.Name = "RushBossProjectile"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.new(1.8, 1.8, 1.8)
	orb.Color = color
	orb.Material = Enum.Material.Neon
	orb.Anchored = true
	orb.CanCollide = false
	orb.CastShadow = false
	orb.Position = fromPos + Vector3.new(0, 1.5, 0) + dir * 2.5
	orb.Parent = container

	task.spawn(function()
		local expires = os.clock() + 3.0
		while orb.Parent and os.clock() < expires do
			local dt = task.wait(0.03)
			orb.Position += dir * 38 * dt
			local char = targetPlayer.Character
			local pRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
			local pHum = if char then char:FindFirstChildOfClass("Humanoid") else nil
			if pRoot and pHum and pHum.Health > 0 and (orb.Position - pRoot.Position).Magnitude <= 3.5 then
				pHum:TakeDamage(damage)
				break
			end
		end
		if orb.Parent then
			orb:Destroy()
		end
	end)
end

function BossRushService.IsPlayerInRush(player: Player): boolean
	return activePlayer == player
end

function BossRushService.LeaveRush(player: Player)
	if activePlayer ~= player then
		return
	end
	sessionToken += 1
	activePlayer = nil

	AutoCastService.SetPlayerActive(player, false)
	local parts = getArenaParts()
	parts.activeEnemies:ClearAllChildren()

	Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
		mode = "None",
		message = "Você saiu do Boss Rush.",
	})
	BaseAllocationService.TeleportPlayerToBase(player)
end

function BossRushService.StartRush(player: Player, canEnterCheck: (Player) -> boolean)
	if activePlayer ~= nil then
		if activePlayer == player then
			return
		end
		Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
			mode = "Notice",
			message = "Boss Rush já está ocupado por outro jogador no momento.",
		})
		return
	end

	if not canEnterCheck(player) then
		return
	end

	local char = player.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	local pRoot = if char then char:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
	if not char or not hum or hum.Health <= 0 or not pRoot then
		return
	end

	local parts = getArenaParts()
	parts.activeEnemies:ClearAllChildren()

	activePlayer = player
	sessionToken += 1
	local myToken = sessionToken

	pRoot.CFrame = parts.playerSpawn.CFrame + Vector3.new(0, 4, 0)
	AutoCastService.SetPlayerActive(player, true)
	AutoCastService.SetPlayerTargetFolder(player, parts.activeEnemies)

	local diedConn: RBXScriptConnection
	diedConn = hum.Died:Connect(function()
		diedConn:Disconnect()
		if activePlayer == player and myToken == sessionToken then
			BossRushService.LeaveRush(player)
		end
	end)

	task.spawn(function()
		local bossStage = 1
		local template = ServerStorage:WaitForChild("Bosses"):WaitForChild("WaveBosses"):FindFirstChild("OverlordBoss") :: Model?
		if not template then
			BossRushService.LeaveRush(player)
			return
		end

		while activePlayer == player and myToken == sessionToken and player.Parent do
			local c = player.Character
			local h = if c then c:FindFirstChildOfClass("Humanoid") else nil
			if not h or h.Health <= 0 then
				break
			end

			Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
				mode = "BossRush",
				stage = bossStage,
				message = `Boss Rush — Chefe #{bossStage} apareceu!`,
			})

			local boss = template:Clone()
			local bRoot = boss:WaitForChild("HumanoidRootPart") :: BasePart
			local bHum = boss:WaitForChild("Humanoid") :: Humanoid
			local scaleMult = 1 + (bossStage - 1) * 0.65

			bHum.MaxHealth = math.round(900 * scaleMult)
			bHum.Health = bHum.MaxHealth
			bHum.WalkSpeed = math.min(18, 12 + bossStage * 0.5)

			boss:PivotTo(parts.bossSpawn.CFrame + Vector3.new(0, 4, 0))
			boss.Parent = parts.activeEnemies

			local bossDamage = math.round(16 * (1 + (bossStage - 1) * 0.25))
			local lastCombo = os.clock()
			local lastTouch = 0

			while boss.Parent and bHum.Health > 0 and activePlayer == player and myToken == sessionToken do
				task.wait(0.2)
				local curChar = player.Character
				local curRoot = if curChar then curChar:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
				local curHum = if curChar then curChar:FindFirstChildOfClass("Humanoid") else nil
				if not curRoot or not curHum or curHum.Health <= 0 then
					break
				end

				bHum:MoveTo(curRoot.Position)
				local dist = (bRoot.Position - curRoot.Position).Magnitude
				local now = os.clock()
				if dist <= 6.5 and (now - lastTouch) >= 0.9 then
					lastTouch = now
					curHum:TakeDamage(bossDamage)
				end

				if (now - lastCombo) >= 4.0 then
					lastCombo = now
					local slamCenter = bRoot.Position
					Remotes.GetEvent("EnemyTelegraph"):FireClient(player, {
						position = Vector3.new(slamCenter.X, parts.floor.Position.Y + 0.8, slamCenter.Z),
						radius = 18,
						durationSec = 1.0,
						color = Color3.fromRGB(244, 63, 94),
					})
					task.delay(1.0, function()
						if boss.Parent and bHum.Health > 0 and activePlayer == player and myToken == sessionToken then
							local cc = player.Character
							local cr = if cc then cc:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
							local ch = if cc then cc:FindFirstChildOfClass("Humanoid") else nil
							if cr and ch and ch.Health > 0 and (cr.Position - slamCenter).Magnitude <= 18 then
								ch:TakeDamage(math.round(bossDamage * 1.6))
							end
							for k = 1, 8 do
								local ang = (k - 1) * (math.pi * 2 / 8)
								local tgt = bRoot.Position + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 20
								spawnBossProjectile(parts.activeEnemies, bRoot.Position, tgt, player, bossDamage, Color3.fromRGB(250, 204, 21))
							end
						end
					end)
				end
			end

			if activePlayer ~= player or myToken ~= sessionToken then
				if boss.Parent then
					boss:Destroy()
				end
				break
			end

			if bHum.Health <= 0 then
				local goldReward = 80 * bossStage
				local prevTotal = (player:GetAttribute("TotalGold") or 0) :: number
				player:SetAttribute("TotalGold", prevTotal + goldReward)
				Remotes.GetEvent("EndgameStatusUpdated"):FireClient(player, {
					mode = "BossRush",
					stage = bossStage,
					message = `Chefe #{bossStage} derrotado! +{goldReward} Ouro`,
				})
				Debris:AddItem(boss, 0.35)
				bossStage += 1
				task.wait(2.0)
			else
				break
			end
		end

		if diedConn.Connected then
			diedConn:Disconnect()
		end
	end)
end

function BossRushService.Init(canEnterCheck: (Player) -> boolean)
	local hub = Workspace:WaitForChild("Map"):WaitForChild("HubCentral"):WaitForChild("HubPlaza")
	local portal = hub:WaitForChild("PortalBossRush") :: BasePart
	local prompt = portal:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.ActionText = "Entrar no Boss Rush (Solo)"
		prompt.Triggered:Connect(function(player: Player)
			BossRushService.StartRush(player, canEnterCheck)
		end)
	end

	Remotes.GetEvent("RequestStartBossRush").OnServerEvent:Connect(function(player: Player)
		BossRushService.StartRush(player, canEnterCheck)
	end)
end

return BossRushService
