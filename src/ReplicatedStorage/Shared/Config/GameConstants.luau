--!strict
-- GameConstants.luau
-- Constantes globais alinhadas ao GDD.md e DECISIONS_LOG.md (DEC-001..DEC-018)

local GameConstants = {
	PROJECT_NAME = "Sobrevivencia de Anime",
	PLACE_ID = 99560341100249,

	-- Arquitetura do Servidor & Bases (DEC-002, DEC-017)
	MAX_BASES = 8,
	BASE_ARENA_SIZE = Vector3.new(120, 1, 120), -- Base ampla para combate em tempo real estilo Brotato
	BASE_RING_RADIUS = 240,
	CAMERA_MODE = Enum.CameraMode.Classic, -- DEC-017: 3ª pessoa padrão do Roblox

	-- Cartas & Combate (DEC-004, DEC-006, DEC-007, DEC-018)
	MAX_EQUIPPED_CARDS = 5,
	TARGET_CHARACTER_COUNT = 50,
	TARGET_RARITY_COUNT = 15, -- DEC-018: ~15 raridades por carta
	REBIRTH_ENABLED = false, -- DEC-010: Sem Rebirth (preserva coleção)
	FRANCHISE_SYNERGY_REQUIRED = false, -- DEC-007: Liberdade total de builds

	-- Waves, Otimização & Bosses (DEC-008)
	BOSS_EVERY_N_WAVES = 10,
	ENDLESS_MODE_SEPARATE = false, -- Progressão infinita nativa na run

	-- Level-Up Draft Entre Waves com Timer AFK (DEC-016)
	LEVEL_UP_OPTIONS_COUNT = 3,
	LEVEL_UP_AFK_TIMEOUT_SEC = 12,
	BASE_XP_TO_LEVEL = 30,
	XP_LEVEL_GROWTH = 1.35,

	-- Endereços Endgame / Co-op (DEC-012)
	BOSS_RAID_MAX_PLAYERS = 5,
	DEFAULT_WALK_SPEED = 20,
	PLAYER_BASE_MAX_HEALTH = 100,
}

return table.freeze(GameConstants)
