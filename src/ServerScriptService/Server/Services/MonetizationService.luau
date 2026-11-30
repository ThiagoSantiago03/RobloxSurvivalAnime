--!strict
-- MonetizationService.luau
-- Pipeline autoritativo e idempotente de monetização Robux (Milestone 4.4 / Trilha B).
-- Gerencia Developer Products (MarketplaceService.ProcessReceipt com trava anti-duplicação) e Gamepass 2x Ouro.
-- NOTA: IDs reais (> 0) são lidos de EconomyConfig, PackConfig, BattlePassConfig e TradingConfig após publicação no Creator Hub.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BattlePassConfig = require(Shared.Config.BattlePassConfig)
local EconomyConfig = require(Shared.Config.EconomyConfig)
local PackConfig = require(Shared.Config.PackConfig)
local SeasonalWheelConfig = require(Shared.Config.SeasonalWheelConfig)
local TradingConfig = require(Shared.Config.TradingConfig)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local BattlePassService = require(script.Parent.BattlePassService)
local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)
local PackGachaService = require(script.Parent.PackGachaService)
local SeasonalWheelService = require(script.Parent.SeasonalWheelService)

local MonetizationService = {}

local initialized = false
local processingPurchases: { [string]: boolean } = {}

local function getConfiguredProductId(productKey: string): number
	if productKey == "ultimate_1x" then
		local pack = PackConfig.GetPack("ultimate")
		return if pack then pack.devProductId else 0
	elseif productKey == "battlepass_premium" then
		return BattlePassConfig.PREMIUM_PRODUCT_ID
	elseif productKey == "trade_token_1x" then
		return TradingConfig.TOKEN_ROBUX_PRODUCT_ID
	elseif productKey == "wheel_spin_1x" then
		return SeasonalWheelConfig.EXTRA_SPIN_ROBUX_PRODUCT_ID
	end
	return 0
end

local function buildProductKeyById(overrides: { [number]: string }?): { [number]: string }
	local map: { [number]: string } = {}
	local ultPack = PackConfig.GetPack("ultimate")
	if ultPack and ultPack.devProductId > 0 then
		map[ultPack.devProductId] = "ultimate_1x"
	end
	if BattlePassConfig.PREMIUM_PRODUCT_ID > 0 then
		map[BattlePassConfig.PREMIUM_PRODUCT_ID] = "battlepass_premium"
	end
	if TradingConfig.TOKEN_ROBUX_PRODUCT_ID > 0 then
		map[TradingConfig.TOKEN_ROBUX_PRODUCT_ID] = "trade_token_1x"
	end
	if SeasonalWheelConfig.EXTRA_SPIN_ROBUX_PRODUCT_ID > 0 then
		map[SeasonalWheelConfig.EXTRA_SPIN_ROBUX_PRODUCT_ID] = "wheel_spin_1x"
	end
	if overrides then
		for id, key in pairs(overrides) do
			map[id] = key
		end
	end
	return map
end

local function grantProductReward(player: Player, productKey: string): (boolean, string, any?)
	if productKey == "ultimate_1x" then
		local res = PackGachaService.GrantPaidPack(player, "ultimate", 1)
		return res.success, res.message, res
	elseif productKey == "battlepass_premium" then
		local profile = DataService.GetProfile(player)
		if profile and profile.battlePassData.isPremium then
			return true, "Passe Premium já ativo nesta temporada!", nil
		end
		local ok = BattlePassService.GrantPremium(player)
		if ok then
			return true, "Passe Sazonal Premium desbloqueado!", nil
		end
		return false, "Não foi possível ativar o Passe Premium.", nil
	elseif productKey == "trade_token_1x" then
		local ok = EconomyService.AddTradeTokens(player, 1)
		if ok then
			return true, "Recebeu +1 Token de Troca!", nil
		end
		return false, "Não foi possível entregar o Token de Troca.", nil
	elseif productKey == "wheel_spin_1x" then
		local ok = SeasonalWheelService.GrantPaidSpin(player, 1)
		if ok then
			return true, "Recebeu +1 Giro Extra na Roleta Sazonal!", nil
		end
		return false, "Não foi possível entregar o Giro Extra.", nil
	end
	return false, "Produto desconhecido.", nil
