--!strict
-- RarityConfig.luau
-- Configuração oficial das 15 raridades por carta (DEC-018 / DEC-019).
-- Escala matemática alinhada com StarterLoadoutProvider (Trilha A).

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

local TIER_DEFS: { { id: string, name: string, color: Color3 } } = {
	{ id = "comum",        name = "Comum",        color = Color3.fromRGB(156, 163, 175) }, -- Tier 1
	{ id = "incomum",      name = "Incomum",      color = Color3.fromRGB(134, 239, 172) }, -- Tier 2
	{ id = "raro",         name = "Raro",         color = Color3.fromRGB(74, 222, 128) },  -- Tier 3
	{ id = "super_raro",   name = "Super Raro",   color = Color3.fromRGB(56, 189, 248) },  -- Tier 4
	{ id = "elite",        name = "Elite",        color = Color3.fromRGB(59, 130, 246) },  -- Tier 5
	{ id = "epico",        name = "Épico",        color = Color3.fromRGB(99, 102, 241) },  -- Tier 6
	{ id = "lendario",     name = "Lendário",     color = Color3.fromRGB(168, 85, 247) },  -- Tier 7
	{ id = "mitico",       name = "Mítico",       color = Color3.fromRGB(217, 70, 239) },  -- Tier 8
	{ id = "ancestral",    name = "Ancestral",    color = Color3.fromRGB(244, 114, 182) }, -- Tier 9
	{ id = "secreto",      name = "Secreto",      color = Color3.fromRGB(251, 146, 60) },  -- Tier 10
	{ id = "celestial",    name = "Celestial",    color = Color3.fromRGB(245, 158, 11) },  -- Tier 11
	{ id = "divino",       name = "Divino",       color = Color3.fromRGB(250, 204, 21) },  -- Tier 12
	{ id = "supremo",      name = "Supremo",      color = Color3.fromRGB(239, 68, 68) },   -- Tier 13
	{ id = "cosmico",      name = "Cósmico",      color = Color3.fromRGB(244, 63, 94) },   -- Tier 14
	{ id = "transcendente",name = "Transcendente",color = Color3.fromRGB(34, 211, 238) },  -- Tier 15
}

local TIERS: { RarityInfo } = {}

for tier = 1, RarityConfig.MAX_TIER do
	local def = TIER_DEFS[tier]
	local info: RarityInfo = {
		tier = tier,
		id = if def then def.id else string.format("tier_%02d", tier),
		displayName = if def then def.name else string.format("Raridade %d", tier),
		damageMultiplier = StarterLoadoutProvider.GetRarityDamageMultiplier(tier),
		cooldownFactor = StarterLoadoutProvider.GetRarityCooldownFactor(tier),
		color = if def then def.color else Color3.fromRGB(255, 255, 255),
		isPlaceholderName = (def == nil),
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
