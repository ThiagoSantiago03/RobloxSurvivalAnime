--!strict
-- EconomyService.luau
-- Gerencia Ouro, Recorde de Wave e multiplicador 2x Ouro (Milestone 2.4 / Trilha B).
-- Sincroniza automaticamente com os atributos TotalGold e BestWave usados por RunLevelService (Trilha A).

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EconomyConfig = require(Shared.Config.EconomyConfig)

local DataService = require(script.Parent.DataService)

local EconomyService = {}

local initialized = false
local lastSyncedGold: { [Player]: number } = {}
local syncingGoldAttr: { [Player]: boolean } = {}
local doubleGoldCache: { [Player]: boolean } = {}
local playerConnections: { [Player]: { RBXScriptConnection } } = {}
local bestWaveCallbacks: { (Player, number) -> () } = {}
local killGoldCallbacks: { (Player, number) -> () } = {}

function EconomyService.OnBestWaveRecorded(cb: (Player, number) -> ())
	table.insert(bestWaveCallbacks, cb)
end

function EconomyService.OnKillGoldEarned(cb: (Player, number) -> ())
	table.insert(killGoldCallbacks, cb)
end

function EconomyService.GetTradeTokens(player: Player): number
	local profile = DataService.GetProfile(player)
	return if profile then (profile.tradeTokens or 0) else 0
end

function EconomyService.AddTradeTokens(player: Player, amount: number): boolean
	if type(amount) ~= "number" or amount <= 0 or math.floor(amount) ~= amount then
		return false
	end
	return DataService.UpdateProfile(player, function(p)
		p.tradeTokens = (p.tradeTokens or 0) + amount
		return true
	end)
end

function EconomyService.SpendTradeTokens(player: Player, amount: number): (boolean, string)
	if type(amount) ~= "number" or amount <= 0 or math.floor(amount) ~= amount then
		return false, "Quantidade de tokens inválida."
	end
	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "Perfil não carregado."
	end
	if (profile.tradeTokens or 0) < amount then
		return false, "Tokens de Troca insuficientes."
	end
	DataService.UpdateProfile(player, function(p)
		p.tradeTokens -= amount
		return true
	end)
	return true, "Token consumido."
end

local function setGoldAttributeSafe(player: Player, amount: number)
	syncingGoldAttr[player] = true
	lastSyncedGold[player] = amount
	player:SetAttribute("TotalGold", amount)
	syncingGoldAttr[player] = false
end

function EconomyService.HasDoubleGold(player: Player): boolean
	if doubleGoldCache[player] ~= nil then
		return doubleGoldCache[player]
	end
	local profile = DataService.GetProfile(player)
	return if profile then profile.hasDoubleGoldPass == true else false
end

function EconomyService.SetDoubleGoldOverride(player: Player, enabled: boolean)
	doubleGoldCache[player] = enabled
	player:SetAttribute("HasDoubleGoldPass", enabled)
	DataService.UpdateProfile(player, function(p)
		if p.hasDoubleGoldPass == enabled then
			return false
		end
		p.hasDoubleGoldPass = enabled
		return true
	end)
end

function EconomyService.GetGold(player: Player): number
	local profile = DataService.GetProfile(player)
	return if profile then profile.gold else 0
end

function EconomyService.AddGold(player: Player, baseAmount: number, applyDoubleGold: boolean?): number
	if type(baseAmount) ~= "number" or baseAmount <= 0 then
		return 0
	end

	local finalAmount = math.floor(baseAmount)
	if applyDoubleGold and EconomyService.HasDoubleGold(player) then
		finalAmount = finalAmount * EconomyConfig.DOUBLE_GOLD_MULTIPLIER
	end

	local newGold = 0
	local changed = DataService.UpdateProfile(player, function(p)
		p.gold += finalAmount
		newGold = p.gold
		return true
	end)

	if changed and player.Parent then
		setGoldAttributeSafe(player, newGold)
		return finalAmount
	end
	return 0
end

function EconomyService.SpendGold(player: Player, amount: number): (boolean, string)
	if type(amount) ~= "number" or amount <= 0 or math.floor(amount) ~= amount then
		return false, "Quantidade de ouro inválida."
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "Perfil não carregado."
	end

	if profile.gold < amount then
		return false, "Ouro insuficiente."
	end

	local newGold = 0
	DataService.UpdateProfile(player, function(p)
		p.gold -= amount
		newGold = p.gold
		return true
	end)

	if player.Parent then
		setGoldAttributeSafe(player, newGold)
	end
	return true, "Compra realizada!"
