--!strict
-- EndgameController.luau
-- Painel rápido de Endgame (Boss Rush Solo + Boss Raid Co-op até 5 Jogadores) para PC e Mobile (Milestone 5.2 / 6.1).
-- Conecta diretamente aos Remotes autoritativos da Trilha A sem modificar nenhum arquivo LOCKED.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local UIController = require(script.Parent.UIController)
local UITheme = require(script.Parent.UITheme)

local EndgameController = {}

local MODAL_ID = "Endgame"
local initialized = false
local currentMode = "None"
local lastStatusMsg = "Escolha um desafio de Endgame ou use os portais no Hub Central."

function EndgameController.Open()
	UIController.OpenModal(MODAL_ID)
end

function EndgameController.Init()
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("EndgamePartyGui", 16)

	local backdrop = UITheme.CreateFrame(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Color3.fromRGB(2, 6, 23))
	backdrop.BackgroundTransparency = 0.45

	local modal = UITheme.CreateFrame(backdrop, UDim2.fromScale(0.86, 0.74), UDim2.fromScale(0.5, 0.5), UITheme.Colors.BgPanel, 14)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	UITheme.AddStroke(modal, UITheme.Colors.AccentRed, 2, 0.1)

	local modalConstraint = Instance.new("UISizeConstraint")
	modalConstraint.MinSize = Vector2.new(300, 240)
	modalConstraint.MaxSize = Vector2.new(960, 620)
	modalConstraint.Parent = modal

	local header = UITheme.CreateFrame(modal, UDim2.fromScale(0.96, 0.13), UDim2.fromScale(0.02, 0.025), UITheme.Colors.BgDeep, 10)
	UITheme.CreateLabel(header, "Desafios Endgame (Chefes)", UDim2.fromScale(0.76, 0.78), UDim2.fromScale(0.025, 0.11), UITheme.Colors.AccentRed, 18, true).TextXAlignment = Enum.TextXAlignment.Left
	local closeBtn = UITheme.CreateButton(header, "X Fechar", UDim2.fromScale(0.16, 0.74), UDim2.fromScale(0.82, 0.13), UITheme.Colors.AccentRed, 13, 8)

	local statusLbl = UITheme.CreateLabel(modal, lastStatusMsg, UDim2.fromScale(0.94, 0.08), UDim2.fromScale(0.03, 0.175), UITheme.Colors.TextMuted, 13, true)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left

	local cardsArea = UITheme.CreateFrame(modal, UDim2.fromScale(0.96, 0.54), UDim2.fromScale(0.02, 0.27), UITheme.Colors.BgDeep, 10)
	cardsArea.BackgroundTransparency = 1

	-- Card Boss Rush (Solo)
	local rushCard = UITheme.CreateFrame(cardsArea, UDim2.fromScale(0.485, 1), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 12)
	UITheme.AddStroke(rushCard, UITheme.Colors.AccentGold, 1.5, 0.1)
	UITheme.CreateLabel(rushCard, "Boss Rush (Solo)", UDim2.fromScale(0.92, 0.18), UDim2.fromScale(0.04, 0.06), UITheme.Colors.AccentGold, 17, true).TextXAlignment = Enum.TextXAlignment.Left
	UITheme.CreateLabel(
		rushCard,
		"Enfrente uma sequência contínua de Chefes cada vez mais fortes na Arena Boss Rush usando suas 5 cartas equipadas.\n• Ganho crescente de Ouro por chefe abatido.",
		UDim2.fromScale(0.92, 0.44),
		UDim2.fromScale(0.04, 0.26),
		UITheme.Colors.TextMuted,
		12,
		false
	).TextXAlignment = Enum.TextXAlignment.Left

	local enterRushBtn = UITheme.CreateButton(rushCard, "Entrar no Boss Rush", UDim2.fromScale(0.92, 0.22), UDim2.fromScale(0.04, 0.73), UITheme.Colors.AccentGold, 14, 8)
	enterRushBtn.TextColor3 = UITheme.Colors.BgDeep

	-- Card Boss Raid Co-op (5P)
	local raidCard = UITheme.CreateFrame(cardsArea, UDim2.fromScale(0.485, 1), UDim2.fromScale(0.515, 0), UITheme.Colors.BgCard, 12)
	UITheme.AddStroke(raidCard, UITheme.Colors.AccentPurple, 1.5, 0.1)
	UITheme.CreateLabel(raidCard, "Boss Raid Co-op (até 5P)", UDim2.fromScale(0.92, 0.18), UDim2.fromScale(0.04, 0.06), UITheme.Colors.AccentPurple, 17, true).TextXAlignment = Enum.TextXAlignment.Left
	UITheme.CreateLabel(
		raidCard,
		"Entre na fila cooperativa com outros jogadores para enfrentar o Chefe Gigante da Raid na Arena dedicada.\n• Recompensa provisória ativa (+500 Ouro); prêmios finais em [OPEN-004].",
		UDim2.fromScale(0.92, 0.44),
		UDim2.fromScale(0.04, 0.26),
		UITheme.Colors.TextMuted,
		12,
		false
	).TextXAlignment = Enum.TextXAlignment.Left

	local joinRaidBtn = UITheme.CreateButton(raidCard, "Entrar na Fila Raid (5P)", UDim2.fromScale(0.92, 0.22), UDim2.fromScale(0.04, 0.73), UITheme.Colors.AccentPurple, 14, 8)

	local leaveBtn = UITheme.CreateButton(modal, "Sair do Endgame / Voltar para Base", UDim2.fromScale(0.96, 0.125), UDim2.fromScale(0.02, 0.84), UITheme.Colors.BgCardHover, 14, 10)

	local function refreshStatus()
		statusLbl.Text = lastStatusMsg
		if currentMode == "BossRush" or currentMode == "BossRaid" or currentMode == "RaidQueue" then
			leaveBtn.BackgroundColor3 = UITheme.Colors.AccentRed
			leaveBtn.TextColor3 = UITheme.Colors.TextMain
		else
			leaveBtn.BackgroundColor3 = UITheme.Colors.BgCardHover
			leaveBtn.TextColor3 = UITheme.Colors.TextMuted
		end
	end

	enterRushBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("RequestStartBossRush"):FireServer()
		lastStatusMsg = "Solicitação enviada para entrar no Boss Rush (feche ou saia da run normal se estiver ativa)."
		statusLbl.Text = lastStatusMsg
		statusLbl.TextColor3 = UITheme.Colors.AccentGold
		UIController.CloseModal(MODAL_ID)
	end)

	joinRaidBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("RequestJoinBossRaid"):FireServer()
		lastStatusMsg = "Solicitação enviada para entrar na fila da Boss Raid (5P)!"
		statusLbl.Text = lastStatusMsg
		statusLbl.TextColor3 = UITheme.Colors.AccentPurple
	end)

	leaveBtn.MouseButton1Click:Connect(function()
		Remotes.GetEvent("RequestLeaveEndgame"):FireServer()
		currentMode = "None"
		lastStatusMsg = "Saindo do desafio Endgame..."
		refreshStatus()
	end)

	closeBtn.MouseButton1Click:Connect(function()
		UIController.CloseModal(MODAL_ID)
	end)

	UIController.RegisterModal(MODAL_ID, gui, function()
		refreshStatus()
	end)

	task.spawn(function()
		Remotes.GetEvent("EndgameStatusUpdated").OnClientEvent:Connect(function(payload: any)
			if type(payload) ~= "table" then
				return
			end
			if type(payload.mode) == "string" then
				currentMode = payload.mode
			end
			if type(payload.message) == "string" and payload.message ~= "" then
				lastStatusMsg = payload.message
			end
			if gui.Enabled then
				refreshStatus()
			end
		end)
	end)
end

return EndgameController
