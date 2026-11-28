--!strict
-- DailyMissionsService.luau
-- Missões diárias com reset diário UTC e recompensa em Ouro + XP do Passe (Milestone 4.2 / Trilha B).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DailyMissionsConfig = require(Shared.Config.DailyMissionsConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local BattlePassService = require(script.Parent.BattlePassService)
local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local FusionService = require(script.Parent.FusionService)
local PackGachaService = require(script.Parent.PackGachaService)

local DailyMissionsService = {}

local initialized = false

local function ensureTodayReset(profile: DataService.PlayerProfile): boolean
	local today = DailyMissionsConfig.GetCurrentUtcDay()
	if profile.dailyMissions.lastResetDay == today then
		return false
	end
	profile.dailyMissions = {
		lastResetDay = today,
		progress = {},
		claimed = {},
	}
	return true
end

function DailyMissionsService.AddProgress(player: Player, metric: string, delta: number)
	if type(delta) ~= "number" or delta <= 0 then
		return
	end
	local cleanDelta = math.floor(delta)

	DataService.UpdateProfile(player, function(p)
		local changed = ensureTodayReset(p)
		for _, m in ipairs(DailyMissionsConfig.GetAllMissions()) do
			if m.metric == metric then
				local cur = p.dailyMissions.progress[m.id] or 0
				if cur < m.target then
					p.dailyMissions.progress[m.id] = math.min(m.target, cur + cleanDelta)
					changed = true
				end
			end
		end
		return changed
	end)
end

function DailyMissionsService.ClaimMission(player: Player, missionId: string): (boolean, string)
	if type(missionId) ~= "string" then
		return false, "Missão inválida."
	end

	local def = DailyMissionsConfig.GetMission(missionId)
	if not def then
		return false, "Missão não encontrada."
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "Perfil não carregado."
	end

	local didClaim = false
	local errMsg = "Não foi possível resgatar."

	DataService.UpdateProfile(player, function(p)
		ensureTodayReset(p)
		if p.dailyMissions.claimed[missionId] then
			errMsg = "Missão já resgatada hoje."
			return false
		end
		local prog = p.dailyMissions.progress[missionId] or 0
		if prog < def.target then
			errMsg = `Progresso insuficiente ({prog}/{def.target}).`
			return false
		end
		p.dailyMissions.claimed[missionId] = true
		didClaim = true
		return true
	end)

	if not didClaim then
		return false, errMsg
	end

	EconomyService.AddGold(player, def.goldReward, false)
	BattlePassService.AddXP(player, def.passXpReward)

	return true, `Resgatado: +{def.goldReward} Ouro e +{def.passXpReward} XP do Passe!`
end

function DailyMissionsService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()
	BattlePassService.Init()

	DataService.OnProfileReady(function(player: Player)
		DataService.UpdateProfile(player, function(p)
			return ensureTodayReset(p)
		end)
	end)

	EconomyService.OnKillGoldEarned(function(player: Player)
		DailyMissionsService.AddProgress(player, "defeat_enemies", 1)
	end)

	PackGachaService.OnPacksOpened(function(player: Player, packId: string, count: number)
		if packId ~= "starter" then
			DailyMissionsService.AddProgress(player, "open_packs", count)
		end
	end)

	FusionService.OnCardFused(function(player: Player)
		DailyMissionsService.AddProgress(player, "fuse_cards", 1)
	end)

	local claimFn = TrilhaBRemotes.GetFunction("ClaimDailyMission")
	claimFn.OnServerInvoke = function(player: Player, missionId: any)
		local ok, msg = DailyMissionsService.ClaimMission(player, missionId)
		return { success = ok, message = msg }
	end
end

return DailyMissionsService
