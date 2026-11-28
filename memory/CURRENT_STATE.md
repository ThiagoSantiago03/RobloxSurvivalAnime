# CURRENT_STATE.md — Memória de Trabalho (Estado Atual do Projeto)

**Última atualização:** `2026-11-28`  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e` / Trilha B: `c7fc0d12-6a26-43c2-8026-67187c6d65bc`)  
**URL ao Vivo (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
**Repositório GitHub:** `https://github.com/ThiagoSantiago03/RobloxSurvivalAnime`

---

## 1. Estado Atual do Workspace Local (`d:\RobloxSurvivalAnime\`)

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
- `docs/` (`ROADMAP.md` com Fases 0–6 e bloqueadores `OPEN-002`..`OPEN-004`; `PROJECT_STRUCTURE.md` com mapa do workspace, serviços do Studio e futura árvore `src/`; `TEAM_WORKFLOW.md` com divisão sem conflito entre 2 devs + Team Create) — Criado em `2026-11-28` e verificado em disco.
- `.agents/` (`AGENTS_ROSTER.md` + 7 skills em `.agents/skills/*/SKILL.md`: `agente-memoria-arquiteto`, `agente-mapa-arenas-3d`, `agente-combate-waves`, `agente-cartas-gacha`, `agente-economia-monetizacao`, `agente-ui-ux-roblox`, `agente-qa-studio`) — Criado em `2026-11-28` (`#8`) e verificado em disco.
- `src/` (código Luau da Trilha B — Etapas 1–4 concluídas em `2026-11-28`):
  - **Shared Configs & Network:**
    - `src/ReplicatedStorage/Shared/Config/RarityConfig.luau` — 15 raridades oficiais (`DEC-018` / `DEC-019`: `Comum` até `Transcendente`) com fórmula de dano/cooldown alinhada ao `StarterLoadoutProvider`.
    - `src/ReplicatedStorage/Shared/Config/CardCatalog.luau` — Catálogo inicial com os 5 personagens demonstrativos (`goku`, `naruto`, `luffy`, `gojo`, `tanjiro`); `BuildSkillSlot` retorna stats base (Tier 1) para o `AutoCastService` (Trilha A).
    - `src/ReplicatedStorage/Shared/Config/EconomyConfig.luau` — Multiplicador Gamepass 2x Ouro (`2x`, referência `~100` Robux, ID `0` pendente de publicação).
    - `src/ReplicatedStorage/Shared/Config/PackConfig.luau` — Pacote Inicial (grátis), Pacote Comum (`100 Ouro`, `1x/3x/10x`), Pacote Ultimate (`149 Robux`) e Pity `25` (`Elite+`) / `100` (`Mítico+`), validados com soma exata `10000` bps.
    - `src/ReplicatedStorage/Shared/Config/DailyMissionsConfig.luau` — 3 missões diárias (`daily_defeat_10`, `daily_open_3`, `daily_fuse_1`) + helper de dia UTC (`00:00 UTC`).
    - `src/ReplicatedStorage/Shared/Config/BattlePassConfig.luau` — Passe de Batalha Season 1 (10 tiers, trilhas Grátis + Paga, `XP_PER_TIER = 100`).
    - `src/ReplicatedStorage/Shared/Config/TradingConfig.luau` — Regras de troca 1-para-1 (`TOKENS_REQUIRED_PER_TRADE = 1`, `MAX_CARDS_PER_OFFER = 4`, compra com Ouro `TOKEN_GOLD_COST = 2500` calibrável).
    - `src/ReplicatedStorage/Shared/Network/TrilhaBRemotes.luau` — Pasta dedicada `ReplicatedStorage.TrilhaBRemotes` (`ProfileUpdated`, `IndexUnlockedNotice`, `StarterPackGranted`, `TradeSessionUpdated`, `LeaderboardUpdated`, `GetProfileSnapshot`, `EquipCard`, `UnequipSlot`, `FuseCards`, `ClaimStarterPack`, `BuyAndOpenPack`, `ClaimDailyMission`, `ClaimBattlePassReward`, `GetLeaderboard`, `BuyTradeTokenWithGold`, `SendTradeInvite`, `RespondTradeInvite`, `UpdateTradeOffer`, `SetTradeReady`, `CancelTrade`).
  - **ServerStorage:**
    - `src/ServerStorage/ServerConfig/DropTables.luau` — Rolagem autoritativa server-side com `Random.new()` e suporte a `minTierOverride` (Pity).
  - **Server Services (`ServerScriptService/Server/`):**
    - `Services/DataService.luau`, `Services/EconomyService.luau`, `Services/IndexService.luau`, `Services/LoadoutService.luau`, `Services/FusionService.luau`, `Services/PackGachaService.luau`, `Services/BattlePassService.luau`, `Services/DailyMissionsService.luau`, `Services/LeaderboardService.luau`, `Services/TradingService.luau`
    - `TrilhaBServerInit.server.luau` — Bootstrap idempotente dos 10 serviços da Trilha B.
  - **Client UI (`StarterPlayer/StarterPlayerScripts/Client/`):**
    - `UI/UITheme.luau`, `UI/UIController.luau`, `UI/ClientProfileState.luau`
    - `UI/RunHUDController.luau` (`TrilhaBCardsDock`: 5 slots + grid `3x2` com `Cartas`, `Pacotes`, `Fusão 3→1`, `Index`, `Passe/Rank`, `Trocas` sem sobrepor `TrilhaAHUD`).
    - `UI/PacksGachaController.luau` (`PacksGachaGui`, Toast de Pacote Inicial, Multi-Open `1x/3x/10x`, visualização de Chances `%`, conexão com `MercadinhoCentral` no Hub e `BaseShopStand` da base alocada).
    - `UI/CardMenuController.luau` (`CardMenuGui` centralizado: `Loadout`, `Fusão 3→1`, `Index`).
    - `UI/HubMenusController.luau` (`HubMenusGui`: abas `Missões Diárias`, `Passe Sazonal`, `Ranking`, conectado ao `LeaderboardMonument.ProximityPrompt`).
    - `UI/TradingController.luau` (`TradingGui`: compra de Token por Ouro, lista de jogadores para convite, convite recebido e janela de troca 1-para-1 com trava dupla Ready).
    - `UI/LevelUpDraftController.luau` (fallback caso `TrilhaAHUD` não exista).
    - `TrilhaBClientInit.client.luau` — Bootstrap da UI da Trilha B.

