--!strict
-- DataService.luau
-- Camada autoritativa de persistência DataStore (Milestone 0.3 / Trilha B).
-- Preserva integralmente a coleção de cartas (GameConstants.REBIRTH_ENABLED == false — SEM Rebirth).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Config.GameConstants)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

assert(GameConstants.REBIRTH_ENABLED == false, "GDD DEC-010: Sistema de Rebirth é estritamente proibido.")

export type CardInstance = {
	uid: string,
	cardId: string,
	rarityTier: number,
	obtainedAt: number,
}

export type BattlePassProgress = {
	seasonId: number,
	xp: number,
	isPremium: boolean,
	claimedFree: { [string]: boolean },
	claimedPremium: { [string]: boolean },
}

export type DailyMissionsState = {
	lastResetDay: number,
	progress: { [string]: number },
	claimed: { [string]: boolean },
}

export type PlayerProfile = {
	schemaVersion: number,
	gold: number,
	cardsInventory: { CardInstance },
	equippedLoadout: { string },
	unlockedIndex: { [string]: boolean },
	pityCounters: { [string]: number },
	bestWaveRecord: number,
	tradeTokens: number,
	battlePassData: BattlePassProgress,
	dailyMissions: DailyMissionsState,
	seasonalWheelLastFreeSpin: number,
	seasonalWheelPaidSpins: number,
	hasStarterPack: boolean,
	hasDoubleGoldPass: boolean,
	processedReceipts: { [string]: boolean },
}

local DATASTORE_NAME = "SobrevivenciaDeAnime_Profiles_v1"
local SCHEMA_VERSION = 1
local AUTO_SAVE_INTERVAL_SEC = 60
local MAX_RETRIES = 3

local DataService = {}

local profiles: { [Player]: PlayerProfile } = {}
local loadingPlayers: { [Player]: boolean } = {}
local mockMemoryStore: { [string]: PlayerProfile } = {}
local profileStore: DataStore? = nil
local useMockFallback = false
local initialized = false
local isShuttingDown = false

local profileReadyEvent = Instance.new("BindableEvent")
local readyCallbacks: { (Player, PlayerProfile) -> () } = {}
local removingCallbacks: { (Player, PlayerProfile) -> () } = {}

local function deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy: { [any]: any } = {}
	for k, v in pairs(value :: any) do
		copy[k] = deepCopy(v)
	end
	return (copy :: any) :: T
end

local function createDefaultProfile(): PlayerProfile
	return {
		schemaVersion = SCHEMA_VERSION,
		gold = 0,
		cardsInventory = {},
		equippedLoadout = {},
		unlockedIndex = {},
		pityCounters = {
			comum = 0,
			ultimate = 0,
		},
		bestWaveRecord = 0,
		tradeTokens = 0,
		battlePassData = {
			seasonId = 1,
			xp = 0,
			isPremium = false,
			claimedFree = {},
			claimedPremium = {},
		},
		dailyMissions = {
			lastResetDay = 0,
			progress = {},
			claimed = {},
		},
		seasonalWheelLastFreeSpin = 0,
		seasonalWheelPaidSpins = 0,
		hasStarterPack = false,
		hasDoubleGoldPass = false,
		processedReceipts = {},
	}
end

local function reconcileProfile(raw: any): PlayerProfile
	local template = createDefaultProfile()
	if type(raw) ~= "table" then
		return template
	end

	local function mergeDefaults(target: { [any]: any }, defaults: { [any]: any })
		for key, defaultVal in pairs(defaults) do
			if target[key] == nil then
				target[key] = deepCopy(defaultVal)
			elseif type(defaultVal) == "table" and type(target[key]) == "table" and #defaultVal == 0 then
				-- Apenas reconcilia dicionários; arrays (ex: cardsInventory, equippedLoadout) permanecem intactos
				mergeDefaults(target[key], defaultVal)
			end
		end
	end

	local cloned = deepCopy(raw)
	mergeDefaults(cloned, template :: any)
	if type(cloned.cardsInventory) ~= "table" then
		cloned.cardsInventory = {}
	end
	if type(cloned.equippedLoadout) ~= "table" then
		cloned.equippedLoadout = {}
	end
	cloned.schemaVersion = SCHEMA_VERSION

	-- Limita equippedLoadout para garantir o teto de 5 slots sem apagar inventário
	if #cloned.equippedLoadout > GameConstants.MAX_EQUIPPED_CARDS then
		local trimmed: { string } = {}
		for i = 1, GameConstants.MAX_EQUIPPED_CARDS do
			trimmed[i] = cloned.equippedLoadout[i]
		end
		cloned.equippedLoadout = trimmed
	end

	return cloned :: PlayerProfile
end

local function getStoreKey(userId: number): string
	return "player_" .. tostring(userId)
end

local function withRetry(operationName: string, fn: () -> any): (boolean, any)
	local lastErr: any = nil
	for attempt = 1, MAX_RETRIES do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		local errStr = tostring(lastErr)
		if RunService:IsStudio() and (
			string.find(errStr, "Studio access to APIs is not allowed", 1, true)
			or string.find(errStr, "StudioAccessToApisNotAllowed", 1, true)
		) then
			return false, lastErr
		end
		if attempt < MAX_RETRIES then
			task.wait(0.4 * (2 ^ (attempt - 1)))
		end
	end
	warn(string.format("[DataService] Falha em %s após %d tentativas: %s", operationName, MAX_RETRIES, tostring(lastErr)))
	return false, lastErr
end

local function notifyClient(player: Player, profile: PlayerProfile)
	if not player.Parent then
		return
	end
	local ev = TrilhaBRemotes.GetEvent("ProfileUpdated")
	ev:FireClient(player, DataService.GetPublicSnapshot(player))
