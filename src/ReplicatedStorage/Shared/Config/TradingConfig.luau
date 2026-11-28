--!strict
-- TradingConfig.luau
-- Configurações do sistema de trocas seguras com Tokens de Troca (GDD §8, §10 / Milestone 4.3).
-- NOTA: Custo final do Token em Ouro e Robux calibrável com o Administrador.

local TradingConfig = {
	TOKENS_REQUIRED_PER_TRADE = 1, -- Cada participante consome 1 Token por troca concluída
	MAX_CARDS_PER_OFFER = 4,
	TOKEN_GOLD_COST = 2500, -- GDD §8: quantia alta em moedas de ouro (calibrável)
	TOKEN_ROBUX_PRODUCT_ID = 0, -- TODO: preencher na Fase 4 (MonetizationService)
}

return table.freeze(TradingConfig)
