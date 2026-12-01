# CURRENT_STATE.md — Memória de Trabalho (Estado Atual do Projeto)

**Última atualização:** `2026-12-01`  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**URL ao Vivo (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
**Repositório GitHub:** `https://github.com/ThiagoSantiago03/RobloxSurvivalAnime`

---

## 1. Estado Atual do Workspace Local (`d:\Rogue like anime\` / `d:\RobloxSurvivalAnime\`)

### Artefatos Validados e Existentes na Raiz / Subpastas
- `GDD.md` — Especificação oficial atualizada com `DEC-016`..`DEC-019` (`PRONTO / LOCKED`).
- `arquitetura_jogo.html` — Página interativa atualizada com `DEC-016`..`DEC-019` e republicada em `https://roblox-survival-anime.contatoplataformadelta.workers.dev` (`PRONTO / LOCKED`).
- `assets/` (`PRONTO / LOCKED`) — 10 imagens `.jpg` presentes (`base_arena.jpg`, `boss_raid.jpg`, `card_merge.jpg`, `card_packs.jpg`, `hub_shop.jpg`, `waves_combat.jpg`, `carta_goku_exemplo.jpg`, `carta_naruto.jpg`, `carta_luffy.jpg`, `carta_tanjiro.jpg`; Gojo com fallback `GOJO_SVG`).
- `_deploy/` (`PRONTO / LOCKED`), `wrangler.jsonc` (`PRONTO / LOCKED`), `roblox-survival-anime.zip` (`PRONTO / LOCKED`), `.wrangler/cache/wrangler-account.json`.

### Sistema de Governança, Memória, Planejamento e Agentes
- `README.md`, `.gitignore`, `GEMINI.md`, `AGENTS.md`, `memory/*`, `docs/*` (`ROADMAP.md`, `PROJECT_STRUCTURE.md`, `TEAM_WORKFLOW.md`), `.agents/*`, `Animações de skills/` (`README.md` + pacote Blender `Luffy/`).
- `src/` (código Luau completo unificado **Trilha A + Trilha B**, **54 arquivos** sincronizados com o Studio):
  - **Trilha A (`PRONTO / LOCKED` após QA e aprovação do Admin):**
    - `src/ReplicatedStorage/Shared/`: `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}.luau`, `Network/Remotes.luau`, `Types/GameTypes.luau`.
    - `src/ServerScriptService/Server/`: `ServerMain.server.luau` + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager, BossRushService, BossRaidService}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `ClientMain.client.luau` + `Controllers/{CameraController, AutoCastVFXController, RunHUDController}.luau`.
  - **Trilha B (Etapas 1–7 concluídas e integradas — aguarda apenas IDs reais no Creator Hub + revisão pré-lançamento):**
    - `src/ReplicatedStorage/Shared/`: `Config/{RarityConfig, CardCatalog (50x15), EconomyConfig, PackConfig, DailyMissionsConfig, BattlePassConfig, TradingConfig, SeasonalWheelConfig}.luau`, `Network/TrilhaBRemotes.luau`.
    - `src/ReplicatedStorage/SkillVFX/`: `Luffy/Gatling.luau` (módulo 3D Auto-Cast de *Gomu Gatling* vindo do Blender, com `Fist_NativeFallback`, mira direcional `TargetPosition` sem travar avatar, pooling `RefreshTarget` e suporte a `FistTemplate` + `SoundId`).
    - `src/ServerStorage/ServerConfig/DropTables.luau`.
    - `src/ServerScriptService/Server/`: `TrilhaBServerInit.server.luau` + `Services/{DataService, EconomyService, IndexService, LoadoutService, FusionService (3->1 + AutoFuseAll), PackGachaService, BattlePassService, DailyMissionsService, LeaderboardService, TradingService, MonetizationService, SeasonalWheelService}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `TrilhaBClientInit.client.luau` + `Skills/SkillVFXController.luau` + `UI/{UITheme, UIController, ClientProfileState, RunHUDController (Dock 4x2), LevelUpDraftController, CardMenuController, PacksGachaController, HubMenusController (Missões/Passe/Roleta/Ranking), TradingController, EndgameController}`.

---

## 2. Estado do Deploy Web (Cloudflare)

- **Endpoint Público Ativo:** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`
- **Status:** Página visual e catálogo atualizados com `DEC-016..019` e espelhados de `_deploy/`.
- **Atenção Técnica:** Conferir `[ERR-003]` antes de futuros redeploys por causa do campo `"name": "oblox-urvival-nime"` em `wrangler.jsonc`.

---

## 3. Estado do Roblox Studio (`Sobrevivência de Anime`)

