# Roadmap de desenvolvimento

**Revisão:** 2 de dezembro de 2026 · **Place:** Sobrevivência de Anime (`99560341100249`) · **Universe:** `10779473165`

A referência de código desta revisão é [`768d8a9` no GitHub](https://github.com/ThiagoSantiago03/RobloxSurvivalAnime/tree/768d8a9816c9d3f8af5c94531595ac1d0c7b6566). O Studio estava em Edit. Os playtests de ondas, oito bases e VFX citados na [memória do projeto](../memory/CURRENT_STATE.md) são históricos. Consulte o [inventário e a posse dos módulos](PROJECT_STRUCTURE.md) antes de editar.

## Entrega no Studio

Team Create v53 · desktop · 02/12/2026. Thiago (A) aplicou a limpeza das oito arenas, identificação por retrato e nome, início pela HUD com validação no servidor e spawn aleatório no perímetro. No Play Solo, o botão apareceu na base própria e ficou oculto na base alheia, onde o servidor recusou iniciar. Léo (B) fica com o acesso a pacotes exclusivo no hub e a redução do dock durante o combate. Próximo teste conjunto: dois jogadores, saída e reocupação, draft e retorno após a onda de chefe.

## Estado do jogo

| Marco | Estado observado |
|---|---|
| 0–2 · Infraestrutura, mapa e run | Oito bases, Hub, inimigos melee/ranged, waves, boss a cada dez ondas, câmera em terceira pessoa e draft temporário por XP com fila e escolha AFK. O draft ocupa o papel da antiga loja entre ondas (`DEC-016`). |
| 3 · Cartas e combate | Auto-cast com cinco slots, catálogo 50 × 15, inventário, loadout, Index, pacotes, pity e fusão já têm código integrado. VFX de Luffy e Tanjiro têm playtests registrados e precisam de regressão após a conciliação. |
| 4 · Meta e economia | Roleta, passe, missões, trocas, leaderboard e serviços de monetização estão presentes. IDs comerciais, persistência de compras, elegibilidade, calibração e premiação final precisam de validação. |
| 5 · Endgame | Arenas e serviços de Boss Rush e Boss Raid presentes. Testar o ciclo completo de party, saída e retorno com jogadores reais no ambiente de teste. Recompensas finais dependem de `OPEN-004`. |
| 6 · Pré-lançamento | O teste histórico registrou 176 inimigos simultâneos e 59,2 FPS médios. Repetir na versão candidata com VFX concorrentes, interfaces e dispositivos representativos. |

## Entrega atual prioritária — arena e interface desktop

| Entrega | Dono | Aceite na câmera do jogador |
|---|---|---|
| Arena de combate | Thiago (A) | Retirar balcão de pacotes, pilar e pad de iniciar das oito bases. Migrar primeiro as dependências de RunControlPad no alocador, tipos e WaveManager para que o servidor continue inicializando. |
| Identidade da base | Thiago (A) | Retrato e nome do dono acima da arena ocupada. A base vaga fica sem identificação. Ao sair ou trocar de dono, remover retrato antigo. Limitar distância e escala para evitar sobreposição de bases vizinhas. |
| Início contextual | Thiago (A) | Exibir Iniciar na própria arena quando disponível. Servidor confere base atribuída, posição nos limites locais do piso, estado da run e endgame. Testar hub, ponte, base alheia e dois cliques consecutivos. |
| Entrada das hordas | Thiago (A) | Sortear posições válidas ao longo do perímetro, variando direção de chegada. Evitar pontos ocupados e proximidade imediata do jogador. Dar um breve aviso visual apenas no local de um nascimento iminente. |
| HUD de combate | Thiago (A) + Léo (B), cada um no seu controlador | A organiza vida, XP e objetivo. B recolhe os oito atalhos de metajogo durante a luta e torna os slots de cartas compactos. Draft recebe foco entre ondas. Conferir sobreposição com VFX e menus em desktop. |
| Mercado e retorno | Léo (B) integra a interação; Thiago (A) cuida do espaço físico | Mercado acessível somente no Hub Central, inclusive pelo fluxo de interface. Após derrota mostrar resultado e permitir iniciar de novo na base ou seguir até o mercado. |
| Direção de arte | Thiago (A) cenário e ameaças; Léo (B) cartas e menus | Arena com borda e piso legíveis, hub reconhecível à distância, placas visíveis por contexto. Usar material e silhueta para navegação. Reservar o maior contraste para perigos, escolhas e interação próxima. |

Validar primeiro em uma base com câmera desktop de jogo, depois aplicar às oito e conferir alocação, liberação e isolamento. O teste seguinte percorre entrada pelo hub, run, draft, chefe e retorno. Mobile e modos alternativos continuam para etapas posteriores.

## Marco atual — A run desktop da Wave 1 à Wave 10

O jogador entra na base, inicia com uma carta, move-se para sobreviver enquanto as cartas atacam automaticamente, ganha XP por abate e escolhe 1 entre 3 buffs por nível no fim da onda. Os buffs duram a run. A cada dez ondas aparece um chefe da própria run. Na derrota, o jogador vê seu resultado, usa o ouro para progredir nas cartas e pode tentar novamente.

O escopo desta etapa é desktop. Mobile fica para o final do desenvolvimento. Boss Rush e Boss Raid são frentes futuras. O boss da Wave 10 integra este marco.

| Ordem | Responsável | Entrega | Critério de aceite |
|---|---|---|---|
| 0 · Estabelecer a sessão de referência | A coordena. B valida o perfil inicial. | Playtest desktop com perfil novo, uma carta inicial e sem Luffy/Tanjiro injetados para QA. Revisar as divergências Studio/Git apenas dos módulos envolvidos nesta etapa, conforme a posse e os locks. | Registrar a versão dos scripts, carta, tempo e resultado por onda, HP, abates, XP, quantidade de drafts e ouro. Repetir com estilos distintos de carta para evitar calibrar em cima de um único sorteio. |
| 1 · Leitura e feedback da run | A cuida da HUD de run e dos sinais de ameaça. B revisa a legibilidade dos VFX de cartas sob sua posse. | HP atual/máximo, objetivo de sobreviver, timer, recorde atualizado no encerramento e contraste entre aviso de ataque inimigo e efeito aliado. | Durante combate é possível identificar vida, dano recebido e ameaça. Wave normal com inimigos vivos termina no timer. Ao morrer ou encerrar, o resultado aparece e o recorde é atualizado na hora. |
| 2 · Draft e curva das ondas 1–9 | A valida XP, aplicação de buffs e evolução de inimigos. B acompanha a variação entre cartas. | Validar a transição entre combate e draft, medir o impacto da fila e ajustar parâmetros só após estabelecer a curva de referência. | Zero nível pendente avança sem modal. Um nível dá uma escolha de 3. Vários níveis produzem uma escolha por nível, inclusive com timeout AFK. Buffs afetam a run e são limpos no reinício. Comparar a primeira run com a expectativa de 5–10 ondas do GDD. |
| 3 · Chefe da Wave 10 | A cuida do spawn, ataques, HUD e transição. | Testar um encontro legível com HP do chefe, antecipação de ataques e avanço condicionado à derrota do chefe. | Testar chefe abatido, derrota do jogador e chefe vivo além do tempo usado nas ondas comuns. Para a regressão, conferir a volta às ondas comuns e o spawn do próximo marco na Wave 20. |
| 4 · Fechar o ciclo base → run → base | A valida reset e limpeza. B valida pacote inicial, ouro e equipagem. | Jogar até derrota, coletar o resultado, comprar pacote quando houver saldo, equipar a carta e recomeçar. | Ouro e recorde coerentes, sem inimigos ou buffs remanescentes, com Wave 1 na nova tentativa. Confirmar isolamento entre duas bases em desktop antes de ampliar a validação. |

### Pontos para confirmar durante o marco

- **Ondas comuns.** O GDD define sobrevivência até o fim do timer. O contador atual informa inimigos ativos em relação ao teto. A HUD deve explicitar o objetivo e evitar que o contador pareça uma meta de abates.
- **Ondas de chefe.** Não têm limite de tempo. O combate continua até derrotar o chefe ou morrer. Após derrotá-lo, o draft pendente é resolvido antes da próxima onda.
- **Ritmo do draft.** Três escolhas apareceram após a primeira onda em teste com cartas extras de QA. Medir XP e tempo total de escolha com uma carta antes de ajustar a curva ou o timer. Preservar uma seleção entre três opções por nível e a resolução AFK.

O trabalho de conteúdo, compras, trocas, endgame e lançamento permanece como backlog. A [análise de pré-lançamento](PRELAUNCH_REVIEW.md) conserva o contexto mais amplo.

## Decisões para revisão com os dois desenvolvedores

- **OPEN-002** — Raridades, pacotes e pity têm parâmetros registrados em `DEC-020`. A calibração final da roleta e a revisão do catálogo seguem abertas (`DEC-021`).
- **OPEN-003** — A câmera em terceira pessoa foi decidida. Público-alvo, artes finais e direção de áudio continuam em aberto.
- **OPEN-004** — Premiações finais de leaderboard e Boss Raid foram adiadas para o fechamento do jogo (`DEC-019`).

A [análise de pré-lançamento](PRELAUNCH_REVIEW.md) detalha as hipóteses, testes e melhorias sugeridas. As decisões aprovadas ficam no [registro de decisões](../memory/DECISIONS_LOG.md).

## Ajuste do holograma de dono — 2026-12-02

Thiago ajustou o `OwnerHologram` na `Base_1`. O mesmo deslocamento foi aplicado e conferido nas oito arenas do Place `99560341100249`. Todas usam `StudsOffsetWorldSpace = (0, 50, 0)` em relação ao `ArenaFloor`. Alteração salva no Team Create v55. O script de migração reproduz o valor também em hologramas existentes.

## Nova direção visual do mapa

Veja o [roadmap visual](ROADMAP_VISUAL_MAPA.md) e a validação parcial da Base 1 na v56.
