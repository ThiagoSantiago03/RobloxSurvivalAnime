--!strict
-- IndexService.luau
-- Coleção e desbloqueio de cartas x raridades (Milestone 3.1 / Trilha B).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local RarityConfig = require(Shared.Config.RarityConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DataService = require(script.Parent.DataService)

local IndexService = {}

local initialized = false

function IndexService.MakeKey(cardId: string, rarityTier: number): string
	return string.format("%s:%d", cardId, rarityTier)
end

function IndexService.IsUnlocked(player: Player, cardId: string, rarityTier: number): boolean
	local profile = DataService.GetProfile(player)
	if not profile then
		return false
	end
	return profile.unlockedIndex[IndexService.MakeKey(cardId, rarityTier)] == true
end

function IndexService.Unlock(player: Player, cardId: string, rarityTier: number): boolean
	if not CardCatalog.HasCard(cardId) or not RarityConfig.IsValidTier(rarityTier) then
		return false
	end

	local key = IndexService.MakeKey(cardId, rarityTier)
	local newlyUnlocked = false

	DataService.UpdateProfile(player, function(profile)
		if profile.unlockedIndex[key] then
			return false
		end
		profile.unlockedIndex[key] = true
		newlyUnlocked = true
		return true
	end)

	if newlyUnlocked and player.Parent then
		local ev = TrilhaBRemotes.GetEvent("IndexUnlockedNotice")
		ev:FireClient(player, {
			cardId = cardId,
			rarityTier = rarityTier,
		})
	end

	return newlyUnlocked
end

function IndexService.GetProgressCounts(player: Player): (number, number)
	local profile = DataService.GetProfile(player)
	local totalPossible = CardCatalog.GetTotalCardCount() * RarityConfig.MAX_TIER
	if not profile then
		return 0, totalPossible
	end

	local unlocked = 0
	for _, isUnlocked in pairs(profile.unlockedIndex) do
		if isUnlocked then
			unlocked += 1
		end
	end
	return unlocked, totalPossible
end

function IndexService.Init()
	if initialized then
		return
	end
	initialized = true
	TrilhaBRemotes.Init()
	DataService.Init()
end

return IndexService
