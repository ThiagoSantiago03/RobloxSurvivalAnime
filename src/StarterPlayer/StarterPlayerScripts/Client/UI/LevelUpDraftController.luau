--!strict
-- LevelUpDraftController.luau
-- Tela de Level-Up Draft entre waves (DEC-016):
-- Exibe 3 opções de buff (válidos pela run inteira), fila de níveis e timer regressivo AFK.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Network.Remotes)

local UITheme = require(script.Parent.UITheme)

local LevelUpDraftController = {}

local initialized = false

function LevelUpDraftController.Init()
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("LevelUpDraftGui", 20)
	gui.Enabled = false

	-- Fundo escurecido leve para destacar escolha sem travar câmera
	local backdrop = UITheme.CreateFrame(
		gui,
		UDim2.fromScale(1, 1),
		UDim2.fromScale(0, 0),
		Color3.fromRGB(2, 6, 23)
	)
	backdrop.BackgroundTransparency = 0.45

	local modal = UITheme.CreateFrame(
		backdrop,
		UDim2.fromScale(0.76, 0.56),
		UDim2.fromScale(0.5, 0.5),
		UITheme.Colors.BgPanel,
		16
	)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	UITheme.AddStroke(modal, UITheme.Colors.AccentPurple, 2, 0)

	local modalConstraint = Instance.new("UISizeConstraint")
	modalConstraint.MinSize = Vector2.new(310, 220)
	modalConstraint.MaxSize = Vector2.new(920, 480)
	modalConstraint.Parent = modal

	local titleLbl = UITheme.CreateLabel(
		modal,
		"SUBIU DE NÍVEL! Escolha 1 melhoria",
		UDim2.fromScale(0.92, 0.13),
		UDim2.fromScale(0.04, 0.04),
		UITheme.Colors.AccentGold,
		24,
		true
	)

	local queueLbl = UITheme.CreateLabel(
		modal,
		"Dura toda a run atual",
		UDim2.fromScale(0.92, 0.08),
		UDim2.fromScale(0.04, 0.16),
		UITheme.Colors.TextMuted,
		14,
		false
	)

	local cardsRow = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.92, 0.56),
		UDim2.fromScale(0.04, 0.26),
		UITheme.Colors.BgDeep,
		10
	)
	cardsRow.BackgroundTransparency = 1

	local listLayout = Instance.new("UIListLayout")
	listLayout.FillDirection = Enum.FillDirection.Horizontal
	listLayout.Padding = UDim.new(0.025, 0)
	listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	listLayout.Parent = cardsRow

	-- Barra do timer AFK (DEC-016)
	local timerBg = UITheme.CreateFrame(
		modal,
		UDim2.fromScale(0.92, 0.08),
		UDim2.fromScale(0.04, 0.86),
		UITheme.Colors.BgDeep,
		8
	)
	local timerFill = UITheme.CreateFrame(
		timerBg,
		UDim2.fromScale(1, 1),
		UDim2.fromScale(0, 0),
		UITheme.Colors.AccentCyan,
		8
	)
	local timerLbl = UITheme.CreateLabel(
		timerBg,
		"Escolha automática em 12s",
		UDim2.fromScale(1, 1),
		UDim2.fromScale(0, 0),
		UITheme.Colors.TextMain,
		13,
		true
	)

	type OptionSlot = {
		button: TextButton,
		title: TextLabel,
		desc: TextLabel,
		optId: string?,
	}

	local optionSlots: { OptionSlot } = {}
	local activeDeadline = 0
	local activeDuration = 12
	local heartbeatConn: RBXScriptConnection? = nil
	local choiceLocked = false

	local function closeDraft()
		gui.Enabled = false
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end

	for i = 1, 3 do
		local cardBtn = UITheme.CreateButton(
			cardsRow,
			"",
			UDim2.fromScale(0.315, 0.96),
			UDim2.fromScale(0, 0),
			UITheme.Colors.BgCard,
			16,
			12
		)
		UITheme.AddStroke(cardBtn, UITheme.Colors.AccentCyan, 1.5, 0.15)

		local badge = UITheme.CreateLabel(
			cardBtn,
			`OPÇÃO {i}`,
			UDim2.fromScale(0.86, 0.14),
			UDim2.fromScale(0.07, 0.07),
			UITheme.Colors.AccentCyan,
			12,
			true
		)
		badge.TextXAlignment = Enum.TextXAlignment.Left

		local optTitle = UITheme.CreateLabel(
			cardBtn,
			"+18% Dano",
			UDim2.fromScale(0.88, 0.28),
			UDim2.fromScale(0.06, 0.24),
			UITheme.Colors.TextMain,
			19,
			true
		)

		local optDesc = UITheme.CreateLabel(
			cardBtn,
			"Descrição",
			UDim2.fromScale(0.88, 0.34),
			UDim2.fromScale(0.06, 0.56),
			UITheme.Colors.TextMuted,
			13,
			false
		)

		local slotEntry: OptionSlot = {
			button = cardBtn,
			title = optTitle,
			desc = optDesc,
			optId = nil,
		}
		optionSlots[i] = slotEntry

		cardBtn.MouseButton1Click:Connect(function()
			if choiceLocked or not slotEntry.optId then
				return
			end
			choiceLocked = true
			closeDraft()
			Remotes.GetEvent("LevelUpChoiceSelected"):FireServer(slotEntry.optId)
		end)
	end

	task.spawn(function()
		while not ReplicatedStorage:FindFirstChild("Remotes") do
			ReplicatedStorage.ChildAdded:Wait()
		end

		Remotes.GetEvent("LevelUpPrompt").OnClientEvent:Connect(function(payload: any)
			-- Evita duplicar modal se o TrilhaAHUD (Trilha A) já estiver gerenciando o Level-Up Draft
			local pg = UITheme.GetPlayerGui()
			if pg:FindFirstChild("TrilhaAHUD") then
				return
			end
			if type(payload) ~= "table" or type(payload.options) ~= "table" then
				return
			end

			choiceLocked = false
			local lvl = payload.level or 2
			local rem = payload.remainingQueue or 0
			activeDuration = math.max(1, payload.timeoutSec or 12)
			activeDeadline = os.clock() + activeDuration

			titleLbl.Text = `NÍVEL {lvl}! Escolha 1 buff para a run`
			if rem > 0 then
				queueLbl.Text = `+{rem} nível(is) aguardando na fila • Vale pela run inteira`
				queueLbl.TextColor3 = UITheme.Colors.AccentCyan
			else
				queueLbl.Text = "Buff permanente até o fim desta run"
				queueLbl.TextColor3 = UITheme.Colors.TextMuted
			end

			for i = 1, 3 do
				local opt = payload.options[i]
				local slot = optionSlots[i]
				if opt then
					slot.button.Visible = true
					slot.optId = opt.id
					slot.title.Text = opt.title or opt.id
					slot.desc.Text = opt.description or ""
				else
					slot.button.Visible = false
					slot.optId = nil
				end
			end

			gui.Enabled = true

			if heartbeatConn then
				heartbeatConn:Disconnect()
			end
			heartbeatConn = RunService.Heartbeat:Connect(function()
				local remaining = math.max(0, activeDeadline - os.clock())
				local ratio = math.clamp(remaining / activeDuration, 0, 1)
				timerFill.Size = UDim2.fromScale(ratio, 1)
				timerLbl.Text = `Escolha automática (AFK) em {math.ceil(remaining)}s`
				if remaining <= 0 then
					closeDraft()
				end
			end)
		end)
	end)
end

return LevelUpDraftController
