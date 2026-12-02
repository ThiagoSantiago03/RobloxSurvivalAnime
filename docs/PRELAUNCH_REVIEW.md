# Análise de pré-lançamento

**Base da revisão:** GitHub `768d8a9` e Studio em Edit, Place `99560341100249`, em 2 de dezembro de 2026. Análise de código e inventário. Resultados de playtest citados são históricos. As propostas abaixo aguardam avaliação pelos donos das trilhas.

## O primeiro ciclo deve justificar a próxima run

O combate automático desloca a decisão para posicionamento, escolha de cartas e buffs entre ondas. O jogador precisa perceber que sua movimentação muda o resultado. A coleção ajuda na retenção quando inspira uma nova estratégia que ele consegue experimentar na partida seguinte. Se a primeira derrota só comunicar um número de onda, é difícil saber por que tentar de novo.

- **Conta nova, sem cartas injetadas pelo modo de QA.** Observem com jogadores que nunca viram o projeto se eles sabem onde abrir o pacote, equipar a carta e iniciar a run. Meçam tempo por etapa, onde pedem ajuda e em qual onda saem. Comecem com instruções contextualizadas no Hub e na base. A revisa posicionamento e gatilhos, B revisa a transição de interface.
- **Feedback de combate.** Testem se o jogador distingue o alvo ocupado pelo auto-cast, o ataque perigoso de um inimigo e a zona segura para se mover. Priorizem antecipação legível, recuperação e contraste antes de aumentar o número de inimigos. Em celular, testem com os efeitos simultâneos de Luffy e Tanjiro.
- **Derrota e retorno.** Prototipem um resumo com onda, contribuição das cartas e uma próxima ação contextual, como mudar o loadout ou tentar de novo. Verifiquem se a pessoa entende o próximo passo sem instrução oral. Avaliem a taxa de início da segunda run.
- **Draft.** Apresentem a alteração com valor antes/depois quando houver base clara, a duração ao longo da run e o efeito já acumulado. Testem a fila de múltiplos níveis sob timer e a seleção AFK. Meçam escolhas repetidas e tempo parado entre ondas para detectar opções dominantes e interrupções longas.

## Progressão, economia e endgame

- **Cartas com papéis distintos.** Separem os testes por alvo único, área, curto alcance e alcance à distância, aproveitando os padrões já existentes. Para cada carta comparem dano útil, tempo ativo em alcance e desempenho contra horda ou boss. Dois loadouts podem alcançar ondas semelhantes com estilos diferentes. Isso vale mais para a variedade do que apenas empilhar multiplicadores de raridade.
- **Curva inicial de ouro.** Registrem ouro líquido, tempo até o primeiro pacote após o inicial e desempenho com perfis de sorte distintos. Comparem com a expectativa do projeto de alcançar 5–10 ondas na primeira run. Se o caso de menor sorte demora demais para experimentar a segunda carta, testem ajustar a curva antes de aprovar preços ou probabilidades novos.
- **Fusão e pity.** Com uma receita 3→1, percorrer 14 tiers usando exclusivamente fusão custaria 3¹⁴ = 4.782.969 cópias da mesma carta no tier inicial, sem contar drops de tier maior. A fusão é mais útil como destino para duplicatas. Avaliem tempo de aquisição por tier a partir de drops, pity e fusão juntos. Na interface, deixem claras as cartas que a auto-fusão vai consumir e protejam a intenção de quem está montando loadout.
- **Boss Rush e Raid.** Testem com grupos de tamanhos diferentes dentro das regras aprovadas, separando vitórias por execução de vitórias por poder bruto. Para avaliar se o co-op funciona, verifiquem se jogadores identificam um perigo comum e coordenam movimento. Depois, discutam premiação do `OPEN-004` com dados de duração, taxa de conclusão e repetição.
- **Ranking.** Antes de definir prêmios, comparem distribuição de melhor onda entre perfis novos e avançados e avaliem o efeito da progressão paga. Uma classificação de temporada ou por condições de run pode ser testada como proposta se o ranking geral mostrar pouca renovação.

