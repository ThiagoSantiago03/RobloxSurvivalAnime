# PROJECT_STRUCTURE.md — Arquitetura de Pastas, Serviços do Studio e Mapa do Workspace

> **Projeto:** Roblox Survival Anime (*Sobrevivência de Anime*)  
> **Workspace Local:** `d:\RobloxSurvivalAnime`  
> **Place Roblox Studio:** `Sobrevivência de Anime` (`placeId: 99560341100249` | `universeId: 10779473165` | `studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
> **Deploy Web Oficial (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
> **Fonte de Verdade de Design:** [GDD.md](../GDD.md)

---

## 1. Visão Geral e Regras de Integridade Estrutural

Este documento mapeia **tudo o que já existe** no disco local e no Place ao vivo do Roblox Studio, bem como a **árvore Luau planejada (`src/`)** espelhando os serviços nativos do Roblox Studio para implementação futura.

### Regras Invioláveis de Organização
1. **Imutabilidade de Artefatos `LOCKED`:** Os itens marcados como `[LOCKED]` (`GDD.md`, `arquitetura_jogo.html`, `assets/`, `_deploy/`, `wrangler.jsonc`, `roblox-survival-anime.zip` e instâncias pré-existentes no Studio listadas em [LOCKED_MODULES.md](../memory/LOCKED_MODULES.md)) **NÃO podem ser movidos, renomeados, editados ou apagados** sem autorização explícita do Administrador do Jogo.
2. **Separação Web/Docs vs. Código Luau:** A camada web (`arquitetura_jogo.html`, `assets/`, `_deploy/`, `wrangler.jsonc`) permanece exatamente onde está para não quebrar referências relativas (`./assets/...`) nem o deploy Cloudflare. Todo o código-fonte do jogo Roblox ficará organizado sob `src/` (espelhando os serviços do Studio) quando a implementação começar.
3. **Alinhamento ao Escopo do GDD:** Não há diretórios para modelos 3D completos de 50 personagens (o foco é **Cartas 2D + VFX em Arena**), não há módulo de *Rebirth* nem módulo de sinergia obrigatória por franquia.

---

## 2. Mapa Completo do Workspace Local (`d:\RobloxSurvivalAnime\`)

```text
d:\RobloxSurvivalAnime\
├── GEMINI.md                          # [ATIVO] Protocolo cerebral e regras globais do Antigravity (< 24 KB, sem frontmatter)
├── AGENTS.md                          # [ATIVO] Constituição operacional multi-agente (< 24 KB, sem frontmatter)
├── GDD.md                             # [LOCKED] Game Design Document oficial (10 seções, fonte da verdade)
├── arquitetura_jogo.html              # [LOCKED] Fluxograma interativo (11 etapas), catálogo 5x5 com VFX CSS + GOJO_SVG, resumo GDD
├── wrangler.jsonc                     # [LOCKED] Config Cloudflare Workers Assets (assets.directory = "_deploy"; alerta [ERR-003])
├── roblox-survival-anime.zip          # [LOCKED] Pacote/backup compactado preservado na raiz (8.885.469 bytes)
│
├── assets/                            # [LOCKED] 10 imagens .jpg oficiais usadas por arquitetura_jogo.html
│   ├── base_arena.jpg                 # Cena: base ampla / arena de combate
│   ├── boss_raid.jpg                  # Cena: Boss Wave e Boss Raid cooperativa
│   ├── card_merge.jpg                 # Cena: fusão de cartas 3 -> 1
│   ├── card_packs.jpg                 # Cena: abertura de pacotes e loadout
│   ├── hub_shop.jpg                   # Cena: Hub Central, mercado e roleta
│   ├── waves_combat.jpg               # Cena: ondas infinitas e lojinha entre waves
│   ├── carta_goku_exemplo.jpg         # Carta demo: Goku (Kamehameha)
│   ├── carta_naruto.jpg               # Carta demo: Naruto (Rasengan)
│   ├── carta_luffy.jpg                # Carta demo: Luffy (Gomu Gatling)
│   └── carta_tanjiro.jpg              # Carta demo: Tanjiro (Hinokami Kagura)
│   # Nota [ERR-004]: Carta do Gojo usa fallback vetorial inline GOJO_SVG em arquitetura_jogo.html
│
├── _deploy/                           # [LOCKED] Bundle estático publicado na Cloudflare Workers Assets
│   ├── index.html                     # Espelho exato de arquitetura_jogo.html
│   └── assets/                        # Espelho das 10 imagens .jpg de assets/
│
├── .wrangler/                         # [INTERNO] Cache e temporários do Wrangler CLI
│   ├── cache/wrangler-account.json    # Conta Cloudflare autenticada em cache
│   └── tmp/                           # Temporários do Wrangler
│
├── memory/                            # [ATIVO - GOVERNANÇA] Sistema de memória persistente inspirado no cérebro
│   ├── BRAIN_INDEX.md                 # 1º boot: mapa cognitivo de arquivos, serviços Studio e deploy
│   ├── CURRENT_STATE.md               # 2º boot: estado real atual do workspace, Studio e bloqueadores
│   ├── LOCKED_MODULES.md              # 3º boot: inventário estrito do que está PRONTO / LOCKED
│   ├── ERRORS_AND_LESSONS.md          # 4º boot: histórico de erros reais e regras preventivas ([ERR-001]..[ERR-005])
│   ├── SUCCESS_PATTERNS.md            # Padrões validados no projeto ([SUC-001]..[SUC-006])
│   └── DECISIONS_LOG.md               # Decisões aprovadas (DEC-001..DEC-015) e bloqueadores (OPEN-001..OPEN-004)
│
├── docs/                              # [ATIVO - PLANEJAMENTO] Documentação de arquitetura e roadmap
│   ├── PROJECT_STRUCTURE.md           # Este documento: mapa do workspace, estado do Studio e hierarquia src/
│   └── ROADMAP.md                     # Plano detalhado de execução (Fases 0 a 6), DoD e bloqueadores
│
├── .agents/                           # [ATIVO - ESPECIALISTAS] Equipe multi-agente do projeto
│   ├── AGENTS_ROSTER.md               # Roster oficial, regras comuns e briefings copiáveis (swarm / subagent)
│   └── skills/                        # 7 Skills auto-descobertas pelo Antigravity
│       ├── agente-memoria-arquiteto/SKILL.md     # Guardião da memória, roadmap, locks e decisões com Admin
│       ├── agente-mapa-arenas-3d/SKILL.md        # Construção 3D no Studio (8 Bases, Hub, Arenas Raid/Rush, Lighting)
│       ├── agente-combate-waves/SKILL.md         # Waves infinitas, cap 8 bases, IA melee/ranged, Bosses, Auto-Cast
│       ├── agente-cartas-gacha/SKILL.md          # 50x5 cartas, pacotes, Pity, Fusão 3->1, Index e VFX das skills
│       ├── agente-economia-monetizacao/SKILL.md  # DataStore, ouro, Lojinha temporária, Roleta, Passe, Trading, Robux
│       ├── agente-ui-ux-roblox/SKILL.md          # StarterGui e UI PC + Mobile (Scale) para todos os fluxos
│       └── agente-qa-studio/SKILL.md             # QA em runtime no Studio MCP, stress test 8 bases e auditoria de locks
│
└── src/                               # [PLANEJADO - AINDA NÃO CRIADO] Código-fonte Luau espelhando o Roblox Studio
    ├── ReplicatedStorage/             # Dados compartilhados, catálogo 50x5, configs e contratos Remote
    ├── ServerScriptService/           # Lógica autoritativa server-side (waves, combate, economia, DataStore)
    ├── ServerStorage/                 # Templates protegidos no servidor (inimigos, bosses, arenas, drop tables)
    ├── StarterPlayer/                 # Controladores client-side (câmera, VFX de skills, feedback, input)
    ├── StarterGui/                    # Interfaces ScreenGui PC + Mobile
    └── Workspace/                     # Especificações/builders idempotentes de mapa 3D e Lighting (aplicados via MCP)
```

---

## 3. Inventário Real Atual do Roblox Studio (`Sobrevivência de Anime`)

Estado verificado em inspeção ao vivo (`Mode: Edit`, `persistedToCloud: true`, usuário `Sanntiag03`, `placeId: 99560341100249`, `studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e`):

| Serviço no Studio | Estado Atual Real | Observação Operacional |
| :--- | :--- | :--- |
| `Workspace` | Template padrão (`Terrain`, `Baseplate` + `Texture`, `SpawnLocation` + `Decal`, `Camera`) | Nenhuma base, Hub ou arena construída ainda. Preservar `Terrain` e `Camera`; só substituir/mover `Baseplate` e `SpawnLocation` conforme aprovação na Fase 1. |
| `ReplicatedStorage` | **Vazio** (`0 BaseScript`, `0 ModuleScript`) | Pronto para receber `Shared/` (Fase 0). |
| `ServerScriptService` | **Vazio** (`0 BaseScript`, `0 ModuleScript`) | Pronto para receber `Server/` (Fase 0). |
| `ServerStorage` | **Vazio** (`0 BaseScript`, `0 ModuleScript`) | Pronto para receber templates de monstros/bosses/arenas e tabelas server-side. |
| `StarterGui` | **Vazio** (`0 BaseScript`, `0 ModuleScript`) | Pronto para receber telas responsivas PC + Mobile. |
| `StarterPlayerScripts` | **Vazio** (`0 BaseScript`, `0 ModuleScript`) | Pronto para receber `Client/` (`ClientMain`, `CameraController`, VFX, UI). |
| `StarterCharacterScripts` | **Vazio** (`0 BaseScript`, `0 ModuleScript`) | Manter limpo ou apenas utilitários leves que não travem movimento do avatar. |
| `Lighting` | Template padrão (`Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`) | Ajustar de forma leve e estilizada na Fase 1 sem degradar FPS em 8 bases. |

---

## 4. Hierarquia Planejada em `src/` (Espelho dos Serviços do Roblox Studio)

> **Status Geral de `src/`:** `[PENDENTE]` — Será criada progressivamente a partir da **Fase 0** do [ROADMAP.md](./ROADMAP.md), respeitando os bloqueadores `[EM ABERTO]` (`OPEN-001` a `OPEN-004`).

### 4.1 `src/ReplicatedStorage/Shared/` → `ReplicatedStorage/Shared`

Contém apenas dados públicos seguros, constantes compartilhadas, tipos Luau e contratos de rede. **Nunca** armazena tabelas secretas de servidor ou chaves de economia manipuláveis pelo cliente.

```text
src/ReplicatedStorage/Shared/
├── Config/
│   ├── GameConstants.luau             # Constantes globais: 8 bases, 5 slots equipáveis, boss a cada 10 waves, sem Rebirth
│   ├── RarityConfig.luau              # 5 raridades: Comum, Raro, Elite, Lendária, Mítica (cores, estrelas, multiplicadores)
│   ├── CardCatalog.luau               # 50 personagens de anime = 50 habilidades únicas disponíveis em todas as 5 raridades
│   ├── AbilityDefinitions.luau        # Tipo (Melee/Ranged/AoE), cooldown base, alcance, dano base e chave de VFX por carta
│   ├── PackConfig.luau                # Definições de pacotes (Inicial, Comum, Ultimate) — chances/Pity dependem de [OPEN-002]
│   ├── WaveConfig.luau                # Duração da onda, teto min/max de monstros por base (8 bases), curvas de HP/dano
│   ├── BossConfig.luau                # Bosses das Boss Waves (10 em 10), Boss Rush e Boss Raid (5p)
│   ├── RunShopConfig.luau             # Buffs temporários da Lojinha Dinâmica entre waves — moeda/duração dependem de [OPEN-001]
│   ├── EconomyConfig.luau             # Ouro por abate escalado, custos de Tokens de Troca, Gamepass 2x Ouro (+100%)
│   ├── SeasonalWheelConfig.luau       # Prêmios sazonais e timer de giro gratuito da Roleta Sazonal
│   ├── BattlePassConfig.luau          # Trilha Grátis e Trilha Paga (Premium) com recompensas e cartas exclusivas
│   ├── DailyMissionsConfig.luau       # Missões diárias (sobreviver waves, abater monstros, abrir pacotes)
│   └── RewardsConfig.luau             # Regras de premiação Leaderboard Top 3-5 e Boss Raid — depende de [OPEN-004]
├── Network/
│   └── Remotes.luau                   # Registro único e tipado de RemoteEvents e RemoteFunctions (Run, Shop, Gacha, Loadout, Fusion, Trading, Raid, Pass, Missions)
├── Types/
│   └── GameTypes.luau                 # Tipos Luau compartilhados (CardInstance, PlayerProfile, WaveState, RunBuff, RaidLobby, TradeOffer)
└── Utils/
    ├── MathUtils.luau                 # Curvas de escalonamento, distância 2D/XZ na arena, clamping seguro
    └── Signal.luau                    # Utilitário leve de eventos internos (ou padrão compatível)
```

### 4.2 `src/ServerScriptService/Server/` → `ServerScriptService/Server`

Toda a autoridade de combate, spawn, RNG de pacotes, Pity, fusão, economia, DataStore, trocas e validação anti-exploit reside aqui.

```text
src/ServerScriptService/Server/
├── ServerMain.server.luau             # Ponto de entrada único: inicializa Services, cria Remotes, conecta PlayerAdded/Removing e BindToClose
└── Services/
    ├── DataService.luau               # Persistência DataStore/Profile (ouro, inventário de cartas, Index, Pity, recorde de wave, Tokens, Passe, Missões; SEM Rebirth)
    ├── BaseAllocationService.luau     # Aloca automaticamente 1 das 8 bases ao entrar, entrega 1º Pacote Comum Inicial e libera base ao sair
    ├── LoadoutService.luau            # Gerencia mão equipada de até 5 cartas (sem bônus forçado por franquia)
    ├── PackGachaService.luau          # Abertura de pacotes (Inicial, Comum, Ultimate), RNG server-side, Pity progressivo e QoL Multi-Open
    ├── FusionService.luau             # Fusão 3 -> 1 (3 cópias iguais da mesma raridade -> 1 da seguinte) + atualização do Index
    ├── IndexService.luau              # Desbloqueio automático e consulta do Index colecionável por personagem e raridade
    ├── WaveManager.luau               # Loop de ondas infinitas por base (tempo, cap min/max para 8 bases, Boss a cada 10 waves, fim de run)
    ├── EnemyAIService.luau            # Spawner controlado por teto, IA Melee (perseguição) e Ranged (projétil à distância), escalonamento HP/dano
    ├── BossService.luau               # Padrões, combos e habilidades exclusivas de Chefes (Wave 10/20/30..., Boss Rush e Raid)
    ├── AutoCastService.luau           # Loop autoritativo de disparo automático das 5 cartas equipadas mirando o monstro mais próximo (sem travar avatar)
    ├── RunShopService.luau            # Lojinha Dinâmica entre waves: gera opções, valida escolha, aplica buffs temporários apenas da run
    ├── EconomyService.luau            # Drop/coleta de ouro por abate (com multiplicador Gamepass 2x Ouro +100%) e compras de mercado
    ├── SeasonalWheelService.luau      # Roleta Sazonal no Hub: cooldown do giro gratuito + giros extras por Robux
    ├── BattlePassService.luau         # XP sazonal, Trilha Grátis vs. Trilha Paga (Premium) e resgate de recompensas
    ├── DailyMissionsService.luau      # Progresso, reset diário UTC e resgate das missões diárias
    ├── TradingService.luau            # Troca segura entre jogadores validando posse de Tokens de Troca e bloqueando doações livres
    ├── LeaderboardService.luau        # OrderedDataStore por maior wave alcançada, atualização periódica no Hub e entrega de prêmios Top 3-5
    ├── BossRushService.luau           # Instância solo de sequência contínua de chefes dentro de arena dedicada
    ├── BossRaidService.luau           # Pareamento em grupo (até 5 jogadores), teleporte para BossRaidArena, combate co-op e recompensas
    └── MonetizationService.luau       # MarketplaceService: ProcessReceipt (Robux pacotes, giros Roleta, Tokens, Passe Premium) e Gamepasses (2x Ouro)
```

### 4.3 `src/ServerStorage/` → `ServerStorage`

Templates instanciados pelo servidor e tabelas sensíveis mantidas fora do alcance de leitura do cliente.

```text
src/ServerStorage/
├── ServerConfig/
│   └── DropTables.luau                # Tabelas autoritativas de RNG (Pacotes, Roleta, Pity) — espelhadas em UI apenas como % pública
├── Enemies/
│   ├── Melee/                         # Templates leves (baixo part count / MeshPart otimizada) para monstros corpo a corpo
│   └── Ranged/                        # Templates leves para monstros à distância
├── Bosses/
│   ├── WaveBosses/                    # Chefes de Waves 10, 20, 30... e Boss Rush
│   └── RaidBosses/                    # Chefes gigantes da Boss Raid cooperativa (5 jogadores)
└── ArenaTemplates/                    # Opcional: props reutilizáveis ou barreiras de base/arena para pooling
```

### 4.4 `src/StarterPlayer/StarterPlayerScripts/Client/` → `StarterPlayer/StarterPlayerScripts/Client`

Responsável exclusivamente por apresentação, VFX locais das habilidades, câmera, feedback visual e envio de intenções via Remotes.

```text
src/StarterPlayer/StarterPlayerScripts/Client/
├── ClientMain.client.luau             # Bootstrap do cliente: inicializa controllers e conecta listeners dos Remotes
└── Controllers/
    ├── CameraController.luau          # Câmera oficial (3ª pessoa vs. Top-Down/Isométrica — bloqueado por [OPEN-003])
    ├── AutoCastVFXController.luau     # Renderiza VFX das 50 habilidades (Kamehameha, Rasengan, Gatling, Vazio Roxo, etc.) sem animar avatar
    ├── EnemyVFXController.luau        # Indicadores de ataque de inimigos/bosses (telegraphs de combo no chão) e impactos
    ├── GoldDropController.luau        # Efeito visual leve de moedas dropadas na arena e coleta fluida
    ├── HubInteractionController.luau  # Prompts de proximidade no Hub Central (NPC Pacotes, Roleta Sazonal, Portais Rush/Raid, Leaderboard)
    ├── AudioController.luau           # SFX e música por estado (Hub vs. Wave vs. Boss) — depende de [OPEN-003]
    └── UIController.luau              # Orquestra abertura/fechamento exclusivo de janelas (evita sobreposição em Mobile/PC)
```

### 4.5 `src/StarterGui/UI/` → `StarterGui`

Todas as interfaces construídas com `UDim2` em **Scale**, `UIAspectRatioConstraint`, `UISizeConstraint` e `UITextSizeConstraint` para funcionar nativamente em **PC e Mobile**.

```text
src/StarterGui/UI/
├── RunHUD.ScreenGui                   # Barra superior de Wave/Tempo, HP do jogador, Ouro da run, 5 slots equipados com cooldown e Botão Iniciar/Sair
├── RunShopGui.ScreenGui               # Lojinha Dinâmica rápida entre waves (cards de buff temporário + botão fechar/próxima wave)
├── LoadoutGui.ScreenGui               # Inventário de cartas + seleção livre de até 5 slots (sem trava de franquia)
├── PacksGachaGui.ScreenGui            # Compra e abertura de pacotes (Inicial, Comum, Ultimate), barra de Pity e botões QoL (Multi-Open)
├── IndexGui.ScreenGui                 # Coleção completa (50 personagens × 5 raridades) mostrando desbloqueios e comparação de atributos
├── FusionGui.ScreenGui                # Tela de Fusão 3 -> 1 (seleção de 3 iguais + preview da próxima raridade)
├── HubMenusGui.ScreenGui              # Abas sociais/meta: Roleta Sazonal, Passe de Batalha (Grátis + Pago), Missões Diárias, Loja Robux
├── TradingGui.ScreenGui               # Interface de troca segura exigindo Tokens de Troca e confirmação dupla
├── LeaderboardGui.ScreenGui           # Ranking de Maior Wave + exibição de prêmios Top 3-5
└── EndgamePartyGui.ScreenGui          # Painel de Boss Rush (solo) e Lobby de Boss Raid Cooperativa (até 5 jogadores)
```

### 4.6 `src/Workspace/Map/` → `Workspace` & `Lighting` (Construção no Studio)

Scripts construtores idempotentes ou especificações espaciais executadas via `Roblox_Studio` MCP (em lotes com `task.wait()` conforme regras em `.agents/AGENTS_ROSTER.md`):

```text
Workspace/
├── Map/
│   ├── HubCentral/                    # Centro social visível a todos
│   │   ├── PackShopNPC                # Mercadinho/NPC central de compra de pacotes
│   │   ├── SeasonalWheelModel         # Roleta Sazonal interativa
│   │   ├── GlobalLeaderboardBoard     # Placar físico Top Waves
│   │   ├── BossRushPortal             # Acesso ao modo Boss Rush solo
│   │   └── BossRaidPortal             # Acesso ao pareamento da Boss Raid (até 5 jogadores)
│   ├── Bases/                         # 8 Bases Amplas distribuídas simetricamente ao redor do Hub
│   │   ├── Base_1/ ... Base_8/        # Cada base contém:
│   │       ├── ArenaFloor             # Piso amplo para combate estilo Brotato em tempo real
│   │       ├── ArenaBounds            # Barreiras invisíveis/luminosas ativas durante wave
│   │       ├── PlayerSpawn            # Ponto de spawn do dono da base
│   │       ├── EnemySpawnPoints/      # Pontos periféricos para spawn melee/ranged/boss
│   │       └── BasePackStand          # Mercadinho rápido da própria base (GDD §2.5 / §6)
│   └── EndgameArenas/                 # Regiões afastadas (culling espacial / streaming)
│       ├── BossRushArena/             # Arena isolada de Boss Rush solo
│       └── BossRaidArena/             # Arena ampla de teleporte para equipe de até 5 jogadores + Boss gigante
└── Lighting/                          # Sky, Atmosphere, Bloom e ColorCorrection estilizados leves para 8 bases
```

---

## 5. Matriz de Propriedade por Agente Especialista

Para evitar conflitos de edição concorrente, cada serviço/pasta possui um agente dono definido em [AGENTS_ROSTER.md](../.agents/AGENTS_ROSTER.md):

| Domínio / Pastas | Agente Responsável (Skill) | Regras de Fronteira |
| :--- | :--- | :--- |
| `memory/*`, `docs/*`, locks | [agente-memoria-arquiteto](../.agents/skills/agente-memoria-arquiteto/SKILL.md) | Atualiza estado, locks e valida decisões com o Admin. |
| `Workspace/Map`, `Lighting` | [agente-mapa-arenas-3d](../.agents/skills/agente-mapa-arenas-3d/SKILL.md) | Constrói as 8 Bases Amplas, Hub Central e Arenas Raid/Rush no Studio. |
| `WaveManager`, `EnemyAIService`, `BossService`, `AutoCastService`, `BossRushService`, `BossRaidService` | [agente-combate-waves](../.agents/skills/agente-combate-waves/SKILL.md) | Respeita teto min/max de monstros, 5 slots sem sinergia obrigatória e sem animações travadas no avatar. |
| `CardCatalog`, `RarityConfig`, `PackGachaService`, `FusionService`, `IndexService`, `AutoCastVFXController` | [agente-cartas-gacha](../.agents/skills/agente-cartas-gacha/SKILL.md) | 50×5 cartas, Fusão 3→1, Pity, Index e VFX (sem modelar 50 avatares 3D). |
| `DataService`, `EconomyService`, `RunShopService`, `SeasonalWheelService`, `BattlePassService`, `TradingService`, `DailyMissionsService`, `LeaderboardService`, `MonetizationService` | [agente-economia-monetizacao](../.agents/skills/agente-economia-monetizacao/SKILL.md) | Persistência sem Rebirth, Lojinha temporária, Trading por Tokens, Gamepass 2x Ouro, Passes. |
| `StarterGui/UI/*`, `UIController`, `CameraController` | [agente-ui-ux-roblox](../.agents/skills/agente-ui-ux-roblox/SKILL.md) | Responsividade obrigatória PC + Mobile (`Scale`). |
| Testes runtime MCP, Stress Test 8 Bases, Auditoria `LOCKED` | [agente-qa-studio](../.agents/skills/agente-qa-studio/SKILL.md) | Valida na sessão principal com MCP ativo (`start_stop_play`, `get_console_output`, `screen_capture`). |

---

## 6. Fluxo de Sincronização Disco ↔ Roblox Studio

1. **Fonte local versionada em `src/`:** Todo código Luau é escrito e revisado primeiro em `d:\RobloxSurvivalAnime\src\`.
2. **Aplicação no Studio via MCP (`Roblox_Studio`):** Como workers isolados do swarm não têm acesso direto ao `call_mcp_tool` (`[ERR-005]`), a aplicação no Place `Sobrevivência de Anime` (`studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e`) ocorre pela sessão principal usando `get_studio_state`, `search_game_tree`, `multi_edit` (para scripts) e `execute_luau` em lotes com `task.wait()` (para instâncias/geometria).
3. **Checkpoint e Save:** Após validação com `start_stop_play` e `get_console_output`, salvar o Place (`save_place`) e atualizar [CURRENT_STATE.md](../memory/CURRENT_STATE.md) e [LOCKED_MODULES.md](../memory/LOCKED_MODULES.md) (somente após aprovação do Administrador).
