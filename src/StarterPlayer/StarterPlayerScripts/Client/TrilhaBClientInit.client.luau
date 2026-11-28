--!strict
-- TrilhaBClientInit.client.luau
-- Bootstrap de todas as interfaces responsivas da Trilha B.

local Client = script.Parent
local UI = Client:WaitForChild("UI")

local ClientProfileState = require(UI:WaitForChild("ClientProfileState"))
local RunHUDController = require(UI:WaitForChild("RunHUDController"))
local LevelUpDraftController = require(UI:WaitForChild("LevelUpDraftController"))
local CardMenuController = require(UI:WaitForChild("CardMenuController"))
local PacksGachaController = require(UI:WaitForChild("PacksGachaController"))
local HubMenusController = require(UI:WaitForChild("HubMenusController"))
local TradingController = require(UI:WaitForChild("TradingController"))

ClientProfileState.Init()
LevelUpDraftController.Init()
CardMenuController.Init()
PacksGachaController.Init()
HubMenusController.Init()
TradingController.Init()
RunHUDController.Init(function(actionName: string)
	if actionName == "Packs" then
		PacksGachaController.Open()
	elseif actionName == "Missions" or actionName == "BattlePass" or actionName == "Leaderboard" then
		HubMenusController.OpenTab(actionName)
	elseif actionName == "Trading" then
		TradingController.Open()
	else
		CardMenuController.OpenTab(actionName)
	end
end)

print("[TrilhaB] UI do cliente inicializada (Dock, PacksGacha, CardMenu, HubMenus, Trading, LevelUpDraft).")
