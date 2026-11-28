--!strict
-- BattlePassService.luau
-- Passe de Batalha Sazonal (Trilha Grátis + Trilha Paga/Premium) — Milestone 4.2 / Trilha B.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BattlePassConfig = require(Shared.Config.BattlePassConfig)
local CardCatalog = require(Shared.Config.CardCatalog)
local RarityConfig = require(Shared.Config.RarityConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local IndexService = require(script.Parent.IndexService)
local PackGachaService = require(script.Parent.PackGachaService)

local BattlePassService = {}

local initialized = false

local function ensureCurrentSeason(profile: DataService.PlayerProfile)
	if profile.battlePassData.seasonId ~= BattlePassConfig.SEASON_ID then
		profile.battlePassData = {
			seasonId = BattlePassConfig.SEASON_ID,
			xp = 0,
			isPremium = false,
			claimedFree = {},
			claimedPremium = {},
		}
	end
end

function BattlePassService.AddXP(player: Player, amount: number): boolean
	if type(amount) ~= "number" or amount <= 0 then
		return false
	end
	local cleanXp = math.floor(amount)
	return DataService.UpdateProfile(player, function(p)
		ensureCurrentSeason(p)
		p.battlePassData.xp += cleanXp
		return true
	end)
end

function BattlePassService.GrantPremium(player: Player): boolean
	return DataService.UpdateProfile(player, function(p)
		ensureCurrentSeason(p)
		if p.battlePassData.isPremium then
			return false
		end
		p.battlePassData.isPremium = true
		return true
	end)
end

local function deliverReward(player: Player, reward: BattlePassConfig.PassReward): (boolean, string)
	if reward.rewardType == "Gold" then
		EconomyService.AddGold(player, reward.amount, false)
		return true, `Recebeu {reward.label}!`
	elseif reward.rewardType == "TradeToken" then
		EconomyService.AddTradeTokens(player, reward.amount)
		return true, `Recebeu {reward.label}!`
	elseif reward.rewardType == "CommonPack" then
		local res = PackGachaService.GrantPaidPack(player, "comum", reward.amount)
		if not res.success then
			return false, res.message
		end
		return true, `Abriu {reward.label} do Passe!`
	elseif reward.rewardType == "Card" and reward.cardId and reward.rarityTier then
		if not CardCatalog.HasCard(reward.cardId) or not RarityConfig.IsValidTier(reward.rarityTier) then
			return false, "Carta do Passe inválida."
		end
		DataService.AddCardInstance(player, reward.cardId, reward.rarityTier)
		IndexService.Unlock(player, reward.cardId, reward.rarityTier)
		return true, `Recebeu {reward.label}!`
	end
	return false, "Tipo de recompensa desconhecido."
end

function BattlePassService.ClaimReward(player: Player, tier: number, track: string): (boolean, string)
	if type(tier) ~= "number" or math.floor(tier) ~= tier then
		return false, "Nível do Passe inválido."
	end
	if track ~= "Free" and track ~= "Premium" then
		return false, "Trilha inválida."
	end

	local tierDef = BattlePassConfig.GetTierDefinition(tier)
	if not tierDef then
		return false, "Nível do Passe não encontrado."
	end

	local reward = if track == "Free" then tierDef.freeReward else tierDef.premiumReward
	if not reward then
		return false, "Sem recompensa neste nível."
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "Perfil não carregado."
	end

	ensureCurrentSeason(profile)

	local unlockedTier = BattlePassConfig.GetTierForXP(profile.battlePassData.xp)
	if tier > unlockedTier then
		return false, `Alcance o nível {tier} do Passe para resgatar.`
	end

	if track == "Premium" and not profile.battlePassData.isPremium then
		return false, "Passe Premium necessário para a trilha paga."
	end

	local key = tostring(tier)
	local claimedMap = if track == "Free" then profile.battlePassData.claimedFree else profile.battlePassData.claimedPremium
	if claimedMap[key] then
		return false, "Recompensa já resgatada."
	end

	local marked = DataService.UpdateProfile(player, function(p)
		local targetMap = if track == "Free" then p.battlePassData.claimedFree else p.battlePassData.claimedPremium
		if targetMap[key] then
			return false
		end
		targetMap[key] = true
		return true
	end)

	if not marked then
		return false, "Recompensa já resgatada."
	end

	local ok, msg = deliverReward(player, reward)
	return ok, msg
end

function BattlePassService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()
	IndexService.Init()
	PackGachaService.Init()

	local claimFn = TrilhaBRemotes.GetFunction("ClaimBattlePassReward")
	claimFn.OnServerInvoke = function(player: Player, tier: any, track: any)
		local ok, msg = BattlePassService.ClaimReward(player, tier, track)
		return { success = ok, message = msg }
	end
end

return BattlePassService