## Riscos a validar antes de compras reais

| Prioridade | Evidência ou hipótese | Validação proposta para B |
|---|---|---|
| Alta · Recibo reconhecido cedo | Na revisão Git, `MonetizationService.ProcessPurchaseByKey` marca o recibo na memória antes de `SaveProfile`. Se o salvamento falhar, uma nova chamada pode entrar no retorno de recibo já processado enquanto o perfil continua em memória. | Falhar o armazenamento, reapresentar o recibo, reiniciar/reconectar e conferir que o reconhecimento depende de uma concessão persistida uma única vez. |
| Alta · Perfis concorrentes | Na revisão Git, `DataService.SaveProfile` grava uma cópia do perfil e a função de `UpdateAsync` retorna esse snapshot. O uso de `UpdateAsync`, por si só, não demonstra que um snapshot antigo será rejeitado. | Testar autosave concorrente com compra, migração de sessão, encerramento e reconexão rápida. Verificar consistência entre inventário, saldo e recibos. |
| Alta · Troca interrompida | `TradingService` reseta os aceites em alteração de oferta e tem estado de execução. A revisão estática não comprova recuperação ao persistir dois perfis. | Forçar saída e falha de gravação no fechamento da troca. Conferir as duas contas após reconectar, incluindo cartas equipadas e tokens. |
| Alta · Aleatoriedade paga | Pacote Ultimate e giros compráveis precisam de revisão de odds e elegibilidade antes de ativar os IDs. As regras do Roblox abrangem compras diretas e indiretas e a troca de itens pagos. | Mostrar as probabilidades numéricas reais dos resultados antes da compra, incluindo modificadores quando aplicáveis. Validar no servidor os caminhos de usuário elegível e restrito, inclusive o fluxo de troca. |

Referência da plataforma: [Política de itens aleatórios pagos do Roblox](https://create.roblox.com/docs/production/monetization/paid-random-items).

## Desempenho e conteúdo

O histórico de 176 inimigos simultâneos é referência para o servidor e não mede, por si só, custo dos VFX no celular. Repetir com bases vizinhas ocupadas, habilidades concorrentes e painéis da Trilha B abertos, medindo frame time, picos e memória ao longo de várias runs. B pode testar limites de partículas, áudio e efeitos offscreen. A valida movimentação, IA e limpeza entre runs. Mantenham o indicador de área de dano visível mesmo com qualidade visual reduzida.

Para um beta fechado, a proposta é validar uma primeira run completa, uma progressão de cartas compreensível e o retorno após derrota. Antes do lançamento público, inventariem os assets de cartas, áudio e malhas usados e registrem origem, permissões e substitutos previstos para o material que ainda precisar de aprovação.

## Conciliação dos scripts

As assinaturas normalizadas dos 56 scripts do Studio foram comparadas com `768d8a9`. Há 40 correspondências e 16 diferenças. A cópia local contém 18 scripts e cada um coincide com a revisão Git de referência. Diferença confirma que o conteúdo mudou, mas não atribui autoria ou determina qual conteúdo deve prevalecer.

| Dono para revisão | Divergências em relação ao GitHub |
|---|---|
| A · Serviços travados | `AutoCastService`, `BossRaidService`, `BossRushService`, `BossService`, `EnemyAIService`, `RunLevelService` |
| B · Configuração e rede | `CardCatalog`, `RarityConfig`, `TrilhaBRemotes` |
| B · Servidor e UI | `EconomyService`, `TradingService`, `Client/UI/CardMenuController`, `Client/UI/RunHUDController` |
| Entrega de VFX · dono da integração | `SkillVFX/Luffy/Gatling`, `SkillVFX/Tanjiro/SunBreathing`, `Client/Skills/SkillVFXController` |

Cada dono revisa seu diff e registra a versão escolhida e o resultado do teste. A revisão conjunta fica restrita aos contratos entre trilhas e às dependências de lançamento. Alterações nos seis serviços travados aguardam autorização específica.
