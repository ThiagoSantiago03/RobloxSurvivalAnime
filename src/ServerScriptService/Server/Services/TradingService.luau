--!strict
-- TradingService.luau
-- Sistema de trocas seguras entre jogadores exigindo Tokens de Troca e dupla confirmação (Milestone 4.3 / Trilha B).
-- Bloqueia doação sem Token e protege contra duplicação por race condition ou alteração de oferta.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local TradingConfig = require(Shared.Config.TradingConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local IndexService = require(script.Parent.IndexService)

local TradingService = {}

export type TradeSession = {
	id: string,
	playerA: Player,
	playerB: Player,
	offerA: { string },
	offerB: { string },
	readyA: boolean,
	readyB: boolean,
	executing: boolean,
}

local initialized = false
local sessionsByPlayer: { [Player]: TradeSession } = {}
local pendingInvites: { [Player]: { [number]: number } } = {} -- [target][requesterUserId] = timestamp

local function serializeOfferCards(player: Player, uids: { string }): { { uid: string, cardId: string, rarityTier: number } }
	local profile = DataService.GetProfile(player)
	local out = {}
	if not profile then
		return out
	end
	local byUid: { [string]: DataService.CardInstance } = {}
	for _, inst in ipairs(profile.cardsInventory) do
		byUid[inst.uid] = inst
	end
	for _, uid in ipairs(uids) do
		local inst = byUid[uid]
		if inst then
			table.insert(out, {
				uid = inst.uid,
				cardId = inst.cardId,
				rarityTier = inst.rarityTier,
			})
		end
	end
	return out
end

local function pushSessionState(session: TradeSession, statusType: string, message: string?)
	local ev = TrilhaBRemotes.GetEvent("TradeSessionUpdated")
	local payloadA = {
		status = statusType,
		message = message,
		sessionId = session.id,
		partnerUserId = session.playerB.UserId,
		partnerName = session.playerB.DisplayName,
		myOffer = serializeOfferCards(session.playerA, session.offerA),
		partnerOffer = serializeOfferCards(session.playerB, session.offerB),
		myReady = session.readyA,
		partnerReady = session.readyB,
	}
	local payloadB = {
		status = statusType,
		message = message,
		sessionId = session.id,
		partnerUserId = session.playerA.UserId,
		partnerName = session.playerA.DisplayName,
		myOffer = serializeOfferCards(session.playerB, session.offerB),
		partnerOffer = serializeOfferCards(session.playerA, session.offerA),
		myReady = session.readyB,
		partnerReady = session.readyA,
	}
	if session.playerA.Parent then
		ev:FireClient(session.playerA, payloadA)
	end
	if session.playerB.Parent then
		ev:FireClient(session.playerB, payloadB)
	end
end

local function closeSession(session: TradeSession, statusType: string, message: string)
	sessionsByPlayer[session.playerA] = nil
	sessionsByPlayer[session.playerB] = nil
	pushSessionState(session, statusType, message)
end

local function validateOfferOwnership(player: Player, uids: { string }): (boolean, string, { DataService.CardInstance })
	if type(uids) ~= "table" then
		return false, "Oferta inválida.", {}
	end
	if #uids > TradingConfig.MAX_CARDS_PER_OFFER then
		return false, `Máximo de {TradingConfig.MAX_CARDS_PER_OFFER} cartas por troca.`, {}
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "Perfil não carregado.", {}
	end

	local equippedSet: { [string]: boolean } = {}
	for _, eqUid in ipairs(profile.equippedLoadout) do
		equippedSet[eqUid] = true
	end

	local invMap: { [string]: DataService.CardInstance } = {}
	for _, inst in ipairs(profile.cardsInventory) do
		invMap[inst.uid] = inst
	end

	local seen: { [string]: boolean } = {}
	local resolved: { DataService.CardInstance } = {}
	for _, uid in ipairs(uids) do
		if type(uid) ~= "string" or seen[uid] then
			return false, "Carta duplicada ou inválida na oferta.", {}
		end
		seen[uid] = true
		if equippedSet[uid] then
			return false, "Desequipe a carta antes de colocá-la na troca.", {}
		end
		local inst = invMap[uid]
		if not inst or not CardCatalog.HasCard(inst.cardId) then
			return false, "Carta ofertada não pertence mais ao inventário.", {}
		end
		table.insert(resolved, inst)
	end

	return true, "OK", resolved
end

local function executeTrade(session: TradeSession)
	if session.executing then
		return
	end
	session.executing = true

	local pA = session.playerA
	local pB = session.playerB

	if not pA.Parent or not pB.Parent then
		closeSession(session, "Cancelled", "Um dos jogadores desconectou.")
		return
	end

	if #session.offerA == 0 and #session.offerB == 0 then
		session.readyA = false
		session.readyB = false
		session.executing = false
		pushSessionState(session, "Active", "Adicione pelo menos 1 carta antes de confirmar.")
		return
	end

	if EconomyService.GetTradeTokens(pA) < TradingConfig.TOKENS_REQUIRED_PER_TRADE
		or EconomyService.GetTradeTokens(pB) < TradingConfig.TOKENS_REQUIRED_PER_TRADE then
		session.readyA = false
		session.readyB = false
		session.executing = false
		pushSessionState(session, "Active", "Ambos os jogadores precisam de pelo menos 1 Token de Troca!")
		return
	end

	local okA, msgA, cardsA = validateOfferOwnership(pA, session.offerA)
	if not okA then
		session.readyA = false
		session.readyB = false
		session.executing = false
		pushSessionState(session, "Active", `{pA.DisplayName}: {msgA}`)
		return
	end

	local okB, msgB, cardsB = validateOfferOwnership(pB, session.offerB)
	if not okB then
		session.readyA = false
		session.readyB = false
		session.executing = false
		pushSessionState(session, "Active", `{pB.DisplayName}: {msgB}`)
		return
	end

	local setA: { [string]: boolean } = {}
	for _, c in ipairs(cardsA) do
		setA[c.uid] = true
	end
	local setB: { [string]: boolean } = {}
	for _, c in ipairs(cardsB) do
		setB[c.uid] = true
	end

	-- Debita Tokens de ambos e executa transferência atômica entre inventários
	local okTokA = EconomyService.SpendTradeTokens(pA, TradingConfig.TOKENS_REQUIRED_PER_TRADE)
	local okTokB = EconomyService.SpendTradeTokens(pB, TradingConfig.TOKENS_REQUIRED_PER_TRADE)
	if not okTokA or not okTokB then
		-- Devolve se só um foi debitado
		if okTokA and not okTokB then
			EconomyService.AddTradeTokens(pA, TradingConfig.TOKENS_REQUIRED_PER_TRADE)
		end
		if okTokB and not okTokA then
			EconomyService.AddTradeTokens(pB, TradingConfig.TOKENS_REQUIRED_PER_TRADE)
		end
		closeSession(session, "Cancelled", "Falha ao debitar Tokens de Troca.")
		return
	end

	DataService.UpdateProfile(pA, function(profA)
		for i = #profA.cardsInventory, 1, -1 do
			if setA[profA.cardsInventory[i].uid] then
				table.remove(profA.cardsInventory, i)
			end
		end
		for _, incoming in ipairs(cardsB) do
			table.insert(profA.cardsInventory, {
				uid = DataService.GenerateCardUid(),
				cardId = incoming.cardId,
				rarityTier = incoming.rarityTier,
				obtainedAt = os.time(),
			})
			profA.unlockedIndex[IndexService.MakeKey(incoming.cardId, incoming.rarityTier)] = true
		end
		return true
	end)

	DataService.UpdateProfile(pB, function(profB)
		for i = #profB.cardsInventory, 1, -1 do
			if setB[profB.cardsInventory[i].uid] then
				table.remove(profB.cardsInventory, i)
			end
		end
		for _, incoming in ipairs(cardsA) do
			table.insert(profB.cardsInventory, {
				uid = DataService.GenerateCardUid(),
				cardId = incoming.cardId,
				rarityTier = incoming.rarityTier,
				obtainedAt = os.time(),
			})
			profB.unlockedIndex[IndexService.MakeKey(incoming.cardId, incoming.rarityTier)] = true
		end
		return true
	end)

	closeSession(session, "Completed", "Troca concluída com sucesso!")
end

function TradingService.BuyTokenWithGold(player: Player): (boolean, string)
	local ok, msg = EconomyService.SpendGold(player, TradingConfig.TOKEN_GOLD_COST)
	if not ok then
		return false, msg
	end
	EconomyService.AddTradeTokens(player, 1)
	return true, `Comprou 1 Token de Troca por {TradingConfig.TOKEN_GOLD_COST} Ouro!`
end

function TradingService.SendInvite(requester: Player, targetUserId: number): (boolean, string)
	if type(targetUserId) ~= "number" or requester.UserId == targetUserId then
		return false, "Jogador alvo inválido."
	end
	if sessionsByPlayer[requester] then
		return false, "Você já está em uma troca."
	end
	if EconomyService.GetTradeTokens(requester) < TradingConfig.TOKENS_REQUIRED_PER_TRADE then
		return false, "Você precisa de pelo menos 1 Token de Troca para iniciar trocas."
	end

	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or not target.Parent then
		return false, "Jogador não está mais no servidor."
	end
	if sessionsByPlayer[target] then
		return false, `{target.DisplayName} já está em outra troca.`
	end

	pendingInvites[target] = pendingInvites[target] or {}
	pendingInvites[target][requester.UserId] = os.clock()

	TrilhaBRemotes.GetEvent("TradeSessionUpdated"):FireClient(target, {
		status = "InviteReceived",
		requesterUserId = requester.UserId,
		requesterName = requester.DisplayName,
		message = `{requester.DisplayName} convidou você para trocar cartas.`,
	})

	return true, `Convite enviado para {target.DisplayName}!`
end

function TradingService.RespondInvite(target: Player, requesterUserId: number, accept: boolean): (boolean, string)
	local invites = pendingInvites[target]
	if not invites or not invites[requesterUserId] then
		return false, "Convite expirado ou inválido."
	end
	invites[requesterUserId] = nil

	local requester = Players:GetPlayerByUserId(requesterUserId)
	if not requester or not requester.Parent then
		return false, "Quem enviou o convite saiu do servidor."
	end

	if not accept then
		TrilhaBRemotes.GetEvent("TradeSessionUpdated"):FireClient(requester, {
			status = "InviteDeclined",
			message = `{target.DisplayName} recusou o convite de troca.`,
		})
		return true, "Convite recusado."
	end

	if sessionsByPlayer[requester] or sessionsByPlayer[target] then
		return false, "Um dos jogadores já entrou em outra troca."
	end

	if EconomyService.GetTradeTokens(target) < TradingConfig.TOKENS_REQUIRED_PER_TRADE
		or EconomyService.GetTradeTokens(requester) < TradingConfig.TOKENS_REQUIRED_PER_TRADE then
		return false, "Ambos precisam ter 1 Token de Troca."
	end

	local session: TradeSession = {
		id = HttpService:GenerateGUID(false),
		playerA = requester,
		playerB = target,
		offerA = {},
		offerB = {},
		readyA = false,
		readyB = false,
		executing = false,
	}
	sessionsByPlayer[requester] = session
	sessionsByPlayer[target] = session

	pushSessionState(session, "Active", "Sessão de troca iniciada!")
	return true, "Troca iniciada!"
end

function TradingService.UpdateOffer(player: Player, cardUids: { string }): (boolean, string)
	local session = sessionsByPlayer[player]
	if not session or session.executing then
		return false, "Nenhuma troca ativa."
	end

	local ok, msg = validateOfferOwnership(player, cardUids)
	if not ok then
		return false, msg
	end

	if session.playerA == player then
		session.offerA = table.clone(cardUids)
	else
		session.offerB = table.clone(cardUids)
	end

	-- Qualquer mudança de oferta reseta a confirmação dos dois lados (anti-scam)
	session.readyA = false
	session.readyB = false
	pushSessionState(session, "Active", `{player.DisplayName} atualizou a oferta. Confirmações resetadas.`)
	return true, "Oferta atualizada."
end

function TradingService.SetReady(player: Player, isReady: boolean): (boolean, string)
	local session = sessionsByPlayer[player]
	if not session or session.executing then
		return false, "Nenhuma troca ativa."
	end

	local readyBool = (isReady == true)
	if session.playerA == player then
		session.readyA = readyBool
	else
		session.readyB = readyBool
	end

	if session.readyA and session.readyB then
		executeTrade(session)
	else
		pushSessionState(session, "Active", if readyBool then `{player.DisplayName} confirmou a troca.` else `{player.DisplayName} cancelou a confirmação.`)
	end
	return true, "Status atualizado."
end

function TradingService.CancelTrade(player: Player): (boolean, string)
	local session = sessionsByPlayer[player]
	if not session or session.executing then
		return false, "Nenhuma troca ativa."
	end
	closeSession(session, "Cancelled", `{player.DisplayName} cancelou a troca.`)
	return true, "Troca cancelada."
end

function TradingService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()
	IndexService.Init()

	TrilhaBRemotes.GetFunction("BuyTradeTokenWithGold").OnServerInvoke = function(player: Player)
		local ok, msg = TradingService.BuyTokenWithGold(player)
		return { success = ok, message = msg }
	end

	TrilhaBRemotes.GetFunction("SendTradeInvite").OnServerInvoke = function(player: Player, targetUserId: any)
		local ok, msg = TradingService.SendInvite(player, targetUserId)
		return { success = ok, message = msg }
	end

	TrilhaBRemotes.GetFunction("RespondTradeInvite").OnServerInvoke = function(player: Player, requesterUserId: any, accept: any)
		local ok, msg = TradingService.RespondInvite(player, requesterUserId, accept == true)
		return { success = ok, message = msg }
	end

	TrilhaBRemotes.GetFunction("UpdateTradeOffer").OnServerInvoke = function(player: Player, cardUids: any)
		local ok, msg = TradingService.UpdateOffer(player, cardUids)
		return { success = ok, message = msg }
	end

	TrilhaBRemotes.GetFunction("SetTradeReady").OnServerInvoke = function(player: Player, ready: any)
		local ok, msg = TradingService.SetReady(player, ready == true)
		return { success = ok, message = msg }
	end

	TrilhaBRemotes.GetFunction("CancelTrade").OnServerInvoke = function(player: Player)
		local ok, msg = TradingService.CancelTrade(player)
		return { success = ok, message = msg }
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		pendingInvites[player] = nil
		local session = sessionsByPlayer[player]
		if session and not session.executing then
			closeSession(session, "Cancelled", `{player.DisplayName} saiu do servidor.`)
		end
	end)
end

return TradingService
