--!strict
-- TrilhaBServerInit.server.luau
-- Inicialização automática e idempotente de todos os serviços da Trilha B.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")

local DataService = require(Services:WaitForChild("DataService"))
local EconomyService = require(Services:WaitForChild("EconomyService"))
local IndexService = require(Services:WaitForChild("IndexService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local FusionService = require(Services:WaitForChild("FusionService"))
local PackGachaService = require(Services:WaitForChild("PackGachaService"))
local BattlePassService = require(Services:WaitForChild("BattlePassService"))
local DailyMissionsService = require(Services:WaitForChild("DailyMissionsService"))
local LeaderboardService = require(Services:WaitForChild("LeaderboardService"))
local TradingService = require(Services:WaitForChild("TradingService"))
local MonetizationService = require(Services:WaitForChild("MonetizationService"))
local SeasonalWheelService = require(Services:WaitForChild("SeasonalWheelService"))

TrilhaBRemotes.Init()
DataService.Init()
EconomyService.Init()
IndexService.Init()
LoadoutService.Init()
FusionService.Init()
PackGachaService.Init()
BattlePassService.Init()
DailyMissionsService.Init()
LeaderboardService.Init()
TradingService.Init()
MonetizationService.Init()
SeasonalWheelService.Init()

-- ============================================================================
-- SOMENTE STUDIO (QA / Teste local do VFX Gomu Gatling):
-- Garante uma carta Luffy (Comum) equipada automaticamente no Slot 2 durante
-- Play Solo no Roblox Studio sem afetar servidores publicados (IsStudio == false).
-- Para desativar antes/depois do teste, mude a flag abaixo para `false`.
-- ============================================================================
local TEST_LUFFY_IN_SLOT_2_STUDIO_ONLY = true
if TEST_LUFFY_IN_SLOT_2_STUDIO_ONLY and RunService:IsStudio() then
	DataService.OnProfileReady(function(player: Player)
		task.defer(function()
			if not player.Parent then
				return
			end
			local profile = DataService.GetProfile(player)
			if not profile then
				return
			end
			if #profile.equippedLoadout == 0 and not profile.hasStarterPack then
				PackGachaService.GrantStarterPackIfNeeded(player)
				profile = DataService.GetProfile(player)
				if not profile then
					return
				end
			end

			if #profile.equippedLoadout < 2 then
				local slot1Uid = profile.equippedLoadout[1]
				local luffyInst: DataService.CardInstance? = nil
				for _, inst in ipairs(profile.cardsInventory) do
					if inst.cardId == "luffy" and inst.uid ~= slot1Uid then
						luffyInst = inst
						break
					end
				end
				if not luffyInst then
					luffyInst = DataService.AddCardInstance(player, "luffy", 1)
				end
				if luffyInst then
					LoadoutService.EquipCard(player, luffyInst.uid, 2)
				end
			end
		end)
	end)
end

print("[TrilhaB] Todos os serviços inicializados (Etapas 1–7: 50x15 Cartas, Pacotes, Economia, Passe, Missões, Roleta, Ranking, Trading, Monetização).")
