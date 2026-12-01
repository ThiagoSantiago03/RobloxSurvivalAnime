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
-- SOMENTE STUDIO (QA / Teste local das skills Luffy Slot 2 + Tanjiro Slot 3):
-- Garante Luffy (Comum) no Slot 2 e Tanjiro (Comum) no Slot 3 durante Play Solo
-- no Roblox Studio sem afetar servidores publicados (IsStudio == false).
-- Para desativar antes/depois dos testes, mude a flag abaixo para `false`.
-- ============================================================================
local TEST_SKILLS_SLOTS_2_3_STUDIO_ONLY = true
if TEST_SKILLS_SLOTS_2_3_STUDIO_ONLY and RunService:IsStudio() then
	local function ensureTestCardInSlot(player: Player, cardId: string, targetSlot: number)
		local profile = DataService.GetProfile(player)
		if not profile then
			return
		end
		if #profile.equippedLoadout >= targetSlot then
			return
		end

		local usedUids: { [string]: boolean } = {}
		for _, uid in ipairs(profile.equippedLoadout) do
			usedUids[uid] = true
		end

		local chosenInst: DataService.CardInstance? = nil
		for _, inst in ipairs(profile.cardsInventory) do
			if inst.cardId == cardId and not usedUids[inst.uid] then
				chosenInst = inst
				break
			end
		end
		if not chosenInst then
			chosenInst = DataService.AddCardInstance(player, cardId, 1)
		end
		if chosenInst then
			LoadoutService.EquipCard(player, chosenInst.uid, targetSlot)
		end
	end

	DataService.OnProfileReady(function(player: Player)
		if not player.Parent then
			return
		end
		local profile = DataService.GetProfile(player)
		if not profile then
			return
		end
		if #profile.equippedLoadout == 0 and not profile.hasStarterPack then
			PackGachaService.GrantStarterPackIfNeeded(player)
		end

		ensureTestCardInSlot(player, "luffy", 2)
		ensureTestCardInSlot(player, "tanjiro", 3)
	end)
end

print("[TrilhaB] Todos os serviços inicializados (Etapas 1–7: 50x15 Cartas, Pacotes, Economia, Passe, Missões, Roleta, Ranking, Trading, Monetização).")
