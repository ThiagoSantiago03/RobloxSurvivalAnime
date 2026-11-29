# LOCKED_MODULES.md — Núcleo de Imutabilidade (`PRONTO / LOCKED`)

> **LEI ESTRITA:** Qualquer arquivo, diretório, configuração ou instância do Roblox Studio listada como **`PRONTO / LOCKED`** neste documento **NUNCA PODE SER ALTERADA, SOBRESCRITA, MOVIDA, RENOMEADA OU EXCLUÍDA** sem **autorização explícita prévia do Administrador do Jogo (o usuário)**.

---

## 1. Legenda de Status

- **`PRONTO / LOCKED`** — Validado/congelado. Edição terminantemente proibida sem permissão expressa do Administrador.
- **`LOCKED (TEMPLATE EXISTENTE)`** — Instâncias já existentes no Roblox Studio verificadas via MCP; proibido apagar, renomear ou substituir sem autorização do Administrador.
- **`VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)`** — Serviços do Studio verificados como vazios (`0 BaseScript`, `0 ModuleScript`), liberados apenas mediante aprovação de cada fase pelo Administrador.
- **`ATIVO (GOVERNANÇA)`** — Arquivos de memória operacional atualizáveis seguindo o protocolo pós-trabalho em `GEMINI.md` / `AGENTS.md`.

---

## 2. Itens Travados no Disco Local (`d:\RobloxSurvivalAnime\`)

| Caminho | Status | Escopo Protegido | Motivo / Regra Específica |
| :--- | :--- | :--- | :--- |
| `GDD.md` | `PRONTO / LOCKED` | Documento oficial completo (atualizado com `DEC-016..019`) | Fonte da verdade aprovada pelo Admin. **Nunca** inserir sugestões não aprovadas (`[ERR-001]`). |
| `arquitetura_jogo.html` | `PRONTO / LOCKED` | Página visual interativa atualizada com `DEC-016..019` | Fluxograma, catálogo 5×5 com `GOJO_SVG` e consolidação do GDD já aprovados e publicados. |
| `src/` (Trilha A) | `PRONTO / LOCKED` | `Shared/` (Trilha A), `Server/` (`ServerMain` + 8 serviços Trilha A) e `Client/` (`ClientMain`, `CameraController`, `AutoCastVFXController`, `RunHUDController`) | Espelho local validado em Playtest (Wave 1, Wave 10 Boss, Level-Up AFK, Boss Rush, Boss Raid, 8 bases @ 59.2 FPS) e aprovado pelo Admin. |
| `assets/*` | `PRONTO / LOCKED` | Todos os 10 arquivos `.jpg`: `base_arena.jpg`, `boss_raid.jpg`, `card_merge.jpg`, `card_packs.jpg`, `carta_goku_exemplo.jpg`, `carta_luffy.jpg`, `carta_naruto.jpg`, `carta_tanjiro.jpg`, `hub_shop.jpg`, `waves_combat.jpg` | Assets visuais oficiais vinculados à arquitetura HTML e ao deploy. |
| `_deploy/*` | `PRONTO / LOCKED` | `_deploy/index.html` e `_deploy/assets/*` | Bundle estático espelhado em produção na Cloudflare (`roblox-survival-anime.contatoplataformadelta.workers.dev`). |
| `wrangler.jsonc` | `PRONTO / LOCKED` | Configuração Cloudflare Workers Assets | Config existente (`assets.directory = "_deploy"`, `"name": "oblox-urvival-nime"`). Não alterar sem autorização do Admin (`[ERR-003]`). |
| `roblox-survival-anime.zip` | `PRONTO / LOCKED` | Pacote compactado na raiz (`8.885.469` bytes) | Backup/pacote existente preservado intacto. |

---

## 3. Itens Travados no Roblox Studio (`Sobrevivência de Anime`)

**Place Alvo:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `61b0758a-4da4-4dad-9e37-f5fa7c3b776c`)  
**Último Save & QA Verificado (`2026-11-29`):** `TeamCreate` versão `25` | `Mode: Edit` | `persistedToCloud: true` | usuário `Sanntiag03`.