end

function MonetizationService.ProcessPurchaseByKey(
	player: Player,
	productKey: string,
	purchaseId: string
): (boolean, string)
	if type(purchaseId) ~= "string" or purchaseId == "" then
		return false, "PurchaseId inválido."
	end

	local profile = DataService.WaitForProfile(player)
	if not profile then
		return false, "Perfil não carregado."
	end

	if profile.processedReceipts[purchaseId] then
		return true, "Recibo já processado anteriormente."
	end

	if processingPurchases[purchaseId] then
		return false, "Recibo já em processamento."
	end
	processingPurchases[purchaseId] = true

	local success = false
	local message = "Erro interno."
	local payload: any = nil

	local okRun, errRun = pcall(function()
		local granted, grantMsg, grantPayload = grantProductReward(player, productKey)
		if not granted then
			message = grantMsg
			return
		end

		DataService.UpdateProfile(player, function(p)
			p.processedReceipts[purchaseId] = true
			return true
		end)

		local saved = DataService.SaveProfile(player)
		if not saved then
			message = "Falha ao persistir recibo no DataStore."
			return
		end

		success = true
		message = grantMsg
		payload = grantPayload
	end)

	processingPurchases[purchaseId] = nil

	if not okRun then
		warn("[MonetizationService] Erro no processamento de recibo: " .. tostring(errRun))
		return false, "Erro interno ao processar compra."
	end

	if success and player.Parent then
		TrilhaBRemotes.GetEvent("RobuxPurchaseCompleted"):FireClient(player, {
			productKey = productKey,
			message = message,
			payload = payload,
		})
	end

	return success, message
end

function MonetizationService.ProcessReceiptPayload(
	receiptInfo: { PlayerId: number, ProductId: number, PurchaseId: string },
	testProductOverrides: { [number]: string }?
): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local productMap = buildProductKeyById(testProductOverrides)
	local productKey = productMap[receiptInfo.ProductId]
	if not productKey then
		warn(`[MonetizationService] ProductId não mapeado: {receiptInfo.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local ok = MonetizationService.ProcessPurchaseByKey(player, productKey, tostring(receiptInfo.PurchaseId))
	if ok then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

function MonetizationService.HandlePurchaseRequest(player: Player, productKey: any): { [string]: any }
	if type(productKey) ~= "string" then
		return { canPrompt = false, message = "Produto inválido." }
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return { canPrompt = false, message = "Perfil ainda carregando." }
	end

	if productKey == "double_gold_pass" then
		if EconomyService.HasDoubleGold(player) then
			return {
				canPrompt = false,
				alreadyOwned = true,
				message = "Gamepass 2x Ouro já está ativo na sua conta!",
			}
		end
		local passId = EconomyConfig.GAMEPASS_IDS.DoubleGold
		if passId <= 0 then
			return {
				canPrompt = false,
				message = "Gamepass 2x Ouro aguardando publicação no Creator Hub (ID = 0).",
			}
		end
		return {
			canPrompt = true,
			kind = "GamePass",
			assetId = passId,
		}
	end

	if productKey == "battlepass_premium" and profile.battlePassData.isPremium then
		return {
			canPrompt = false,
			alreadyOwned = true,
			message = "Passe Sazonal Premium já está desbloqueado!",
		}
	end

	local assetId = getConfiguredProductId(productKey)
	if assetId <= 0 then
		return {
			canPrompt = false,
			message = "Produto Robux aguardando ID publicado no Creator Hub (ID = 0).",
		}
	end

	return {
		canPrompt = true,
		kind = "Product",
		assetId = assetId,
	}
end

function MonetizationService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()
	EconomyService.Init()
	PackGachaService.Init()
	BattlePassService.Init()
	SeasonalWheelService.Init()

	MarketplaceService.ProcessReceipt = function(receiptInfo)
		return MonetizationService.ProcessReceiptPayload(receiptInfo, nil)
	end

	local reqFn = TrilhaBRemotes.GetFunction("RequestRobuxPurchase")
	reqFn.OnServerInvoke = function(player: Player, productKey: any)
		return MonetizationService.HandlePurchaseRequest(player, productKey)
	end
end

return MonetizationService
