--!strict
-- FusionService.luau
-- Fusão de cartas 3 -> 1 e Auto-Fusão QoL (Milestone 3.4 & DEC-015 / Trilha B).
-- 3 cartas iguais da mesma raridade geram 1 carta da raridade seguinte, de forma atômica no servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local RarityConfig = require(Shared.Config.RarityConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DataService = require(script.Parent.DataService)
local IndexService = require(script.Parent.IndexService)

local FusionService = {}

FusionService.REQUIRED_COPIES = 3

local initialized = false
local activeFusions: { [Player]: boolean } = {}
local fusedCallbacks: { (Player, string, number) -> () } = {}

function FusionService.OnCardFused(cb: (Player, string, number) -> ())
	table.insert(fusedCallbacks, cb)
end

export type FusionResult = {
	success: boolean,
	message: string,
	newCardUid: string?,
	newRarityTier: number?,
}

local function executeSingleFusion(
	player: Player,
	profile: DataService.PlayerProfile,
	cardId: string,
	rarityTier: number,
	nextTier: number
): (boolean, string?, string?)
	local equippedSet: { [string]: boolean } = {}
	for _, uid in ipairs(profile.equippedLoadout) do
		equippedSet[uid] = true
	end

	local unequippedMatches: { number } = {}
	local equippedMatches: { number } = {}

	for idx, inst in ipairs(profile.cardsInventory) do
		if inst.cardId == cardId and inst.rarityTier == rarityTier then
			if equippedSet[inst.uid] then
				table.insert(equippedMatches, idx)
			else
				table.insert(unequippedMatches, idx)
			end
		end
	end

	if (#unequippedMatches + #equippedMatches) < FusionService.REQUIRED_COPIES then
		return false, string.format("São necessárias %d cartas iguais para fundir.", FusionService.REQUIRED_COPIES), nil
	end

	-- Prioriza consumir cópias que NÃO estão equipadas para preservar a mão do jogador
	local chosenIndices: { number } = {}
	for _, idx in ipairs(unequippedMatches) do
		table.insert(chosenIndices, idx)
		if #chosenIndices == FusionService.REQUIRED_COPIES then
			break
		end
	end
	if #chosenIndices < FusionService.REQUIRED_COPIES then
		for _, idx in ipairs(equippedMatches) do
			table.insert(chosenIndices, idx)
			if #chosenIndices == FusionService.REQUIRED_COPIES then
				break
			end
		end
	end

	table.sort(chosenIndices, function(a, b)
		return a > b
	end)

	local newUid = DataService.GenerateCardUid()
	local consumedUids: { [string]: boolean } = {}

	DataService.UpdateProfile(player, function(p)
		for _, invIdx in ipairs(chosenIndices) do
			local removed = table.remove(p.cardsInventory, invIdx)
			if removed then
				consumedUids[removed.uid] = true
			end
		end

		local newCard: DataService.CardInstance = {
			uid = newUid,
			cardId = cardId,
			rarityTier = nextTier,
			obtainedAt = os.time(),
		}
		table.insert(p.cardsInventory, newCard)

		-- Se alguma carta consumida estava equipada, promove o primeiro slot afetado para a nova carta
		local promoted = false
		local newLoadout: { string } = {}
		for _, uid in ipairs(p.equippedLoadout) do
			if consumedUids[uid] then
				if not promoted then
					table.insert(newLoadout, newUid)
					promoted = true
				end
			else
				table.insert(newLoadout, uid)
			end
		end
		p.equippedLoadout = newLoadout

		return true
	end)

	IndexService.Unlock(player, cardId, nextTier)
	for _, cb in ipairs(fusedCallbacks) do
		task.spawn(cb, player, cardId, nextTier)
	end

	return true, nil, newUid
end

function FusionService.FuseCards(player: Player, cardId: string, rarityTier: number): FusionResult
	if activeFusions[player] then
		return { success = false, message = "Fusão em andamento. Aguarde." }
	end

	if type(cardId) ~= "string" or not CardCatalog.HasCard(cardId) then
		return { success = false, message = "Carta inválida para fusão." }
	end

	if not RarityConfig.IsValidTier(rarityTier) then
		return { success = false, message = "Raridade inválida." }
	end

	local nextTier = RarityConfig.GetNextTier(rarityTier)
	if not nextTier then
		return { success = false, message = "Esta carta já está na raridade máxima." }
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return { success = false, message = "Perfil não carregado." }
	end

	activeFusions[player] = true

	local result: FusionResult = { success = false, message = "Falha na fusão." }

	local ok, err = pcall(function()
		local didFuse, errMsg, newUid = executeSingleFusion(player, profile, cardId, rarityTier, nextTier)
		if didFuse then
			result = {
				success = true,
				message = "Fusão concluída com sucesso!",
				newCardUid = newUid,
				newRarityTier = nextTier,
			}
		else
			result = {
				success = false,
				message = errMsg or "Não foi possível fundir.",
			}
		end
	end)

	activeFusions[player] = nil

	if not ok then
		warn("[FusionService] Erro interno na fusão: " .. tostring(err))
		return { success = false, message = "Erro interno ao fundir cartas." }
	end

	return result
end

-- QoL DEC-015: Auto-Fusão em cascata (Tier 1 -> Tier MAX-1) mantendo cartas equipadas prioritárias
function FusionService.AutoFuseAll(player: Player): { success: boolean, fusionsCount: number, message: string }
	if activeFusions[player] then
		return { success = false, fusionsCount = 0, message = "Fusão em andamento. Aguarde." }
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return { success = false, fusionsCount = 0, message = "Perfil não carregado." }
	end

	activeFusions[player] = true
	local fusionsCount = 0

	local ok, err = pcall(function()
		for tier = 1, RarityConfig.MAX_TIER - 1 do
			local nextTier = RarityConfig.GetNextTier(tier)
			if nextTier then
				while true do
					local counts: { [string]: number } = {}
					local targetCardId: string? = nil
					for _, inst in ipairs(profile.cardsInventory) do
						if inst.rarityTier == tier and CardCatalog.HasCard(inst.cardId) then
							local nextCount = (counts[inst.cardId] or 0) + 1
							counts[inst.cardId] = nextCount
							if nextCount >= FusionService.REQUIRED_COPIES then
								targetCardId = inst.cardId
								break
							end
						end
					end

					if not targetCardId then
						break
					end

					local didFuse = executeSingleFusion(player, profile, targetCardId, tier, nextTier)
					if not didFuse then
						break
					end
					fusionsCount += 1
				end
			end
		end
	end)

	activeFusions[player] = nil

	if not ok then
		warn("[FusionService] Erro interno na Auto-Fusão: " .. tostring(err))
		return { success = false, fusionsCount = fusionsCount, message = "Erro interno durante Auto-Fusão." }
	end

	if fusionsCount == 0 then
		return { success = false, fusionsCount = 0, message = "Nenhum grupo com 3 cópias iguais disponível para Auto-Fusão." }
	end

	return {
		success = true,
		fusionsCount = fusionsCount,
		message = string.format("Auto-Fusão concluída: %d fusão(ões) 3→1 realizada(s)!", fusionsCount),
	}
end

function FusionService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	IndexService.Init()

	local fuseFn = TrilhaBRemotes.GetFunction("FuseCards")
	fuseFn.OnServerInvoke = function(player: Player, cardId: any, rarityTier: any)
		return FusionService.FuseCards(player, cardId, rarityTier)
	end

	local autoFuseFn = TrilhaBRemotes.GetFunction("AutoFuseAll")
	autoFuseFn.OnServerInvoke = function(player: Player)
		return FusionService.AutoFuseAll(player)
	end
end

return FusionService
