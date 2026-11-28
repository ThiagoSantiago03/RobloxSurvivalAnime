# CURRENT_STATE.md — Memória de Trabalho (Estado Atual do Projeto)

**Última atualização:** `2026-11-28`  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**URL ao Vivo (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
**Repositório GitHub:** `https://github.com/ThiagoSantiago03/RobloxSurvivalAnime`

---

## 1. Estado Atual do Workspace Local (`d:\Rogue like anime\` / `d:\RobloxSurvivalAnime\`)

### Artefatos Validados e Existentes na Raiz / Subpastas
- `GDD.md` (`10.338` bytes) — Especificação oficial em 10 seções (status: `PRONTO / LOCKED`).
- `arquitetura_jogo.html` (`54.880` bytes, `1.376` linhas) — Página interativa completa com fluxograma de 11 etapas, filtros, catálogo de 5 animes × 5 raridades (`Comum`, `Raro`, `Elite`, `Lendária`, `Mítica`) e painel consolidado do GDD (`PRONTO / LOCKED`).
- `assets/` (`PRONTO / LOCKED`) — 10 imagens `.jpg` presentes:
  - Cenas (6): `base_arena.jpg`, `boss_raid.jpg`, `card_merge.jpg`, `card_packs.jpg`, `hub_shop.jpg`, `waves_combat.jpg`
  - Cartas (4): `carta_goku_exemplo.jpg`, `carta_naruto.jpg`, `carta_luffy.jpg`, `carta_tanjiro.jpg`
  - Observação: a carta do **Gojo** usa o fallback vetorial inline `GOJO_SVG` em `arquitetura_jogo.html` devido ao limite de cota de geração de imagem (`[ERR-004]`).
- `_deploy/` (`PRONTO / LOCKED`) — Contém `index.html` (hash SHA idêntico ao de `arquitetura_jogo.html`, verificado em `2026-11-28`) e subpasta `assets/` com as mesmas 10 imagens `.jpg`.
- `wrangler.jsonc` (`222` bytes, `PRONTO / LOCKED`) — Configurado com `"name": "oblox-urvival-nime"`, `"compatibility_date": "2026-11-27"`, `"observability": { "enabled": true }`, `"assets": { "directory": "_deploy" }`. *(Ver `[ERR-003]` sobre o nome `oblox-urvival-nime` vs `roblox-survival-anime`.)*
- `roblox-survival-anime.zip` (`8.885.469` bytes, `PRONTO / LOCKED`) — Pacote compactado existente na raiz.
- `.wrangler/cache/wrangler-account.json` (`125` bytes) — Conta autenticada em cache: `Contatoplataformadelta@gmail.com's Account` (`id`: `36d10e5b79f1eae8e5bd0d3f2cf1411b`).

### Sistema de Governança, Memória, Planejamento e Agentes
- `README.md` e `.gitignore` — Guia de onboarding para parceiro/agentes externos e exclusão de cache local (`.wrangler/`, `_deploy/`, `.zip`).
- `GEMINI.md` e `AGENTS.md` — Criados na raiz (sem YAML frontmatter, `< 24 KB`), aplicando boot obrigatório, regra de imutabilidade, pergunta antes de supor e atualização pós-trabalho.
- `memory/` — Criada com os 6 módulos cognitivos (`BRAIN_INDEX.md`, `CURRENT_STATE.md`, `LOCKED_MODULES.md`, `ERRORS_AND_LESSONS.md`, `SUCCESS_PATTERNS.md`, `DECISIONS_LOG.md`).
- `docs/` (`ROADMAP.md`, `PROJECT_STRUCTURE.md`, `TEAM_WORKFLOW.md`).
- `.agents/` (`AGENTS_ROSTER.md` + 7 skills em `.agents/skills/*/SKILL.md`).
- `src/` (código Luau unificado **Trilha A + Trilha B** e sincronizado com o Studio em `2026-11-28`):
  - **Trilha A (Core, Mapa & Combate):**
    - `src/ReplicatedStorage/Shared/`: `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}.luau`, `Network/Remotes.luau`, `Types/GameTypes.luau`.
    - `src/ServerScriptService/Server/`: `ServerMain.server.luau` + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `ClientMain.client.luau` + `Controllers/{AutoCastVFXController, RunHUDController}.luau`.
  - **Trilha B (Cartas, Pacotes, Economia, Meta-Jogo, Monetização & UI — Etapas 1–5):**
    - `src/ReplicatedStorage/Shared/`: `Config/{RarityConfig, CardCatalog, EconomyConfig, PackConfig, DailyMissionsConfig, BattlePassConfig, TradingConfig}.luau`, `Network/TrilhaBRemotes.luau`.
    - `src/ServerStorage/ServerConfig/DropTables.luau`.
    - `src/ServerScriptService/Server/`: `TrilhaBServerInit.server.luau` + `Services/{DataService, EconomyService, IndexService, LoadoutService, FusionService, PackGachaService, BattlePassService, DailyMissionsService, LeaderboardService, TradingService, MonetizationService}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `TrilhaBClientInit.client.luau` + `UI/{UITheme, UIController, ClientProfileState, RunHUDController, LevelUpDraftController, CardMenuController, PacksGachaController, HubMenusController, TradingController}.luau`.

---

## 2. Estado do Deploy Web (Cloudflare)

- **Endpoint Público Ativo:** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`
- **Status:** Página visual e catálogo de cartas espelhados a partir de `_deploy/`.
- **Atenção Técnica:** Antes de qualquer futuro redeploy, conferir `[ERR-003]` por causa de `"name": "oblox-urvival-nime"` presente em `wrangler.jsonc` e obter confirmação do Administrador caso precise editar `wrangler.jsonc`.

---

## 3. Estado do Roblox Studio (`Sobrevivência de Anime`)

- **Place:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165`)
- **Sessão Trilha A:** `studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e` (`Sanntiag03`)
- **Sessão Trilha B:** `studio_id: c7fc0d12-6a26-43c2-8026-67187c6d65bc` (`Mode: Edit`, `persistedToCloud: true`, **versão salva `20`** no `TeamCreate`)
- **Inventário Verificado dos Serviços após Integração Trilha A + Trilha B (Etapas 1–5):**
  - **`Workspace`:** Template preservado (`Terrain`, `Baseplate`, `SpawnLocation`, `Camera`) + **`Workspace.Map` construído**: `HubCentral` (`MercadinhoCentral`, `RoletaSazonal`, `LeaderboardMonument`, `PortalBossRush`, `PortalBossRaid` + 8 pontes), `Bases` (`Base_1..Base_8` amplas `120×120` com `ArenaFloor`, `ArenaBounds`, `PlayerSpawn`, `RunControlPad`, `BaseShopStand`, `OwnerSign`, `EnemySpawns` ×8 e `ActiveEnemies`), `BossRushArena` e `BossRaidArena`.
  - **`Lighting`:** Template padrão preservado (`Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`).
  - **`ReplicatedStorage.Shared`:** Trilha A (`GameConstants`, `WaveConfig`, `StarterLoadoutProvider`, `Remotes`, `GameTypes`) + Trilha B (`RarityConfig`, `CardCatalog`, `EconomyConfig`, `PackConfig`, `DailyMissionsConfig`, `BattlePassConfig`, `TradingConfig`, `TrilhaBRemotes`).
  - **`ServerScriptService.Server`:** `ServerMain` + `TrilhaBServerInit` e 17 módulos em `Services/` (6 Trilha A + 11 Trilha B, incluindo `MonetizationService`).
  - **`ServerStorage`:** Templates leves em `Enemies/Melee/ShadowOniMelee`, `Enemies/Ranged/VoidCasterRanged`, `Bosses/WaveBosses/OverlordBoss` e `ServerConfig/DropTables`.
  - **`StarterPlayer.StarterPlayerScripts.Client`:** `ClientMain` (`AutoCastVFXController`, `RunHUDController` → `TrilhaAHUD`) + `TrilhaBClientInit` (`UI/*` → `TrilhaBCardsDock`, `LevelUpDraftController`, `CardMenuController`, `PacksGachaController`, `HubMenusController`, `TradingController`).
- **Verificação Integrada em Runtime (`start_stop_play` em `2026-11-28`, pré-save `v20`):**
  - **Console sem erros de script:** `[ServerMain] ... inicializado`, `[TrilhaB] Todos os serviços inicializados (Etapas 1–5: Cartas, Pacotes, Economia, Passe, Missões, Ranking, Trading, Monetização).`, `[ClientMain]` e `[TrilhaB] UI do cliente inicializada`.
  - **Integração Ao Vivo Trilha A × Trilha B (Wave 1):** `AutoCastService` (consumindo loadout via `StarterLoadoutProvider`) combateu inimigos na `Base_1` (`ActiveEnemies=6` → `4` abates), gerando `TotalGold=20`, `ProfileGold=20`, `MissionKills=4`, `Nv.2`, `BestWave=1` e `LeaderboardService Top1=FreireAura:W1`.
  - **`MonetizationService.ProcessReceiptPayload`:** Validado com idempotência (`MONETIZATION_TESTS_PASSED | UltCardTier=5 | DupPrevented=true | IsPremium=true | Tokens=1 | Unknown=NotProcessedYet`) + validação de `RequestRobuxPurchase` (`ID = 0` aguardando publicação no Creator Hub).
  - **Inspeção Visual (`screen_capture` + cliques via `user_mouse_input`):** `TrilhaBCardsDock` (`3x2`), `TradingGui` (`Trocas Seguras` + botões Ouro/Robux), `HubMenusGui` (`Missões Diárias`, `Passe Sazonal` com Passe Premium + Gamepass 2x Ouro, `Ranking`), `PacksGachaGui` (`Comprar (149 R$)` + `[NOVA!] Goku Elite`) e `CardMenuGui` (`Index da Coleção: 1 / 75`), todos sem sobreposição nem cortes.

---

## 4. Próximos Passos e Bloqueadores Abertos

### Bloqueadores de Decisão (ver `memory/DECISIONS_LOG.md`)
1. **Resolvidos (`2026-11-28`):** `DEC-016` (XP por abate → Level-Up Draft com fila + timer AFK), `DEC-017` (Câmera 3ª pessoa), `DEC-018` (~15 raridades) e `DEC-019` (15 raridades oficiais, pacotes Inicial/Comum/Ultimate, Pity 25/100 e 5 cartas base). *Pendente autorização do Admin para destravar e sincronizar `GDD.md` e `arquitetura_jogo.html`.*
2. **`OPEN-002` (Restante):** Probabilidades (%) e intervalo do giro grátis da **Roleta Sazonal** (`SeasonalWheelService`) + lista oficial dos outros **45 personagens** até completar 50.
3. **`OPEN-003` (Parcial):** Público-alvo, direção de arte e áudio (`GDD.md §1, §9`) — câmera já definida (`DEC-017`).
4. **`OPEN-004` (Pendente):** Premiação exata do Leaderboard (Top 3/5) e da Boss Raid cooperativa (5 jogadores).

### Próximos Passos Operacionais Imediatos
1. **Trilha B (Aguardando Admin):** Respostas de `OPEN-002` (Roleta Sazonal + 45 personagens) e `OPEN-004` (prêmios Top 3/5 e Raid) + IDs publicados no Creator Hub (`EconomyConfig`, `PackConfig`, `BattlePassConfig`, `TradingConfig`).
2. **Trilha A (Endgame & Testes):** Testar em Playtest a **Wave 10 (Boss)**, fila de múltiplos Level-Ups + timer AFK (`12s`), e depois avançar para **Boss Rush** e **Boss Raid (5 jogadores)**.
3. **Governança:** Confirmar com o Administrador se aprova travar os módulos concluídos em `memory/LOCKED_MODULES.md` e se podemos destravar/atualizar `GDD.md` e `arquitetura_jogo.html`.
