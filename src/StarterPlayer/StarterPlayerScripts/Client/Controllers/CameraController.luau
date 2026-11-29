--!strict
-- CameraController.luau
-- Câmera em 3ª pessoa padrão do Roblox (DEC-017) com alcance confortável para visibilidade das hordas na base ampla

local Players = game:GetService("Players")

local CameraController = {}

function CameraController.Init()
	local player = Players.LocalPlayer
	player.CameraMode = Enum.CameraMode.Classic
	player.CameraMinZoomDistance = 12
	player.CameraMaxZoomDistance = 42
end

return CameraController