end

function EconomyService.RecordWaveProgress(player: Player, waveNumber: number): boolean
	if type(waveNumber) ~= "number" or waveNumber <= 0 then
		return false
	end

	local cleanWave = math.floor(waveNumber)
	local updated = false

	DataService.UpdateProfile(player, function(p)
		if cleanWave <= p.bestWaveRecord then
			return false
		end
		p.bestWaveRecord = cleanWave
		updated = true
		return true
	end)

	if updated and player.Parent then
		player:SetAttribute("BestWave", cleanWave)
		for _, cb in ipairs(bestWaveCallbacks) do
			task.spawn(cb, player, cleanWave)
		end
	end
	return updated
end

local function checkGamepassAsync(player: Player)
	local passId = EconomyConfig.GAMEPASS_IDS.DoubleGold
	if passId <= 0 then
		return
	end
	task.spawn(function()
		local ok, owns = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
		end)
		if ok and owns and player.Parent then
			EconomyService.SetDoubleGoldOverride(player, true)
		end
	end)
end

local function setupPlayerBridge(player: Player, profile: DataService.PlayerProfile)
	-- Limpa conexões antigas caso existam
	local oldConns = playerConnections[player]
	if oldConns then
		for _, c in ipairs(oldConns) do
			c:Disconnect()
		end
	end

	doubleGoldCache[player] = profile.hasDoubleGoldPass == true
	player:SetAttribute("HasDoubleGoldPass", doubleGoldCache[player])
	player:SetAttribute("BestWave", profile.bestWaveRecord)
	setGoldAttributeSafe(player, profile.gold)

	local conns: { RBXScriptConnection } = {}

	-- Escuta alterações de TotalGold vindas da Trilha A (RunLevelService.AddKillRewards)
	table.insert(conns, player:GetAttributeChangedSignal("TotalGold"):Connect(function()
		if syncingGoldAttr[player] then
			return
		end
		local attrGold = player:GetAttribute("TotalGold")
		if type(attrGold) ~= "number" then
			return
		end
		local prevGold = lastSyncedGold[player] or 0
		local delta = math.floor(attrGold - prevGold)
		if delta <= 0 then
			return
		end

		local bonus = 0
		if EconomyService.HasDoubleGold(player) then
			bonus = delta * (EconomyConfig.DOUBLE_GOLD_MULTIPLIER - 1)
		end
		local finalTotal = prevGold + delta + bonus

		DataService.UpdateProfile(player, function(p)
			p.gold = finalTotal
			return true
		end)

		if bonus > 0 then
			setGoldAttributeSafe(player, finalTotal)
		else
			lastSyncedGold[player] = finalTotal
		end

		for _, cb in ipairs(killGoldCallbacks) do
			task.spawn(cb, player, delta + bonus)
		end
	end))

	-- Escuta alterações de BestWave vindas da Trilha A
	table.insert(conns, player:GetAttributeChangedSignal("BestWave"):Connect(function()
		local bestAttr = player:GetAttribute("BestWave")
		if type(bestAttr) == "number" then
			EconomyService.RecordWaveProgress(player, bestAttr)
		end
	end))

	playerConnections[player] = conns
	checkGamepassAsync(player)
end

function EconomyService.Init()
	if initialized then
		return
	end
	initialized = true

	DataService.Init()
	DataService.OnProfileReady(setupPlayerBridge)

	local passId = EconomyConfig.GAMEPASS_IDS.DoubleGold
	if passId > 0 then
		MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, finishedPassId: number, wasPurchased: boolean)
			if wasPurchased and finishedPassId == passId and player.Parent then
				EconomyService.SetDoubleGoldOverride(player, true)
			end
		end)
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		local conns = playerConnections[player]
		if conns then
			for _, c in ipairs(conns) do
				c:Disconnect()
			end
			playerConnections[player] = nil
		end
		lastSyncedGold[player] = nil
		syncingGoldAttr[player] = nil
		doubleGoldCache[player] = nil
	end)
end

return EconomyService
