--!strict
-- ClientMain.client.luau
-- Ponto de entrada do cliente para a Trilha A

local Controllers = script.Parent:WaitForChild("Controllers")
local CameraController = require(Controllers.CameraController)
local AutoCastVFXController = require(Controllers.AutoCastVFXController)
local RunHUDController = require(Controllers.RunHUDController)

CameraController.Init()
AutoCastVFXController.Init()
RunHUDController.Init()

print("[ClientMain] Cliente Trilha A inicializado.")
