--!strict
-- WaveConfig.luau
-- Escalonamento de waves infinitas com teto rígido min/max por base (otimização 8 bases)

local GameConstants = require(script.Parent.GameConstants)

export type WaveParams = {
	waveNumber: number,
	durationSec: number,
	minActiveEnemies: number,
	maxActiveEnemies: number,
	spawnIntervalSec: number,
	enemyHealth: number,
	enemyDamage: number,
	enemySpeed: number,
	goldPerKill: number,
	xpPerKill: number,
	rangedRatio: number,
	isBossWave: boolean,
}

local WaveConfig = {}

-- Limites rígidos para evitar lag com 8 bases ativas simultaneamente
WaveConfig.HARD_MIN_ENEMIES_PER_BASE = 4
WaveConfig.HARD_MAX_ENEMIES_PER_BASE = 22

function WaveConfig.GetWaveParams(waveNumber: number): WaveParams
	local w = math.max(1, math.floor(waveNumber))
	local isBoss = (w % GameConstants.BOSS_EVERY_N_WAVES) == 0

	-- Duração cresce suavemente de 22s até teto de 45s (Boss waves têm 60s)
	local duration = if isBoss then 60 else math.min(45, 20 + w * 1.5)

	-- Cap dinâmico contido entre HARD_MIN e HARD_MAX para proteger as 8 bases
	local minEnemies = math.clamp(4 + math.floor(w * 0.4), WaveConfig.HARD_MIN_ENEMIES_PER_BASE, 10)
	local maxEnemies = math.clamp(8 + math.floor(w * 0.9), 8, WaveConfig.HARD_MAX_ENEMIES_PER_BASE)

	local spawnInterval = math.max(0.45, 1.4 - (w * 0.04))

	-- Curva calibrada para carta inicial Comum avançar ~5 a 10 ondas (DEC-003)
	local healthScale = (1 + (w - 1) * 0.28) * (1.06 ^ math.max(0, w - 5))
	local damageScale = 1 + (w - 1) * 0.16

	local enemyHealth = math.round(35 * healthScale)
	local enemyDamage = math.round(8 * damageScale)
	local enemySpeed = math.min(18, 11 + w * 0.25)

	local goldPerKill = math.round(5 * (1 + (w - 1) * 0.35))
	local xpPerKill = math.round(10 * (1 + (w - 1) * 0.22))

	-- Inimigos ranged começam a surgir a partir da wave 2
	local rangedRatio = if w < 2 then 0 else math.min(0.4, 0.15 + (w - 2) * 0.03)

	return {
		waveNumber = w,
		durationSec = duration,
		minActiveEnemies = minEnemies,
		maxActiveEnemies = maxEnemies,
		spawnIntervalSec = spawnInterval,
		enemyHealth = enemyHealth,
		enemyDamage = enemyDamage,
		enemySpeed = enemySpeed,
		goldPerKill = goldPerKill,
		xpPerKill = xpPerKill,
		rangedRatio = rangedRatio,
		isBossWave = isBoss,
	}
end

function WaveConfig.GetXPForNextLevel(currentLevel: number): number
	local lvl = math.max(1, math.floor(currentLevel))
	return math.round(GameConstants.BASE_XP_TO_LEVEL * (GameConstants.XP_LEVEL_GROWTH ^ (lvl - 1)))
end

-- Opções de Buff Temporário (Level-Up Draft válido por toda a run atual — DEC-016)
WaveConfig.RUN_BUFF_POOL = {
	{ id = "atk_dmg", title = "+18% Dano", description = "Aumenta todo dano das suas cartas nesta run.", stat = "DamageMult", delta = 0.18 },
	{ id = "atk_spd", title = "+15% Velocidade de Ataque", description = "Reduz o cooldown do Auto-Cast nesta run.", stat = "AttackSpeedMult", delta = 0.15 },
	{ id = "max_hp", title = "+30 Vida Máxima", description = "Aumenta vida máxima e cura +30 HP agora.", stat = "MaxHealthBonus", delta = 30 },
	{ id = "move_spd", title = "+12% Velocidade", description = "Ajuda a desviar das hordas e combos de Boss.", stat = "MoveSpeedMult", delta = 0.12 },
	{ id = "range_aoe", title = "+20% Alcance & Área", description = "Aumenta alcance das habilidades nesta run.", stat = "RangeMult", delta = 0.20 },
	{ id = "crit_chance", title = "+10% Chance Crítica", description = "Golpes críticos causam 1.75x de dano.", stat = "CritChance", delta = 0.10 },
	{ id = "life_regen", title = "+2 HP/seg Regeneração", description = "Recupera vida continuamente durante a wave.", stat = "HealthRegen", delta = 2 },
	{ id = "xp_gain", title = "+20% Ganho de XP", description = "Sobe de nível mais rápido para pegar mais buffs.", stat = "XpMult", delta = 0.20 },
}

return WaveConfig
