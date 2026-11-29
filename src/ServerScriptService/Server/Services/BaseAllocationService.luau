--!strict
-- BaseAllocationService.luau
-- Aloca automaticamente jogadores às 8 bases amplas (Base_1..Base_8) e limpa ao sair

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Network.Remotes)

local BaseAllocationService = {}

local basesByIndex: { [number]: GameTypes.BaseSlotInfo } = {}
local playerToBaseIndex: { [number]: number } = {}
local onRunTriggerCallback: ((Player) -> ())? = nil

local function setSignText(baseModel: Model, subtitle: string)
	local sign = baseModel:FindFirstChild("OwnerSign")
	if sign then
		local gui = sign:FindFirstChild("StationLabel")
		if gui then
			local frame = gui:FindFirstChildOfClass("Frame")
			local sub = if frame then frame:FindFirstChild("Subtitle") else nil
			if sub and sub:IsA("TextLabel") then
				sub.Text = subtitle
			end
		end
	end
end

function BaseAllocationService.Init(onRunTrigger: (Player) -> ())
	onRunTriggerCallback = onRunTrigger
	local basesFolder = Workspace:WaitForChild("Map"):WaitForChild("Bases")

	for i = 1, GameConstants.MAX_BASES do
		local baseModel = basesFolder:WaitForChild("Base_" .. tostring(i)) :: Model
		local arenaFloor = baseModel:WaitForChild("ArenaFloor") :: BasePart
		local playerSpawn = baseModel:WaitForChild("PlayerSpawn") :: BasePart
		local runPad = baseModel:WaitForChild("RunControlPad") :: BasePart
		local enemySpawnsFolder = baseModel:WaitForChild("EnemySpawns") :: Folder

		local enemySpawns: { BasePart } = {}
		for _, child in ipairs(enemySpawnsFolder:GetChildren()) do
			if child:IsA("BasePart") then
				table.insert(enemySpawns, child)
			end
		end

		local halfX = arenaFloor.Size.X * 0.5 - 4
		local halfZ = arenaFloor.Size.Z * 0.5 - 4

		local info: GameTypes.BaseSlotInfo = {
			baseIndex = i,
			model = baseModel,
			arenaFloor = arenaFloor,
			playerSpawn = playerSpawn,
			runPad = runPad,
			enemySpawns = enemySpawns,
			ownerUserId = nil,
			arenaCenter = arenaFloor.Position,
			halfExtents = Vector3.new(halfX, 0, halfZ),
		}
		basesByIndex[i] = info

		local prompt = runPad:FindFirstChild("StartRunPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Triggered:Connect(function(triggerPlayer: Player)
				if info.ownerUserId == triggerPlayer.UserId and onRunTriggerCallback then
					onRunTriggerCallback(triggerPlayer)
				end
			end)
		end
	end
end

function BaseAllocationService.TeleportPlayerToBase(player: Player, character: Model?)
	local baseInfo = BaseAllocationService.GetPlayerBase(player)
	if not baseInfo then
		return
	end
	local char = character or player.Character
	if not char then
		return
	end
	local root = char:WaitForChild("HumanoidRootPart", 5) :: BasePart?
	if root then
		root.CFrame = baseInfo.playerSpawn.CFrame + Vector3.new(0, 4, 0)
	end
end

function BaseAllocationService.AssignBase(player: Player): GameTypes.BaseSlotInfo?
	if playerToBaseIndex[player.UserId] then
		return basesByIndex[playerToBaseIndex[player.UserId]]
	end

	for i = 1, GameConstants.MAX_BASES do
		local info = basesByIndex[i]
		if info and info.ownerUserId == nil then
			info.ownerUserId = player.UserId
			playerToBaseIndex[player.UserId] = i
			player:SetAttribute("BaseIndex", i)
			setSignText(info.model, player.DisplayName)

			Remotes.GetEvent("BaseAllocated"):FireClient(player, {
				baseIndex = i,
				arenaCenter = info.arenaCenter,
			})

			if player.Character then
				task.defer(function()
					BaseAllocationService.TeleportPlayerToBase(player, player.Character)
				end)
			end
			return info
		end
	end

	return nil
end

function BaseAllocationService.ReleaseBase(player: Player)
	local idx = playerToBaseIndex[player.UserId]
	if not idx then
		return
	end
	playerToBaseIndex[player.UserId] = nil
	local info = basesByIndex[idx]
	if info then
		info.ownerUserId = nil
		setSignText(info.model, "Disponível")
		local active = info.model:FindFirstChild("ActiveEnemies")
		if active then
			active:ClearAllChildren()
		end
	end
end

function BaseAllocationService.GetPlayerBase(player: Player): GameTypes.BaseSlotInfo?
	local idx = playerToBaseIndex[player.UserId]
	return if idx then basesByIndex[idx] else nil
end

function BaseAllocationService.GetBaseByIndex(index: number): GameTypes.BaseSlotInfo?
	return basesByIndex[index]
end

return BaseAllocationService