end

function DataService.GenerateCardUid(): string
	return HttpService:GenerateGUID(false)
end

function DataService.GetProfile(player: Player): PlayerProfile?
	return profiles[player]
end

function DataService.WaitForProfile(player: Player): PlayerProfile?
	if profiles[player] then
		return profiles[player]
	end
	if not player.Parent then
		return nil
	end
	while loadingPlayers[player] and player.Parent do
		profileReadyEvent.Event:Wait()
	end
	return profiles[player]
end

function DataService.GetPublicSnapshot(player: Player): { [string]: any }?
	local profile = profiles[player]
	if not profile then
		return nil
	end
	local snapshot = deepCopy(profile) :: any
	snapshot.processedReceipts = nil
	return snapshot
end

function DataService.UpdateProfile(player: Player, mutator: (PlayerProfile) -> boolean): boolean
	local profile = profiles[player]
	if not profile then
		return false
	end

	local changed = mutator(profile)
	if changed then
		notifyClient(player, profile)
	end
	return changed
end

function DataService.AddCardInstance(player: Player, cardId: string, rarityTier: number): CardInstance?
	local profile = profiles[player]
	if not profile then
		return nil
	end

	local instance: CardInstance = {
		uid = DataService.GenerateCardUid(),
		cardId = cardId,
		rarityTier = rarityTier,
		obtainedAt = os.time(),
	}

	table.insert(profile.cardsInventory, instance)
	local indexKey = string.format("%s:%d", cardId, rarityTier)
	profile.unlockedIndex[indexKey] = true

	notifyClient(player, profile)
	return instance
end

function DataService.LoadProfile(player: Player): PlayerProfile?
	if profiles[player] then
		return profiles[player]
	end

	loadingPlayers[player] = true
	local key = getStoreKey(player.UserId)
	local loadedData: any = nil

	if useMockFallback or not profileStore then
		loadedData = mockMemoryStore[key]
	else
		local store = profileStore :: DataStore
		local ok, data = withRetry("GetAsync:" .. key, function()
			return store:GetAsync(key)
		end)
		if ok then
			loadedData = data
		else
			-- Em Studio local sem API Services habilitados, faz fallback seguro para mock em memória
			if RunService:IsStudio() then
				useMockFallback = true
				warn("[DataService] API Services indisponíveis no Studio — operando com fallback em memória para testes.")
				loadedData = mockMemoryStore[key]
			end
		end
	end

	loadingPlayers[player] = nil

	if not player.Parent then
		profileReadyEvent:Fire(player)
		return nil
	end

	local profile = reconcileProfile(loadedData)
	profiles[player] = profile
	profileReadyEvent:Fire(player)

	for _, cb in ipairs(readyCallbacks) do
		task.spawn(cb, player, profile)
	end

	notifyClient(player, profile)
	return profile
end

function DataService.SaveProfile(player: Player): boolean
	local profile = profiles[player]
	if not profile then
		return false
	end

	local key = getStoreKey(player.UserId)
	local payload = deepCopy(profile)

	if useMockFallback or not profileStore then
		mockMemoryStore[key] = payload
		return true
	end

	local store = profileStore :: DataStore
	local ok = withRetry("UpdateAsync:" .. key, function()
		return store:UpdateAsync(key, function()
			return payload
		end)
	end)

	if not ok and RunService:IsStudio() then
		mockMemoryStore[key] = payload
		return true
	end

	return ok
end

function DataService.OnProfileReady(callback: (Player, PlayerProfile) -> ())
	table.insert(readyCallbacks, callback)
	for player, profile in pairs(profiles) do
		task.spawn(callback, player, profile)
	end
end

function DataService.OnProfileRemoving(callback: (Player, PlayerProfile) -> ())
	table.insert(removingCallbacks, callback)
end

function DataService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()

	local okStore, storeOrErr = pcall(function()
		return DataStoreService:GetDataStore(DATASTORE_NAME)
	end)

	if okStore and storeOrErr then
		profileStore = storeOrErr
	else
		useMockFallback = true
		warn("[DataService] DataStore indisponível no momento (" .. tostring(storeOrErr) .. "). Usando fallback em memória.")
	end

	local getSnapshotFn = TrilhaBRemotes.GetFunction("GetProfileSnapshot")
	getSnapshotFn.OnServerInvoke = function(player: Player)
		DataService.WaitForProfile(player)
		return DataService.GetPublicSnapshot(player)
	end

	Players.PlayerAdded:Connect(function(player: Player)
		DataService.LoadProfile(player)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		local profile = profiles[player]
		if profile then
			for _, cb in ipairs(removingCallbacks) do
				pcall(cb, player, profile)
			end
			DataService.SaveProfile(player)
			profiles[player] = nil
		end
		loadingPlayers[player] = nil
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(DataService.LoadProfile, player)
	end

	task.spawn(function()
		while not isShuttingDown do
			task.wait(AUTO_SAVE_INTERVAL_SEC)
			if isShuttingDown then
				break
			end
			for player in pairs(profiles) do
				if player.Parent then
					DataService.SaveProfile(player)
				end
			end
		end
	end)

	game:BindToClose(function()
		isShuttingDown = true
		local tasksRemaining = 0
		for player in pairs(profiles) do
			tasksRemaining += 1
			task.spawn(function()
				DataService.SaveProfile(player)
				tasksRemaining -= 1
			end)
		end
		local deadline = os.clock() + 8
		while tasksRemaining > 0 and os.clock() < deadline do
			task.wait(0.05)
		end
	end)
end

return DataService
