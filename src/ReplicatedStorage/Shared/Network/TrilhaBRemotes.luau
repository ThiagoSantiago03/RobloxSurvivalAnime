--!strict
-- TrilhaBRemotes.luau
-- Contrato de rede exclusivo dos sistemas da Trilha B (Perfil, Loadout, Fusão, Index, Pacotes, Meta & Trading).
-- Usa uma pasta dedicada (ReplicatedStorage.TrilhaBRemotes) para zero colisão com Remotes.luau (Trilha A).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TrilhaBRemotes = {}

local FOLDER_NAME = "TrilhaBRemotes"

local EVENT_NAMES = {
	"ProfileUpdated",
	"IndexUnlockedNotice",
	"StarterPackGranted",
	"TradeSessionUpdated",
	"LeaderboardUpdated",
	"RobuxPurchaseCompleted",
}

local FUNCTION_NAMES = {
	"GetProfileSnapshot",
	"EquipCard",
	"UnequipSlot",
	"FuseCards",
	"ClaimStarterPack",
	"BuyAndOpenPack",
	"ClaimDailyMission",
	"ClaimBattlePassReward",
	"GetLeaderboard",
	"BuyTradeTokenWithGold",
	"SendTradeInvite",
	"RespondTradeInvite",
	"UpdateTradeOffer",
	"SetTradeReady",
	"CancelTrade",
	"RequestRobuxPurchase",
	"GetSeasonalWheelStatus",
	"SpinSeasonalWheel",
	"AutoFuseAll",
}

local folder: Folder? = nil

function TrilhaBRemotes.Init(): Folder
	if folder then
		return folder
	end

	local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		assert(RunService:IsServer(), "TrilhaBRemotes.Init precisa ser chamado primeiro no Server!")
		local newFolder = Instance.new("Folder")
		newFolder.Name = FOLDER_NAME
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

function TrilhaBRemotes.GetEvent(name: string): RemoteEvent
	local root = folder or ReplicatedStorage:WaitForChild(FOLDER_NAME)
	local inst = root:WaitForChild(name)
	assert(inst:IsA("RemoteEvent"), `Esperado RemoteEvent para {name}`)
	return inst
end

function TrilhaBRemotes.GetFunction(name: string): RemoteFunction
	local root = folder or ReplicatedStorage:WaitForChild(FOLDER_NAME)
	local inst = root:WaitForChild(name)
	assert(inst:IsA("RemoteFunction"), `Esperado RemoteFunction para {name}`)
	return inst
end

return TrilhaBRemotes
