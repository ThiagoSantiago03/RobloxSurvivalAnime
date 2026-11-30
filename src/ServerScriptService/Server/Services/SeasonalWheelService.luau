--!strict
-- SeasonalWheelService.luau
-- Roleta Sazonal no Hub Central (GDD §7, §10 / Milestone 4.1 / Trilha B).
-- Controla giro gratuito periódico por timestamp do servidor (os.time) + giros extras por ticket/Robux.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local RarityConfig = require(Shared.Config.RarityConfig)
local SeasonalWheelConfig = require(Shared.Config.SeasonalWheelConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local BattlePassService = require(script.Parent.BattlePassService)
local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local IndexService = require(script.Parent.IndexService)
local PackGachaService = require(script.Parent.PackGachaService)

local SeasonalWheelService = {}

local initialized = false
local activeSpins: { [Player]: boolean } = {}
local rng = Random.new()

local function rollSlice(): SeasonalWheelConfig.WheelSlice
	local slices = SeasonalWheelConfig.GetSlices()
	local roll = rng:NextInteger(1, SeasonalWheelConfig.TOTAL_BPS)
	local accum = 0
	for _, slice in ipairs(slices) do
		accum += slice.bps
		if roll <= accum then
			return slice
		end
	end
	return slices[#slices]
end

local function deliverSliceReward(player: Player, slice: SeasonalWheelConfig.WheelSlice): (boolean, string)
	if slice.rewardType == "Gold" then
		EconomyService.AddGold(player, slice.amount, false)
		return true, `Roleta Sazonal: você ganhou {slice.label}!`
	elseif slice.rewardType == "CommonPack" then
		local res = PackGachaService.GrantPaidPack(player, "comum", slice.amount)
		if not res.success then
			return false, res.message
		end
		return true, `Roleta Sazonal: abriu {slice.label}!`
	elseif slice.rewardType == "PassXP" then
		BattlePassService.AddXP(player, slice.amount)
		return true, `Roleta Sazonal: recebeu {slice.label}!`
	elseif slice.rewardType == "TradeToken" then
		EconomyService.AddTradeTokens(player, slice.amount)
		return true, `Roleta Sazonal: ganhou {slice.label}!`
	elseif slice.rewardType == "Card" and slice.cardId and slice.rarityTier then
		if not CardCatalog.HasCard(slice.cardId) or not RarityConfig.IsValidTier(slice.rarityTier) then
			return false, "Carta sazonal inválida."
		end
		DataService.AddCardInstance(player, slice.cardId, slice.rarityTier)
		IndexService.Unlock(player, slice.cardId, slice.rarityTier)
		return true, `Roleta Sazonal: sorte grande — {slice.label}!`
	end
	return false, "Tipo de prêmio inválido na Roleta."
end

function SeasonalWheelService.GetStatus(player: Player): { [string]: any }
	local profile = DataService.GetProfile(player)
	local now = os.time()
	local lastFree = if profile then (profile.seasonalWheelLastFreeSpin or 0) else 0
	local elapsed = math.max(0, now - lastFree)
	local remaining = math.max(0, SeasonalWheelConfig.FREE_SPIN_COOLDOWN_SEC - elapsed)
	local paidSpins = if profile then (profile.seasonalWheelPaidSpins or 0) else 0

	return {
		seasonId = SeasonalWheelConfig.SEASON_ID,
		cooldownSec = SeasonalWheelConfig.FREE_SPIN_COOLDOWN_SEC,
		remainingFreeSec = remaining,
		canFreeSpin = (profile ~= nil) and (remaining == 0),
		paidSpins = paidSpins,
	}
end

function SeasonalWheelService.GrantPaidSpin(player: Player, amount: number): boolean
	if type(amount) ~= "number" or amount <= 0 or math.floor(amount) ~= amount then
		return false
	end
	return DataService.UpdateProfile(player, function(p)
		p.seasonalWheelPaidSpins = (p.seasonalWheelPaidSpins or 0) + amount
		return true
	end)
end

function SeasonalWheelService.Spin(player: Player): { [string]: any }
	if activeSpins[player] then
		return { success = false, message = "Giro já em andamento. Aguarde." }
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return { success = false, message = "Perfil não carregado." }
	end

	activeSpins[player] = true
	local response: { [string]: any } = { success = false, message = "Não foi possível girar." }

	local ok, err = pcall(function()
		local now = os.time()
		local lastFree = profile.seasonalWheelLastFreeSpin or 0
		local isFree = (now - lastFree) >= SeasonalWheelConfig.FREE_SPIN_COOLDOWN_SEC
		local usedPaid = false

		local committed = DataService.UpdateProfile(player, function(p)
			if isFree then
				if (now - (p.seasonalWheelLastFreeSpin or 0)) < SeasonalWheelConfig.FREE_SPIN_COOLDOWN_SEC then
					return false
				end
				p.seasonalWheelLastFreeSpin = now
				return true
			elseif (p.seasonalWheelPaidSpins or 0) > 0 then
				p.seasonalWheelPaidSpins -= 1
				usedPaid = true
				return true
			end
			return false
		end)

		if not committed then
			response = {
				success = false,
				message = "Aguarde o cooldown do giro grátis ou compre um giro extra (Robux).",
				status = SeasonalWheelService.GetStatus(player),
			}
			return
		end

		local slice = rollSlice()
		local delivered, msg = deliverSliceReward(player, slice)
		response = {
			success = delivered,
			message = msg,
			sliceId = slice.id,
			rewardLabel = slice.label,
			usedFreeSpin = isFree and not usedPaid,
			status = SeasonalWheelService.GetStatus(player),
		}
	end)

	activeSpins[player] = nil

	if not ok then
		warn("[SeasonalWheelService] Erro ao girar Roleta: " .. tostring(err))
		return { success = false, message = "Erro interno ao girar Roleta Sazonal." }
	end

	return response
end

function SeasonalWheelService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()
	IndexService.Init()
	PackGachaService.Init()
	BattlePassService.Init()

	local statusFn = TrilhaBRemotes.GetFunction("GetSeasonalWheelStatus")
	statusFn.OnServerInvoke = function(player: Player)
		return SeasonalWheelService.GetStatus(player)
	end

	local spinFn = TrilhaBRemotes.GetFunction("SpinSeasonalWheel")
	spinFn.OnServerInvoke = function(player: Player)
		return SeasonalWheelService.Spin(player)
	end
end

return SeasonalWheelService