---

## 2. Estado do Deploy Web (Cloudflare)

- **Endpoint Público Ativo:** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`
- **Status:** Página visual e catálogo de cartas espelhados a partir de `_deploy/`.
- **Atenção Técnica:** Antes de qualquer futuro redeploy, conferir `[ERR-003]` por causa de `"name": "oblox-urvival-nime"` presente em `wrangler.jsonc` e obter confirmação do Administrador caso precise editar `wrangler.jsonc`.

---

## 3. Estado do Roblox Studio (`Sobrevivência de Anime`)

- **Place:** `Sobrevivência de Anime`
- **Place ID:** `99560341100249`
- **Universe ID:** `10779473165`
- **Studio ID (sessão Trilha B):** `c7fc0d12-6a26-43c2-8026-67187c6d65bc` (versão salva `19`, `TeamCreate` com `Sanntiag03` e `OnFreire`)
- **Inventário Verificado dos Serviços (`2026-11-28`, pós-Etapa Pacotes & Gacha):**
  - **`Workspace`:** template padrão + `Workspace.Map` construído pela Trilha A (`Bases` Base_1..Base_8, `HubCentral`, `BossRushArena`, `BossRaidArena`).
  - **`Lighting`:** template padrão (`Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`).
  - **`ReplicatedStorage.Shared`:** Trilha A (`GameConstants`, `WaveConfig`, `StarterLoadoutProvider`, `Remotes`, `GameTypes`) + Trilha B (`RarityConfig`, `CardCatalog`, `EconomyConfig`, `PackConfig`, `DailyMissionsConfig`, `BattlePassConfig`, `TradingConfig`, `TrilhaBRemotes`).
  - **`ServerScriptService.Server`:** `ServerMain` (Trilha A) + `TrilhaBServerInit` (Trilha B) + 16 módulos em `Services/` (6 da Trilha A + 10 da Trilha B).
  - **`ServerStorage`:** `ServerConfig/DropTables` (Trilha B) + `Enemies` / `Bosses` (Trilha A).
  - **`StarterGui`:** vazio (UIs responsivas `Scale` em `PlayerGui`).
  - **`StarterPlayerScripts.Client`:** `ClientMain` + `Controllers/` (Trilha A) e `TrilhaBClientInit` + `UI/` (Trilha B).
- **Verificação em Runtime (`start_stop_play` em `2026-11-28`):**
  - **Etapa 3 (Pacotes & Gacha):** Entrega automática do Pacote Inicial (`StarterOk=true`), `Base_1.BaseShopStand` + `MercadinhoCentral.ProximityPrompt` conectados, 1.000 rolagens (`T1In1000=470`), Multi-Open `10x`, Soft Pity `25` (`SoftTier=6`) e Hard Pity `100` (`HardTier=8`, reset para `0`) validados com `PACK_TESTS_PASSED`.
  - **Etapa 4 (Missões, Passe, Ranking e Trading):**
    - Console sem erros com `[TrilhaB] Todos os serviços inicializados (Etapas 1–4: Cartas, Pacotes, Economia, Passe, Missões, Ranking, Trading).` e `[TrilhaB] UI do cliente inicializada (Dock, PacksGacha, CardMenu, HubMenus, Trading, LevelUpDraft).`.
    - Testes Client/Server (`execute_luau`): `ETAPA4_TESTS_PASSED | Gold=650 | Tokens=2 | BP_Tier=3 | Cards=1 | TopWave=27` e `LbOk=true | TokFail=Ouro insuficiente.`.
    - Verificação visual (`screen_capture` + clique via `user_mouse_input` no botão `Passe/Rank`): `TrilhaBCardsDock` (`3x2`) alinhado sem sobrepor `TrilhaAHUD`; `HubMenusGui` aberto (`HubEnabled=true`) exibindo as 3 missões diárias (`Caçador de Ondas`, `Colecionador de Pacotes`, `Mestre da Fusão`) sem corte ou sobreposição.

---

## 4. Próximos Passos e Bloqueadores Abertos

### Bloqueadores de Decisão (ver `memory/DECISIONS_LOG.md`)
1. **Resolvidos (`2026-11-28`):** `DEC-016` (XP + Level-Up Draft), `DEC-017` (câmera 3ª pessoa), `DEC-018` (15 raridades) e `DEC-019` (nomes das 15 raridades, Pacotes Inicial/Comum/Ultimate, Pity 25/100).
2. **`OPEN-002` (Parcial):** Chances (%) da **Roleta Sazonal**, cooldown do giro grátis e expansão dos outros 45 personagens no `CardCatalog`.
3. **`OPEN-003` (Parcial):** Público-alvo, direção de arte e áudio (`GDD.md §1, §9`).
4. **`OPEN-004` (Pendente):** Premiação exata do Leaderboard (Top 3/5) e da Boss Raid cooperativa (5 jogadores).

### Próximo Passo Sugerido (Etapa 5 — Roleta Sazonal, Monetização Robux e Catálogo Completo)
- Aguardando definição do Administrador para itens em aberto (`GEMINI.md §3`):
  - **`OPEN-002` (Roleta Sazonal):** probabilidades exatas, intervalo do giro grátis e custo extra para implementar `SeasonalWheelService` + UI.
  - **`OPEN-004` (Recompensas Leaderboard / Raid):** premiações automáticas Top 3/5 e drop de Boss Raid para finalizar pagamentos no `LeaderboardService`.
  - **Monetização Robux (`MonetizationService`):** IDs reais de Gamepasses (`2x Ouro`, `Passe Pago`) e Developer Products (`Pacote Ultimate 149 Robux`, Tokens extras, etc.) + decisão sobre catálogo completo de 50 personagens.
