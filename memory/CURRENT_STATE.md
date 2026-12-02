# CURRENT_STATE.md — Memória de Trabalho (Estado Atual do Projeto)

**Última atualização:** `2026-11-28`  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**URL ao Vivo (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
**Repositório GitHub:** `https://github.com/ThiagoSantiago03/RobloxSurvivalAnime`

---

## 1. Estado Atual do Workspace Local (`d:\RobloxSurvivalAnime\`)

### Artefatos Validados e Existentes na Raiz / Subpastas
- `GDD.md` — Especificação oficial atualizada com `DEC-016`..`DEC-019` (`PRONTO / LOCKED`).
- `arquitetura_jogo.html` — Página interativa atualizada com `DEC-016`..`DEC-019` e republicada em `https://roblox-survival-anime.contatoplataformadelta.workers.dev` (`PRONTO / LOCKED`).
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
- `src/` (código Luau espelhado da Trilha A — `PRONTO / LOCKED` após QA e aprovação do Admin):
  - `src/ReplicatedStorage/Shared/`: `Config/{GameConstants, WaveConfig, StarterLoadoutProvider}.luau`, `Network/Remotes.luau`, `Types/GameTypes.luau`.
  - `src/ServerScriptService/Server/`: `ServerMain.server.luau` + `Services/{BaseAllocationService, RunLevelService, EnemyAIService, BossService, AutoCastService, WaveManager, BossRushService, BossRaidService}.luau`.
  - `src/StarterPlayer/StarterPlayerScripts/Client/`: `ClientMain.client.luau` + `Controllers/{CameraController, AutoCastVFXController, RunHUDController}.luau`.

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
- **Sessão Inspecionada & Testada em Playtest (`2026-11-28`):** `Mode: Edit` (retornado após Playtest) | `persistedToCloud: true` | usuário `Sanntiag03` *(Team Create ativo com contribuições paralelas de Trilha A e Trilha B).*
- **Inventário Verificado dos Serviços após Fases 0–2 (Trilha A) + Trilha B:**
  - **`Workspace`:** Template preservado + **`Workspace.Map` (`PRONTO / LOCKED`):** `HubCentral` (`MercadinhoCentral`, `RoletaSazonal`, `LeaderboardMonument`, `PortalBossRush` + arco, `PortalBossRaid` + arco, 8 pontes), `Bases` (`Base_1..Base_8` amplas `120×120`), `BossRushArena` e `BossRaidArena`.
  - **`Lighting`:** Estilo Anime aplicado (`Brightness=2.1`, `ClockTime=14.5`, `AnimeColorCorrection`, `Bloom` calibrado — `PRONTO / LOCKED`).
  - **`ReplicatedStorage.Shared`:** Trilha A (`GameConstants`, `WaveConfig`, `StarterLoadoutProvider`, `Remotes`, `GameTypes`) + Trilha B (`RarityConfig`, `CardCatalog`, `EconomyConfig`, `TrilhaBRemotes`).
  - **`ServerScriptService.Server`:** `ServerMain` + `TrilhaBServerInit` e Services (`BaseAllocationService`, `RunLevelService`, `EnemyAIService`, `BossService`, `AutoCastService`, `WaveManager`, `DataService`, `EconomyService`, `IndexService`, `LoadoutService`, `FusionService`, `PackGachaService`).
  - **`ServerStorage`:** Templates leves criados em `Enemies/Melee/ShadowOniMelee`, `Enemies/Ranged/VoidCasterRanged` e `Bosses/WaveBosses/OverlordBoss`.
  - **`StarterPlayer.StarterPlayerScripts.Client`:** `ClientMain` (`AutoCastVFXController`, `RunHUDController` → `TrilhaAHUD`) + `TrilhaBClientInit` (`UI/*` → `TrilhaBCardsDock`, `LevelUpDraftController`, `CardMenuController`, `PacksGachaController`).
  - **Resultado do Playtest em Runtime (`start_stop_play`):**
    - **Wave 1 (Base 1):** `BASE_ATTR=1`, `HAS_A=true`, `HAS_B=true`, `ENEMIES_IN_BASE1=5`, `TOTAL_GOLD=5`, `TOP_HUD=Base 1 • Wave 1 | 18s | Inimigos: 5/8`.
    - **Wave 10 (Boss Wave):** `OverlordBoss` spawnado com `1815/1815` HP (`W10_ENEMIES=10`, abaixo do teto `22`).
    - **Fila Multi-Nível + Timer AFK (`DEC-016`):** `BEFORE(LVL=3 P=2) -> P1_OPEN(P=1) -> P2_OPEN(P=0) -> AFTER(LVL=3 P=0 ... HP+30)` confirmando abertura sequencial e auto-seleção AFK após `12s`.
    - **Endgame (`BossRush` & `BossRaid`):** `RUSH_Z=-675.0 RUSH_HP=868/900 RUSH_CLEAN=0 BACK_X=216.0 | RAID_Z=605.0 RAID_HP=3468/3500 RAID_CLEAN=0`.
    - **Stress Test de 8 Bases (`Milestone 6.3`):** `176` inimigos simultâneos (`22` em cada uma das 8 bases) com AI `MoveTo` ativa rodaram a **`59.2 FPS` médios** (`16.88 ms/frame`, pico `72.20 ms`) e limpeza `100%` (`CLEAN_SVC=0`, `CLEAN_WS=0`).
    - **Câmera 3ª Pessoa (`CameraController`):** `CAM_MODE=Enum.CameraMode.Classic MIN=12.0 MAX=42.0`, **0 erros vermelhos** no `get_console_output`.
    - **Place Salvo:** `save_place` executado com sucesso na nuvem do Studio (`Sobrevivência de Anime`).

---

## 4. Próximos Passos e Bloqueadores Abertos

### Bloqueadores de Decisão (ver `memory/DECISIONS_LOG.md`)
1. **Resolvidos (`2026-11-28/29`):** `DEC-016` (XP/Level-Up Draft AFK), `DEC-017` (Câmera 3ª pessoa), `DEC-018` (~15 raridades) e `DEC-019` (prêmios de Leaderboard e Boss Raid adiados para quando o jogo estiver praticamente completo). Todos sincronizados em `GDD.md`, `arquitetura_jogo.html` e Cloudflare.
2. **`OPEN-002` (Parcial — Trilha B):** Nomes exatos das ~15 raridades, drop rates (%) e número exato do Pity.
3. **`OPEN-003` (Parcial):** Público-alvo e trilha/áudio final (`GDD.md §1, §9`).

### Próximos Passos Operacionais Imediatos
1. **Trilha A concluída para o estado atual do projeto (`[LOCKED]`)**, aguardando avanço da **Trilha B** (catálogo 50×15, Passe, Roleta, Trading UI, áudio/arte final) para integração final, calibração de `OPEN-004` (prêmios na reta final) e publicação (`Milestone 6.4`).

## Revisão de integração Codex — 2026-12-02

- Revisão da cópia local: 18 scripts Luau da Trilha A. O código confirma a ponte StarterLoadoutProvider.RegisterExternalProvider e os atributos BaseIndex, TotalGold e BestWave. A Trilha B consta no histórico de inspeção do Studio; seus scripts não estão presentes no espelho local desta sessão.
- Inventário e playtests do Studio acima são históricos. O processo RobloxStudioBeta está ativo, mas não houve conexão MCP nesta sessão nem verificação da versão ao vivo. Ver registro de acesso do Codex em ERRORS_AND_LESSONS.md.
- A cópia disponível não contém .git. A consulta ao remoto falhou nesta sessão, portanto não foi possível vincular o conteúdo local a uma revisão atual do GitHub. Nenhum script ou objeto do Place foi alterado.

- Reteste após liberação pelo Administrador: seção Roblox_Studio presente na configuração do Codex e processos StudioMCP ativos. A sessão ainda não expôs as ferramentas. O Place não foi inspecionado.

- Reteste após reinício do Codex: configuração Roblox_Studio presente, ferramentas ausentes e launcher configurado retorna Acesso negado no terminal desta sessão. A leitura ao vivo continua pendente.

- Teste manual do Administrador: launcher MCP inicia sem erro visível no PowerShell elevado e fica aguardando entrada. A sessão Codex continua sem ferramentas Roblox_Studio e sem leitura ao vivo do Place.

- O Administrador confirmou que o launcher também inicia no PowerShell normal. A sessão Work continua sem ferramentas do Studio. Não foi localizado erro de handshake nos logs consultados.

- Confirmacao ao vivo em 2026-12-02 via MCP Roblox_Studio: uma instancia aberta, Sobrevivência de Anime, Place ID 99560341100249, Universe ID 10779473165, Studio ID da sessao f8a1a67c-eff3-4a26-ab34-061de97139cf. O MCP indicou persistencia na nuvem e get_studio_state confirmou modo Edit. A consulta foi somente de leitura.

## Revisão GitHub e Studio ao vivo — 2026-12-02

- Place 99560341100249 em modo Edit, Studio ID f8a1a67c-eff3-4a26-ab34-061de97139cf. Inspeção somente de leitura, sem playtest, salvamento ou publicação.
- GitHub HEAD consultado em 768d8a9816c9d3f8af5c94531595ac1d0c7b6566. A cópia local contém 18 dos 56 scripts versionados e as assinaturas normalizadas desses 18 coincidem com o remoto.
- Os 56 scripts versionados foram localizados no Studio. Comparação por tamanho e checksum do código normalizado: 40 coincidem e 16 divergem, incluindo serviços de combate/endgame, configurações de cartas, UI e VFX de Luffy/Tanjiro. A origem das diferenças não foi determinada.
- Validados por inspeção estática: 8 bases, Hub, arenas de endgame, 50 definições de cartas, inicializadores das duas trilhas e ponte de loadout. A documentação remota de 2026-12-01 registra etapas 1–7 da Trilha B integradas, com IDs comerciais e revisão pré-lançamento pendentes. Considerar o registro remoto mais recente para o status de design.

## Roadmap e revisão de pré-lançamento — 2026-12-02

- Reconferido o inventário de 56 scripts no Studio em Edit, com as mesmas assinaturas da inspeção anterior. As 16 diferenças com o GitHub continuam abertas para decisão dos donos.
- Atualizados ROADMAP.md e PROJECT_STRUCTURE.md em docs/. PRELAUNCH_REVIEW.md documenta a conciliação, os cenários de QA e propostas para a primeira run, economia, endgame e VFX.
- Studio e módulos travados preservados. Documentação publicada para revisão no PR #1 (commit 963fab0).

## Playtest visual e mecânico — 2026-12-02

- Play Solo desktop no Place 99560341100249. Primeira run sem movimento intencional chegou à Wave 3, com 235 Ouro e BestWave=3, mas o HUD exibiu W0 até a próxima run. O perfil de Studio tinha Frieza inicial e Luffy/Tanjiro injetados para QA, portanto o resultado não mede a curva com uma carta.
- Mercado recusou a abertura 3x com 235 Ouro e concluiu a abertura 1x por 100, elevando o pity para 1/25 e 1/100. Madara Incomum equipou no slot 4 pelo fluxo normal. Segunda run confirmou movimento, auto-cast e draft com fila. Wave 1 foi concluída pelo timer com três inimigos no último segundo.
- Inspeção visual mostrou placas de bases sobrepostas, cenário com baseplate exposta e VFX ocupando área ampla da tela durante combate. Boss Rush permitiu entrar e voltar à base. PlayerSpawn está a 60 studs de BossSpawn e orientado na direção oposta (produto escalar -1), o que explica a entrada com o chefe fora de vista.
- Studio devolvido a Edit. Nenhum script, instância persistente ou arquivo no GitHub foi alterado nesta etapa. Mobile, Raid em grupo e persistência real ficaram fora do playtest.

## Planejamento da run desktop — 2026-12-02

- Atualizado docs/ROADMAP.md com o marco da Wave 1 à 10, critérios de aceite e divisão de responsabilidades. Inspeção em Edit confirmou o caminho do timer no WaveManager. A condição de conclusão com chefe vivo ao fim do tempo segue pendente de definição.
- Sem nova rodada de playtest e sem mudanças no Studio. Itens travados seguem sob autorização específica.

## Onda de chefe e HUD da run desktop — 2026-12-02

- Thiago autorizou editar WaveManager e RunHUDController da Trilha A no código e no Studio. Implementado no modo Edit e espelhado nos dois arquivos locais. O chefe deve morrer para a onda avançar e não há timer nessas ondas. O HUD mostra vida do jogador e do chefe e atualiza o recorde no encerramento.
- Baseline antes da mudança: Asta Comum como única carta equipada, extras de QA retiradas pela UI. Wave 1 gerou uma escolha e 25 Ouro. O timeout AFK liberou a Wave 2.
- Regressão via QA_Bridge: chefe da Wave 10 permaneceu vivo após o override de 2 s. Morte simulada do chefe disparou o draft. Após a fila, a Wave 11 exibiu timer normal. Wave 20 manteve chefe vivo além do override de 1 s. Morte simulada do jogador encerrou a run, limpou inimigos e mostrou W20 no HUD.
- Studio devolvido a Edit. Versão publicada do Place e curva completa com uma carta ainda não verificadas.
- A mudança dos dois scripts foi documentada no PR #2 do GitHub (a132417). PR aberto para revisão. O Place publicado não foi atualizado.


Team Create v53 · desktop · 02/12/2026. Thiago (A) aplicou a limpeza das oito arenas, identificação por retrato e nome, início pela HUD com validação no servidor e spawn aleatório no perímetro. No Play Solo, o botão apareceu na base própria e ficou oculto na base alheia, onde o servidor recusou iniciar. Léo (B) fica com o acesso a pacotes exclusivo no hub e a redução do dock durante o combate. Próximo teste conjunto: dois jogadores, saída e reocupação, draft e retorno após a onda de chefe.

## Ajuste do holograma de dono — 2026-12-02

Thiago ajustou o `OwnerHologram` na `Base_1`. O mesmo deslocamento foi aplicado e conferido nas oito arenas do Place `99560341100249`. Todas usam `StudsOffsetWorldSpace = (0, 50, 0)` em relação ao `ArenaFloor`. Alteração salva no Team Create v55. O script de migração reproduz o valor também em hologramas existentes.

## Protótipo Base 1 · Team Create v56

Aplicados piso de pedra clara, selo central, portal de madeira com lanternas, ruínas e vegetação. A decoração está em `MountainShrinePrototype` e suas 295 peças não participam de colisões, toque ou consultas físicas. Foram ocultados os acabamentos neon e a aparência das paredes de limite; a geometria funcional foi preservada. A moldura do dono usa tons quentes e mantém o deslocamento de 50 studs.

Play Solo desktop confirmou a identificação da base ocupada, o botão de início, o spawn de inimigos e o combate em curso na Wave 1. O hub neon ainda aparece ao fundo pela entrada. Chegada a pé, combate completo no perímetro e desempenho com dois jogadores seguem pendentes. Hub, outras bases e chefes ficam para etapas próprias.

## Expansão para oito arenas · Team Create v57

O cenário da Base 1 foi replicado nas bases 2 a 8 antes da revisão do Hub, conforme solicitado por Thiago. A inspeção em Edit confirmou o portal voltado para a ponte correspondente, 295 peças decorativas por arena sem colisão, toque ou consulta física, acabamento neon oculto e identificação a 50 studs em todas as bases. A Base 5 foi conferida em captura do Studio. O playtest simultâneo e a medição de desempenho seguem pendentes. O Hub e os chefes ficaram fora desta entrega.

## Vila do Hub Central · Team Create v58

A Trilha A montou um pavilhão de santuário na praça e a fachada Selos e Relíquias em torno de `HubPlaza.MercadinhoCentral`. A praça recebeu piso de pedra e perdeu o anel neon. As oito pontes ganharam madeira e lanternas nos acessos. Um caminho de pedra aponta para a Base 1. A montagem fica agrupada em `MountainVillage`.

A captura em Edit confirmou a fachada e os acessos. Uma checagem de piso por raycast nos oito eixos não detectou lacunas nos pontos amostrados. `MercadinhoCentral.ProximityPrompt` permanece habilitado no ponto existente (−34, 1,4, −26). O Léo (Trilha B) fica com o teste de compras e a regra de acesso exclusivo pelo hub. O balcão neon, a roleta e os portais de chefe ainda aparecem na composição. O Play Solo a pé e o teste simultâneo de desempenho seguem pendentes.
