--!strict
-- TrilhaBClientInit.client.luau
-- Bootstrap das interfaces responsivas da Trilha B (Dock, Pacotes/Gacha, Level-Up Draft, Loadout, Fusão, Index).

local Client = script.Parent
local UI = Client:WaitForChild("UI")

local ClientProfileState = require(UI:WaitForChild("ClientProfileState"))
local RunHUDController = require(UI:WaitForChild("RunHUDController"))
local LevelUpDraftController = require(UI:WaitForChild("LevelUpDraftController"))
local CardMenuController = require(UI:WaitForChild("CardMenuController"))
local PacksGachaController = require(UI:WaitForChild("PacksGachaController"))

ClientProfileState.Init()
LevelUpDraftController.Init()
CardMenuController.Init()
PacksGachaController.Init()
RunHUDController.Init(function(actionName: string)
	if actionName == "Packs" then
		PacksGachaController.Open()
	else
		CardMenuController.OpenTab(actionName)
	end
end)

print("[TrilhaB] UI do cliente inicializada (Dock, PacksGacha, LevelUpDraft, CardMenu).")
