# BRAIN_INDEX.md — Córtex Associativo (Mapa Cognitivo do Projeto)

Este arquivo é o **índice central da memória** do projeto **Roblox Survival Anime (*Sobrevivência de Anime*)**. Ele conecta cada área do projeto aos seus arquivos reais no disco, ao deploy na Cloudflare, ao Roblox Studio e aos demais módulos da memória.

---

## 1. Arquitetura Cognitiva da Memória (`memory/` e Raiz)

| Analogia Cerebral | Arquivo | Função no Sistema | Quando Ler / Atualizar |
| :--- | :--- | :--- | :--- |
| **Reflexos de Boot & Constituição** | `GEMINI.md` / `AGENTS.md` | Regras invioláveis de boot, imutabilidade, pergunta antes de supor e atualização pós-trabalho | Carregado automaticamente na raiz; nunca usar YAML frontmatter; manter `< 24 KB` |
| **Córtex Associativo** | `memory/BRAIN_INDEX.md` | Mapa mestre de localização de arquivos, serviços do Studio, deploy e agentes | Ler **1º** no boot; atualizar quando novos módulos/serviços entrarem no projeto |
| **Memória de Trabalho** | `memory/CURRENT_STATE.md` | Estado atual real do workspace, Studio, deploy Cloudflare e bloqueios abertos | Ler **2º** no boot; atualizar **sempre** ao fim de cada tarefa |
| **Núcleo Imutável** | `memory/LOCKED_MODULES.md` | Lista rígida de tudo o que está `PRONTO / LOCKED` no disco e no Roblox Studio | Ler **3º** no boot; consultar **antes de qualquer edição** |
| **Hipocampo Aversivo** | `memory/ERRORS_AND_LESSONS.md` | Erros reais já cometidos, limites de ferramentas e regras preventivas | Ler **4º** no boot; registrar imediatamente qualquer novo erro |
| **Memória Procedural** | `memory/SUCCESS_PATTERNS.md` | Fluxos, padrões técnicos e contornos que funcionaram bem | Consultar antes de executar tarefas similares; atualizar após sucessos |
| **Memória Episódica** | `memory/DECISIONS_LOG.md` | Decisões oficiais aprovadas no GDD e lacunas em aberto (`OPEN-001` a `OPEN-004`) | Consultar antes de projetar sistemas; atualizar somente com aval do Admin |

---

## 2. Mapa do Workspace Local (`d:\RobloxSurvivalAnime\`)

| Caminho | Tipo | Estado | Descrição |
| :--- | :--- | :--- | :--- |
| `d:\RobloxSurvivalAnime\GEMINI.md` | Regra Raiz | Ativo | Protocolo obrigatório do Antigravity (sem frontmatter, `< 24 KB`) |
| `d:\RobloxSurvivalAnime\AGENTS.md` | Regra Raiz | Ativo | Constituição operacional para todos os agentes e subagentes (sem frontmatter, `< 24 KB`) |
| `d:\RobloxSurvivalAnime\GDD.md` | Contrato Design | `PRONTO / LOCKED` | Game Design Document oficial (10 seções). Fonte da verdade; proibido inserir sugestões não aprovadas |
| `d:\RobloxSurvivalAnime\arquitetura_jogo.html` | Web Interativa | `PRONTO / LOCKED` | Fluxograma clicável (11 etapas), catálogo 5×5 com VFX CSS (`GOJO_SVG` inline) e resumo do GDD |
| `d:\RobloxSurvivalAnime\assets\` | Imagens `.jpg` | `PRONTO / LOCKED` | 10 ilustrações: `base_arena.jpg`, `boss_raid.jpg`, `card_merge.jpg`, `card_packs.jpg`, `carta_goku_exemplo.jpg`, `carta_luffy.jpg`, `carta_naruto.jpg`, `carta_tanjiro.jpg`, `hub_shop.jpg`, `waves_combat.jpg` |
| `d:\RobloxSurvivalAnime\_deploy\` | Build Estático | `PRONTO / LOCKED` | Espelho de publicação Cloudflare (`index.html` idêntico a `arquitetura_jogo.html` + `assets/*`) |
| `d:\RobloxSurvivalAnime\wrangler.jsonc` | Config Cloudflare | `PRONTO / LOCKED` | Config Wrangler (`assets.directory = "_deploy"`, `"name": "oblox-urvival-nime"` — ver `[ERR-003]`) |
| `d:\RobloxSurvivalAnime\roblox-survival-anime.zip` | Arquivo Compactado | `PRONTO / LOCKED` | Pacote compactado preservado na raiz (`8.885.469` bytes) |
| `d:\RobloxSurvivalAnime\.wrangler\` | Cache CLI | Interno | Cache local de conta Wrangler (`Contatoplataformadelta@gmail.com's Account`) |
| `d:\RobloxSurvivalAnime\memory\` | Memória Persistente | Ativo | Os 6 arquivos cognitivos (`BRAIN_INDEX`, `CURRENT_STATE`, `LOCKED_MODULES`, `ERRORS_AND_LESSONS`, `SUCCESS_PATTERNS`, `DECISIONS_LOG`) |
| `d:\RobloxSurvivalAnime\docs\` | Planejamento | Ativo | `ROADMAP.md` (Fases 0–6 e bloqueadores) e `PROJECT_STRUCTURE.md` (arquitetura de pastas e futura árvore `src/`) |
| `d:\RobloxSurvivalAnime\.agents\` | Especialistas | Ativo | `AGENTS_ROSTER.md` e 7 skills em `skills/*/SKILL.md` (equipe especialista do projeto) |
| `d:\RobloxSurvivalAnime\src\` | Código Luau *(Futuro)* | Ainda não criado | Futura árvore Luau espelhando os serviços do Studio após desbloqueio das decisões abertas |

---

## 3. Mapa de Deploy Web (Cloudflare)

- **URL Pública ao Vivo:** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`
- **Worker Oficial:** `roblox-survival-anime`
- **Conta Wrangler Cacheada:** `Contatoplataformadelta@gmail.com's Account` (`id`: `36d10e5b79f1eae8e5bd0d3f2cf1411b`)
- **Diretório de Assets Publicado:** `_deploy/`
- **Alerta Operacional:** Conferir `[ERR-002]` e `[ERR-003]` em `memory/ERRORS_AND_LESSONS.md` antes de rodar qualquer comando `wrangler`.

