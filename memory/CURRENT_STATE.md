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
- `src/` (código Luau da Trilha B — Etapa 1 + Etapa 2 Economia + UI Base implementados em `2026-11-28`):
  - **Shared Configs & Network:**
    - `src/ReplicatedStorage/Shared/Config/RarityConfig.luau` — Motor de 15 raridades (`DEC-018`) alinhado ao `StarterLoadoutProvider` (placeholders Tiers 2..15 pendentes de `OPEN-002`).
    - `src/ReplicatedStorage/Shared/Config/CardCatalog.luau` — Catálogo inicial com os 5 personagens demonstrativos (`goku`, `naruto`, `luffy`, `gojo`, `tanjiro`); `BuildSkillSlot` retorna stats base (Tier 1) para o `AutoCastService` (Trilha A) aplicar o multiplicador de raridade sem duplicação.
    - `src/ReplicatedStorage/Shared/Config/EconomyConfig.luau` — Multiplicador Gamepass 2x Ouro (`2x`, referência `~100` Robux, ID `0` pendente de publicação).
    - `src/ReplicatedStorage/Shared/Network/TrilhaBRemotes.luau` — Pasta dedicada `ReplicatedStorage.TrilhaBRemotes` (zero conflito com `Remotes.luau`).
  - **Server Services (`ServerScriptService/Server/`):**
    - `Services/DataService.luau` — Persistência `DataStore` (`SobrevivenciaDeAnime_Profiles_v1`) com `UpdateAsync`, fast-fallback em Studio (`Studio access to APIs is not allowed`), `BindToClose`, auto-save e garantia anti-Rebirth (`REBIRTH_ENABLED == false`).
    - `Services/EconomyService.luau` — Ouro persistente, `SpendGold`, `AddGold`, `RecordWaveProgress`, Gamepass 2x Ouro (+100%) e ponte automática com os atributos `TotalGold` e `BestWave` da Trilha A (`RunLevelService` / `WaveManager`).
    - `Services/IndexService.luau` — Registro e consulta de desbloqueios `<cardId>:<rarityTier>`.
    - `Services/LoadoutService.luau` — 5 slots livres (`DEC-007`) conectados via `StarterLoadoutProvider.RegisterExternalProvider`.
    - `Services/FusionService.luau` — Fusão atômica `3 → 1` no servidor com promoção segura de slot equipado e desbloqueio no Index.
    - `TrilhaBServerInit.server.luau` — Bootstrap idempotente dos serviços da Trilha B.
  - **Client UI (`StarterPlayer/StarterPlayerScripts/Client/`):**
    - `UI/UITheme.luau`, `UI/UIController.luau`, `UI/ClientProfileState.luau`
    - `UI/RunHUDController.luau` (`TrilhaBCardsDock` no canto inferior direito `X=0.31..0.98`, exibindo 5 slots + botões `Cartas`, `Fusão 3→1`, `Index` sem sobrepor o `TrilhaAHUD`).
    - `UI/CardMenuController.luau` (`CardMenuGui` centralizado com abas `Loadout 5 Slots`, `Fusão 3→1` e `Index`).
    - `UI/LevelUpDraftController.luau` (fallback automático caso `TrilhaAHUD` não exista).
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
- **Studio ID (sessão Trilha B):** `c7fc0d12-6a26-43c2-8026-67187c6d65bc` (versão salva `16`, `TeamCreate` com `Sanntiag03` e `OnFreire`)
- **Inventário Verificado dos Serviços (`2026-11-28`, pós-Etapa 2 Economia + UI Base):**
  - **`Workspace`:** template padrão + `Workspace.Map` construído pela Trilha A (`Bases` Base_1..Base_8, `HubCentral`, `BossRushArena`, `BossRaidArena`).
  - **`Lighting`:** template padrão (`Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`).
  - **`ReplicatedStorage.Shared`:**
    - Trilha A: `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}`, `Network/Remotes`, `Types/GameTypes`, `Utils/`.
    - Trilha B: `Config/{RarityConfig, CardCatalog, EconomyConfig}`, `Network/TrilhaBRemotes`.
  - **`ServerScriptService.Server`:** `ServerMain` (Trilha A) + `TrilhaBServerInit` (Trilha B) + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager, DataService, EconomyService, IndexService, LoadoutService, FusionService}`.
  - **`ServerStorage`:** pastas base (`ServerConfig`, `Enemies/{Melee, Ranged}`, `Bosses/{WaveBosses, RaidBosses}`).
  - **`StarterGui`:** vazio (UIs criadas dinamicamente em `Scale` pelos controladores de `Client/`).
  - **`StarterPlayerScripts.Client`:** `ClientMain` + `Controllers/{AutoCastVFXController, RunHUDController}` (Trilha A) e `TrilhaBClientInit` + `UI/{UITheme, UIController, ClientProfileState, RunHUDController, LevelUpDraftController, CardMenuController}` (Trilha B).
- **Verificação em Runtime (`start_stop_play` em `2026-11-28`):**
  - `ServerMain` + `TrilhaBServerInit` + `ClientMain` + `TrilhaBClientInit` inicializaram juntos sem erros nem avisos de infinite yield; `DataService` acionou o fallback em memória na 1ª tentativa.
  - `PlayerGui` exibiu `TrilhaAHUD` + `TrilhaBCardsDock` lado a lado sem sobreposição (`screen_capture`), clique via `user_mouse_input` no botão `Index` abriu `CardMenuGui` centralizado exibindo as 5 cartas (`0 / 75 variações desbloqueadas`).
  - Bateria unitária de `EconomyService` & `CardCatalog.BuildSkillSlot` validou `2x Ouro` (`25` → `50`), `SpendGold`, `RecordWaveProgress` (`14`) e retorno dos stats base de `gojo` (`baseDamage = 32`).

---

## 4. Próximos Passos e Bloqueadores Abertos

### Bloqueadores de Decisão (ver `memory/DECISIONS_LOG.md`)
1. **Resolvidos (`2026-11-28`):** `DEC-016` (XP por abate → Level-Up Draft entre waves com 3 opções, fila sequencial para múltiplos níveis e timer AFK aleatório), `DEC-017` (Câmera em 3ª pessoa padrão do Roblox) e `DEC-018` (~15 raridades por carta). *Pendente autorização do Admin para destravar e sincronizar `GDD.md` e `arquitetura_jogo.html`.*
2. **`OPEN-002` (Parcial):** Nomes exatos das ~15 raridades, drop rates (%) e número exato do Pity (+ lista final dos 50 personagens e preços em Ouro/Robux).
3. **`OPEN-003` (Parcial):** Público-alvo, direção de arte e áudio (`GDD.md §1, §9`) — câmera já definida (`DEC-017`).
4. **`OPEN-004` (Pendente):** Premiação exata do Leaderboard (Top 3/5) e da Boss Raid cooperativa (5 jogadores).

### Próximos Passos Operacionais Imediatos
1. **Fechar `OPEN-002` com Admin/Parceiro:** Definir nomes dos 15 tiers, taxas (%) de drop dos pacotes/roleta, valor do Pity e preços em Ouro/Robux para implementar `PackGachaService` + `PacksGachaGui` + Mercado de Pacotes na base/Hub (`BasePackStand` e `PackShopNPC` já estão visíveis no mapa!).
2. **Etapa 4 da Trilha B (não bloqueados por `OPEN-002`):** `DailyMissionsService`, `BattlePassService` (Grátis + Pago), `TradingService` (Tokens de Troca) e `LeaderboardService` (placar de maior wave).