- **Place:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165`)
- **Sessão Verificada & Editada (`2026-12-01` — pendente `save_place` após aval do Admin):** `studio_id: cb162551-a7b5-401f-9672-f6a496c82183` (`studioUserId: 8415403998` / `OnFreire`) | `Mode: Edit` | último save salvo em nuvem: versão `29` no `TeamCreate` (`Sanntiag03` + `OnFreire`).
- **Atualização Roleta Sazonal 3D + Menu UI (`2026-11-30`, commit `c29d76a` no GitHub, em validação no Studio):**
  - `Workspace.Map.HubCentral.HubPlaza.RoletaSazonal` atualizado em `Edit` com o modelo 3D (`Roleta3DModel`: plataforma base, 2 pilares com placas vermelhas, tambores laterais nervurados com anéis neon, aro neon vermelho, ponteiro superior **verde neon**, disco `WheelRotor` com 8 fatias de `SeasonalWheelConfig` em `SurfaceGui` frente/trás, `StationLabel` `"Roda de Giro"` + timer ao vivo e `ProximityPrompt [E] Girar`).
  - `src/StarterPlayer/StarterPlayerScripts/Client/UI/HubMenusController.luau` (e espelho no Studio) atualizado para animar o giro contínuo da roda 3D (`RenderStepped`), atualizar o countdown da placa 3D e abrir a tela dedicada da Roleta (botões `ODDS`, `X`, `Menu Hub`, roda com **setinha verde**, giro rápido `1.75s` / 8 voltas com `Pular Animação` desmarcado por padrão, `Comprar 1` / `Girar` / `Comprar 5` / `5x Giro`).
  - **Backups preservados para rollback rápido:** `ServerStorage._Backup_RoletaSazonal_Original` e `ServerStorage._Backup_HubMenusController_Source` (além do histórico Git de `HubMenusController.luau`).
  - **Playtest verificado (`2026-11-30`):** 0 erros no console, `MovedDeg=9.02` em `0.45s` na roda 3D, abertura por `[E]` e botão Dock `Roleta`, giro real via `SpinSeasonalWheel` (`RotorRot=3128.7`, prêmio `+600 Ouro` parando sob a setinha verde).
- **Integração Skill VFX Luffy — `Gomu Gatling` (`2026-12-01`, malhas oficiais ativas no Studio + espelhadas no GitHub):**
  - Criado `ReplicatedStorage.SkillVFX.Luffy.Gatling` (`src/ReplicatedStorage/SkillVFX/Luffy/Gatling.luau`) e `StarterPlayerScripts.Client.Skills.SkillVFXController` (`src/StarterPlayer/StarterPlayerScripts/Client/Skills/SkillVFXController.luau`), inicializado via `TrilhaBClientInit.client.luau` **sem alterar nenhum módulo `LOCKED` da Trilha A** (`AutoCastService` / `AutoCastVFXController`).
  - **Assets oficiais do Blender enviados via Open Cloud MCP (conta `8415403998`):** `Fist.fbx` (`assetId = 97249615665781`, `MeshId = rbxassetid://72692898198628`, escalado em `0.01` = `1.275 × 0.634 × 0.912`), `ElasticArm.fbx` (`assetId = 108394427193795`, `MeshId = rbxassetid://70882345844829`, espessura `0.46 * scale` como `ElasticArmTemplate`) e áudio `GATLING-4s-ORIGINAL.wav` (`assetId = 137190628816385`, `Approved`, configurado em `Gatling.SoundId`). Para contornar o overwrite de `Model.PrimaryPart:PivotTo()` (`[ERR-009]`), `Gatling.luau` aplica explicitamente `BLENDER_FIST_ROTATION = CFrame.Angles(0, -math.pi/2, 0) * CFrame.Angles(-math.pi/2, 0, 0)` (nós para frente, dedos na vertical igual ao Blender).
  - **Leque horizontal e arcos curvos (`2026-12-01`):** atualizado a pedido do Dev B para sair separado pelos ombros esquerdo/direito (`±0.95..1.35`) com trajetória em curva quadrática de Bézier (`ctrl` abrindo lateralmente) e leque horizontal mais largo (`±4.4` studs de largura vs `±1.45` vertical), alinhando também o roll do `ElasticArm` (`a - math.rad(131)`) para curvar para fora. Corrigido ainda o sync do `TEST_LUFFY_IN_SLOT_2_STUDIO_ONLY` em `TrilhaBServerInit.server.luau` (execução síncrona sem `task.defer`) para garantir `Luffy` visível imediatamente no Slot 2 da Dock ao entrar.
  - `SkillVFXController` escuta `AutoCastVFX` (`skillName == "Gomu Gatling"`), identifica o jogador pela posição `origin`, aplica distância máxima (`190` studs) e `LowQuality` (`> 75` studs) para preservar FPS em 8 bases, executa a cadência exata do Blender (`Scale = 1`, `4.0s`, `120` frames @ `30` fps) mirando na direção de `target` sem travar/girar o avatar e reutiliza o pool ativo com `RefreshTarget`.
  - **Playtest verificado (`2026-12-01`):** `dockSlots` exibindo `Luffy (Comum)` no Slot 2, Wave 1 real com `visibleFists = 8`, abertura horizontal medida de `6.78`–`7.67` studs (`spanY = 2.28`–`2.57` studs) e `0` erros de script no console.
  - **Pendência única de permissão (`asset-permissions:write`):** como os 3 assets pertencem à conta `8415403998` e o jogo é de `Sanntiag03` (`users/3752933888`), o áudio `137190628816385` exibiu aviso de acesso no Output (`"Clique para compartilhar o acesso"`). Falta apenas autorizar `Use` no `universeId: 10779473165` no Creator Hub / Output do Studio (ou conceder o escopo `asset-permissions:write` no MCP).
