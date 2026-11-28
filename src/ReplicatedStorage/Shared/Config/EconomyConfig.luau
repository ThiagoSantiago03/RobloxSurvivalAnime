--!strict
-- EconomyConfig.luau
-- Configurações base de economia e Gamepass 2x Ouro (Trilha B).
-- NOTA: IDs reais de Gamepass/DevProducts e custos finais aguardam calibração/publicação do Administrador.

local EconomyConfig = {
	DOUBLE_GOLD_MULTIPLIER = 2, -- GDD §10: +100% de moedas de ouro por abate
	DOUBLE_GOLD_SUGGESTED_ROBUX = 100, -- GDD §10: referência inicial (~100 Robux, a calibrar)

	GAMEPASS_IDS = {
		DoubleGold = 0, -- TODO: preencher após publicar Gamepass no Creator Hub
	},

	CURRENCY_LABELS = {
		Gold = "Ouro",
		TradeTokens = "Tokens de Troca",
	},
}

return table.freeze(EconomyConfig)
