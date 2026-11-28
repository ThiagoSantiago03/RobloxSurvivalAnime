--!strict
-- RarityConfig.luau
-- Configuração das ~15 raridades por carta (DEC-018).
-- NOTA [OPEN-002]: Os nomes definitivos dos Tiers 2..15 e taxas de drop aguardam validação do Administrador.
-- A curva matemática segue exatamente as fórmulas já alinhadas com StarterLoadoutProvider (Trilha A).

local GameConstants = require(script.Parent.GameConstants)
local StarterLoadoutProvider = require(script.Parent.StarterLoadoutProvider)

export type RarityInfo = {
	tier: number,
	id: string,
	displayName: string,
	damageMultiplier: number,
	cooldownFactor: number,
	color: Color3,
	isPlaceholderName: boolean,
}

local RarityConfig = {}

RarityConfig.MAX_TIER = GameConstants.TARGET_RARITY_COUNT

-- Paleta progressiva de cores para os 15 tiers (do comum cinza ao prismático/celestial)
local TIER_COLORS: { Color3 } = {
	Color3.fromRGB(156, 163, 175), -- Tier 1 (Comum)
	Color3.fromRGB(134, 239, 172), -- Tier 2
	Color3.fromRGB(74, 222, 128),  -- Tier 3
	Color3.fromRGB(56, 189, 248),  -- Tier 4
	Color3.fromRGB(59, 130, 246),  -- Tier 5
	Color3.fromRGB(99, 102, 241),  -- Tier 6
	Color3.fromRGB(168, 85, 247),  -- Tier 7
	Color3.fromRGB(217, 70, 239),  -- Tier 8
	Color3.fromRGB(244, 114, 182), -- Tier 9
	Color3.fromRGB(251, 146, 60),  -- Tier 10
	Color3.fromRGB(245, 158, 11),  -- Tier 11
	Color3.fromRGB(250, 204, 21),  -- Tier 12
	Color3.fromRGB(239, 68, 68),   -- Tier 13
	Color3.fromRGB(244, 63, 94),   -- Tier 14
	Color3.fromRGB(34, 211, 238),  -- Tier 15 (Máxima)
}

local TIERS: { RarityInfo } = {}

for tier = 1, RarityConfig.MAX_TIER do
	local isFirst = (tier == 1)
	local info: RarityInfo = {
		tier = tier,
		id = if isFirst then "comum" else string.format("tier_%02d", tier),
		displayName = if isFirst then "Comum" else string.format("Raridade %d", tier),
		damageMultiplier = StarterLoadoutProvider.GetRarityDamageMultiplier(tier),
		cooldownFactor = StarterLoadoutProvider.GetRarityCooldownFactor(tier),
		color = TIER_COLORS[tier] or Color3.fromRGB(255, 255, 255),
		isPlaceholderName = not isFirst,
	}
	TIERS[tier] = table.freeze(info)
end

table.freeze(TIERS)

function RarityConfig.IsValidTier(tier: number): boolean
	return type(tier) == "number"
		and math.floor(tier) == tier
		and tier >= 1
		and tier <= RarityConfig.MAX_TIER
end

function RarityConfig.GetTier(tier: number): RarityInfo?
	if not RarityConfig.IsValidTier(tier) then
		return nil
	end
	return TIERS[tier]
end

function RarityConfig.GetNextTier(tier: number): number?
	if not RarityConfig.IsValidTier(tier) or tier >= RarityConfig.MAX_TIER then
		return nil
	end
	return tier + 1
end

function RarityConfig.IsMaxTier(tier: number): boolean
	return tier == RarityConfig.MAX_TIER
end

function RarityConfig.GetAllTiers(): { RarityInfo }
	return TIERS
end

return table.freeze(RarityConfig)
