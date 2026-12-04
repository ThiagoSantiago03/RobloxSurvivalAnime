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
- `README.md`, `.gitignore`, `GEMINI.md`, `AGENTS.md`, `memory/*`, `docs/*` (`ROADMAP.md`, `PROJECT_STRUCTURE.md`, `TEAM_WORKFLOW.md`), `.agents/*`, `Animações de skills/` (`README.md` + pacotes Blender `Luffy/` e `Tanjiro/`).
- `src/` (código Luau completo unificado **Trilha A + Trilha B**, **56 arquivos** sincronizados com o Studio):
  - **Trilha A (`PRONTO / LOCKED` após QA e aprovação do Admin):**
    - `src/ReplicatedStorage/Shared/`: `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}.luau`, `Network/Remotes.luau`, `Types/GameTypes.luau`.
    - `src/ServerScriptService/Server/`: `ServerMain.server.luau` + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager, BossRushService, BossRaidService}.luau`.
    - `src/StarterPlayer/StarterPlayerScripts/Client/`: `ClientMain.client.luau` + `Controllers/{CameraController, AutoCastVFXController, RunHUDController}.luau`.
  - **Trilha B (Etapas 1–7 concluídas e integradas — aguarda apenas IDs reais no Creator Hub + revisão pré-lançamento):**
    - `src/ReplicatedStorage/Shared/`: `Config/{RarityConfig, CardCatalog (50x15), EconomyConfig, PackConfig, DailyMissionsConfig, BattlePassConfig, TradingConfig, SeasonalWheelConfig}.luau`, `Network/TrilhaBRemotes.luau`.
    - `src/ReplicatedStorage/SkillVFX/`: `Luffy/Gatling.luau` (VFX 3D *Gomu Gatling* com malhas e áudio oficiais `97249615665781` / `108394427193795` / `137190628816385`, fallback `Fist_NativeFallback`, mira direcional `TargetPosition` sem travar avatar e leque horizontal com centro + arcos curvos) e `Tanjiro/SunBreathing/{init,Motion}.luau` (VFX 3D *Hinokami Kagura* com espada Nichirin `94607344434813`, chama `116872523005487` e áudio `115414779063492`).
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
- **Integração Skill VFX Luffy — `Gomu Gatling` (`2026-12-01`, concluída no Studio + espelhada no GitHub):**
  - Criado `ReplicatedStorage.SkillVFX.Luffy.Gatling` (`src/ReplicatedStorage/SkillVFX/Luffy/Gatling.luau`) e `StarterPlayerScripts.Client.Skills.SkillVFXController` (`src/StarterPlayer/StarterPlayerScripts/Client/Skills/SkillVFXController.luau`), inicializado via `TrilhaBClientInit.client.luau` **sem alterar nenhum módulo `LOCKED` da Trilha A** (`AutoCastService` / `AutoCastVFXController`).
  - **Assets oficiais publicados & autorizados (`universeId: 10779473165`):** `Fist.fbx` (`97249615665781` / `MeshId 72692898198628`, `0.01x`), `ElasticArm.fbx` (`108394427193795` / `MeshId 70882345844829`, espessura `0.46*scale`) e áudio 4s `GATLING-4s-ORIGINAL.wav` (`137190628816385`). `Gatling.luau` aplica `BLENDER_FIST_ROTATION` (`[ERR-009]`), faixas centrais (`±0.28`) + arcos laterais curvos de Bézier (`±4.10` horizontal × `±1.40` vertical), pooling com `RefreshTarget` e culling para 8 bases (`75` / `190` studs).
  - **Modo teste local (`RunService:IsStudio()`):** `TrilhaBServerInit.server.luau` possui `TEST_SKILLS_SLOTS_2_3_STUDIO_ONLY = true` (zero efeito em servidor publicado) equipando `Luffy (Comum)` no **Slot 2** e `Tanjiro (Comum)` no **Slot 3** para QA em Play Solo.
  - **Playtest verificado (`2026-12-01`):** `Slot 2 = Luffy (Comum)`, `visibleFists = 10` distribuídos do centro às laterais (`-2.35 .. -0.43 .. +4.09`), áudio `137190628816385` carregado e tocando (`liveSoundLoaded = true`, `liveSoundPlaying = true`, `4.0s`) e `0` erros no console.
- **Integração Skill VFX Tanjiro — `Hinokami Kagura` (`2026-12-01`, concluída no Studio + espelhada no GitHub):**
  - Criado `ReplicatedStorage.SkillVFX.Tanjiro.SunBreathing` (`init.luau`, filho `Motion.luau` com 150 frames e modelo `SwordTemplate` com `GripPivot` no `(0,0,0)` + 20 `MeshPart`s em escala `0.01`) e registrado handler `["Hinokami Kagura"]` em `Client.Skills.SkillVFXController`.
  - **Assets oficiais publicados & autorizados (`universeId: 10779473165`):** `NICHIRIN-SWORD.fbx` (`94607344434813`, `0.74 × 4.695 × 0.55` studs), textura `SUN-FLAME-RIBBON.png` (`116872523005487`) e áudio `hinokami-kagura-made-with-Voicemod.mp3` (`115414779063492`, `2.256s`).
  - **Playtest verificado (`2026-12-01`):** `Slot 2 = Luffy` e `Slot 3 = Tanjiro` ativos simultaneamente no `TrilhaBCardsDock`, `SunBreathing_LocalVFX` + `Gatling_LocalVFX` disparando em Wave 1, lâmina varrendo horizontalmente em XZ (`pivotYRel ≈ 0.35`, `bladeUpY = 0`, `bladeDistMoved = 1.37` studs em `0.45s`), `SunfirePaintedTrail.Enabled = true`, áudio `115414779063492` (`IsLoaded = true`, `IsPlaying = true`, `2.256s`) e `0` erros de script ou avisos de permissão dos assets da skill.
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

1. **IDs Reais no Creator Hub:** Criar os Developer Products e o Gamepass 2x Ouro no Roblox e substituir os `0` em `EconomyConfig.luau`, `PackConfig.luau`, `BattlePassConfig.luau`, `TradingConfig.luau` e `SeasonalWheelConfig.luau`. *(Assets do Luffy `97249615665781`, `108394427193795`, `137190628816385` e do Tanjiro `94607344434813`, `116872523005487`, `115414779063492` já autorizados para `universeId: 10779473165`.)*
2. **Aprovação & Travamento Final (`Milestone 6.4`):** Revisar juntos pesos/preços calibráveis (`DEC-020` / `DEC-021`), definir trilha sonora/SFX (`OPEN-003`) e premiações finais do Leaderboard/Boss Raid (`DEC-019` / `OPEN-004`), aprovar `LOCKED` para Trilha B em `memory/LOCKED_MODULES.md` e publicar o Place.

## Sincronização da frente de Léo / GPT — 2026-12-03

- Workspace ativo: `D:\Rogue like anime\trabalho-leo`; branch `feat/leo-trilha-b`. Referências remotas atualizadas por `git fetch origin` com sucesso.
- Registro específico da Trilha B: [docs/LEO_STATUS.md](../docs/LEO_STATUS.md). Contém SHAs consultados, divisão atual de trabalho, backup de ajustes adiados e limites da inspeção do Studio.
- `main` está em `b055d6c`; nove commits de Thiago estão separados em `feat/run-chefe-desktop` (`a084129`). Nenhuma integração automática ou substituição de scripts foi feita.
- Frente atual de B: dock reduzido/contextual e pacotes no hub. O dock do Studio tem assinatura diferente do arquivo local; reconciliar antes de editar. Tanjiro segue adiado em backup. Cubo e TXT de teste removidos.
- Nesta tarefa: apenas documentação e sincronização de referências; Studio inspecionado em Edit, sem escrita, Play Solo ou publicação. A permissão de Git funciona no clone novo; a restrição da cópia antiga não se aplica a ele.

## Trocas - implementação definitiva
Atualização autorizada por Léo: ícone 124669133533936 aplicado e confirmado no LocalScript StarterPlayer.StarterPlayerScripts.Client.MainHUD em Edit. Substitui a pendência anterior. PNG em Hud menus/trocas.png; gerador mantém o ID. Prévia anterior carregou IsLoaded=true. Sem mudança de callbacks, layout ou lógica de troca. Índice permanece inalterada; representação futura por cartas foi apenas discutida. Sem publicação explícita do Place.

## 2026-12-04 - Menu simplificado e viagens da HUD (Léo)
- Pedido e confirmação: Inventário, Índice, Loja, Pacotes, Trocas (provisório), Missões, Base e Praça. Ranking somente no monumento da praça; Roleta somente na estação do mundo; Passe sem botão/acesso na vitrine.
- Inventário: abas Slots e Fusão. Índice abre separadamente, sem abas do inventário. Descobertas e arte da coleção permanecem iguais.
- Novo HUDTravel.server.luau: RemoteFunction com destinos fechados Base/Praça, base validada pelo BaseAllocationService e movimento no servidor, personagem vivo e intervalo entre pedidos. Não inicia nem encerra run; não altera os serviços da Trilha A. Novos ícones Base/casinha e Praça/fonte desenhados na UI.
- Aba Ocultar/Mostrar recolhe apenas os botões; vida, cartas e ação da run permanecem. Banner de prontidão oculto pelo adaptador; texto de wave/boss continua aparecendo.
- Testes Studio: oito botões, integração pronta; cliques reais recolher/reabrir, Inventário (Slots/Fusão), Índice (sem abas), Missões (sem Passe/Roleta/Ranking), Base e Praça. Servidor confirmou chegada ao centro da praça e à base atribuída. Destino Base_8 rejeitado sem mover. Run iniciada por clique: banner Wave 1 voltou a aparecer corretamente. Captura confirmou botões/ícones; console sem novos erros de script (avisos antigos de APIs DataStore e asset 203785492 persistem). Sem teste multiplayer/mobile, compras ou publicação explícita do Place.
- Plano futuro solicitado: trocas serão iniciadas por um item usado com outros jogadores; manter sistema/botão atual por enquanto. Não implementar nem inventar esse item nesta etapa.
