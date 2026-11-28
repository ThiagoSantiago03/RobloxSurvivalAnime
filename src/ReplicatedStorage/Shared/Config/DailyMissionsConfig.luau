--!strict
-- DailyMissionsConfig.luau
-- Definição das missões diárias recorrentes (GDD §10 / Milestone 4.2 / Trilha B).

export type MissionDefinition = {
	id: string,
	title: string,
	description: string,
	metric: "defeat_enemies" | "open_packs" | "fuse_cards",
	target: number,
	goldReward: number,
	passXpReward: number,
}

local DailyMissionsConfig = {}

local MISSIONS: { MissionDefinition } = {
	{
		id = "daily_defeat_10",
		title = "Caçador de Ondas",
		description = "Derrote 10 monstros nas waves da sua base.",
		metric = "defeat_enemies",
		target = 10,
		goldReward = 150,
		passXpReward = 60,
	},
	{
		id = "daily_open_3",
		title = "Colecionador de Pacotes",
		description = "Abra 3 pacotes de cartas no mercado.",
		metric = "open_packs",
		target = 3,
		goldReward = 180,
		passXpReward = 80,
	},
	{
		id = "daily_fuse_1",
		title = "Mestre da Fusão",
		description = "Realize 1 fusão 3 → 1 de cartas.",
		metric = "fuse_cards",
		target = 1,
		goldReward = 220,
		passXpReward = 100,
	},
}

local BY_ID: { [string]: MissionDefinition } = {}
for _, m in ipairs(MISSIONS) do
	table.freeze(m)
	BY_ID[m.id] = m
end
table.freeze(MISSIONS)
table.freeze(BY_ID)

function DailyMissionsConfig.GetCurrentUtcDay(): number
	return math.floor(os.time() / 86400)
end

function DailyMissionsConfig.GetAllMissions(): { MissionDefinition }
	return MISSIONS
end

function DailyMissionsConfig.GetMission(missionId: string): MissionDefinition?
	return BY_ID[missionId]
end

return table.freeze(DailyMissionsConfig)
