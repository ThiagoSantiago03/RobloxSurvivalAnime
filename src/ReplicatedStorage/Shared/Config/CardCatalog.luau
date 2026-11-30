--!strict
-- CardCatalog.luau
-- Catálogo oficial completo de 50 personagens/habilidades únicas (GDD.md §3 / Milestone 3.1).
-- Cada personagem existe em todos os 15 tiers de RarityConfig (50 x 15 = 750 combinações).
-- Os 5 primeiros IDs (goku, naruto, luffy, gojo, tanjiro) preservam os exemplos originais.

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

local function def(
	id: string,
	displayName: string,
	anime: string,
	skillName: string,
	attackStyle: GameTypes.AttackStyle,
	baseDamage: number,
	baseCooldownSec: number,
	rangeStuds: number,
	aoeRadius: number?,
	r: number,
	g: number,
	b: number,
	description: string
): CardDefinition
	return {
		id = id,
		displayName = displayName,
		anime = anime,
		skillName = skillName,
		attackStyle = attackStyle,
		baseDamage = baseDamage,
		baseCooldownSec = baseCooldownSec,
		rangeStuds = rangeStuds,
		aoeRadius = aoeRadius,
		vfxColor = Color3.fromRGB(r, g, b),
		description = description,
	}
end

local DEFINITIONS: { CardDefinition } = {
	-- 1..5: Personagens demonstrativos originais
	def("goku", "Goku", "Dragon Ball", "Kamehameha", "Ranged", 24, 1.85, 55, 6, 56, 189, 248, "Dispara um Kamehameha automático no inimigo mais próximo."),
	def("naruto", "Naruto", "Naruto", "Rasengan", "Melee", 22, 1.80, 16, 8, 96, 165, 250, "Explode um Rasengan de impacto em curta distância."),
	def("luffy", "Luffy", "One Piece", "Gomu Gatling", "Melee", 20, 1.50, 18, 6, 248, 113, 113, "Rajada rápida de socos corpo a corpo no alvo mais próximo."),
	def("gojo", "Gojo", "Jujutsu Kaisen", "Vazio Roxo", "AoE", 32, 2.80, 45, 16, 168, 85, 247, "Libera uma esfera de energia roxa causando dano em área."),
	def("tanjiro", "Tanjiro", "Demon Slayer", "Hinokami Kagura", "Melee", 24, 1.90, 20, 9, 251, 146, 60, "Corte flamejante em arco ao redor dos inimigos próximos."),

	-- 6..10: Dragon Ball
	def("vegeta", "Vegeta", "Dragon Ball", "Final Flash", "Ranged", 27, 2.10, 58, 7, 250, 204, 21, "Feixe dourado concentrado de alta potência à distância."),
	def("gohan", "Gohan", "Dragon Ball", "Masenko", "Ranged", 23, 1.75, 52, 6, 253, 224, 71, "Raio rápido de energia espiritual mirando o alvo próximo."),
	def("piccolo", "Piccolo", "Dragon Ball", "Makankosappo", "Ranged", 29, 2.35, 64, 5, 167, 139, 250, "Disparo perfurante de longo alcance com dano elevado."),
	def("frieza", "Frieza", "Dragon Ball", "Supernova", "AoE", 31, 2.75, 48, 15, 249, 115, 22, "Esfera solar destrutiva que explode em área ampla."),
	def("trunks", "Trunks", "Dragon Ball", "Burning Attack", "Melee", 23, 1.70, 22, 8, 56, 189, 248, "Cortes velozes com espada seguidos de onda de energia."),

	-- 11..15: Naruto
	def("sasuke", "Sasuke", "Naruto", "Chidori", "Melee", 25, 1.75, 20, 7, 59, 130, 246, "Avanço relâmpago concentrado no alvo mais próximo."),
	def("kakashi", "Kakashi", "Naruto", "Kamui Raikiri", "Ranged", 26, 2.00, 50, 7, 147, 197, 253, "Corte dimensional relâmpago com alcance estendido."),
	def("itachi", "Itachi", "Naruto", "Amaterasu", "AoE", 30, 2.55, 44, 14, 220, 38, 38, "Chamas negras contínuas em área ao redor do inimigo."),
	def("minato", "Minato", "Naruto", "Hiraishin", "Melee", 21, 1.35, 22, 6, 250, 204, 21, "Ataque instantâneo com recarga ultra rápida."),
	def("madara", "Madara", "Naruto", "Tengai Shinsei", "AoE", 34, 2.95, 50, 18, 129, 140, 248, "Impacto meteórico devastador em grande raio de ação."),

	-- 16..20: One Piece
	def("zoro", "Zoro", "One Piece", "Santoryu Onigiri", "Melee", 26, 1.85, 21, 9, 34, 197, 94, "Corte triplo de espadas varrendo inimigos próximos."),
	def("sanji", "Sanji", "One Piece", "Diable Jambe", "Melee", 22, 1.60, 19, 7, 249, 115, 22, "Chutes flamejantes rápidos contra o alvo mais perto."),
	def("ace", "Ace", "One Piece", "Hiken", "Ranged", 26, 2.00, 54, 10, 251, 146, 60, "Punho de fogo projetado a média e longa distância."),
	def("law", "Law", "One Piece", "Gamma Knife", "AoE", 29, 2.40, 42, 15, 45, 212, 191, "Sala cirúrgica causando dano elétrico em múltiplos alvos."),
	def("shanks", "Shanks", "One Piece", "Kamusari", "Ranged", 30, 2.30, 52, 9, 239, 68, 68, "Onda de corte com Haki disparada à frente."),

	-- 21..25: Jujutsu Kaisen
	def("yuji", "Yuji", "Jujutsu Kaisen", "Kokusen", "Melee", 25, 1.75, 18, 7, 244, 63, 94, "Soco divergente com impacto crítico negro."),
	def("megumi", "Megumi", "Jujutsu Kaisen", "Nue Relâmpago", "Ranged", 23, 1.85, 50, 8, 250, 204, 21, "Descarga elétrica guiada invocada à distância."),
	def("sukuna", "Sukuna", "Jujutsu Kaisen", "Santuário Malevolente", "AoE", 33, 2.70, 46, 17, 225, 29, 72, "Rajada cortante invisível atingindo toda a área."),
	def("yuta", "Yuta", "Jujutsu Kaisen", "Rika Beam", "Ranged", 28, 2.20, 56, 9, 192, 132, 252, "Disparo puro de energia amaldiçoada em feixe."),
	def("nobara", "Nobara", "Jujutsu Kaisen", "Ressonância", "Ranged", 21, 1.55, 52, 6, 251, 113, 133, "Pregos imbuídos de energia disparados em sequência."),

	-- 26..30: Demon Slayer
	def("nezuko", "Nezuko", "Demon Slayer", "Sangue Explosivo", "AoE", 25, 2.15, 34, 13, 244, 114, 182, "Explosão de chamas rosadas ao redor do alvo."),
	def("zenitsu", "Zenitsu", "Demon Slayer", "Hekireki Issen", "Melee", 24, 1.45, 26, 6, 250, 204, 21, "Investida trovão ultraveloz em curta distância."),
	def("inosuke", "Inosuke", "Demon Slayer", "Presas Serrilhadas", "Melee", 21, 1.55, 18, 7, 56, 189, 248, "Cortes duplos selvagens contínuos."),
	def("rengoku", "Rengoku", "Demon Slayer", "Nona Forma: Rengoku", "AoE", 31, 2.50, 40, 14, 249, 115, 22, "Turbilhão flamejante de alto dano em área."),
	def("giyu", "Giyu", "Demon Slayer", "Calmaria", "Melee", 25, 1.80, 22, 10, 59, 130, 246, "Corte aquático fluido com defesa ofensiva em arco."),

	-- 31..35: Bleach
	def("ichigo", "Ichigo", "Bleach", "Getsuga Tensho", "Ranged", 27, 2.00, 56, 8, 56, 189, 248, "Lâmina lunar de Reiatsu lançada contra os monstros."),
	def("rukia", "Rukia", "Bleach", "Hakka no Togame", "AoE", 27, 2.35, 42, 16, 186, 230, 253, "Zero absoluto congelante em área ampla."),
	def("byakuya", "Byakuya", "Bleach", "Senbonzakura", "AoE", 28, 2.25, 46, 15, 244, 114, 182, "Nuvem de mil pétalas cortantes cercando o alvo."),
	def("kenpachi", "Kenpachi", "Bleach", "Nozarashi", "Melee", 32, 2.40, 22, 10, 234, 179, 8, "Golpe brutal de espada com dano maciço corpo a corpo."),
	def("aizen", "Aizen", "Bleach", "Kurohitsugi", "AoE", 32, 2.85, 48, 16, 147, 51, 234, "Caixão negro de gravidade esmagando o grupo."),

	-- 36..40: Solo Leveling & Chainsaw Man
	def("sung_jinwoo", "Sung Jinwoo", "Solo Leveling", "Domínio do Monarca", "AoE", 31, 2.45, 46, 16, 139, 92, 246, "Sombra invocada ceifando múltiplos monstros na área."),
	def("igris", "Igris", "Solo Leveling", "Lâmina Carmesim", "Melee", 26, 1.80, 22, 8, 220, 38, 38, "Estocada veloz de cavaleiro sombrio."),
	def("denji", "Denji", "Chainsaw Man", "Motosserra Furiosa", "Melee", 25, 1.65, 18, 7, 249, 115, 22, "Cortes contínuos de serra elétrica em curta distância."),
	def("power", "Power", "Chainsaw Man", "Martelo de Sangue", "Melee", 27, 2.10, 21, 10, 239, 68, 68, "Impacto pesado com arma de sangue solidificado."),
	def("makima", "Makima", "Chainsaw Man", "Bang!", "Ranged", 29, 2.20, 62, 6, 244, 63, 94, "Disparo invisível de longa distância e alta precisão."),

	-- 41..45: Hunter x Hunter & My Hero Academia
	def("gon", "Gon", "Hunter x Hunter", "Jajanken: Pedra", "Melee", 29, 2.20, 18, 8, 34, 197, 94, "Soco carregado de Aura com explosão no impacto."),
	def("killua", "Killua", "Hunter x Hunter", "Kanmuru", "Melee", 23, 1.40, 22, 7, 96, 165, 250, "Descarga relâmpago ultrarrápida ao redor."),
	def("kurapika", "Kurapika", "Hunter x Hunter", "Correntes de Julgamento", "Ranged", 24, 1.90, 50, 7, 250, 204, 21, "Correntes materializadas prendendo e ferindo à distância."),
	def("deku", "Deku", "My Hero Academia", "Delaware Detroit", "Ranged", 26, 1.95, 52, 8, 74, 222, 128, "Onda de pressão sônica de One For All."),
	def("bakugo", "Bakugo", "My Hero Academia", "Howitzer Impact", "AoE", 30, 2.45, 40, 15, 251, 146, 60, "Explosão giratória massiva em área."),

	-- 46..50: One Punch Man, Attack on Titan, Black Clover & Fullmetal
	def("todoroki", "Todoroki", "My Hero Academia", "Gelo e Fogo", "AoE", 28, 2.30, 44, 15, 56, 189, 248, "Rajada elemental dupla cobrindo toda a zona."),
	def("saitama", "Saitama", "One Punch Man", "Soco Sério", "Melee", 35, 2.90, 24, 12, 250, 204, 21, "Onda de choque física esmagadora à frente."),
	def("genos", "Genos", "One Punch Man", "Incinerar", "Ranged", 27, 2.05, 58, 10, 249, 115, 22, "Canhão térmico automático mirando o alvo mais próximo."),
	def("levi", "Levi", "Attack on Titan", "Giro DMT", "Melee", 24, 1.50, 22, 8, 148, 163, 184, "Giro acrobático de lâminas em alta velocidade."),
	def("asta", "Asta", "Black Clover", "Divisor Negro", "Ranged", 27, 2.00, 52, 8, 30, 41, 59, "Onda antimagia cortando inimigos em linha."),
}

