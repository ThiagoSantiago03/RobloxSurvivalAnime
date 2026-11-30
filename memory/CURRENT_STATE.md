# CURRENT_STATE.md — Memória de Trabalho (Estado Atual do Projeto)

**Última atualização:** `2026-11-29`  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**URL ao Vivo (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
**Repositório GitHub:** `https://github.com/ThiagoSantiago03/RobloxSurvivalAnime`

---

## 1. Estado Atual do Workspace Local (`d:\Rogue like anime\` / `d:\RobloxSurvivalAnime\`)

### Artefatos Validados e Existentes na Raiz / Subpastas
- `GDD.md` — Especificação oficial atualizada com `DEC-016`..`DEC-019` (`PRONTO / LOCKED`).
- `arquitetura_jogo.html` — Página interativa atualizada com `DEC-016`..`DEC-019` e republicada em `https://roblox-survival-anime.contatoplataformadelta.workers.dev` (`PRONTO / LOCKED`).
- `assets/` (`PRONTO / LOCKED`) — 10 imagens `.jpg` presentes:
  - Cenas (6): `base_arena.jpg`, `boss_raid.jpg`, `card_merge.jpg`, `card_packs.jpg`, `hub_shop.jpg`, `waves_combat.jpg`
  - Cartas (4): `carta_goku_exemplo.jpg`, `carta_naruto.jpg`, `carta_luffy.jpg`, `carta_tanjiro.jpg`
  - Observação: a carta do **Gojo** usa o fallback vetorial inline `GOJO_SVG` em `arquitetura_jogo.html` devido ao limite de cota de geração de imagem (`[ERR-004]`).
- `_deploy/` (`PRONTO / LOCKED`) — Contém `index.html` (hash SHA idêntico ao de `arquitetura_jogo.html`) e subpasta `assets/` com as mesmas 10 imagens `.jpg`.
- `wrangler.jsonc` (`222` bytes, `PRONTO / LOCKED`) — Configurado com `"name": "oblox-urvival-nime"`, `"compatibility_date": "2026-11-27"`, `"observability": { "enabled": true }`, `"assets": { "directory": "_deploy" }`. *(Ver `[ERR-003]`.)*
- `roblox-survival-anime.zip` (`8.885.469` bytes, `PRONTO / LOCKED`) — Pacote compactado existente na raiz.
- `.wrangler/cache/wrangler-account.json` (`125` bytes) — Conta autenticada em cache: `Contatoplataformadelta@gmail.com's Account` (`id`: `36d10e5b79f1eae8e5bd0d3f2cf1411b`).

### Sistema de Governança, Memória, Planejamento e Agentes
- `README.md` e `.gitignore` — Guia de onboarding e exclusão de cache local.
- `GEMINI.md` e `AGENTS.md` — Boot obrigatório, imutabilidade, pergunta antes de supor e atualização pós-trabalho.
- `memory/` — 6 módulos cognitivos (`BRAIN_INDEX.md`, `CURRENT_STATE.md`, `LOCKED_MODULES.md`, `ERRORS_AND_LESSONS.md`, `SUCCESS_PATTERNS.md`, `DECISIONS_LOG.md`).
- `docs/` (`ROADMAP.md`, `PROJECT_STRUCTURE.md`, `TEAM_WORKFLOW.md`).
- `.agents/` (`AGENTS_ROSTER.md` + 7 skills em `.agents/skills/*/SKILL.md`).
- `src/` (código Luau unificado **Trilha A + Trilha B**, **49 arquivos** sincronizados com o Studio):
  - **Trilha A (`PRONTO / LOCKED` após QA e aprovação do Admin):**
    - `src/ReplicatedStorage/Shared/`: `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}.luau`, `Network/Remotes.luau`, `Types/GameTypes.luau`.
    - `src/ServerScriptService/Server/`: `ServerMain.server.luau` + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager, BossRushService, BossRaidService}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `ClientMain.client.luau` + `Controllers/{CameraController, AutoCastVFXController, RunHUDController}.luau`.
  - **Trilha B (Etapas 1–5 concluídas e integradas; aguardando Roleta `OPEN-002`, expansão para 50 cartas e IDs Robux):**
    - `src/ReplicatedStorage/Shared/`: `Config/{RarityConfig, CardCatalog, EconomyConfig, PackConfig, DailyMissionsConfig, BattlePassConfig, TradingConfig}.luau`, `Network/TrilhaBRemotes.luau`.
    - `src/ServerStorage/ServerConfig/DropTables.luau`.
    - `src/ServerScriptService/Server/`: `TrilhaBServerInit.server.luau` + `Services/{DataService, EconomyService, IndexService, LoadoutService, FusionService, PackGachaService, BattlePassService, DailyMissionsService, LeaderboardService, TradingService, MonetizationService}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `TrilhaBClientInit.client.luau` + `UI/{UITheme, UIController, ClientProfileState, RunHUDController, LevelUpDraftController, CardMenuController, PacksGachaController, HubMenusController, TradingController}.luau`.

---

## 2. Estado do Deploy Web (Cloudflare)

- **Endpoint Público Ativo:** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`
- **Status:** Página visual e catálogo de cartas atualizados com `DEC-016..019` e espelhados a partir de `_deploy/`.
- **Atenção Técnica:** Antes de qualquer futuro redeploy, conferir `[ERR-003]` por causa de `"name": "oblox-urvival-nime"` presente em `wrangler.jsonc`.

---

## 3. Estado do Roblox Studio (`Sobrevivência de Anime`)

