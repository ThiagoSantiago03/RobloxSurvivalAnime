--!strict
-- CardCatalog.luau
-- Catálogo oficial de personagens/cartas (Trilha B).
-- Alinhado com GDD.md §3/§4, arquitetura_jogo.html e StarterLoadoutProvider (Trilha A).
-- Contém inicialmente os 5 personagens demonstrativos aprovados; preparado para escalar até 50.

local GameTypes = require(script.Parent.Parent.Types.GameTypes)
local RarityConfig = require(script.Parent.RarityConfig)

export type CardDefinition = {
	id: string,
	displayName: string,
	anime: string,
	skillName: string,
	attackStyle: GameTypes.AttackStyle,
	baseDamage: number,
	baseCooldownSec: number,
	rangeStuds: number,
	aoeRadius: number?,
	vfxColor: Color3,
	description: string,
}

local CardCatalog = {}

local DEFINITIONS: { CardDefinition } = {
	{
		id = "goku",
		displayName = "Goku",
		anime = "Dragon Ball",
		skillName = "Kamehameha",
		attackStyle = "Ranged",
		baseDamage = 24,
		baseCooldownSec = 1.85,
		rangeStuds = 55,
		aoeRadius = 6,
		vfxColor = Color3.fromRGB(56, 189, 248),
		description = "Dispara um Kamehameha automático na direção do inimigo mais próximo.",
	},
	{
		id = "naruto",
		displayName = "Naruto",
		anime = "Naruto",
		skillName = "Rasengan",
		attackStyle = "Melee",
		baseDamage = 22,
		baseCooldownSec = 1.80,
		rangeStuds = 16,
		aoeRadius = 8,
		vfxColor = Color3.fromRGB(96, 165, 250),
		description = "Explode um Rasengan de impacto no inimigo mais próximo em curta distância.",
	},
	{
		id = "luffy",
		displayName = "Luffy",
		anime = "One Piece",
		skillName = "Gomu Gatling",
		attackStyle = "Melee",
		baseDamage = 20,
		baseCooldownSec = 1.50,
		rangeStuds = 18,
		aoeRadius = 6,
		vfxColor = Color3.fromRGB(248, 113, 113),
		description = "Rajada rápida de socos corpo a corpo no alvo mais próximo.",
	},
	{
		id = "gojo",
		displayName = "Gojo",
		anime = "Jujutsu Kaisen",
		skillName = "Vazio Roxo",
		attackStyle = "AoE",
		baseDamage = 32,
		baseCooldownSec = 2.80,
		rangeStuds = 45,
		aoeRadius = 16,
		vfxColor = Color3.fromRGB(168, 85, 247),
		description = "Libera uma esfera de energia roxa causando dano em área.",
	},
	{
		id = "tanjiro",
		displayName = "Tanjiro",
		anime = "Demon Slayer",
		skillName = "Hinokami Kagura",
		attackStyle = "Melee",
		baseDamage = 24,
		baseCooldownSec = 1.90,
		rangeStuds = 20,
		aoeRadius = 9,
		vfxColor = Color3.fromRGB(251, 146, 60),
		description = "Corte flamejante em arco ao redor dos inimigos próximos.",
	},
}

local BY_ID: { [string]: CardDefinition } = {}

for _, def in ipairs(DEFINITIONS) do
	table.freeze(def)
	BY_ID[def.id] = def
end

table.freeze(DEFINITIONS)
table.freeze(BY_ID)

function CardCatalog.GetCard(cardId: string): CardDefinition?
	return BY_ID[cardId]
end

function CardCatalog.HasCard(cardId: string): boolean
	return BY_ID[cardId] ~= nil
end

function CardCatalog.GetAllCards(): { CardDefinition }
	return DEFINITIONS
end

function CardCatalog.GetTotalCardCount(): number
	return #DEFINITIONS
end

function CardCatalog.ComputeStats(cardId: string, rarityTier: number): (number?, number?)
	local def = BY_ID[cardId]
	local rarity = RarityConfig.GetTier(rarityTier)
	if not def or not rarity then
		return nil, nil
	end

	local scaledDamage = math.round(def.baseDamage * rarity.damageMultiplier)
	local scaledCooldown = math.max(0.25, math.round(def.baseCooldownSec * rarity.cooldownFactor * 100) / 100)
	return scaledDamage, scaledCooldown
end

-- Constrói o CardSkillSlot exatamente no formato esperado pela Trilha A (GameTypes.CardSkillSlot).
-- IMPORTANTE: AutoCastService (Trilha A) aplica GetRarityDamageMultiplier e GetRarityCooldownFactor sobre baseDamage/cooldownSec,
-- portanto este slot retorna os valores BASE (Tier 1) da carta para evitar multiplicação dupla.
function CardCatalog.BuildSkillSlot(cardId: string, rarityTier: number): GameTypes.CardSkillSlot?
	local def = BY_ID[cardId]
	local rarity = RarityConfig.GetTier(rarityTier)
	if not def or not rarity then
		return nil
	end

	return {
		cardId = def.id,
		displayName = def.displayName,
		skillName = def.skillName,
		rarityTier = rarity.tier,
		attackStyle = def.attackStyle,
		baseDamage = def.baseDamage,
		cooldownSec = def.baseCooldownSec,
		rangeStuds = def.rangeStuds,
		aoeRadius = def.aoeRadius,
		vfxColor = def.vfxColor,
	}
end

return table.freeze(CardCatalog)
