--!strict
-- PackConfig.luau
-- Definição oficial dos pacotes de cartas, chances públicas (%) e limites de Pity (DEC-019 / Milestone 3.3).
-- As chances usam basis points (10000 = 100.00%) para soma exata sem erro de ponto flutuante.

export type DropEntry = {
	tier: number,
	bps: number, -- 100 bps = 1.00%
}

export type PackDefinition = {
	id: string,
	displayName: string,
	description: string,
	currency: "Free" | "Gold" | "Robux",
	goldCost: number,
	robuxPrice: number,
	devProductId: number,
	supportsPity: boolean,
	allowedMultiCounts: { number },
	dropTable: { DropEntry },
}

local PackConfig = {}

PackConfig.TOTAL_BPS = 10000

-- Garantia progressiva (Pity) configurada no GDD §3 e DEC-019
PackConfig.SOFT_PITY_STEP = 25
PackConfig.SOFT_PITY_MIN_TIER = 5 -- Garante Elite+ (Tier 5+) a cada 25 pacotes

PackConfig.HARD_PITY_STEP = 100
PackConfig.HARD_PITY_MIN_TIER = 8 -- Garante Mítico+ (Tier 8+) no 100º pacote e reseta o ciclo

local PACKS: { [string]: PackDefinition } = {
	starter = {
		id = "starter",
		displayName = "Pacote Comum Inicial",
		description = "Entregue gratuitamente ao entrar pela primeira vez. Quase sempre entrega uma carta Comum.",
		currency = "Free",
		goldCost = 0,
		robuxPrice = 0,
		devProductId = 0,
		supportsPity = false,
		allowedMultiCounts = { 1 },
		dropTable = {
			{ tier = 1, bps = 9500 }, -- 95.00% Comum
			{ tier = 2, bps = 450 },  -- 4.50% Incomum
			{ tier = 3, bps = 50 },   -- 0.50% Raro
		},
	},
	comum = {
		id = "comum",
		displayName = "Pacote Comum",
		description = "Comprado com Ouro coletado nas waves. Conta para o Pity progressivo!",
		currency = "Gold",
		goldCost = 100,
		robuxPrice = 0,
		devProductId = 0,
		supportsPity = true,
		allowedMultiCounts = { 1, 3, 10 },
		dropTable = {
			{ tier = 1,  bps = 4500 }, -- 45.00%
			{ tier = 2,  bps = 2500 }, -- 25.00%
			{ tier = 3,  bps = 1400 }, -- 14.00%
			{ tier = 4,  bps = 800 },  -- 8.00%
			{ tier = 5,  bps = 400 },  -- 4.00%
			{ tier = 6,  bps = 200 },  -- 2.00%
			{ tier = 7,  bps = 100 },  -- 1.00%
			{ tier = 8,  bps = 50 },   -- 0.50%
			{ tier = 9,  bps = 24 },   -- 0.24%
			{ tier = 10, bps = 12 },   -- 0.12%
			{ tier = 11, bps = 6 },    -- 0.06%
			{ tier = 12, bps = 4 },    -- 0.04%
			{ tier = 13, bps = 2 },    -- 0.02%
			{ tier = 14, bps = 1 },    -- 0.01%
			{ tier = 15, bps = 1 },    -- 0.01%
		},
	},
	ultimate = {
		id = "ultimate",
		displayName = "Pacote Ultimate",
		description = "Pacote premium com chances elevadas de cartas Elite até Transcendente.",
		currency = "Robux",
		goldCost = 0,
		robuxPrice = 149,
		devProductId = 0, -- TODO: preencher com Developer Product ID na Fase 4 (MonetizationService)
		supportsPity = true,
		allowedMultiCounts = { 1, 3, 10 },
		dropTable = {
			{ tier = 5,  bps = 3000 }, -- 30.00%
			{ tier = 6,  bps = 2500 }, -- 25.00%
			{ tier = 7,  bps = 1800 }, -- 18.00%
			{ tier = 8,  bps = 1200 }, -- 12.00%
			{ tier = 9,  bps = 650 },  -- 6.50%
			{ tier = 10, bps = 400 },  -- 4.00%
			{ tier = 11, bps = 220 },  -- 2.20%
			{ tier = 12, bps = 120 },  -- 1.20%
			{ tier = 13, bps = 60 },   -- 0.60%
			{ tier = 14, bps = 35 },   -- 0.35%
			{ tier = 15, bps = 15 },   -- 0.15%
		},
	},
}

-- Validação em tempo de carregamento garantindo que todas as tabelas somam 100.00% (10000 bps)
for packId, pack in pairs(PACKS) do
	local total = 0
	for _, entry in ipairs(pack.dropTable) do
		assert(entry.bps > 0, `Pack {packId} possui peso inválido no tier {entry.tier}`)
		total += entry.bps
	end
	assert(total == PackConfig.TOTAL_BPS, `Pack {packId} soma {total} bps em vez de {PackConfig.TOTAL_BPS}`)
	table.freeze(pack.allowedMultiCounts)
	table.freeze(pack.dropTable)
	table.freeze(pack)
end
table.freeze(PACKS)

function PackConfig.GetPack(packId: string): PackDefinition?
	return PACKS[packId]
end

function PackConfig.GetAllPacks(): { [string]: PackDefinition }
	return PACKS
end

function PackConfig.IsValidMultiCount(packId: string, count: number): boolean
	local pack = PACKS[packId]
	if not pack or type(count) ~= "number" then
		return false
	end
	for _, allowed in ipairs(pack.allowedMultiCounts) do
		if allowed == count then
			return true
		end
	end
	return false
end

function PackConfig.FormatChancePercent(bps: number): string
	local pct = bps / 100
	if pct >= 1 and math.floor(pct) == pct then
		return string.format("%d%%", pct)
	end
	return string.format("%.2f%%", pct)
end

return table.freeze(PackConfig)