- **Place:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165`)
- **Sessão Ativa Verificada (`2026-11-29`):** `studio_id: b22246ad-59b2-48c1-a1c5-264dc78e328e` | `Mode: Edit` | `persistedToCloud: true` | **Base salva na nuvem `TeamCreate v25`** (`Sanntiag03` + `OnFreire`).
- **Inventário Verificado dos Serviços (Trilha A `LOCKED` + Trilha B Etapas 1–5 intactas em `v25`):**
  - **`Workspace`:** Template preservado + **`Workspace.Map` (`PRONTO / LOCKED`):** `HubCentral` (`MercadinhoCentral`, `RoletaSazonal`, `LeaderboardMonument`, `PortalBossRush` + arco, `PortalBossRaid` + arco, 8 pontes), `Bases` (`Base_1..Base_8` amplas `120×120`), `BossRushArena` e `BossRaidArena`.
  - **`Lighting`:** Estilo Anime aplicado (`Brightness=2.1`, `ClockTime=14.5`, `AnimeColorCorrection`, `Bloom` calibrado — `PRONTO / LOCKED`).
  - **`ReplicatedStorage.Shared`:** Trilha A (`GameConstants`, `WaveConfig`, `StarterLoadoutProvider`, `Remotes`, `GameTypes` — `LOCKED`) + Trilha B (`RarityConfig`, `CardCatalog`, `EconomyConfig`, `PackConfig`, `DailyMissionsConfig`, `BattlePassConfig`, `TradingConfig`, `TrilhaBRemotes`).
  - **`ServerScriptService.Server`:** `ServerMain` (`LOCKED`) + `TrilhaBServerInit` + **19 módulos** em `Services/` (8 da Trilha A `LOCKED` + 11 da Trilha B).
  - **`ServerStorage`:** `Enemies/Melee/ShadowOniMelee`, `Enemies/Ranged/VoidCasterRanged`, `Bosses/WaveBosses/OverlordBoss` (`LOCKED`) + `ServerConfig/DropTables`.
  - **`StarterPlayer.StarterPlayerScripts.Client`:** `ClientMain` + `Controllers/{CameraController, AutoCastVFXController, RunHUDController}` (`LOCKED`) + `TrilhaBClientInit` + `UI/` (9 módulos da Trilha B).
- **Resultados de Playtests em Runtime (`start_stop_play`):**
  - **Trilha A (`v25` QA do Admin):** Wave 1 (`5/8` inimigos), Wave 10 Boss (`OverlordBoss` `1815/1815` HP), fila multi-nível AFK (`P=2 -> P=1 -> P=0`, `12s`), `BossRush` (`Z=-675.0`) & `BossRaid` (`Z=605.0`), Stress Test de 8 bases (**176 inimigos @ `59.2 FPS`**, limpeza `100%`) e `CameraController` (`Classic`, zoom `12..42`).
  - **Trilha B Etapas 1–5 + Verificação de Compatibilidade na `v25` (`2026-11-29`):**
    - Boot conjunto limpo sem erros: `[ServerMain] ... inicializado`, `[TrilhaB] Todos os serviços inicializados (Etapas 1–5: Cartas, Pacotes, Economia, Passe, Missões, Ranking, Trading, Monetização).`, `[ClientMain]` e `[TrilhaB] UI do cliente inicializada`.
    - `TrilhaAHUD` vs `TrilhaBCardsDock`: `VP=(2272x899) | Cards=1 | OverlapA_B=false | A=(45..659, 681..816) | B=(704..1664, 693..811) | CamMode=Enum.CameraMode.Classic | Zoom=12..42` validado via `screen_capture` e `execute_luau`.
    - Fluxos anteriores validados em runtime: run ao vivo (`TotalGold=20`, `MissionKills=4`, `BestWave=1`, `Leaderboard Top1=FreireAura:W1`), `MonetizationService.ProcessReceiptPayload` com idempotência (`MONETIZATION_TESTS_PASSED | DupPrevented=true`), Gacha/Pity (`PACK_TESTS_PASSED`), Fusão `3→1` e Trading com Tokens.

---

## 4. Próximos Passos e Bloqueadores Abertos

### Bloqueadores de Decisão (ver `memory/DECISIONS_LOG.md`)
1. **Resolvidos (`2026-11-28/29`):** `DEC-016` (XP/Level-Up Draft AFK), `DEC-017` (Câmera 3ª pessoa), `DEC-018` (~15 raridades), `DEC-019` (prêmios de Leaderboard e Boss Raid adiados para a reta final) e `DEC-020` (15 raridades oficiais, pacotes Inicial/Comum/Ultimate, Pity 25/100 e 5 cartas iniciais).
2. **`OPEN-002` (Restante — Trilha B):** Chances (%) e intervalo do giro grátis / custo Robux da **Roleta Sazonal** (`SeasonalWheelService`) + lista oficial dos outros **45 personagens** até completar 50.
3. **`OPEN-003` (Parcial):** Público-alvo, estética final das cartas e trilha/áudio final (`GDD.md §1, §9`).
4. **`OPEN-004` (Adiado por `DEC-019`):** Premiação exata do Leaderboard (Top 3/5) e da Boss Raid na reta final (`Milestone 6.4`).

### Próximos Passos Operacionais Imediatos
1. **Trilha A:** Concluída e **`[LOCKED]`** em `v25`, aguardando conclusão da Trilha B e calibração final pré-publicação (`Milestone 6.4`).
2. **Trilha B:** Coletar com o usuário as definições de **Roleta Sazonal** (`OPEN-002`), expansão de **5 → 50 cartas** (habilidades/personagens), eventual **tela extra de Boss Rush/Raid (`EndgamePartyGui`)**, **IDs reais do Creator Hub** (`EconomyConfig`, `PackConfig`, `BattlePassConfig`, `TradingConfig`) e validar responsividade **Mobile (`Milestone 6.1`)** para fechar e travar Trilha B.
