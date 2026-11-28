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
| `GDD.md` | `PRONTO / LOCKED` | Documento oficial completo (86 linhas) | Fonte da verdade aprovada pelo Admin. **Nunca** inserir sugestões não aprovadas (`[ERR-001]`). |
| `arquitetura_jogo.html` | `PRONTO / LOCKED` | Página visual interativa (1.376 linhas) | Fluxograma, catálogo 5×5 com `GOJO_SVG` e consolidação do GDD já aprovados e publicados. |
| `assets/*` | `PRONTO / LOCKED` | Todos os 10 arquivos `.jpg`: `base_arena.jpg`, `boss_raid.jpg`, `card_merge.jpg`, `card_packs.jpg`, `carta_goku_exemplo.jpg`, `carta_luffy.jpg`, `carta_naruto.jpg`, `carta_tanjiro.jpg`, `hub_shop.jpg`, `waves_combat.jpg` | Assets visuais oficiais vinculados à arquitetura HTML e ao deploy. |
| `_deploy/*` | `PRONTO / LOCKED` | `_deploy/index.html` e `_deploy/assets/*` | Bundle estático espelhado em produção na Cloudflare (`roblox-survival-anime.contatoplataformadelta.workers.dev`). |
| `wrangler.jsonc` | `PRONTO / LOCKED` | Configuração Cloudflare Workers Assets | Config existente (`assets.directory = "_deploy"`, `"name": "oblox-urvival-nime"`). Não alterar sem autorização do Admin (`[ERR-003]`). |
| `roblox-survival-anime.zip` | `PRONTO / LOCKED` | Pacote compactado na raiz (`8.885.469` bytes) | Backup/pacote existente preservado intacto. |

---

## 3. Itens Travados no Roblox Studio (`Sobrevivência de Anime`)

**Place Alvo:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**Última Inspeção Verificada (`2026-11-28`, `#10`):** `Mode: Edit` | `persistedToCloud: true` | usuário `Sanntiag03` *(executada pela sessão principal/coordenador via `Roblox_Studio` MCP)*.

| Serviço / Instância no Studio | Conteúdo Verificado | Status | Regra Aplicada |
| :--- | :--- | :--- | :--- |
| **`Workspace`** | `Terrain`, `Baseplate` (+ `Texture`), `SpawnLocation` (+ `Decal`), `Camera` | `LOCKED (TEMPLATE EXISTENTE)` | Template Baseplate padrão atualmente no Place. **Não apagar, mover ou substituir** sem autorização explícita do Administrador / aprovação da Fase 1. |
| **`Lighting`** | `Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField` | `LOCKED (TEMPLATE EXISTENTE)` | Configuração padrão atual preservada até aprovação explícita do Administrador na Fase 1 (`OPEN-003`). |
| **`ReplicatedStorage`** | Vazio (`0 BaseScript`, `0 ModuleScript`) | `VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)` | Pronto para receber `Shared/` conforme `docs/PROJECT_STRUCTURE.md` após autorização do Administrador. |
| **`ServerScriptService`** | Vazio (`0 BaseScript`, `0 ModuleScript`) | `VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)` | Pronto para receber `Server/` conforme `docs/PROJECT_STRUCTURE.md` após autorização do Administrador. |
| **`ServerStorage`** | Vazio (`0 BaseScript`, `0 ModuleScript`) | `VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)` | Pronto para receber templates de monstros/Bosses após autorização do Administrador. |
| **`StarterGui`** | Vazio (`0 BaseScript`, `0 ModuleScript`) | `VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)` | Pronto para receber interfaces PC + Mobile após autorização do Administrador. |
| **`StarterPlayerScripts` e `StarterCharacterScripts`** | Vazios (`0 BaseScript`, `0 ModuleScript`) | `VAZIO (DISPONÍVEL PARA CONSTRUÇÃO)` | Prontos para receber scripts de cliente (VFX, HUD, câmera após decisão `OPEN-003`). |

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
