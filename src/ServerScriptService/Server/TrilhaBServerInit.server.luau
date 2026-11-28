--!strict
-- TrilhaBServerInit.server.luau
-- Inicialização automática e idempotente dos serviços da Trilha B (Cartas, Dados, Economia, Loadout, Index, Fusão, Pacotes).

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

TrilhaBRemotes.Init()
DataService.Init()
EconomyService.Init()
IndexService.Init()
LoadoutService.Init()
FusionService.Init()
PackGachaService.Init()

print("[TrilhaB] Serviços inicializados (DataService, EconomyService, IndexService, LoadoutService, FusionService, PackGachaService).")
