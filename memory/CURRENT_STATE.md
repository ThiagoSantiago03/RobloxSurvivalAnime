# CURRENT_STATE.md — Memória de Trabalho (Estado Atual do Projeto)

**Última atualização:** `2026-11-28`  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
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
- `src/` (código Luau do jogo) — **Ainda não iniciado.** Aguarda conclusão do planejamento, inventário do Studio e respostas do Administrador para os bloqueadores em aberto.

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
- **Studio ID:** `974c9ddc-5a0a-48e8-9374-a50d1716169e`
- **Sessão Inspecionada (`2026-11-28`, `#10`):** `Mode: Edit` | `persistedToCloud: true` | usuário `Sanntiag03` *(inspecionado pela sessão principal/coordenador via `Roblox_Studio` MCP; nota: workers isolados do swarm não possuem `call_mcp_tool` — ver `[ERR-005]`)*.
- **Inventário Verificado dos Serviços:**
  - **`Workspace`:** apenas template padrão (`Terrain`, `Baseplate` + `Texture`, `SpawnLocation` + `Decal`, `Camera`).
  - **`Lighting`:** template padrão (`Sky`, `SunRays`, `Atmosphere`, `Bloom`, `DepthOfField`).
  - **`ReplicatedStorage`:** vazio (`0 BaseScript`, `0 ModuleScript`).
  - **`ServerScriptService`:** vazio (`0 BaseScript`, `0 ModuleScript`).
  - **`ServerStorage`:** vazio (`0 BaseScript`, `0 ModuleScript`).
  - **`StarterGui`:** vazio (`0 BaseScript`, `0 ModuleScript`).
  - **`StarterPlayerScripts` e `StarterCharacterScripts`:** vazios (`0 BaseScript`, `0 ModuleScript`).
- **Resumo do Estado no Studio:** Place limpo em template Baseplate padrão, pronto para construção do zero seguindo o `ROADMAP.md` após o aval do Administrador (respeitando as instâncias existentes listadas em `memory/LOCKED_MODULES.md`).

---

## 4. Próximos Passos e Bloqueadores Abertos

### Bloqueadores de Decisão (ver `memory/DECISIONS_LOG.md`)
1. **Resolvidos (`2026-11-28`):** `DEC-016` (XP por abate → Level-Up Draft entre waves com 3 opções, fila sequencial para múltiplos níveis e timer AFK aleatório), `DEC-017` (Câmera em 3ª pessoa padrão do Roblox) e `DEC-018` (~15 raridades por carta). *Pendente autorização do Admin para destravar e sincronizar `GDD.md` e `arquitetura_jogo.html`.*
2. **`OPEN-002` (Parcial):** Nomes exatos das ~15 raridades, drop rates (%) e número exato do Pity.
3. **`OPEN-003` (Parcial):** Público-alvo, direção de arte e áudio (`GDD.md §1, §9`) — câmera já definida (`DEC-017`).
4. **`OPEN-004` (Pendente):** Premiação exata do Leaderboard (Top 3/5) e da Boss Raid cooperativa (5 jogadores).

### Próximos Passos Operacionais Imediatos
1. Confirmar com o Administrador se podemos **destravar e atualizar `GDD.md` / `arquitetura_jogo.html`** com `DEC-016`, `DEC-017` e `DEC-018`.
2. Confirmar início da **Fase 0 / Fase 1** no Place `Sobrevivência de Anime` (`src/` + pastas no Studio + 8 Bases Amplas e Hub Central).