| Serviço / Instância no Studio | Conteúdo Verificado | Status | Regra Aplicada |
| :--- | :--- | :--- | :--- |
| **`Workspace`** | `Terrain`, `Baseplate` (+ `Texture`), `SpawnLocation` (+ `Decal`), `Camera` + `Workspace.Map` (`HubCentral` com arcos nos portais, `Bases` `Base_1..Base_8`, `BossRushArena`, `BossRaidArena`) | `PRONTO / LOCKED` | Mapa base e arenas da Trilha A validados em Playtest (`59.2 FPS` com 176 inimigos) e salvos (v25). Não apagar/mover sem aval do Administrador. |
| **`Lighting`** | `Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`, `AnimeColorCorrection` | `PRONTO / LOCKED` | Iluminação anime calibrada e leve para 8 bases; só ajustar se o Admin pedir refino estético. |
| **`ReplicatedStorage.Shared` (Trilha A)** | `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}`, `Network/Remotes`, `Types/GameTypes` | `PRONTO / LOCKED` | Contratos e configs base validados e espelhados em `src/`. *(Trilha B mantém posse sobre `RarityConfig`, `CardCatalog`, `EconomyConfig`, `TrilhaBRemotes`.)* |
| **`ServerScriptService.Server` (Trilha A)** | `ServerMain` + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager, BossRushService, BossRaidService}` | `PRONTO / LOCKED` | Core Loop, Waves, Wave 10 Boss, Level-Up AFK, Boss Rush, Boss Raid e `QA_Bridge` testados com 0 erros no console. *(Trilha B mantém posse sobre `TrilhaBServerInit` e seus serviços.)* |
| **`ServerStorage` (Trilha A)** | `Enemies/{Melee/ShadowOniMelee, Ranged/VoidCasterRanged}`, `Bosses/WaveBosses/OverlordBoss` | `PRONTO / LOCKED` | Templates leves validados em runtime e stress test. |
| **`StarterPlayerScripts.Client` (Trilha A)** | `ClientMain` + `Controllers/{CameraController, AutoCastVFXController, RunHUDController}` | `PRONTO / LOCKED` | Câmera 3ª pessoa (`Classic` zoom `12..42`), VFX Auto-Cast e `TrilhaAHUD` testados com 0 erros. *(Trilha B mantém posse sobre `TrilhaBClientInit` e `UI/*`.)* |
| **`StarterGui`** | Vazio (`0 BaseScript`, `0 ModuleScript`) — UIs geradas em runtime por `TrilhaAHUD` e `TrilhaB` | `VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)` | Disponível para elementos estáticos adicionais se a Trilha B precisar. |

---

## 4. Arquivos de Governança e Memória (Controle de Escrita)

| Caminho | Status | Regra de Manutenção |
| :--- | :--- | :--- |
| `GEMINI.md`, `AGENTS.md` | `PRONTO / LOCKED` *(após entrega)* | Regras globais de boot e segurança. Só alterar se o Administrador solicitar mudança nas regras. |
| `memory/CURRENT_STATE.md` | `ATIVO (GOVERNANÇA)` | Atualizar obrigatoriamente após cada tarefa concluída, deploy ou inspeção do Studio. |
| `memory/BRAIN_INDEX.md` | `ATIVO (GOVERNANÇA)` | Atualizar quando novos diretórios (`docs/`, `.agents/`, `src/`) ou serviços do Studio forem adicionados. |
| `memory/ERRORS_AND_LESSONS.md` | `ATIVO (GOVERNANÇA)` | Apenas acrescentar novos registros de erros/lições; nunca apagar lições históricas sem ordem do Admin. |
| `memory/SUCCESS_PATTERNS.md` | `ATIVO (GOVERNANÇA)` | Acrescentar padrões comprovados ao longo do projeto. |
| `memory/DECISIONS_LOG.md` | `ATIVO (GOVERNANÇA)` | Registrar novas decisões apenas após aprovação explícita do Administrador. |

---

## 5. Protocolo Obrigatório para Desbloquear ou Alterar um Item `LOCKED`

Se uma tarefa futura exigir mexer em qualquer item listado nas seções 2 ou 3:
1. **Pare imediatamente** antes de modificar o alvo.
2. Informe ao Administrador do Jogo:
   - Qual arquivo ou caminho no Roblox Studio está `LOCKED`;
   - Exatamente o que precisa mudar e por qual motivo;
   - Qual o impacto (ex.: impacto em deploy Cloudflare ou em instâncias do Place).
3. Aguarde **confirmação explícita ("pode alterar X")** do Administrador.
4. Após executar e validar a alteração autorizada, registre o evento em `memory/CURRENT_STATE.md` e restaure o status `PRONTO / LOCKED` aqui.
