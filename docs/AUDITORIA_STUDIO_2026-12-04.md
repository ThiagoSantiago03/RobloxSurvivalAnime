# Auditoria Studio e GitHub · 4 de dezembro de 2026

**Estado** Provisório. Este registro descreve o que foi observado no Place `99560341100249` em Edit e a autoria esclarecida por Thiago. Nenhuma entrega é definitiva. A auditoria não aprova mecânicas, não altera o Studio e não substitui os checkpoints de cada trilha.

## Referências consultadas

| Referência | Revisão auditada | Situação |
|---|---|---|
| `main` | `b055d6c` | Os dois commits após `768d8a9` adicionaram e removeram um arquivo de teste, sem efeito líquido na árvore |
| `feat/run-chefe-desktop` | `a084129` | Trilha A e [PR #2](https://github.com/ThiagoSantiago03/RobloxSurvivalAnime/pull/2) |
| `feat/leo-trilha-b` | `32f78d5` | Entregas e checkpoints da Trilha B |

Comparamos 65 fontes pelos caminhos correspondentes, normalizando quebras de linha e espaços finais. 43 correspondem a pelo menos uma branch de trabalho, 19 divergem em texto e 3 não foram encontrados nessas branches. Diferença textual por si só não prova alteração funcional. Não houve playtest nesta auditoria.

## Trilha A · Thiago

- Oito santuários, hologramas a 50 studs e hub circular de 176 studs confirmados no Studio. Montagem das arenas, do hub e das estações, com acabamento sem neon visível, documentada no PR #2.
- `WaveManager`, `Client.Controllers.RunHUDController`, `BaseAllocationService`, `ServerMain` e `GameTypes` correspondem à branch A. Isso inclui início contextual da run e progressão condicionada à derrota do chefe sem limite de tempo.
- `EnemyAIService` diverge em texto. A comparação por linhas sem comentários, ordem e espaços não mostrou linhas de código novas ou removidas; revisar diff e ordem antes de sincronizar.
- `AutoCastService` tem declaração adicional de `customDamageMults`; `BossRushService` guarda o retorno de `task.wait(0.2)` em `step`. O impacto não foi demonstrado.
- Permanecem pendentes o teste funcional das estações e a avaliação de duas runs simultâneas.

## Trilha B · Léo

- Léo adicionou parte da HUD. Sua branch registra a MainHUD, o Índice com 50 personagens e 15 raridades, os fluxos separados de Loja e Pacotes e os atalhos Base e Praça.
- `HUDTravel`, os módulos do Índice, `CardMenuController` e `PacksGachaController` correspondem ao Studio. A HUD vista no Studio usa ícones próprios de Base e Praça e removeu Trocas da integração. A vitrine volta a exibir Passe de Batalha e deixa de listar Tokens de Troca. `HubMenusController` volta a expor Ranking e Passe em partes da navegação. `Client.UI.RunHUDController` (dock da Trilha B) também diverge do GitHub. A configuração atual é provisória.
- A superfície da grama e a correção de cintilação estão documentadas na branch B. O Studio confirma 2.314 peças sem colisão, terreno decorativo de 2.048 × 2.048 studs e Baseplate transparente. Impacto de desempenho ainda não medido.
- VFX de Tanjiro diverge em textura, âncoras, duração e comportamento dos rastros, com escala 1,85 no controlador do Studio. O checkpoint do Léo registra o adiamento da restauração de sua cópia. A origem da versão observada no Studio segue sem confirmação.
- Outras divergências de texto observadas incluem `RunLevelService`, `BossService`, `BossRaidService`, `EconomyService`, `TradingService`, `RarityConfig`, `CardCatalog`, `TrilhaBRemotes` e o VFX Gatling de Luffy. A autoria desses diffs segue sem confirmação.

## Booster Pack · criação de Thiago, inclusão no Studio por Léo

Protótipo visual. Thiago criou o sistema e Léo o adicionou ao Studio. Os três componentes observados são `ServerScriptService.BoosterPackServer`, `StarterPlayer.StarterPlayerScripts.BoosterPackClient` e `ReplicatedStorage.BoosterPackAnimation`. Esses fontes não foram encontrados nos caminhos correspondentes nas branches auditadas.

O botão **ABRIR BOOSTER (TESTE)** aciona sorteio e revelação próprios. Cliente e servidor verificam `IsStudio()`, e o preço configurado é zero. A futura integração ao fluxo oficial de Pacotes permanece em aberto. Nenhum código do protótipo foi exportado neste registro.
