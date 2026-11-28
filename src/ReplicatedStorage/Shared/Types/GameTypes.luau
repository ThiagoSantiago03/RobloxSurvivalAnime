--!strict
-- GameTypes.luau
-- Tipos compartilhados entre Trilha A (Combate/Waves/Mapa) e Trilha B (Cartas/Economia/UI)

export type AttackStyle = "Ranged" | "Melee" | "AoE"

export type CardSkillSlot = {
	cardId: string,
	displayName: string,
	skillName: string,
	rarityTier: number, -- 1..15 (DEC-018)
	attackStyle: AttackStyle,
	baseDamage: number,
	cooldownSec: number,
	rangeStuds: number,
	aoeRadius: number?,
	vfxColor: Color3,
}

export type RunBuffModifiers = {
	DamageMult: number,
	AttackSpeedMult: number,
	MaxHealthBonus: number,
	MoveSpeedMult: number,
	RangeMult: number,
	CritChance: number,
	HealthRegen: number,
	XpMult: number,
}

export type BaseSlotInfo = {
	baseIndex: number,
	model: Model,
	arenaFloor: BasePart,
	playerSpawn: BasePart,
	runPad: BasePart,
	enemySpawns: { BasePart },
	ownerUserId: number?,
	arenaCenter: Vector3,
	halfExtents: Vector3,
}

export type RunStateName = "Idle" | "WaveActive" | "LevelUpDraft" | "RunEnded"

return {}
