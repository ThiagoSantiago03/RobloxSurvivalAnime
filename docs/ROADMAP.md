# ROADMAP.md — Plano Completo de Desenvolvimento (Roblox Survival Anime)

> **Projeto:** Roblox Survival Anime (*Sobrevivência de Anime*)  
> **Place Roblox Studio:** `Sobrevivência de Anime` (`placeId: 99560341100249` | `universeId: 10779473165` | `studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
> **Estado Inicial Verificado no Studio:** Template padrão `Baseplate` em `Workspace` e `Lighting` padrão; `ReplicatedStorage`, `ServerScriptService`, `ServerStorage`, `StarterGui`, `StarterPlayerScripts` e `StarterCharacterScripts` com **0 scripts e 0 módulos**.  
> **Fonte da Verdade:** [GDD.md](../GDD.md) | **Estrutura Técnica:** [PROJECT_STRUCTURE.md](./PROJECT_STRUCTURE.md) | **Memória de Decisões:** [DECISIONS_LOG.md](../memory/DECISIONS_LOG.md)

---

## Legenda de Status dos Marcos

- **`[LOCKED]`** — Entregue, validado ou congelado como baseline do projeto; **proibido alterar** sem permissão explícita do Administrador do Jogo.
- **`[EM ABERTO]`** — Depende de resposta oficial do Administrador antes de qualquer implementação (`Perguntar ao Administrador antes de implementar`).
- **`[PENDENTE]`** — Especificado no GDD e pronto para implementação assim que suas dependências (e eventuais bloqueadores `[EM ABERTO]`) estiverem resolvidas.

---

## Baseline Já Existente no Projeto (`[LOCKED]`)

Antes da Fase 0 de código Luau, os seguintes artefatos já existem e permanecem protegidos em [LOCKED_MODULES.md](../memory/LOCKED_MODULES.md):

| Marco / Artefato | Status | Observação |
| :--- | :--- | :--- |
| `B-01`: `GDD.md` (10 seções) e `arquitetura_jogo.html` + `assets/*` + `_deploy/*` + `wrangler.jsonc` + `roblox-survival-anime.zip` | `[LOCKED]` | Contrato de design e protótipo visual publicados em `https://roblox-survival-anime.contatoplataformadelta.workers.dev`. |
| `B-02`: Governança e Equipe Multi-Agente (`GEMINI.md`, `AGENTS.md`, `memory/*`, `.agents/AGENTS_ROSTER.md`, 7 skills) | `[LOCKED]` / Ativo | Regras de boot de memória, proteção de locks e pergunta antes de chutar ativas. |
| `B-03`: Template base do Place `Sobrevivência de Anime` no Studio | `[LOCKED]` *(Preventivo)* | Inventário verificado (`Baseplate`, `SpawnLocation`, `Terrain`, `Camera`, `Lighting` padrão; `0` scripts). |

---

## Bloqueadores de Decisão do Administrador (`[EM ABERTO]`)

> **REGRA INEGOCIÁVEL (`Perguntar ao Administrador antes de implementar`):** Nenhum agente pode adivinhar, inventar números ou implementar código definitivo para as mecânicas dependentes dos **4 bloqueadores abaixo** sem aprovação explícita do Administrador do Jogo.

| ID | Bloqueador / Lacuna no GDD | Estado / Pergunta Objetiva para o Administrador | Impacto Direto no Roadmap |
| :--- | :--- | :--- | :--- |
| **`OPEN-001`** | **Lojinha / Level-Up Entre Waves** | **RESOLVIDO (`DEC-016`):** Inimigos dão **XP**; ao subir de nível, abre janela entre waves para escolher **1 de 3 buffs** válidos pela **run inteira** (fila sequencial se subir vários níveis + **timer/cooldown AFK** que escolhe aleatoriamente). | Desbloqueia **Milestone 2.5** (`RunLevelService` e `LevelUpDraftGui`). |
| **`OPEN-002`** | **~15 Raridades, Drop Rates & Pity** | **PARCIAL (`DEC-018`):** Definido **~15 raridades por carta** (em vez de 5). Falta definir **nomes dos ~15 tiers**, **porcentagens exatas (%)** por pacote/roleta e **limite do Pity**. | Bloqueia calibração final de **Milestones 3.3 e 4.1** (`RarityConfig`, `PackConfig`, `DropTables`). |
| **`OPEN-003`** | **Câmera, Público-alvo, Arte & Áudio** | **PARCIAL (`DEC-017`):** Câmera definida como **3ª pessoa padrão do Roblox**. Público-alvo, estética visual e áudio ficam para calibração futura. | Desbloqueia **Milestones 0.4 e 1.4** (câmera e escala das 8 bases); `6.2` aguarda arte/áudio. |
| **`OPEN-004`** | **Premiações de Leaderboard & Boss Raid** | **PENDENTE (Admin):** Premiação exata do Leaderboard (Top 3/5) e da Boss Raid (5 jogadores) mantida pendente por enquanto. | Mantém **Milestones 4.5 (prêmios) e 5.2 (recompensa final)** pendentes; não bloqueia Fases 0–3. |

### Decisões Secundárias de Calibração (Confirmar antes da Fase 3 / Fase 4)
- **Lista oficial dos 50 personagens de anime e suas 50 habilidades** (`GDD.md §3` cita 50 personagens; `arquitetura_jogo.html` exemplifica 5: Goku, Naruto, Luffy, Gojo, Tanjiro).
- **Preços finais em Ouro e Robux:** custo do Pacote Comum em ouro, Pacote Ultimate em Robux, Token de Troca em ouro vs. Robux, giros extras da Roleta em Robux, calibração do Gamepass **2x Ouro (+100%)** (`~100 Robux` no GDD), e priorização dos itens QoL sugeridos (*Multi-Open 3x/10x*, *Auto-Fusão*, *Expansão de Inventário*, *Luck Boost*).

---

## Fase 0 — Infraestrutura, Studio MCP, Memória e Arquitetura Base

**Objetivo:** Preparar a fundação compartilhada em `ReplicatedStorage/Shared`, contratos `RemoteEvents`/`RemoteFunctions`, camada de persistência `DataStore` (sem Rebirth) e ciclo de sincronização seguro entre `src/` e o Place `Sobrevivência de Anime`.

### Milestone 0.1 — Alinhamento de Workspace e Bootstrap de `src/`
- **Status:** `[EM TESTE / CONCLUÍDO NO STUDIO]` *(aguardando revisão e LOCK do Administrador)*.
- **Dependências:** Baseline `B-01` e `B-02` `[LOCKED]`.
- **Agente Responsável:** `agente-memoria-arquiteto` (coordenação) + sessão principal com MCP `Roblox_Studio`.
- **Escopo:**
  - Criar a estrutura de diretórios `src/` definida em [PROJECT_STRUCTURE.md](./PROJECT_STRUCTURE.md) sem mover ou tocar em `GDD.md`, `arquitetura_jogo.html`, `assets/`, `_deploy/`, `wrangler.jsonc` ou `roblox-survival-anime.zip`.
  - Criar as pastas raiz equivalentes no Roblox Studio (`ReplicatedStorage/Shared`, `ServerScriptService/Server`, `ServerStorage/*`, `StarterPlayerScripts/Client`, `StarterGui/*`).
- **Definition of Done:**
  - Árvore local `src/` espelha exatamente os serviços do Studio.
  - Pastas raiz criadas no Studio sem deletar ou corromper instâncias existentes do template.
- **Verificação no Studio (MCP):**
  - `get_studio_state` confirmando `studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e` em `Edit`.
  - `search_game_tree(max_depth=3)` confirmando criação das pastas sem erros e preservação dos objetos base.

### Milestone 0.2 — Configs Compartilhadas Base e Contratos de Rede (`Shared/Config` e `Remotes`)
- **Status:** `[EM TESTE / CONCLUÍDO NO STUDIO]` *(GameConstants, WaveConfig, StarterLoadoutProvider, Remotes, GameTypes implementados; RarityConfig/CardCatalog iniciados pela Trilha B)*.
- **Dependências:** Milestone 0.1.
- **Agente Responsável:** `agente-combate-waves` + `agente-cartas-gacha` + `agente-economia-monetizacao` (alinhados via `Shared`).
- **Escopo:**
  - Implementar `GameConstants.luau` (8 bases, 5 slots equipáveis, Boss a cada 10 waves, `RebirthEnabled = false`, `FranchiseSynergyRequired = false`).
  - Implementar `RarityConfig.luau` com as **5 raridades oficiais** (`Comum`, `Raro`, `Elite`, `Lendária`, `Mítica`) usando inicialmente os multiplicadores de referência do protótipo visual em `arquitetura_jogo.html` como placeholders calibráveis.
  - Implementar `GameTypes.luau` e `Remotes.luau` (registro centralizado de `RemoteEvents` e `RemoteFunctions` com validação de payload).
- **Definition of Done:**
  - Todos os `ModuleScripts` de configuração base compilam sem erros de sintaxe ou dependência circular.
  - Contrato único de Remotes publicado em `ReplicatedStorage/Shared/Network`.
- **Verificação no Studio (MCP):**
  - `start_stop_play(is_start=true)` + `get_console_output()` com 0 erros/warnings ao requerer os módulos no servidor e no cliente, seguido de `start_stop_play(is_start=false)`.

### Milestone 0.3 — Camada de Persistência (`DataService`) sem Rebirth
- **Status:** `[PENDENTE]`
- **Dependências:** Milestone 0.2.
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Criar `DataService.luau` com DataStore seguro (`Profile` em memória, retry exponencial, `BindToClose`, auto-save periódico e versionamento de schema).
  - Esquema inicial do perfil: `Gold`, `CardsInventory`, `EquippedLoadout` (até 5 slots), `UnlockedIndex`, `PityCounters`, `BestWaveRecord`, `TradeTokens`, `BattlePassData`, `DailyMissions`, `SeasonalWheelLastFreeSpin`, `HasStarterPack`.
  - Garantir por arquitetura que **não existe função de reset/Rebirth de coleção**.
- **Definition of Done:**
  - Entrada e saída de jogador carregam e salvam perfil com fallback seguro em Studio (quando API Services estiverem habilitadas ou mock local em teste).
  - Nenhum dado sensível de inventário/ouro confia em escrita vinda do cliente.
- **Verificação no Studio (MCP):**
  - `start_stop_play` com simulação de `PlayerAdded`/`PlayerRemoving`, verificando logs limpos em `get_console_output` e persistência consistente.

### Milestone 0.4 — Desbloqueio Inicial das Decisões `OPEN-001` a `OPEN-004`
- **Status:** `[EM ABERTO]` — **Perguntar ao Administrador antes de implementar** os dependentes.
- **Dependências:** Milestone 0.1.
- **Agente Responsável:** `agente-memoria-arquiteto`.
- **Escopo:**
  - Apresentar ao Administrador as 4 perguntas objetivas (`OPEN-001` a `OPEN-004`) e registrar as respostas oficiais em [DECISIONS_LOG.md](../memory/DECISIONS_LOG.md) antes de iniciar os módulos bloqueados das Fases 1–5.
- **Definition of Done:**
  - As 4 decisões registradas como `APROVADAS` em `memory/DECISIONS_LOG.md` pelo Administrador.
- **Verificação no Studio (MCP):** N/A (portão documental e de aprovação).

---

## Fase 1 — Mapa 3D, 8 Bases Amplas, Hub Central & Otimização de Servidor

**Objetivo:** Construir no `Workspace` e `Lighting` o espaço físico do servidor social para **8 jogadores simultâneos**, garantindo bases amplas para combate estilo *Brotato* em tempo real e estabilidade de desempenho.

### Milestone 1.1 — Geometria das 8 Bases Amplas (`Workspace/Map/Bases`)
- **Status:** `[EM TESTE / CONCLUÍDO NO STUDIO]` *(8 bases 120×120 + spawns + pads construídos; aguardando aprovação visual/LOCK do Administrador)*.
- **Dependências:** Fase 0 concluída (Milestones 0.1–0.3); recomendável confirmação de câmera (`OPEN-003`) para calibrar área visível.
- **Agente Responsável:** `agente-mapa-arenas-3d`.
- **Escopo:**
  - Construir `Base_1` até `Base_8` dispostas ao redor do Hub Central, todas visíveis no servidor social (`GDD.md §8`).
  - Garantir que cada base seja **ampla o bastante para combate em tempo real dentro dela** (`ArenaFloor`, `ArenaBounds`, `PlayerSpawn`, `EnemySpawnPoints` periféricos, `BasePackStand` para mercadinho local da base).
  - Aplicar criação via `execute_luau` em lotes com `task.wait()` para evitar congelamento do Studio (`[AGENTS_ROSTER]`).
- **Definition of Done:**
  - 8 bases idênticas em área jogável, com colisões limpas, spawns livres e baixo número de peças (sem excesso de `UnionOperation` ou luzes dinâmicas caras).
- **Verificação no Studio (MCP):**
  - `search_game_tree` em `Workspace/Map/Bases` verificando `Base_1..Base_8` e filhos obrigatórios.
  - `screen_capture` aéreo e ao nível do personagem em múltiplas bases.

### Milestone 1.2 — Alocação Automática de Base (`BaseAllocationService`)
- **Status:** `[TESTADO NO PLAYTEST]` *(Base 1 alocada e jogador teleportado automaticamente com 0 erros; aguardando LOCK do Administrador)*.
- **Dependências:** Milestones 0.3 e 1.1.
- **Agente Responsável:** `agente-economia-monetizacao` + `agente-mapa-arenas-3d`.
- **Escopo:**
  - Ao entrar no servidor, alocar automaticamente o jogador a uma das 8 bases livres (`PlayerSpawn`), exibindo placa/identificador do dono e garantindo teleporte inicial direto para sua base.
  - Liberar a base e limpar entidades residuais imediatamente quando o jogador sair.
- **Definition of Done:**
  - Jogador nasce automaticamente dentro da base alocada; saída limpa 100% dos monstros/VFX da base.
- **Verificação no Studio (MCP):**
  - `start_stop_play` + `character_navigation` dentro da base alocada + `get_console_output`.

### Milestone 1.3 — Hub Central Social (`Workspace/Map/HubCentral`)
- **Status:** `[EM TESTE / CONCLUÍDO NO STUDIO]` *(Hub + 5 estações + 8 passarelas construídos; falta conectar ações finais de cada estação na Fase 4/5)*.
- **Dependências:** Milestone 1.1.
- **Agente Responsável:** `agente-mapa-arenas-3d`.
- **Escopo:**
  - Construir o Hub no centro do mapa contendo: NPC/Mercadinho Central de Pacotes, **Roleta Sazonal**, Placar Físico do **Leaderboard**, Portal de **Boss Rush** e Portal de **Boss Raid (5 jogadores)**.
  - Adicionar `ProximityPrompt` / zonas de interação bem sinalizadas para PC e Mobile.
- **Definition of Done:**
  - Todas as 8 bases têm acesso direto e rápido ao Hub Central sem bloqueios de colisão.
- **Verificação no Studio (MCP):**
  - `screen_capture` do Hub Central e `character_navigation` testando caminhada da Base até o Hub.

### Milestone 1.4 — Arenas de Endgame & Otimização (`BossRushArena`, `BossRaidArena`, `Lighting`, Culling)
- **Status:** `[GEOMETRIA PROTOTIPADA]` *(BossRushArena e BossRaidArena criadas isoladamente em Z=±640; Lighting/estética final aguardam `OPEN-003`)*.
- **Dependências:** Milestone 1.1 e decisão `OPEN-003`.
- **Agente Responsável:** `agente-mapa-arenas-3d`.
- **Escopo:**
  - Construir `BossRushArena` e `BossRaidArena` em coordenadas afastadas do Hub e das 8 bases (para teleporte limpo de até 5 jogadores na Raid).
  - Configurar `Lighting` estilizada anime leve (sem sombras pesadas desnecessárias em dezenas de props), `StreamingEnabled` / culling de distância para efeitos e limites de `Part`/partículas nas 8 arenas.
- **Definition of Done:**
  - Iluminação consistente sem queda de FPS; arenas isoladas acessíveis apenas por teleporte controlado pelo servidor.
- **Verificação no Studio (MCP):**
  - `screen_capture` em `HubCentral`, `Base_1` e `BossRaidArena`; `get_console_output` sem alertas de memória/streaming.

---

## Fase 2 — Core Loop de Run, Waves Infinitas, Inimigos & Lojinha Dinâmica

**Objetivo:** Fazer o ciclo central de sobrevivência funcionar de ponta a ponta dentro da base do jogador: iniciar Wave 1, sobreviver ao tempo da onda com cap seguro de monstros, enfrentar Boss a cada 10 ondas, coletar ouro e fechar a run com salvamento de recorde.

### Milestone 2.1 — Loop de Run & `WaveManager` (Progressão Infinita Nativa + Cap 8 Bases)
- **Status:** `[TESTADO NO PLAYTEST — WAVE 1]` *(Início da run, timer, teto min/max e sync HUD testados ao vivo; aguardando teste multi-wave/morte e LOCK)*.
- **Dependências:** Milestones 0.2, 0.3, 1.2.
- **Agente Responsável:** `agente-combate-waves`.
- **Escopo:**
  - Implementar início de run na própria base (Wave 1 em diante, **sem teto máximo de waves / sem modo Endless separado**).
  - Cada wave possui **tempo determinado** para sobreviver e **limite rígido de mínimo e máximo de monstros** simultâneos por base para proteger o servidor com 8 bases ativas.
  - Controlar estados da run por base: `Idle` → `WaveActive` → `BetweenWavesShop` → `WaveActive` / `RunEnded`.
  - Ao morrer (HP = 0): encerrar run, conservar 100% do ouro coletado e atualizar `BestWaveRecord` se superado.
- **Definition of Done:**
  - Jogador inicia Wave 1 na base, timer conta até 0, wave avança infinitamente (`1, 2, ... 10, 11...`) e nunca ultrapassa o teto `MaxEnemiesPerBase`.
- **Verificação no Studio (MCP):**
  - `start_stop_play` simulando run até múltiplas ondas e derrota intencional; confirmar transição limpa de estados em `get_console_output`.

### Milestone 2.2 — IA de Inimigos Melee e Ranged + Escalonamento
- **Status:** `[TESTADO NO PLAYTEST — WAVE 1]` *(ShadowOniMelee e VoidCasterRanged em ServerStorage; combate melee testado na Wave 1)*.
- **Dependências:** Milestone 2.1.
- **Agente Responsável:** `agente-combate-waves`.
- **Escopo:**
  - Criar `EnemyAIService.luau` e templates leves em `ServerStorage/Enemies/`:
    - **Melee:** persegue o jogador dono da base dentro dos limites da arena e aplica dano ao encostar/alcance curto.
    - **Ranged:** mantém distância tática e dispara projéteis evitáveis na direção do jogador.
  - Implementar escalonamento progressivo de **vida** e **dano** conforme o número da onda, mantendo a curva inicial calibrada para que a **carta comum inicial avance cerca de 5 a 10 ondas** (`GDD.md §2.2`).
- **Definition of Done:**
  - Monstros melee e ranged permanecem contidos dentro da respectiva base, não invadem bases vizinhas e escalam corretamente por onda.
- **Verificação no Studio (MCP):**
  - `start_stop_play` + `screen_capture` verificando movimentação melee/ranged, projéteis e ausência de vazamento para fora da base.

### Milestone 2.3 — Boss Waves (A Cada 10 Ondas: 10, 20, 30...)
- **Status:** `[TESTADO NO PLAYTEST — WAVE 10]` *(OverlordBoss 1815 HP spawnado na Wave 10 dentro do cap `W10_ENEMIES=10`; aguardando aprovação/LOCK do Administrador)*.
- **Dependências:** Milestone 2.2.
- **Agente Responsável:** `agente-combate-waves`.
- **Escopo:**
  - Na onda `wave % 10 == 0` (`10, 20, 30...`), spawnar um **Boss** via `BossService.luau` com pool de vida muito superior, habilidades exclusivas e combos telegráficos para pressionar a movimentação do jogador.
- **Definition of Done:**
  - Waves 10, 20, 30 invocam o Boss corretamente com aviso visual, telegraphs de combo evitáveis e limpeza ao morrer ou derrotar o jogador.
- **Verificação no Studio (MCP):**
  - Teste em Studio forçando entrada na Wave 10 e verificando comportamento/combos do Boss via `screen_capture` e `get_console_output`.

### Milestone 2.4 — Ouro por Abate Escalado & Coleta
- **Status:** `[PENDENTE]`
- **Dependências:** Milestones 0.3 e 2.2.
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Cada monstro abatido dropa uma quantia `X` de moedas de ouro que escala progressivamente conforme o número da onda.
  - Aplicar multiplicador de Gamepass **2x Ouro (+100%)** no servidor quando o jogador possuir o passe (`MonetizationService`).
  - Garantir que o ouro obtido na run seja creditado com segurança e preservado após a derrota (`GDD.md §2.5, §6`).
- **Definition of Done:**
  - Abates concedem ouro escalado pela wave, respeitam multiplicador 2x server-side e persistem após morte/reconexão.
- **Verificação no Studio (MCP):**
  - `start_stop_play` verificando incremento exato de ouro antes/depois do abate e após fim da run.

### Milestone 2.5 — Level-Up Draft Entre Waves (XP + 3 Opções + Timer AFK)
- **Status:** `[TESTADO NO PLAYTEST — MULTI-NÍVEL & AFK]` *(Desbloqueado por `DEC-016`: testados 2 níveis na mesma wave com abertura sequencial `P=2 -> P=1 -> P=0`, timer AFK 12s e aplicação de buff `HP+30`)*.
- **Dependências:** Milestone 2.1 + decisão `DEC-016` (aprovada em `2026-11-28`).
- **Agente Responsável:** `agente-economia-monetizacao` (lógica) + `agente-ui-ux-roblox` (`RunShopGui`).
- **Escopo:**
  - Ao fim de cada wave, pausar o spawn e abrir rapidamente na tela (`RunShopGui`) opções de melhorias **estritamente temporárias apenas para a run atual** (sem adicionar variáveis permanentes complexas ao avatar, conforme `GDD.md §6`).
  - Ao escolher ou fechar, iniciar imediatamente a próxima onda para manter o ritmo frenético.
- **Definition of Done:**
  - Buffs aplicam-se apenas durante a run ativa, expiram/resetam 100% quando a run termina e o painel abre/fecha sem travar o loop.
- **Verificação no Studio (MCP):**
  - `start_stop_play` + `user_mouse_input` comprando item entre waves, verificando efeito na wave seguinte e reset completo ao morrer.

---

## Fase 3 — Sistema de Cartas (50×5), Pacotes, Pity, Fusão, Index & Combate Auto-Cast

**Objetivo:** Substituir personagens 3D complexos pelo sistema completo de **50 personagens em 5 raridades**, equipagem livre de até **5 slots**, disparo automático sem travar o avatar, Fusão `3 → 1`, Index e Pity.

### Milestone 3.1 — Catálogo 50×5, Loadout Livre (5 Slots) & Sistema de Index
- **Status:** `[PENDENTE]` *(Catálogo completo de 50 nomes/habilidades sujeito à lista final validada com o Admin; arquitetura 50×5 e 5 cartas demo de `arquitetura_jogo.html` já prontas como base)*.
- **Dependências:** Milestone 0.2 e 0.3.
- **Agente Responsável:** `agente-cartas-gacha`.
- **Escopo:**
  - Estruturar `CardCatalog.luau` com **50 personagens de anime = 50 habilidades únicas**, existindo em todas as **5 raridades** (`Comum → Raro → Elite → Lendária → Mítica`), onde raridades maiores aumentam atributos e poder da habilidade (`GDD.md §3`).
  - Implementar `LoadoutService.luau` permitindo equipar **até 5 cartas** simultaneamente **sem nenhum bônus obrigatório por franquia/grupo** (`DEC-007`).
  - Implementar `IndexService.luau` registrando todas as cartas obtidas e exibindo a diferença de atributos entre tiers.
- **Definition of Done:**
  - 250 combinações (`50 × 5`) endereçáveis por ID único; jogador equipa qualquer combinação de até 5 cartas; Index atualiza em tempo real ao adquirir nova carta/raridade.
- **Verificação no Studio (MCP):**
  - Auditoria de tabela no console (`250` entradas válidas) + `start_stop_play` equipando 5 cartas de franquias mistas e abrindo o Index.

### Milestone 3.2 — Combate Auto-Cast (Melee & Ranged sem Animação Travada) + VFX das Habilidades
- **Status:** `[PENDENTE]`
- **Dependências:** Milestones 2.2 e 3.1.
- **Agente Responsável:** `agente-combate-waves` (cálculo autoritativo em `AutoCastService.luau`) + `agente-cartas-gacha` (VFX em `AutoCastVFXController.luau`).
- **Escopo:**
  - Ativar automaticamente as habilidades das até 5 cartas equipadas a cada intervalo de cooldown mirando o **monstro mais próximo** dentro da base do jogador (`GDD.md §4`).
  - Suportar disparo **À Distância** (projéteis/raios na direção do inimigo, ex.: Goku → *Kamehameha*), **Corpo a Corpo** (golpe/VFX gerado por proximidade ao inimigo, ex.: Luffy → *Gomu Gatling*) e **Área/AoE** (ex.: Gojo → *Vazio Roxo*).
  - Garantir **zero animação travada no avatar** (jogador apenas anda e desvia livremente).
  - Escalar os 50 VFX usando arquétipos reutilizáveis parametrizados por cor/elemento/raridade (partículas leves + pooling) para manter FPS estável nas 8 bases.
- **Definition of Done:**
  - Avatar movimenta-se livremente sem *animation lock* enquanto as 5 habilidades disparam no ritmo de seus cooldowns no inimigo mais próximo; VFX visíveis sem vazamento de `Part`s.
- **Verificação no Studio (MCP):**
  - `start_stop_play` + `character_navigation` desviando enquanto Auto-Cast abate monstros nas Waves 1–5; `screen_capture` dos VFX e inspeção de contagem de instâncias.

### Milestone 3.3 — Pacote Inicial, Compra de Pacotes & Sistema de Pity
- **Status:** `[EM ABERTO]` — **Perguntar ao Administrador antes de implementar (`OPEN-002`)**.
- **Dependências:** Milestones 0.3, 3.1 + resposta oficial de **`OPEN-002`** (drop rates exatos das 5 raridades e limiar exato do Pity).
- **Agente Responsável:** `agente-cartas-gacha`.
- **Escopo:**
  - Entregar **1 Pacote Comum Inicial** ao novo jogador ao entrar pela primeira vez (`GDD.md §2.1`), normalmente entregando 1 carta Comum (chance muito baixa de raridades altas).
  - Implementar `PackGachaService.luau` para compra/abertura de pacotes com **ouro** (mercadinho da base ou Hub Central) e pacotes avançados com **Robux** (ex.: *Pacote Ultimate*), executando 100% do RNG no servidor.
  - Implementar contador persistente de **Pity** progressivo (ex.: a cada X pacotes abertos, o pacote seguinte entrega chance elevada/garantida de raridade superior) e suporte planejado a *Multi-Open* (se aprovado pelo Admin).
- **Definition of Done:**
  - RNG validado server-side somando 100% por tabela, Pity incrementa e reseta corretamente ao cumprir garantia, e novo jogador conclui fluxo Pacote Inicial → Equipar → Wave 1.
- **Verificação no Studio (MCP):**
  - Simulação de 1.000 aberturas em script de QA verificando distribuição estatística, disparo do Pity e atualização do Index.

### Milestone 3.4 — Fusão de Cartas (`3 → 1`)
- **Status:** `[PENDENTE]`
- **Dependências:** Milestone 3.1.
- **Agente Responsável:** `agente-cartas-gacha`.
- **Escopo:**
  - Implementar `FusionService.luau`: ao possuir **3 cartas iguais da mesma raridade** (ex.: `3x Goku Comum`), validar transacionalmente no servidor (evitando duplicação ou uso de carta em uso se insuficiente), consumir as 3 e entregar **1 carta da raridade seguinte** (ex.: `1x Goku Raro`).
  - Bloquear fusão acima de `Mítica` (tier máximo) e atualizar automaticamente o Index caso a nova raridade seja inédita.
- **Definition of Done:**
  - Fusão atômica no servidor; impossível duplicar cartas por cliques rápidos; impossível fundir cartas insuficientes ou já no tier Mítico.
- **Verificação no Studio (MCP):**
  - `start_stop_play` fundindo 3 cartas comuns e verificando salto de raridade/atributos no loadout e no Index.

---

## Fase 4 — Meta-Jogo, Economia Social, Passe de Batalha & Monetização

**Objetivo:** Construir os sistemas de retenção, economia social e monetização justa (preservando equilíbrio F2P e **sem Rebirth**).

### Milestone 4.1 — Roleta Sazonal (Giro Gratuito + Giros Robux)
- **Status:** `[EM ABERTO]` — **Perguntar ao Administrador antes de implementar (`OPEN-002`)** (probabilidades exatas da Roleta).
- **Dependências:** Milestones 0.3, 1.3, 3.1 + `OPEN-002`.
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Implementar `SeasonalWheelService.luau` ligada ao modelo no Hub Central (`GDD.md §7, §10`).
  - Controlar **1 giro gratuito periódico** (cooldown diário ou a cada X horas definido) via timestamp persistido em servidor + compra de giros extras ilimitados com Robux.
- **Definition of Done:**
  - Cooldown do giro gratuito imune a alteração de relógio local; prêmio sorteado server-side entregue ao inventário/ouro.
- **Verificação no Studio (MCP):**
  - Teste em Play testando giro grátis, bloqueio antes do cooldown e entrega de recompensa.

### Milestone 4.2 — Passe de Batalha Sazonal (Trilha Grátis + Trilha Paga) & Missões Diárias
- **Status:** `[PENDENTE]` *(Lista final de prêmios sazonais/exclusivos validar com Admin na entrada da fase)*.
- **Dependências:** Milestones 0.3 e 3.1.
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Implementar `DailyMissionsService.luau`: missões recorrentes (sobreviver a X waves, derrotar Y monstros, abrir Z pacotes) com reset diário e recompensas em ouro/pacotes/XP de Passe.
  - Implementar `BattlePassService.luau`: **Trilha Grátis** (mais longa/simples) e **Trilha Paga (Premium)** desbloqueada via Robux com recompensas superiores e cartas exclusivas sazonais.
- **Definition of Done:**
  - Progresso das missões integra-se aos eventos de wave/abate/pacote; resgate idempotente nas duas trilhas do Passe.
- **Verificação no Studio (MCP):**
  - Teste em Play completando missão diária, ganhando XP do Passe e validando bloqueio da Trilha Paga para F2P.

### Milestone 4.3 — Sistema de Trocas Seguras (`Trading` com Tokens de Troca)
- **Status:** `[PENDENTE]` *(Confirmar preços exatos do Token em Ouro e Robux com o Admin)*.
- **Dependências:** Milestones 0.3, 2.4, 3.1.
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Implementar `TradingService.luau` com confirmação dupla e trava atômica de inventário.
  - Exigir obrigatoriamente **Tokens de Troca** para efetivar trocas entre jogadores (evitando doações livres de veteranos para iniciantes), permitindo obter Tokens por **quantia alta de moedas de ouro** ou **Robux**.
- **Definition of Done:**
  - Troca aborta automaticamente se qualquer parte não possuir Tokens suficientes, se desconectar ou alterar oferta sem reconfirmar.
- **Verificação no Studio (MCP):**
  - Teste com 2 clientes simulados no Studio (ou testes unitários de servidor em Play) garantindo atomicidade e consumo de Token.

### Milestone 4.4 — Monetização Robux, Gamepass 2x Ouro (+100%) & QoL Opcionais
- **Status:** `[PENDENTE]` *(Calibração final de preços Robux e priorização dos QoL opcionais com Admin)*.
- **Dependências:** Milestones 2.4, 3.3, 4.1, 4.2, 4.3.
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Implementar `MonetizationService.luau` usando `MarketplaceService.ProcessReceipt` (idempotente com registro de `PurchaseId` no DataStore para evitar perda ou duplicação de compra):
    - **Gamepass 2x Ouro (+100%)** permanente (referência GDD: ~100 Robux a calibrar).
    - Compra de **moeda / Pacote Ultimate** com Robux.
    - Compra de **giros extras na Roleta Sazonal**, **Tokens de Troca** e **Passe Premium**.
    - Itens QoL se aprovados pelo Admin: *Multi-Open (3x/10x)*, *Auto-Fusão*, *Expansão de Inventário*, *Luck Boost* temporário.
- **Definition of Done:**
  - Toda compra valida `ProcessReceipt` retornando `PurchaseGranted` apenas após salvar o benefício no perfil.
- **Verificação no Studio (MCP):**
  - Teste de compra simulada no Studio (Test Purchase prompt) verificando crédito único e persistência.

### Milestone 4.5 — Leaderboard Global (Maior Wave) & Premiação Top 3–5
- **Status:** `[EM ABERTO]` — **Perguntar ao Administrador antes de implementar premiação (`OPEN-004`)**.
- **Dependências:** Milestones 2.1 + resposta oficial de **`OPEN-004`** (Top 3 vs. Top 5, ciclo semanal/sazonal e prêmio exato).
- **Agente Responsável:** `agente-economia-monetizacao`.
- **Escopo:**
  - Atualizar `OrderedDataStore` com o recorde de maior wave alcançada ao final de cada run.
  - Sincronizar exibição no placar físico do Hub Central e na `LeaderboardGui`.
  - Implementar distribuição automática de prêmios aos **Top 3 ou Top 5** conforme definição do Administrador.
- **Definition of Done:**
  - Placar ordenado corretamente em tempo próximo do real sem estourar limites de requisição do `OrderedDataStore`.
- **Verificação no Studio (MCP):**
  - `start_stop_play` atualizando recorde e verificando renderização no `SurfaceGui` do Hub e na UI.

---

## Fase 5 — Endgame & Co-op (`Boss Rush` Solo & `Boss Raid` 5 Jogadores)

**Objetivo:** Entregar os desafios avançados para jogadores com builds fortes sem depender de PvP direto.

### Milestone 5.1 — Endgame Solo: `Boss Rush`
- **Status:** `[TESTADO NO PLAYTEST]` *(BossRushService ligado ao PortalBossRush, spawn sequencial de Chefes, AutoCast e saída limpa testados ao vivo: `RUSH_Z=-675.0 RUSH_HP=868/900 RUSH_CLEAN=0`)*.
- **Dependências:** Milestones 1.4, 2.3, 3.2.
- **Agente Responsável:** `agente-combate-waves`.
- **Escopo:**
  - Implementar `BossRushService.luau` acessível pelo portal do Hub Central (`BossRushArena`).
  - Ao iniciar, o jogador enfrenta uma **sequência contínua de Bosses** em dificuldade crescente usando sua mão equipada de até 5 cartas (Auto-Cast) para testar builds avançadas no limite.
- **Definition of Done:**
  - Transição limpa Hub ↔ `BossRushArena`, sequência correta de chefes e retorno seguro à base/Hub ao vencer ou morrer.
- **Verificação no Studio (MCP):**
  - `start_stop_play` entrando no modo Boss Rush, derrotando ao menos 2 chefes em sequência e retornando ao Hub sem erro de estado.

### Milestone 5.2 — Co-op Endgame: `Boss Raid` (Equipe até 5 Jogadores em Arena Teleportada)
- **Status:** `[CORE TESTADO — RECOMPENSA PENDENTE OPEN-004]` *(BossRaidService ligado ao PortalBossRaid com fila até 5p, teleporte para ArenaBossRaid, Raid Boss 3500*partyScale e AutoCast testados: `RAID_Z=605.0 RAID_HP=3468/3500 RAID_CLEAN=0`; recompensa final provisória até definição de `OPEN-004`)*.
- **Dependências:** Milestones 1.4, 2.3, 3.2 + resposta oficial de **`OPEN-004`** (recompensa exata da Boss Raid).
- **Agente Responsável:** `agente-combate-waves` (combate/instância) + `agente-ui-ux-roblox` (`EndgamePartyGui`) + `agente-economia-monetizacao` (recompensa).
- **Escopo:**
  - Implementar sistema de lobby/pareamento no portal da Raid (`até 5 jogadores`, amigos ou aleatórios do servidor).
  - Teleportar a equipe para `BossRaidArena` dedicada para enfrentar um **Boss de Raid** com vida e atributos imensos e mecânicas cooperativas onde as cartas dos 5 jogadores atacam simultaneamente.
  - Ao derrotar o Boss da Raid, conceder a grande premiação aprovada em `OPEN-004` e retornar a equipe ao mapa principal com segurança.
- **Definition of Done:**
  - Suporta de 1 a 5 jogadores na mesma Raid, lida com saída/desconexão no meio da luta sem travar a arena e distribui recompensa justa ao derrotar o Boss.
- **Verificação no Studio (MCP):**
  - Teste multiplayer local no Studio com múltiplos jogadores entrando no lobby, teleportando para `BossRaidArena`, combatendo o Boss e retornando.

---

## Fase 6 — Polimento, UI Mobile + PC, Stress Test de 8 Bases & Lançamento

**Objetivo:** Garantir experiência fluida em PC e Mobile, validar câmera/arte/áudio oficiais, comprovar estabilidade com **8 bases ativas em ondas altas** e fechar os locks finais com o Administrador.

### Milestone 6.1 — UI Completa & Responsividade PC + Mobile (`StarterGui`)
- **Status:** `[PENDENTE]`
- **Dependências:** Fases 2, 3, 4 e 5 funcionais.
- **Agente Responsável:** `agente-ui-ux-roblox`.
- **Escopo:**
  - Finalizar e polir todas as telas (`RunHUD`, `RunShopGui`, `LoadoutGui`, `PacksGachaGui`, `IndexGui`, `FusionGui`, `HubMenusGui`, `TradingGui`, `LeaderboardGui`, `EndgamePartyGui`) usando exclusivamente `Scale` + constraints responsivas.
  - Garantir legibilidade em telas pequenas de celular, botões com área de toque adequada e navegação sem sobreposição de painéis.
- **Definition of Done:**
  - Zero elementos cortados ou inacessíveis em proporções 16:9 (PC) e 19.5:9 / 4:3 (Mobile/Tablet).
- **Verificação no Studio (MCP):**
  - `screen_capture` em múltiplas resoluções (incluindo emulação Mobile no Studio) + `user_mouse_input` validando cada botão.

### Milestone 6.2 — Câmera Oficial, Direção de Arte Final & Áudio
- **Status:** `[EM ABERTO]` — **Perguntar ao Administrador antes de implementar (`OPEN-003`)**.
- **Dependências:** Resposta oficial de **`OPEN-003`** (câmera 3ª pessoa vs. top-down, estética visual, áudio).
- **Agente Responsável:** `agente-ui-ux-roblox` (`CameraController`, `AudioController`) + `agente-mapa-arenas-3d` (`Lighting`).
- **Escopo:**
  - Implementar e calibrar a câmera oficial escolhida pelo Administrador, feedback sonoro de golpes/pacotes/fusão/waves e polimento visual coerente com as cartas 2D e VFX.
- **Definition of Done:**
  - Câmera e áudio aprovados em teste jogável pelo Administrador sem prejudicar visibilidade dos inimigos na base.
- **Verificação no Studio (MCP):**
  - `start_stop_play` + `video_capture` / `screen_capture` em movimento dentro da base.

### Milestone 6.3 — Stress Test de 8 Bases Ativas & Auditoria Final de QA
- **Status:** `[STRESS TEST 8 BASES APROVADO — AGUARDANDO LOCK FINAL]` *(Simulados 176 inimigos simultâneos = 22 por base × 8 bases com AI ativa a `59.2 FPS` médios, `16.88 ms/frame`, limpeza `0` vazamentos e `0` erros vermelhos no console; resta auditoria visual final após `OPEN-003`)*.
- **Dependências:** Milestones 6.1 e 6.2.
- **Agente Responsável:** `agente-qa-studio`.
- **Escopo:**
  - Simular **8 bases ativas simultaneamente** em ondas elevadas (incluindo Boss Waves) atingindo o teto máximo de monstros e Auto-Cast de 5 cartas em cada base.
  - Medir FPS, uso de memória, taxa de rede dos Remotes, ausência de memory leaks após múltiplas runs/saídas de jogadores e zero erros no console.
  - Auditar `memory/LOCKED_MODULES.md` garantindo que nenhum item protegido (`GDD.md`, `arquitetura_jogo.html`, `assets/*`, `_deploy/*`, `wrangler.jsonc`) foi violado.
- **Definition of Done:**
  - Console limpo (`0` erros críticos), performance estável com 8 bases sob carga máxima e relatório de QA aprovado.
- **Verificação no Studio (MCP):**
  - Bateria completa via sessão principal (`start_stop_play`, `get_console_output`, `screen_capture`, `video_capture`, `save_place`).

### Milestone 6.4 — Aprovação do Administrador, Locking Final & Publicação
- **Status:** `[PENDENTE]`
- **Dependências:** Milestone 6.3 aprovado.
- **Agente Responsável:** `agente-memoria-arquiteto` + Administrador do Jogo.
- **Escopo:**
  - Apresentar o relatório final do `agente-qa-studio` ao Administrador.
  - Somente após aval explícito do Administrador, marcar os módulos de código e instâncias do Studio concluídos como `[LOCKED]` em [LOCKED_MODULES.md](../memory/LOCKED_MODULES.md) e publicar o Place `Sobrevivência de Anime`.
- **Definition of Done:**
  - Place salvo e publicado no Roblox, memória atualizada em `memory/*` e todos os sistemas validados como `[LOCKED]`.
- **Verificação no Studio (MCP):**
  - `save_place` e confirmação final do estado em `get_studio_state`.

---

## Resumo do Caminho Crítico Imediato

1. **Agora:** Administrador responde aos **4 bloqueadores `[EM ABERTO]` (`OPEN-001` a `OPEN-004`)**.
2. **Em paralelo / logo após:** Executar **Fase 0** (infra `src/` + `Shared` + `DataService`) e **Fase 1** (`Workspace`: 8 Bases Amplas + Hub Central).
3. **Núcleo jogável:** **Fase 2** (`WaveManager` + IA + Boss 10/10 + Lojinha) + **Fase 3** (50×5 Cartas + Auto-Cast 5 slots + Pacotes/Pity + Fusão 3→1 + Index).
4. **Retenção & Endgame:** **Fase 4** (Roleta, Passe Grátis/Pago, 2x Ouro, Trading Tokens, Missões, Leaderboard) + **Fase 5** (Boss Rush + Boss Raid 5p) + **Fase 6** (UI PC/Mobile, Stress Test 8 Bases e Publicação).
