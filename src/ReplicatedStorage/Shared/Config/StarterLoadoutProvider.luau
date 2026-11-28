--!strict
-- StarterLoadoutProvider.luau
-- Interface ponte da Trilha A para obter os até 5 slots equipados do jogador.
-- Quando a Trilha B implementar CardCatalog/LoadoutService, basta conectar o provider aqui.

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

local StarterLoadoutProvider = {}

-- Fórmula de escalonamento para ~15 raridades (DEC-018) enquanto Trilha B finaliza nomes/taxas exatas
function StarterLoadoutProvider.GetRarityDamageMultiplier(rarityTier: number): number
	local tier = math.clamp(math.floor(rarityTier), 1, 15)
	return 1 + (tier - 1) * 0.45
end

function StarterLoadoutProvider.GetRarityCooldownFactor(rarityTier: number): number
	local tier = math.clamp(math.floor(rarityTier), 1, 15)
	return math.max(0.45, 1 - (tier - 1) * 0.035)
end

-- Loadout inicial padrão: Goku (Tier 1 - Comum) conforme GDD.md §2.1 e §2.2
function StarterLoadoutProvider.GetDefaultStarterSlot(): GameTypes.CardSkillSlot
	return {
		cardId = "goku",
		displayName = "Goku",
		skillName = "Kamehameha",
		rarityTier = 1,
		attackStyle = "Ranged",
		baseDamage = 24,
		cooldownSec = 1.85,
		rangeStuds = 55,
		aoeRadius = 6,
		vfxColor = Color3.fromRGB(56, 189, 248),
	}
end

local externalProvider: ((Player) -> { GameTypes.CardSkillSlot })? = nil

function StarterLoadoutProvider.RegisterExternalProvider(fn: (Player) -> { GameTypes.CardSkillSlot })
	externalProvider = fn
end

function StarterLoadoutProvider.GetPlayerEquippedSlots(player: Player): { GameTypes.CardSkillSlot }
	if externalProvider then
		return externalProvider(player)
	end
	return { StarterLoadoutProvider.GetDefaultStarterSlot() }
end

return StarterLoadoutProvider
