--!strict
-- TrilhaBServerInit.server.luau
-- Inicialização automática e idempotente dos serviços da Trilha B (Cartas, Dados, Loadout, Index, Fusão).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")

local DataService = require(Services:WaitForChild("DataService"))
local IndexService = require(Services:WaitForChild("IndexService"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local FusionService = require(Services:WaitForChild("FusionService"))

TrilhaBRemotes.Init()
DataService.Init()
IndexService.Init()
LoadoutService.Init()
FusionService.Init()

print("[TrilhaB] Serviços da Etapa 1 inicializados (DataService, IndexService, LoadoutService, FusionService).")
