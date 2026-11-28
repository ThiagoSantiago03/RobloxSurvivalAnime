--!strict
-- PackGachaService.luau
-- Abertura de pacotes (Inicial grátis, Comum por Ouro, Ultimate Robux), Multi-Open e Pity (Milestone 3.3 / Trilha B).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local PackConfig = require(Shared.Config.PackConfig)
local RarityConfig = require(Shared.Config.RarityConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DropTables = require(ServerStorage:WaitForChild("ServerConfig"):WaitForChild("DropTables"))

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local IndexService = require(script.Parent.IndexService)

local PackGachaService = {}

export type OpenedCardResult = {
	uid: string,
	cardId: string,
	displayName: string,
	skillName: string,
	rarityTier: number,
	rarityName: string,
	isNewIndex: boolean,
	triggeredPity: string?,
}

export type PackOpenResponse = {
	success: boolean,
	message: string,
	packId: string?,
	results: { OpenedCardResult }?,
	pityCount: number?,
}

local initialized = false
local activeOpens: { [Player]: boolean } = {}
local openedCallbacks: { (Player, string, number) -> () } = {}

function PackGachaService.OnPacksOpened(cb: (Player, string, number) -> ())
	table.insert(openedCallbacks, cb)
end

local function rollSingleCardIntoProfile(
	profile: DataService.PlayerProfile,
	packId: string,
	countForPity: boolean
): OpenedCardResult
	local minTier: number? = nil
	local pityTag: string? = nil

	if countForPity then
		local currentPity = (profile.pityCounters.comum or 0) + 1
		if currentPity >= PackConfig.HARD_PITY_STEP then
			minTier = PackConfig.HARD_PITY_MIN_TIER
			pityTag = "HardPity100"
			profile.pityCounters.comum = 0
		elseif (currentPity % PackConfig.SOFT_PITY_STEP) == 0 then
			minTier = PackConfig.SOFT_PITY_MIN_TIER
			pityTag = "SoftPity25"
			profile.pityCounters.comum = currentPity
		else
			profile.pityCounters.comum = currentPity
		end
	end

	local tier = DropTables.RollRarityTier(packId, minTier)
	local cardId = DropTables.RollCardId()

	local instance: DataService.CardInstance = {
		uid = DataService.GenerateCardUid(),
		cardId = cardId,
		rarityTier = tier,
		obtainedAt = os.time(),
	}
	table.insert(profile.cardsInventory, instance)

	local indexKey = IndexService.MakeKey(cardId, tier)
	local isNew = not profile.unlockedIndex[indexKey]
	profile.unlockedIndex[indexKey] = true

	local def = CardCatalog.GetCard(cardId)
	local rarity = RarityConfig.GetTier(tier)

	return {
		uid = instance.uid,
		cardId = cardId,
		displayName = if def then def.displayName else cardId,
		skillName = if def then def.skillName else "",
		rarityTier = tier,
		rarityName = if rarity then rarity.displayName else `Tier {tier}`,
		isNewIndex = isNew,
		triggeredPity = pityTag,
	}
end

function PackGachaService.GrantStarterPackIfNeeded(player: Player): PackOpenResponse
	local profile = DataService.GetProfile(player)
	if not profile then
		return { success = false, message = "Perfil não carregado." }
	end

	if profile.hasStarterPack then
		return { success = false, message = "Pacote inicial já resgatado." }
	end

	local grantedResult: OpenedCardResult? = nil

	DataService.UpdateProfile(player, function(p)
		if p.hasStarterPack then
			return false
		end
		p.hasStarterPack = true
		local cardRes = rollSingleCardIntoProfile(p, "starter", false)
		grantedResult = cardRes

		-- Equipa automaticamente no Slot 1 se a mão estiver vazia (GDD §2.1)
		if #p.equippedLoadout == 0 then
			table.insert(p.equippedLoadout, cardRes.uid)
		end
		return true
	end)

	if not grantedResult then
		return { success = false, message = "Pacote inicial já resgatado." }
	end

	local resList = { grantedResult :: OpenedCardResult }
	if player.Parent then
		local ev = TrilhaBRemotes.GetEvent("StarterPackGranted")
		ev:FireClient(player, resList[1])
	end

	return {
		success = true,
		message = "Pacote Comum Inicial aberto!",
		packId = "starter",
		results = resList,
		pityCount = profile.pityCounters.comum or 0,
	}
end

function PackGachaService.BuyAndOpenPack(player: Player, packId: string, count: number): PackOpenResponse
	if activeOpens[player] then
		return { success = false, message = "Abertura em andamento. Aguarde." }
	end

	if type(packId) ~= "string" then
		return { success = false, message = "Pacote inválido." }
	end

	local pack = PackConfig.GetPack(packId)
	if not pack then
		return { success = false, message = "Pacote não encontrado." }
	end

	if pack.id == "starter" then
		return PackGachaService.GrantStarterPackIfNeeded(player)
	end

	if pack.currency == "Robux" then
		return {
			success = false,
			message = "Pacote Ultimate usa compra em Robux (ProcessReceipt na Fase 4).",
		}
	end

	if not PackConfig.IsValidMultiCount(packId, count) then
		return { success = false, message = "Quantidade inválida (use 1x, 3x ou 10x)." }
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return { success = false, message = "Perfil não carregado." }
	end

	local totalCost = pack.goldCost * count
	if profile.gold < totalCost then
		return {
			success = false,
			message = string.format("Ouro insuficiente! Precisa de %d Ouro.", totalCost),
		}
	end

	activeOpens[player] = true
	local response: PackOpenResponse = { success = false, message = "Erro ao abrir pacote." }

	local ok, err = pcall(function()
		local spentOk, spendMsg = EconomyService.SpendGold(player, totalCost)
		if not spentOk then
			response = { success = false, message = spendMsg }
			return
		end

		local results: { OpenedCardResult } = {}
		DataService.UpdateProfile(player, function(p)
			for _ = 1, count do
				local cardRes = rollSingleCardIntoProfile(p, packId, pack.supportsPity)
				table.insert(results, cardRes)
			end
			return true
		end)

		response = {
			success = true,
			message = string.format("%s (%dx) aberto!", pack.displayName, count),
			packId = packId,
			results = results,
			pityCount = profile.pityCounters.comum or 0,
		}
		for _, cb in ipairs(openedCallbacks) do
			task.spawn(cb, player, packId, count)
		end
	end)

	activeOpens[player] = nil

	if not ok then
		warn("[PackGachaService] Erro ao abrir pacote: " .. tostring(err))
		return { success = false, message = "Erro interno ao abrir pacote." }
	end

	return response
end

-- Usado futuramente por MonetizationService (ProcessReceipt) após validar compra em Robux
function PackGachaService.GrantPaidPack(player: Player, packId: string, count: number): PackOpenResponse
	local pack = PackConfig.GetPack(packId)
	local profile = DataService.GetProfile(player)
	if not pack or not profile or count < 1 then
		return { success = false, message = "Pacote ou perfil inválido." }
	end

	local results: { OpenedCardResult } = {}
	DataService.UpdateProfile(player, function(p)
		for _ = 1, count do
			table.insert(results, rollSingleCardIntoProfile(p, packId, pack.supportsPity))
		end
		return true
	end)

	for _, cb in ipairs(openedCallbacks) do
		task.spawn(cb, player, packId, count)
	end

	return {
		success = true,
		message = string.format("%s (%dx) entregue!", pack.displayName, count),
		packId = packId,
		results = results,
		pityCount = profile.pityCounters.comum or 0,
	}
end

function PackGachaService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()
	IndexService.Init()

	-- Entrega automaticamente o 1º Pacote Comum Inicial quando o novo jogador carrega o perfil (GDD §2.1)
	DataService.OnProfileReady(function(player: Player, profile: DataService.PlayerProfile)
		if not profile.hasStarterPack then
			PackGachaService.GrantStarterPackIfNeeded(player)
		end
	end)

	local claimStarterFn = TrilhaBRemotes.GetFunction("ClaimStarterPack")
	claimStarterFn.OnServerInvoke = function(player: Player)
		return PackGachaService.GrantStarterPackIfNeeded(player)
	end

	local buyFn = TrilhaBRemotes.GetFunction("BuyAndOpenPack")
	buyFn.OnServerInvoke = function(player: Player, packId: any, count: any)
		return PackGachaService.BuyAndOpenPack(player, packId, count)
	end
end

return PackGachaService