- **Inventário Verificado dos Serviços em `v29`:**
  - **`Workspace`:** Template preservado + **`Workspace.Map` (`PRONTO / LOCKED`):** `HubCentral` (`MercadinhoCentral`, `RoletaSazonal`, `LeaderboardMonument`, `PortalBossRush`, `PortalBossRaid`, 8 pontes), `Bases` (`Base_1..Base_8`), `BossRushArena`, `BossRaidArena`.
  - **`Lighting`:** Estilo Anime (`Brightness=2.1`, `ClockTime=14.5`, `AnimeColorCorrection`, `Bloom` — `PRONTO / LOCKED`).
  - **`ReplicatedStorage.Shared`:** Trilha A (`LOCKED`) + Trilha B (`RarityConfig`, `CardCatalog` 50×15, `EconomyConfig`, `PackConfig`, `DailyMissionsConfig`, `BattlePassConfig`, `TradingConfig`, `SeasonalWheelConfig`, `TrilhaBRemotes`).
  - **`ServerScriptService.Server`:** `ServerMain` (`LOCKED`) + `TrilhaBServerInit` + **20 módulos** em `Services/` (8 da Trilha A `LOCKED` + 12 da Trilha B).
  - **`ServerStorage`:** Templates de inimigos/boss (`LOCKED`) + `ServerConfig/DropTables`.
  - **`StarterPlayer.StarterPlayerScripts.Client`:** `ClientMain` + `Controllers/*` (`LOCKED`) + `TrilhaBClientInit` + `UI/` (10 módulos da Trilha B).
- **Resultados de Playtests em Runtime (`start_stop_play` em `v29`):**
  - **Console limpo (0 erros de script):** `[ServerMain] ... inicializado`, `[TrilhaB] Todos os serviços inicializados (Etapas 1–7: 50x15 Cartas, Pacotes, Economia, Passe, Missões, Roleta, Ranking, Trading, Monetização).`, `[ClientMain]` e `[TrilhaB] UI do cliente inicializada (Dock 4x2, PacksGacha, CardMenu, HubMenus/Roleta, Trading, Endgame, LevelUpDraft).`
  - **Bateria Server Etapas 6–7:** `ETAPA6_7_SERVER_PASSED | Combos=750 | RolledDistinct=49 | WheelPaid=1->0 | AutoFusions=4 | ZoroT3=1` (50 cartas × 15 tiers validados, Roleta 24h + ticket `wheel_spin_1x` via `ProcessReceiptPayload`, Auto-Fusão em cascata `9x T1 -> 1x T3`).
  - **Bateria Client & Layout (`v29`):** `Cat=50 | Wheel1=true(+120 XP do Passe) | Wheel2=false | AutoMsg=Nenhum grupo com 3 cópias iguais disponível para Auto-Fusão. | Overlap=false | B.y2=814/899` com todas as `9` ScreenGuis carregadas em `PlayerGui`.
  - **Inspeção Visual (`screen_capture` + cliques reais):** `Dock_4x2` (sem sobreposição com `TrilhaAHUD`, Pacote Inicial sorteando `Kenpachi Comum`), `RoletaSazonal_Open` (timer `23:59:22`, 8 prêmios com %), `EndgameParty_Open` (`Boss Rush` + `Boss Raid 5P`), `Index_50x15` (`1/750 variações • 1/50 personagens`, filtro `Todos (50)`) e `CardMenu_Fusion_AutoFuse` (`Auto-Fundir Tudo (3→1)`).

---

## 4. Pendências Finais de Pré-Lançamento (Integração Conjunto Admin + Devs)

1. **IDs Reais no Creator Hub & Permissões de Assets Blender:** Criar os Developer Products e o Gamepass 2x Ouro no Roblox e substituir os `0` em `EconomyConfig.luau`, `PackConfig.luau`, `BattlePassConfig.luau`, `TradingConfig.luau` e `SeasonalWheelConfig.luau`; compartilhar/autorizar os assets do Luffy (`137190628816385` áudio, `97249615665781` punho e `108394427193795` braço) da conta `8415403998` para o `universeId: 10779473165`.
2. **Aprovação & Travamento Final (`Milestone 6.4`):** Revisar juntos pesos/preços calibráveis (`DEC-020` / `DEC-021`), definir trilha sonora/SFX (`OPEN-003`) e premiações finais do Leaderboard/Boss Raid (`DEC-019` / `OPEN-004`), aprovar `LOCKED` para Trilha B em `memory/LOCKED_MODULES.md` e publicar o Place.