---

## 4. Mapa Cognitivo do Roblox Studio (`Sobrevivência de Anime`)

- **Nome do Place:** `Sobrevivência de Anime` (`Mode: Edit`, `persistedToCloud: true`, usuário `Sanntiag03`)
- **Identificadores Oficiais:**
  - `placeId`: `99560341100249`
  - `universeId`: `10779473165`
  - `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`
- **Schemas do MCP `Roblox_Studio`:** `C:\Users\Usuario\.gemini\antigravity\mcp\Roblox_Studio\` (40 definições JSON + `instructions.md`, incluindo `get_studio_state`, `search_game_tree`, `inspect_instance`, `script_search`, `script_read`, `multi_edit`, `execute_luau`, `start_stop_play`, `get_console_output`, `screen_capture`, `save_place`). *(Nota: apenas a sessão principal com MCP ativo expõe `call_mcp_tool`; workers isolados não têm acesso — ver `[ERR-005]`.)*
- **Inventário ao Vivo Verificado (2026-11-28, `#10`):**
  - `Workspace`: template padrão (`Terrain`, `Baseplate` + `Texture`, `SpawnLocation` + `Decal`, `Camera`).
  - `Lighting`: template padrão (`Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`).
  - `ReplicatedStorage`, `ServerScriptService`, `ServerStorage`, `StarterGui`, `StarterPlayerScripts`, `StarterCharacterScripts`: todos vazios (`0 BaseScript`, `0 ModuleScript`).
  - Detalhes e status de trava em `memory/CURRENT_STATE.md` e `memory/LOCKED_MODULES.md`.

### Arquitetura Planejada por Serviço no Studio (Alinhada ao `GDD.md`)

| Serviço Roblox | Responsabilidade no Projeto | Sistemas Principais do GDD |
| :--- | :--- | :--- |
| `Workspace` | Mundo 3D e arenas ativas | 8 Bases Amplas simultâneas, Hub Central (NPC Pacotes + Roleta Sazonal), Arenas de Boss Raid (5p), limites/culling |
| `ReplicatedStorage` | Dados compartilhados e contratos de rede | Catálogo de 50 Cartas × 5 Raridades, configs de Waves/Packs/Pity/Passe, `RemoteEvents` / `RemoteFunctions` |
| `ServerScriptService` | Lógica autoritativa server-side | Alocação das 8 bases, `WaveManager` (cap min/max, Boss 10/10), `AutoCastCombat` (5 slots), `Pack/Fusion/Pity`, `Economy/Trading/Pass`, `BossRush/Raid`, `DataStore` |
| `ServerStorage` | Templates protegidos no servidor | Modelos de monstros melee/ranged, Bosses, templates de arena e tabelas privadas de drop |
| `StarterGui` | Interface PC + Mobile | HUD de run, Lojinha Dinâmica rápida entre waves, Pacotes/Index/Fusão 3→1, Roleta, Passe (Grátis+Pago), Missões, Leaderboard, Raid Party |
| `StarterPlayer` | Experiência e VFX no cliente | `StarterPlayerScripts`: câmera *(pendente `OPEN-003`)*, renderização de VFX das habilidades, feedback de ouro/dano, controles PC/Mobile |
| `Lighting` | Atmosfera visual | Iluminação estilizada anime sem pesar FPS nas 8 arenas |

---

## 5. Roteamento Rápido ("Preciso de X → Onde Ir")

- **"O que já está aprovado no jogo?"** → `GDD.md` + `memory/DECISIONS_LOG.md`
- **"O que já existe hoje no disco e no Studio?"** → `memory/CURRENT_STATE.md`
- **"Posso alterar o arquivo X ou objeto Y do Studio?"** → `memory/LOCKED_MODULES.md`
- **"Que erros devo evitar a todo custo?"** → `memory/ERRORS_AND_LESSONS.md`
- **"O que falta o Administrador decidir antes de programar?"** → `memory/DECISIONS_LOG.md` (Seção 2: `OPEN-001` a `OPEN-004`)
- **"Qual a próxima fase e ordem de implementação?"** → `docs/ROADMAP.md` e `docs/PROJECT_STRUCTURE.md`
- **"Qual agente especialista acionar para cada área?"** → `.agents/AGENTS_ROSTER.md` e `.agents/skills/*/SKILL.md`
