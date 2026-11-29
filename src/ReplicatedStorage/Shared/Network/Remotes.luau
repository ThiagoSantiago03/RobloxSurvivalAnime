--!strict
-- Remotes.luau
-- Contrato único de rede entre Server e Client (idempotente)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

local EVENT_NAMES = {
	"RequestStartRun",
	"RequestStopRun",
	"BaseAllocated",
	"RunStateChanged",
	"WaveUpdated",
	"PlayerRunStatsUpdated",
	"LevelUpPrompt",
	"LevelUpChoiceSelected",
	"AutoCastVFX",
	"EnemyTelegraph",
	"DamageNumberVFX",
	"RequestStartBossRush",
	"RequestJoinBossRaid",
	"RequestLeaveEndgame",
	"EndgameStatusUpdated",
}

local FUNCTION_NAMES = {
	"GetInitialState",
}

local folder: Folder? = nil

function Remotes.Init(): Folder
	if folder then
		return folder
	end

	local existing = ReplicatedStorage:FindFirstChild("Remotes")
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		assert(RunService:IsServer(), "Remotes.Init precisa ser chamado primeiro no Server!")
		local newFolder = Instance.new("Folder")
		newFolder.Name = "Remotes"
		newFolder.Parent = ReplicatedStorage
		folder = newFolder
	end

	local target = folder :: Folder
	if RunService:IsServer() then
		for _, name in ipairs(EVENT_NAMES) do
			if not target:FindFirstChild(name) then
				local ev = Instance.new("RemoteEvent")
				ev.Name = name
				ev.Parent = target
			end
		end
		for _, name in ipairs(FUNCTION_NAMES) do
			if not target:FindFirstChild(name) then
				local fn = Instance.new("RemoteFunction")
				fn.Name = name
				fn.Parent = target
			end
		end
	end

	return target
end

function Remotes.GetEvent(name: string): RemoteEvent
	local root = folder or ReplicatedStorage:WaitForChild("Remotes")
	local inst = root:WaitForChild(name)
	assert(inst:IsA("RemoteEvent"), `Esperado RemoteEvent para {name}`)
	return inst
end

function Remotes.GetFunction(name: string): RemoteFunction
	local root = folder or ReplicatedStorage:WaitForChild("Remotes")
	local inst = root:WaitForChild(name)
	assert(inst:IsA("RemoteFunction"), `Esperado RemoteFunction para {name}`)
	return inst
end

return Remotes
