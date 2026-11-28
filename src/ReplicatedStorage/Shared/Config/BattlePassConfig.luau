--!strict
-- BattlePassConfig.luau
-- Passe de Batalha Sazonal (Trilha Grátis + Trilha Paga/Premium) — GDD §10 / Milestone 4.2.
-- NOTA: Recompensas sazonais finais e preço Robux do Passe Premium calibráveis com o Administrador.

export type PassReward = {
	rewardType: "Gold" | "CommonPack" | "TradeToken" | "Card",
	amount: number,
	cardId: string?,
	rarityTier: number?,
	label: string,
}

export type PassTierDefinition = {
	tier: number,
	freeReward: PassReward?,
	premiumReward: PassReward?,
}

local BattlePassConfig = {}

BattlePassConfig.SEASON_ID = 1
BattlePassConfig.SEASON_NAME = "Temporada 1: Despertar"
BattlePassConfig.XP_PER_TIER = 100
BattlePassConfig.MAX_TIER = 10
BattlePassConfig.PREMIUM_PRODUCT_ID = 0 -- TODO: preencher na Fase 4 (MonetizationService)

local TIERS: { PassTierDefinition } = {
	{
		tier = 1,
		freeReward = { rewardType = "Gold", amount = 100, label = "100 Ouro" },
		premiumReward = { rewardType = "Gold", amount = 250, label = "250 Ouro" },
	},
	{
		tier = 2,
		freeReward = { rewardType = "CommonPack", amount = 1, label = "1x Pacote Comum" },
		premiumReward = { rewardType = "CommonPack", amount = 2, label = "2x Pacotes Comuns" },
	},
	{
		tier = 3,
		freeReward = { rewardType = "Gold", amount = 150, label = "150 Ouro" },
		premiumReward = { rewardType = "TradeToken", amount = 1, label = "1x Token de Troca" },
	},
	{
		tier = 4,
		freeReward = { rewardType = "Gold", amount = 200, label = "200 Ouro" },
		premiumReward = { rewardType = "Card", amount = 1, cardId = "naruto", rarityTier = 4, label = "Naruto (Super Raro)" },
	},
	{
		tier = 5,
		freeReward = { rewardType = "CommonPack", amount = 1, label = "1x Pacote Comum" },
		premiumReward = { rewardType = "Gold", amount = 500, label = "500 Ouro" },
	},
	{
		tier = 6,
		freeReward = { rewardType = "Gold", amount = 250, label = "250 Ouro" },
		premiumReward = { rewardType = "CommonPack", amount = 3, label = "3x Pacotes Comuns" },
	},
	{
		tier = 7,
		freeReward = { rewardType = "CommonPack", amount = 1, label = "1x Pacote Comum" },
		premiumReward = { rewardType = "TradeToken", amount = 1, label = "1x Token de Troca" },
	},
	{
		tier = 8,
		freeReward = { rewardType = "Gold", amount = 300, label = "300 Ouro" },
		premiumReward = { rewardType = "Card", amount = 1, cardId = "tanjiro", rarityTier = 5, label = "Tanjiro (Elite)" },
	},
	{
		tier = 9,
		freeReward = { rewardType = "CommonPack", amount = 2, label = "2x Pacotes Comuns" },
		premiumReward = { rewardType = "Gold", amount = 800, label = "800 Ouro" },
	},
	{
		tier = 10,
		freeReward = { rewardType = "CommonPack", amount = 3, label = "3x Pacotes Comuns" },
		premiumReward = { rewardType = "Card", amount = 1, cardId = "gojo", rarityTier = 7, label = "Gojo (Lendário)" },
	},
}

for _, t in ipairs(TIERS) do
	if t.freeReward then
		table.freeze(t.freeReward)
	end
	if t.premiumReward then
		table.freeze(t.premiumReward)
	end
	table.freeze(t)
end
table.freeze(TIERS)

function BattlePassConfig.GetTierForXP(xp: number): number
	local cleanXp = math.max(0, math.floor(xp))
	return math.min(BattlePassConfig.MAX_TIER, math.floor(cleanXp / BattlePassConfig.XP_PER_TIER) + 1)
end

function BattlePassConfig.GetTierDefinition(tier: number): PassTierDefinition?
	if type(tier) ~= "number" or tier < 1 or tier > #TIERS then
		return nil
	end
	return TIERS[tier]
end

function BattlePassConfig.GetAllTiers(): { PassTierDefinition }
	return TIERS
end

return table.freeze(BattlePassConfig)
