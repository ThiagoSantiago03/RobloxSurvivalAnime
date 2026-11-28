--!strict
-- LeaderboardService.luau
-- Ranking global de Maior Wave via OrderedDataStore + atualização no Hub (Milestone 4.5 / Trilha B).
-- NOTA [OPEN-004]: Entrega automática de prêmios aos Top 3-5 aguarda definição do Administrador.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)

local LeaderboardService = {}

export type LeaderboardEntry = {
	rank: number,
	userId: number,
	displayName: string,
	bestWave: number,
}

local ORDERED_STORE_NAME = "SobrevivenciaDeAnime_BestWave_v1"
local REFRESH_INTERVAL_SEC = 30
local MAX_ENTRIES = 10

local initialized = false
local orderedStore: OrderedDataStore? = nil
local useMockFallback = false
local mockScores: { [string]: number } = {}
local nameCache: { [number]: string } = {}
local cachedTop: { LeaderboardEntry } = {}
local lastFetchTime = 0

local function resolveDisplayName(userId: number): string
	if nameCache[userId] then
		return nameCache[userId]
	end
	local online = Players:GetPlayerByUserId(userId)
	if online then
		nameCache[userId] = online.DisplayName
		return online.DisplayName
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and type(name) == "string" and name ~= "" then
		nameCache[userId] = name
		return name
	end
	return `Jogador #{userId}`
end

local function updateHubMonumentText(entries: { LeaderboardEntry })
	local map = Workspace:FindFirstChild("Map")
	local hub = if map then map:FindFirstChild("HubCentral") else nil
	local plaza = if hub then hub:FindFirstChild("HubPlaza") else nil
	local monument = if plaza then plaza:FindFirstChild("LeaderboardMonument") else nil
	local label = if monument then monument:FindFirstChild("StationLabel") else nil
	local frame = if label then label:FindFirstChild("Frame") else nil
	local subtitle = if frame then frame:FindFirstChild("Subtitle") else nil
	if subtitle and subtitle:IsA("TextLabel") then
		if #entries == 0 then
			subtitle.Text = "Sem recordes ainda — Inicie uma Run!"
		else
			local top1 = entries[1]
			local parts = { `#1 {top1.displayName} (W{top1.bestWave})` }
			if entries[2] then
				table.insert(parts, `#2 {entries[2].displayName} (W{entries[2].bestWave})`)
			end
			if entries[3] then
				table.insert(parts, `#3 {entries[3].displayName} (W{entries[3].bestWave})`)
			end
			subtitle.Text = table.concat(parts, " • ")
		end
	end
end

function LeaderboardService.SubmitScore(userId: number, bestWave: number)
	if type(userId) ~= "number" or type(bestWave) ~= "number" or bestWave <= 0 then
		return
	end
	local cleanWave = math.floor(bestWave)
	local key = tostring(userId)

	if useMockFallback or not orderedStore then
		local prev = mockScores[key] or 0
		if cleanWave > prev then
			mockScores[key] = cleanWave
		end
		return
	end

	local store = orderedStore :: OrderedDataStore
	local ok, err = pcall(function()
		store:UpdateAsync(key, function(oldVal: any)
			local prev = if type(oldVal) == "number" then oldVal else 0
			return math.max(prev, cleanWave)
		end)
	end)

	if not ok then
		local errStr = tostring(err)
		if RunService:IsStudio() and (
			string.find(errStr, "Studio access to APIs is not allowed", 1, true)
			or string.find(errStr, "StudioAccessToApisNotAllowed", 1, true)
		) then
			useMockFallback = true
		end
		local prev = mockScores[key] or 0
		if cleanWave > prev then
			mockScores[key] = cleanWave
		end
	end
end

function LeaderboardService.RefreshTop(force: boolean?): { LeaderboardEntry }
	local now = os.clock()
	if not force and #cachedTop > 0 and (now - lastFetchTime) < REFRESH_INTERVAL_SEC then
		return cachedTop
	end
	lastFetchTime = now

	local list: { LeaderboardEntry } = {}

	if not useMockFallback and orderedStore then
		local store = orderedStore :: OrderedDataStore
		local ok, pages = pcall(function()
			return store:GetSortedAsync(false, MAX_ENTRIES)
		end)
		if ok and pages then
			local currentPage = pages:GetCurrentPage()
			for rank, item in ipairs(currentPage) do
				local uid = tonumber(item.key) or 0
				local waveVal = tonumber(item.value) or 0
				if uid > 0 and waveVal > 0 then
					table.insert(list, {
						rank = rank,
						userId = uid,
						displayName = resolveDisplayName(uid),
						bestWave = waveVal,
					})
				end
			end
		else
			local errStr = tostring(pages)
			if RunService:IsStudio() and (
				string.find(errStr, "Studio access to APIs is not allowed", 1, true)
				or string.find(errStr, "StudioAccessToApisNotAllowed", 1, true)
			) then
				useMockFallback = true
			end
		end
	end

	if useMockFallback or #list == 0 then
		local temp: { { userId: number, bestWave: number } } = {}
		for key, waveVal in pairs(mockScores) do
			local uid = tonumber(key)
			if uid and waveVal > 0 then
				table.insert(temp, { userId = uid, bestWave = waveVal })
			end
		end
		table.sort(temp, function(a, b)
			return a.bestWave > b.bestWave
		end)
		for rank = 1, math.min(MAX_ENTRIES, #temp) do
			local row = temp[rank]
			table.insert(list, {
				rank = rank,
				userId = row.userId,
				displayName = resolveDisplayName(row.userId),
				bestWave = row.bestWave,
			})
		end
	end

	cachedTop = list
	updateHubMonumentText(list)
	return list
end

function LeaderboardService.GetSnapshotForPlayer(player: Player): { entries: { LeaderboardEntry }, myBestWave: number, myRank: number? }
	local entries = LeaderboardService.RefreshTop(false)
	local profile = DataService.GetProfile(player)
	local myBest = if profile then (profile.bestWaveRecord or 0) else 0
	local myRank: number? = nil
	for _, entry in ipairs(entries) do
		if entry.userId == player.UserId then
			myRank = entry.rank
			break
		end
	end
	return {
		entries = entries,
		myBestWave = myBest,
		myRank = myRank,
	}
end

function LeaderboardService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()

	local okStore, storeOrErr = pcall(function()
		return DataStoreService:GetOrderedDataStore(ORDERED_STORE_NAME)
	end)
	if okStore and storeOrErr then
		orderedStore = storeOrErr
	else
		useMockFallback = true
	end

	DataService.OnProfileReady(function(player: Player, profile: DataService.PlayerProfile)
		nameCache[player.UserId] = player.DisplayName
		if (profile.bestWaveRecord or 0) > 0 then
			LeaderboardService.SubmitScore(player.UserId, profile.bestWaveRecord)
		end
	end)

	EconomyService.OnBestWaveRecorded(function(player: Player, bestWave: number)
		LeaderboardService.SubmitScore(player.UserId, bestWave)
		local entries = LeaderboardService.RefreshTop(true)
		TrilhaBRemotes.GetEvent("LeaderboardUpdated"):FireAllClients(entries)
	end)

	local getFn = TrilhaBRemotes.GetFunction("GetLeaderboard")
	getFn.OnServerInvoke = function(player: Player)
		return LeaderboardService.GetSnapshotForPlayer(player)
	end

	task.spawn(function()
		while true do
			LeaderboardService.RefreshTop(true)
			task.wait(REFRESH_INTERVAL_SEC)
		end
	end)
end

return LeaderboardService
