--!strict
-- TrilhaBServerInit.server.luau
-- Inicialização automática e idempotente de todos os serviços da Trilha B.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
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

print("[TrilhaB] Todos os serviços inicializados (Etapas 1–5: Cartas, Pacotes, Economia, Passe, Missões, Ranking, Trading, Monetização).")
