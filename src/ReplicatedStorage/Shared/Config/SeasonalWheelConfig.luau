--!strict
-- SeasonalWheelConfig.luau
-- Roleta Sazonal do Hub Central (GDD §7, §10 / Milestone 4.1 / Trilha B).
-- Valores calibráveis pelo Administrador antes ou durante a Temporada.

export type WheelSlice = {
	id: string,
	label: string,
	bps: number, -- 100 bps = 1.00% (soma total obrigatória: 10000)
	rewardType: "Gold" | "CommonPack" | "PassXP" | "TradeToken" | "Card",
	amount: number,
	cardId: string?,
	rarityTier: number?,
	accentColor: Color3,
}

local SeasonalWheelConfig = {}

SeasonalWheelConfig.SEASON_ID = 1
SeasonalWheelConfig.TOTAL_BPS = 10000
SeasonalWheelConfig.FREE_SPIN_COOLDOWN_SEC = 86400 -- 1 giro grátis a cada 24 horas (timestamp persistido no servidor)
SeasonalWheelConfig.EXTRA_SPIN_ROBUX_PRODUCT_ID = 0 -- TODO: preencher ao publicar Developer Product no Creator Hub

local SLICES: { WheelSlice } = {
	{
		id = "wheel_gold_250",
		label = "+250 Ouro",
		bps = 3200, -- 32.00%
		rewardType = "Gold",
		amount = 250,
		accentColor = Color3.fromRGB(250, 204, 21),
	},
	{
		id = "wheel_pack_1",
		label = "1x Pacote Comum",
		bps = 2400, -- 24.00%
		rewardType = "CommonPack",
		amount = 1,
		accentColor = Color3.fromRGB(74, 222, 128),
	},
	{
		id = "wheel_gold_600",
		label = "+600 Ouro",
		bps = 1500, -- 15.00%
		rewardType = "Gold",
		amount = 600,
		accentColor = Color3.fromRGB(251, 146, 60),
	},
	{
		id = "wheel_xp_120",
		label = "+120 XP do Passe",
		bps = 1200, -- 12.00%
		rewardType = "PassXP",
		amount = 120,
		accentColor = Color3.fromRGB(56, 189, 248),
	},
	{
		id = "wheel_pack_3",
		label = "3x Pacotes Comuns",
		bps = 800, -- 8.00%
		rewardType = "CommonPack",
		amount = 3,
		accentColor = Color3.fromRGB(34, 197, 94),
	},
	{
		id = "wheel_token_1",
		label = "1x Token de Troca",
		bps = 500, -- 5.00%
		rewardType = "TradeToken",
		amount = 1,
		accentColor = Color3.fromRGB(45, 212, 191),
	},
	{
		id = "wheel_card_gojo_epico",
		label = "Gojo (Épico)",
		bps = 300, -- 3.00%
		rewardType = "Card",
		amount = 1,
		cardId = "gojo",
		rarityTier = 6,
		accentColor = Color3.fromRGB(168, 85, 247),
	},
	{
		id = "wheel_card_goku_mitico",
		label = "Goku Sazonal (Mítico)",
		bps = 100, -- 1.00%
		rewardType = "Card",
		amount = 1,
		cardId = "goku",
		rarityTier = 8,
		accentColor = Color3.fromRGB(244, 63, 94),
	},
}

local total = 0
for _, slice in ipairs(SLICES) do
	assert(slice.bps > 0, `Fatia {slice.id} com peso inválido`)
	total += slice.bps
	table.freeze(slice)
end
assert(total == SeasonalWheelConfig.TOTAL_BPS, `SeasonalWheelConfig soma {total} bps em vez de {SeasonalWheelConfig.TOTAL_BPS}`)
table.freeze(SLICES)

function SeasonalWheelConfig.GetSlices(): { WheelSlice }
	return SLICES
end

function SeasonalWheelConfig.FormatChancePercent(bps: number): string
	local pct = bps / 100
	if pct >= 1 and math.floor(pct) == pct then
		return string.format("%d%%", pct)
	end
	return string.format("%.2f%%", pct)
end

return table.freeze(SeasonalWheelConfig)
