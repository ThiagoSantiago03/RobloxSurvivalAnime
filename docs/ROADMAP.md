# Roadmap de integração e pré-lançamento

**Revisão:** 2 de dezembro de 2026 · **Place:** Sobrevivência de Anime (`99560341100249`) · **Universe:** `10779473165`

A referência de código desta revisão é [`768d8a9` no GitHub](https://github.com/ThiagoSantiago03/RobloxSurvivalAnime/tree/768d8a9816c9d3f8af5c94531595ac1d0c7b6566). O Studio estava em Edit. Os playtests de ondas, oito bases e VFX citados na [memória do projeto](../memory/CURRENT_STATE.md) são históricos. Consulte o [inventário e a posse dos módulos](PROJECT_STRUCTURE.md) antes de editar.

## Estado do jogo

| Marco | Estado observado |
|---|---|
| 0–2 · Infraestrutura, mapa e run | Oito bases, Hub, inimigos melee/ranged, waves, boss a cada dez ondas, câmera em terceira pessoa e draft temporário por XP com fila e escolha AFK. O draft ocupa o papel da antiga loja entre ondas (`DEC-016`). |
| 3 · Cartas e combate | Auto-cast com cinco slots, catálogo 50 × 15, inventário, loadout, Index, pacotes, pity e fusão já têm código integrado. VFX de Luffy e Tanjiro têm playtests registrados e precisam de regressão após a conciliação. |
| 4 · Meta e economia | Roleta, passe, missões, trocas, leaderboard e serviços de monetização estão presentes. IDs comerciais, persistência de compras, elegibilidade, calibração e premiação final precisam de validação. |
| 5 · Endgame | Arenas e serviços de Boss Rush e Boss Raid presentes. Testar o ciclo completo de party, saída e retorno com jogadores reais no ambiente de teste. Recompensas finais dependem de `OPEN-004`. |
| 6 · Pré-lançamento | O teste histórico registrou 176 inimigos simultâneos e 59,2 FPS médios. Repetir na versão candidata com VFX concorrentes, interfaces e dispositivos representativos. |

## Ordem de trabalho

| Ordem | Responsável | Entrega | Critério de aceite |
|---|---|---|---|
| 1 · Conciliação | A coordena, cada trilha revisa seus scripts | Comparar as 16 divergências de conteúdo entre o Studio e a revisão Git, registrando origem, versão escolhida e teste por módulo. | Toda diferença tem dono e destino registrado. Qualquer edição em item `LOCKED` recebe autorização específica. O PR e a versão do Place apontam para a mesma entrega. |
| 2 · Primeira run | A valida run e combate. B valida onboarding, cartas e UI. | Playtest de conta nova em PC e celular, com progressão pacote inicial → equipar → iniciar → draft → boss ou derrota → voltar. | Registrar tempo até a primeira ação, onda alcançada, abandono por etapa, capacidade de retomar após derrota e legibilidade da HUD. Comparar ondas alcançadas com a expectativa de 5–10 da primeira run (`DEC-003`). |
| 3 · Persistência, compras e trocas | B implementa e valida. A coordena a integração. | Perfis, recibos, resgate, trocas, probabilidades e elegibilidade. Configurar IDs comerciais após validação dos fluxos e aprovação dos produtos. | Simular falha de gravação, reentrega de recibo, reconexão, encerramento do servidor e troca interrompida. Compra confirmada persiste uma única concessão. Restrições e probabilidades correspondem ao caminho habilitado para cada jogador. |
| 4 · Endgame e desempenho | A valida arenas, IA e transições. B valida UI, recompensas e efeitos de cartas. | Boss Rush, Raid com até cinco jogadores e teste de oito bases com VFX. | Testar entrada, desistência, desconexão, vitória, derrota, retorno e limpeza. Registrar tempo de quadro, picos, memória e legibilidade em PC e dispositivo móvel de referência. |
| 5 · Conteúdo e lançamento | A e B, com aprovação do administrador | Resolver decisões em aberto, revisar arte/áudio, identificar versão candidata e executar QA final. | Revisão Git e versão do Place registradas. Fluxos habilitados têm evidência de teste, escopo de beta acordado e procedimento de reversão. Publicação e novos locks dependem de aprovação. |

A Trilha B pode preparar os cenários de persistência enquanto a A concilia seus módulos. Playtests que comparam resultados entre as trilhas devem registrar a revisão e a versão exatas.

## Decisões para revisão com os dois desenvolvedores

- **OPEN-002** — Raridades, pacotes e pity têm parâmetros registrados em `DEC-020`. A calibração final da roleta e a revisão do catálogo seguem abertas (`DEC-021`).
- **OPEN-003** — A câmera em terceira pessoa foi decidida. Público-alvo, artes finais e direção de áudio continuam em aberto.
- **OPEN-004** — Premiações finais de leaderboard e Boss Raid foram adiadas para o fechamento do jogo (`DEC-019`).

A [análise de pré-lançamento](PRELAUNCH_REVIEW.md) detalha as hipóteses, testes e melhorias sugeridas. As decisões aprovadas ficam no [registro de decisões](../memory/DECISIONS_LOG.md).
