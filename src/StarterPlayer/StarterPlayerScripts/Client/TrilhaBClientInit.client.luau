--!strict
-- TrilhaBClientInit.client.luau
-- Bootstrap de todas as interfaces responsivas da Trilha B (PC e Mobile).

local Client = script.Parent
local UI = Client:WaitForChild("UI")
local Skills = Client:WaitForChild("Skills")

local ClientProfileState = require(UI:WaitForChild("ClientProfileState"))
local RunHUDController = require(UI:WaitForChild("RunHUDController"))
local LevelUpDraftController = require(UI:WaitForChild("LevelUpDraftController"))
local CardMenuController = require(UI:WaitForChild("CardMenuController"))
local PacksGachaController = require(UI:WaitForChild("PacksGachaController"))
local HubMenusController = require(UI:WaitForChild("HubMenusController"))
local TradingController = require(UI:WaitForChild("TradingController"))
local EndgameController = require(UI:WaitForChild("EndgameController"))
local SkillVFXController = require(Skills:WaitForChild("SkillVFXController"))

ClientProfileState.Init()
LevelUpDraftController.Init()
CardMenuController.Init()
PacksGachaController.Init()
HubMenusController.Init()
TradingController.Init()
EndgameController.Init()
SkillVFXController.Init()
RunHUDController.Init(function(actionName: string)
	if actionName == "Packs" then
		PacksGachaController.Open()
	elseif actionName == "Missions" or actionName == "BattlePass" or actionName == "Wheel" or actionName == "Leaderboard" then
		HubMenusController.OpenTab(actionName)
	elseif actionName == "Trading" then
		TradingController.Open()
	elseif actionName == "Endgame" then
		EndgameController.Open()
	else
		CardMenuController.OpenTab(actionName)
	end
end)

print("[TrilhaB] UI e SkillVFX do cliente inicializados (Dock 4x2, PacksGacha, CardMenu, HubMenus/Roleta, Trading, Endgame, LevelUpDraft, SkillVFX/Gatling).")