assert(#DEFINITIONS == 50, `CardCatalog deve possuir exatamente 50 personagens (atual: {#DEFINITIONS})`)

local BY_ID: { [string]: CardDefinition } = {}

for _, entry in ipairs(DEFINITIONS) do
	assert(BY_ID[entry.id] == nil, `ID duplicado em CardCatalog: {entry.id}`)
	table.freeze(entry)
	BY_ID[entry.id] = entry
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
	local cardDef = BY_ID[cardId]
	local rarity = RarityConfig.GetTier(rarityTier)
	if not cardDef or not rarity then
		return nil, nil
	end

	local scaledDamage = math.round(cardDef.baseDamage * rarity.damageMultiplier)
	local scaledCooldown = math.max(0.25, math.round(cardDef.baseCooldownSec * rarity.cooldownFactor * 100) / 100)
	return scaledDamage, scaledCooldown
end

-- Constrói o CardSkillSlot exatamente no formato esperado pela Trilha A (GameTypes.CardSkillSlot).
-- AutoCastService (Trilha A) aplica GetRarityDamageMultiplier e GetRarityCooldownFactor sobre baseDamage/cooldownSec,
-- portanto este slot retorna os valores BASE (Tier 1) da carta para evitar multiplicação dupla.
function CardCatalog.BuildSkillSlot(cardId: string, rarityTier: number): GameTypes.CardSkillSlot?
	local cardDef = BY_ID[cardId]
	local rarity = RarityConfig.GetTier(rarityTier)
	if not cardDef or not rarity then
		return nil
	end

	return {
		cardId = cardDef.id,
		displayName = cardDef.displayName,
		skillName = cardDef.skillName,
		rarityTier = rarity.tier,
		attackStyle = cardDef.attackStyle,
		baseDamage = cardDef.baseDamage,
		cooldownSec = cardDef.baseCooldownSec,
		rangeStuds = cardDef.rangeStuds,
		aoeRadius = cardDef.aoeRadius,
		vfxColor = cardDef.vfxColor,
	}
end

return CardCatalog
