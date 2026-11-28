--!strict
-- FusionService.luau
-- Fusão de cartas 3 -> 1 (Milestone 3.4 / Trilha B).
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
			result = {
				success = false,
				message = string.format("São necessárias %d cartas iguais para fundir.", FusionService.REQUIRED_COPIES),
			}
			return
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

			-- Se alguma carta consumida estava equipada, promove o primeiro slot afetado para a nova carta e limpa duplicatas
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

		result = {
			success = true,
			message = "Fusão concluída com sucesso!",
			newCardUid = newUid,
			newRarityTier = nextTier,
		}
	end)

	activeFusions[player] = nil

	if not ok then
		warn("[FusionService] Erro interno na fusão: " .. tostring(err))
		return { success = false, message = "Erro interno ao fundir cartas." }
	end

	return result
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
end

return FusionService
