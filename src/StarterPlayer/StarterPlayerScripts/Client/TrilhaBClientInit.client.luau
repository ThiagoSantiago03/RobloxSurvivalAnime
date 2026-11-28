--!strict
-- TrilhaBClientInit.client.luau
-- Bootstrap das interfaces responsivas da Trilha B (RunHUD, Level-Up Draft, Loadout, Fusão, Index).

local Client = script.Parent
local UI = Client:WaitForChild("UI")

local ClientProfileState = require(UI:WaitForChild("ClientProfileState"))
local RunHUDController = require(UI:WaitForChild("RunHUDController"))
local LevelUpDraftController = require(UI:WaitForChild("LevelUpDraftController"))
local CardMenuController = require(UI:WaitForChild("CardMenuController"))

ClientProfileState.Init()
LevelUpDraftController.Init()
CardMenuController.Init()
RunHUDController.Init(function(tabName: string)
	CardMenuController.OpenTab(tabName)
end)

print("[TrilhaB] UI do cliente inicializada (RunHUD, LevelUpDraft, CardMenu).")
