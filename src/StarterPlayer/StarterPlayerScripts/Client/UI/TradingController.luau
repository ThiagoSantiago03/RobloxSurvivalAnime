--!strict
-- TradingController.luau
-- Interface de Trocas Seguras com Tokens de Troca e confirmação dupla (Milestone 4.3 / Trilha B).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local RarityConfig = require(Shared.Config.RarityConfig)
local TradingConfig = require(Shared.Config.TradingConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local ClientProfileState = require(script.Parent.ClientProfileState)
local UIController = require(script.Parent.UIController)
local UITheme = require(script.Parent.UITheme)

local TradingController = {}

local MODAL_ID = "Trading"
local initialized = false
local lastSnapshot: { [string]: any }? = nil
local activeSession: { [string]: any }? = nil
local pendingInvite: { requesterUserId: number, requesterName: string }? = nil
local selectedOfferUids: { [string]: boolean } = {}
local requestPending = false
local renderFn: (() -> ())? = nil

local function invokeSafely(fnName: string, ...: any): (boolean, any)
	if requestPending then
		return false, { success = false, message = "Aguarde..." }
	end
	requestPending = true
	local args = { ... }
	local ok, res = pcall(function()
		return TrilhaBRemotes.GetFunction(fnName):InvokeServer(table.unpack(args))
	end)
	requestPending = false
	if not ok then
		return false, { success = false, message = "Erro de comunicação." }
	end
	return true, res
end

local function clearContent(container: Instance)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

function TradingController.Open()
	UIController.OpenModal(MODAL_ID)
end

function TradingController.Init()
	if initialized then
		return
	end
	initialized = true

	local gui = UITheme.CreateScreenGui("TradingGui", 16)

	local backdrop = UITheme.CreateFrame(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Color3.fromRGB(2, 6, 23))
	backdrop.BackgroundTransparency = 0.45

	local modal = UITheme.CreateFrame(backdrop, UDim2.fromScale(0.86, 0.80), UDim2.fromScale(0.5, 0.5), UITheme.Colors.BgPanel, 14)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	UITheme.AddStroke(modal, UITheme.Colors.AccentCyan, 2, 0.1)

	local modalConstraint = Instance.new("UISizeConstraint")
	modalConstraint.MinSize = Vector2.new(320, 280)
	modalConstraint.MaxSize = Vector2.new(1040, 700)
	modalConstraint.Parent = modal

	local header = UITheme.CreateFrame(modal, UDim2.fromScale(0.96, 0.115), UDim2.fromScale(0.02, 0.02), UITheme.Colors.BgDeep, 10)
	UITheme.CreateLabel(header, "Trocas Seguras", UDim2.fromScale(0.24, 0.78), UDim2.fromScale(0.015, 0.11), UITheme.Colors.AccentCyan, 17, true).TextXAlignment = Enum.TextXAlignment.Left

	local tokensLbl = UITheme.CreateLabel(header, "Tokens: 0", UDim2.fromScale(0.16, 0.78), UDim2.fromScale(0.26, 0.11), UITheme.Colors.AccentGold, 15, true)
	local buyTokenBtn = UITheme.CreateButton(header, `Token ({TradingConfig.TOKEN_GOLD_COST} Ouro)`, UDim2.fromScale(0.22, 0.74), UDim2.fromScale(0.425, 0.13), UITheme.Colors.AccentGold, 11, 8)
	buyTokenBtn.TextColor3 = UITheme.Colors.BgDeep
	local buyTokenRobuxBtn = UITheme.CreateButton(header, "Token (Robux)", UDim2.fromScale(0.18, 0.74), UDim2.fromScale(0.655, 0.13), UITheme.Colors.AccentPurple, 11, 8)
	local closeBtn = UITheme.CreateButton(header, "X Fechar", UDim2.fromScale(0.14, 0.74), UDim2.fromScale(0.845, 0.13), UITheme.Colors.AccentRed, 13, 8)

	local statusLbl = UITheme.CreateLabel(modal, "Toda troca exige 1 Token de Troca de cada jogador.", UDim2.fromScale(0.94, 0.06), UDim2.fromScale(0.03, 0.145), UITheme.Colors.TextMuted, 13, true)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left

	local bodyFrame = UITheme.CreateFrame(modal, UDim2.fromScale(0.96, 0.755), UDim2.fromScale(0.02, 0.22), UITheme.Colors.BgDeep, 10)

	local function setStatus(msg: string, color: Color3)
		statusLbl.Text = msg
		statusLbl.TextColor3 = color
	end

	local function buildScrollList(parent: Instance): ScrollingFrame
		local s = Instance.new("ScrollingFrame")
		s.Size = UDim2.fromScale(1, 1)
		s.BackgroundTransparency = 1
		s.BorderSizePixel = 0
		s.CanvasSize = UDim2.fromScale(0, 0)
		s.AutomaticCanvasSize = Enum.AutomaticSize.Y
		s.ScrollBarThickness = 6
		s.Parent = parent

		local l = Instance.new("UIListLayout")
		l.FillDirection = Enum.FillDirection.Vertical
		l.Padding = UDim.new(0.025, 0)
		l.Parent = s
		UITheme.AddPadding(s, 0.02)
		return s
	end

	local function renderLobby()
		local localPlayer = Players.LocalPlayer
		local listBox = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.96, 0.94), UDim2.fromScale(0.02, 0.03), UITheme.Colors.BgPanel, 8)
		local scroll = buildScrollList(listBox)

		if pendingInvite then
			local invRow = UITheme.CreateFrame(scroll, UDim2.fromScale(0.98, 0.18), UDim2.fromScale(0, 0), UITheme.Colors.BgCardHover, 8)
			UITheme.AddStroke(invRow, UITheme.Colors.AccentGreen, 2, 0)
			UITheme.CreateLabel(invRow, `Convite de {pendingInvite.requesterName}`, UDim2.fromScale(0.54, 0.8), UDim2.fromScale(0.03, 0.1), UITheme.Colors.AccentGreen, 15, true).TextXAlignment = Enum.TextXAlignment.Left

			local reqId = pendingInvite.requesterUserId
			local accBtn = UITheme.CreateButton(invRow, "Aceitar", UDim2.fromScale(0.18, 0.72), UDim2.fromScale(0.60, 0.14), UITheme.Colors.AccentGreen, 13, 6)
			accBtn.TextColor3 = UITheme.Colors.BgDeep
			local decBtn = UITheme.CreateButton(invRow, "Recusar", UDim2.fromScale(0.18, 0.72), UDim2.fromScale(0.80, 0.14), UITheme.Colors.AccentRed, 13, 6)

			accBtn.MouseButton1Click:Connect(function()
				pendingInvite = nil
				local _, res = invokeSafely("RespondTradeInvite", reqId, true)
				setStatus(res.message or "Convite respondido", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
				if renderFn then
					renderFn()
				end
			end)
			decBtn.MouseButton1Click:Connect(function()
				pendingInvite = nil
				invokeSafely("RespondTradeInvite", reqId, false)
				if renderFn then
					renderFn()
				end
			end)
		end

		local others = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= localPlayer then
				others += 1
				local row = UITheme.CreateFrame(scroll, UDim2.fromScale(0.98, 0.15), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 8)
				UITheme.CreateLabel(row, p.DisplayName, UDim2.fromScale(0.68, 0.76), UDim2.fromScale(0.03, 0.12), UITheme.Colors.TextMain, 14, true).TextXAlignment = Enum.TextXAlignment.Left
				local invBtn = UITheme.CreateButton(row, "Convidar", UDim2.fromScale(0.24, 0.72), UDim2.fromScale(0.73, 0.14), UITheme.Colors.AccentCyan, 13, 6)
				invBtn.TextColor3 = UITheme.Colors.BgDeep
				invBtn.MouseButton1Click:Connect(function()
					local _, res = invokeSafely("SendTradeInvite", p.UserId)
					setStatus(res.message or "Convite enviado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
				end)
			end
		end

		if others == 0 and not pendingInvite then
			UITheme.CreateLabel(scroll, "Nenhum outro jogador online no momento. Entre com outro jogador para testar trocas!", UDim2.fromScale(0.94, 0.30), UDim2.fromScale(0.03, 0.2), UITheme.Colors.TextMuted, 14, false)
		end
	end

	local function renderActiveSession(snap: { [string]: any }, session: { [string]: any })
		local inv = snap.cardsInventory or {}
		local equipped = snap.equippedLoadout or {}
		local equippedSet: { [string]: boolean } = {}
		for _, uid in ipairs(equipped) do
			equippedSet[uid] = true
		end

		-- Esquerda: Seu inventário disponível + oferta selecionada
		local leftBox = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.47, 0.78), UDim2.fromScale(0.02, 0.03), UITheme.Colors.BgPanel, 8)
		UITheme.CreateLabel(leftBox, `Sua Oferta ({#(session.myOffer or {})}/{TradingConfig.MAX_CARDS_PER_OFFER})`, UDim2.fromScale(0.94, 0.11), UDim2.fromScale(0.03, 0.02), UITheme.Colors.AccentCyan, 14, true).TextXAlignment = Enum.TextXAlignment.Left

		local leftScrollHolder = UITheme.CreateFrame(leftBox, UDim2.fromScale(0.96, 0.84), UDim2.fromScale(0.02, 0.14), UITheme.Colors.BgDeep, 6)
		local scroll = buildScrollList(leftScrollHolder)

		for _, inst in ipairs(inv) do
			if not equippedSet[inst.uid] then
				local def = CardCatalog.GetCard(inst.cardId)
				local rarity = RarityConfig.GetTier(inst.rarityTier)
				if def and rarity then
					local isSel = selectedOfferUids[inst.uid] == true
					local btn = UITheme.CreateButton(
						scroll,
						`{if isSel then "[NA OFERTA] " else ""}{def.displayName} ({rarity.displayName})`,
						UDim2.fromScale(0.98, 0.16),
						UDim2.fromScale(0, 0),
						if isSel then UITheme.Colors.BgCardHover else UITheme.Colors.BgCard,
						12,
						6
					)
					UITheme.AddStroke(btn, if isSel then UITheme.Colors.AccentGreen else rarity.color, 1.4, 0.1)
					btn.MouseButton1Click:Connect(function()
						selectedOfferUids[inst.uid] = not isSel
						local uidList: { string } = {}
						for uid, chosen in pairs(selectedOfferUids) do
							if chosen then
								table.insert(uidList, uid)
							end
						end
						local _, res = invokeSafely("UpdateTradeOffer", uidList)
						if not res.success then
							selectedOfferUids[inst.uid] = isSel
						end
						setStatus(res.message or "Oferta atualizada", if res.success then UITheme.Colors.AccentCyan else UITheme.Colors.AccentRed)
					end)
				end
			end
		end

		-- Direita: Oferta do Parceiro
		local rightBox = UITheme.CreateFrame(bodyFrame, UDim2.fromScale(0.47, 0.78), UDim2.fromScale(0.51, 0.03), UITheme.Colors.BgPanel, 8)
		local pStatus = if session.partnerReady then "[PRONTO]" else "[Escolhendo...]"
		UITheme.CreateLabel(rightBox, `Oferta de {session.partnerName} {pStatus}`, UDim2.fromScale(0.94, 0.11), UDim2.fromScale(0.03, 0.02), UITheme.Colors.AccentGold, 14, true).TextXAlignment = Enum.TextXAlignment.Left

		local rightScrollHolder = UITheme.CreateFrame(rightBox, UDim2.fromScale(0.96, 0.84), UDim2.fromScale(0.02, 0.14), UITheme.Colors.BgDeep, 6)
		local pScroll = buildScrollList(rightScrollHolder)
		for _, item in ipairs(session.partnerOffer or {}) do
			local def = CardCatalog.GetCard(item.cardId)
			local rarity = RarityConfig.GetTier(item.rarityTier)
			local tile = UITheme.CreateFrame(pScroll, UDim2.fromScale(0.98, 0.16), UDim2.fromScale(0, 0), UITheme.Colors.BgCard, 6)
			UITheme.AddStroke(tile, if rarity then rarity.color else UITheme.Colors.StrokeSubtle, 1.3, 0.1)
			UITheme.CreateLabel(tile, `{if def then def.displayName else item.cardId} ({if rarity then rarity.displayName else item.rarityTier})`, UDim2.fromScale(0.94, 0.8), UDim2.fromScale(0.03, 0.1), UITheme.Colors.TextMain, 13, true)
		end

		-- Rodapé: Confirmar / Cancelar
		local myReady = session.myReady == true
		local readyBtn = UITheme.CreateButton(
			bodyFrame,
			if myReady then "Aguardando Parceiro... (Cancelar Pronto)" else "Confirmar Troca (1 Token)",
			UDim2.fromScale(0.58, 0.13),
			UDim2.fromScale(0.02, 0.84),
			if myReady then UITheme.Colors.AccentGold else UITheme.Colors.AccentGreen,
			14,
			8
		)
		readyBtn.TextColor3 = UITheme.Colors.BgDeep
		readyBtn.MouseButton1Click:Connect(function()
			local _, res = invokeSafely("SetTradeReady", not myReady)
			setStatus(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
		end)

		local cancelBtn = UITheme.CreateButton(bodyFrame, "Cancelar Troca", UDim2.fromScale(0.36, 0.13), UDim2.fromScale(0.62, 0.84), UITheme.Colors.AccentRed, 14, 8)
		cancelBtn.MouseButton1Click:Connect(function()
			invokeSafely("CancelTrade")
		end)
	end

	renderFn = function()
		clearContent(bodyFrame)
		local snap = lastSnapshot or ClientProfileState.GetSnapshot() or {}
		tokensLbl.Text = `Tokens: {snap.tradeTokens or 0}`
		if activeSession then
			renderActiveSession(snap, activeSession)
		else
			renderLobby()
		end
	end

	buyTokenBtn.MouseButton1Click:Connect(function()
		local _, res = invokeSafely("BuyTradeTokenWithGold")
		setStatus(res.message or "Atualizado", if res.success then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
	end)

	buyTokenRobuxBtn.MouseButton1Click:Connect(function()
		local ok, msg = UIController.PromptRobuxPurchase("trade_token_1x")
		setStatus(msg, if ok then UITheme.Colors.AccentPurple else UITheme.Colors.AccentGold)
	end)

	closeBtn.MouseButton1Click:Connect(function()
		UIController.CloseModal(MODAL_ID)
	end)

	UIController.RegisterModal(MODAL_ID, gui, function()
		if renderFn then
			renderFn()
		end
	end)

	ClientProfileState.OnUpdated(function(snapshot)
		lastSnapshot = snapshot
		if gui.Enabled and renderFn then
			renderFn()
		end
	end)

	task.spawn(function()
		TrilhaBRemotes.GetEvent("TradeSessionUpdated").OnClientEvent:Connect(function(payload: any)
			if type(payload) ~= "table" then
				return
			end
			if payload.status == "InviteReceived" then
				pendingInvite = {
					requesterUserId = payload.requesterUserId,
					requesterName = payload.requesterName,
				}
				setStatus(payload.message or "Convite recebido!", UITheme.Colors.AccentGreen)
			elseif payload.status == "Active" then
				activeSession = payload
				setStatus(payload.message or "Troca ativa", UITheme.Colors.AccentCyan)
			elseif payload.status == "Completed" or payload.status == "Cancelled" then
				activeSession = nil
				table.clear(selectedOfferUids)
				setStatus(payload.message or "Troca encerrada.", if payload.status == "Completed" then UITheme.Colors.AccentGreen else UITheme.Colors.AccentRed)
			elseif payload.status == "InviteDeclined" then
				setStatus(payload.message or "Convite recusado.", UITheme.Colors.AccentRed)
			end
			if gui.Enabled and renderFn then
				renderFn()
			end
		end)
	end)
end

return TradingController
