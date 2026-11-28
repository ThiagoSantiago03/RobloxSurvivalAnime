--!strict
-- DropTables.luau
-- Rolagem autoritativa server-side para pacotes e Pity (ServerStorage/ServerConfig/DropTables).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local PackConfig = require(Shared.Config.PackConfig)

local DropTables = {}

local rng = Random.new()

function DropTables.RollRarityTier(packId: string, minTierOverride: number?): number
	local pack = PackConfig.GetPack(packId)
	assert(pack ~= nil, `Pacote desconhecido em DropTables: {tostring(packId)}`)

	local minTier = minTierOverride or 1
	local filtered: { PackConfig.DropEntry } = {}
	local totalWeight = 0

	for _, entry in ipairs(pack.dropTable) do
		if entry.tier >= minTier then
			table.insert(filtered, entry)
			totalWeight += entry.bps
		end
	end

	-- Se o pacote não possuir entries >= minTier, promove para o maior tier disponível no pacote
	if totalWeight <= 0 then
		local highestTier = 1
		for _, entry in ipairs(pack.dropTable) do
			if entry.tier > highestTier then
				highestTier = entry.tier
			end
		end
		return math.max(minTier, highestTier)
	end

	local roll = rng:NextInteger(1, totalWeight)
	local accum = 0
	for _, entry in ipairs(filtered) do
		accum += entry.bps
		if roll <= accum then
			return entry.tier
		end
	end

	return filtered[#filtered].tier
end

function DropTables.RollCardId(): string
	local cards = CardCatalog.GetAllCards()
	assert(#cards > 0, "CardCatalog está vazio!")
	local idx = rng:NextInteger(1, #cards)
	return cards[idx].id
end

return DropTables
