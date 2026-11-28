--!strict
-- ClientMain.client.luau
-- Ponto de entrada do cliente para a Trilha A

local Controllers = script.Parent:WaitForChild("Controllers")
local AutoCastVFXController = require(Controllers.AutoCastVFXController)
local RunHUDController = require(Controllers.RunHUDController)

AutoCastVFXController.Init()
RunHUDController.Init()

print("[ClientMain] Cliente Trilha A inicializado.")
