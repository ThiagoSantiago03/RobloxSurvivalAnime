# GEMINI.md — Protocolo Cerebral e Regras Globais do Projeto

**Projeto:** Roblox Survival Anime (*Sobrevivência de Anime*)  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**Arquitetura Visual Online (Cloudflare):** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`  
**Idioma Oficial:** Português (pt-BR)

Este workspace opera com um **sistema de memória persistente inspirado no cérebro humano** localizado em `memory/`. Todo agente, sessão do Antigravity ou subagente que atuar neste diretório **DEVE** obedecer estritamente aos protocolos abaixo.

## 1. Protocolo de Inicialização Obrigatório (Boot Sequence)

**ANTES de planejar, editar arquivos, executar scripts no Roblox Studio ou responder tecnicamente**, leia **SEMPRE** e nesta ordem exata os 4 arquivos nucleares da memória:

1. `memory/BRAIN_INDEX.md` — Córtex associativo: mapa completo dos arquivos, Studio, deploy e documentação.
2. `memory/CURRENT_STATE.md` — Memória de trabalho: estado real atual do disco, Roblox Studio, Cloudflare e pendências.
3. `memory/LOCKED_MODULES.md` — Núcleo de proteção: lista absoluta de arquivos e itens do Studio marcados como `PRONTO` / `LOCKED`.
4. `memory/ERRORS_AND_LESSONS.md` — Hipocampo preventivo: erros reais já cometidos neste projeto e armadilhas proibidas.

Em seguida, sempre que a tarefa envolver decisões de game design, balanceamento, arquitetura Luau ou fluxo operacional, consulte também:
- `memory/DECISIONS_LOG.md` — Decisões já aprovadas pelo Administrador no `GDD.md` e lacunas em aberto.
- `memory/SUCCESS_PATTERNS.md` — Padrões e fluxos comprovadamente eficazes neste projeto.
- `docs/ROADMAP.md`, `docs/PROJECT_STRUCTURE.md` e `.agents/AGENTS_ROSTER.md` (quando existentes e aplicáveis à área da tarefa).

**Proibido agir "no escuro":** jamais responda ou modifique o projeto confiando apenas em suposições sem passar pelo boot de memória.

## 2. Regra Estrita de Imutabilidade (`PRONTO` / `LOCKED`)

Qualquer módulo, arquivo, asset, configuração ou objeto marcado como `PRONTO` ou `LOCKED` em `memory/LOCKED_MODULES.md` — **seja no disco local (`d:\RobloxSurvivalAnime\`) ou dentro do Roblox Studio** — é **ESTRITAMENTE IMUTÁVEL**.

- **NUNCA** edite, sobrescreva, mova, renomeie, refatore ou exclua um item `PRONTO` / `LOCKED` sem **autorização explícita prévia do Administrador do Jogo (o usuário)** nesta conversa.
- Mesmo que pareça "melhorar", "padronizar" ou "corrigir" um item travado (por exemplo: `GDD.md`, `arquitetura_jogo.html`, `assets/*`, `_deploy/*`, `wrangler.jsonc`, `roblox-survival-anime.zip` ou scripts/objetos já existentes no Roblox Studio), **É TERMINANTEMENTE PROIBIDO ALTERÁ-LO** sem ordem expressa do Administrador.
- **NUNCA insira sugestões não aprovadas dentro de `GDD.md`.** O GDD registra exclusivamente decisões validadas pelo Administrador.
- Se uma tarefa exigir alteração de algo travado, **PARE**, explique exatamente qual item `LOCKED` precisa ser destravado e o porquê, e aguarde confirmação explícita do Administrador.

## 3. Regra de Ouro: Perguntar Antes de Chutar (`Ask Before Guessing`)

Sempre que existir **qualquer dúvida, ambiguidade, lacuna de especificação no GDD ou múltiplas alternativas válidas**:

- **PARE e PERGUNTE ao Administrador do Jogo (usuário)** antes de implementar ou assumir qualquer valor.
- Nunca invente ou assuma silenciosamente regras pendentes (como moeda da lojinha entre waves, drop rates exatos dos pacotes, tipo de câmera em 3ª pessoa vs. top-down, ou premiações exatas de Leaderboard e Boss Raid).
- Quando apresentar dúvidas ao Administrador, mostre opções curtas e objetivas indicando o impacto de cada escolha.

## 4. Protocolo Obrigatório Pós-Trabalho (Consolidação de Memória)

Nenhum trabalho é considerado concluído sem atualizar a memória persistente do projeto ao final da execução:

1. **`memory/CURRENT_STATE.md`:** Atualizar com tudo o que foi criado, alterado, testado ou verificado no disco, no Roblox Studio ou em deploy.
2. **`memory/LOCKED_MODULES.md`:** Somente quando um módulo novo for concluído **e aprovado pelo Administrador**, registrá-lo com status `PRONTO / LOCKED` (e manter o histórico de travas atualizado).
3. **`memory/ERRORS_AND_LESSONS.md`:** Registrar imediatamente qualquer erro encontrado, bug, limite de cota, falha de ferramenta/MCP ou correção pedida pelo Administrador.
4. **`memory/SUCCESS_PATTERNS.md`:** Registrar abordagens, comandos ou arquiteturas que funcionaram com alta eficiência.
5. **`memory/DECISIONS_LOG.md`:** Registrar toda nova decisão de design, economia ou arquitetura aprovada pelo Administrador.

## 5. Disciplina Operacional (Roblox Studio, MCP e CLI)

- **Inspeção antes de ação no Studio:** antes de criar ou editar instâncias via MCP `Roblox_Studio`, inspecione o estado atual (`get_studio_state`, `search_game_tree`, `inspect_instance`) e confirme que o alvo não está em `memory/LOCKED_MODULES.md`.
- **Consciência de ambiente MCP:** o servidor `StudioMCP` (`Roblox_Studio`) pode exigir reload do MCP para expor ferramentas nativamente e pode não estar exposto em contextos isolados de subagentes/workers. Se as ferramentas do Studio não estiverem disponíveis, **nunca invente estado do Place** — reporte o bloqueio claramente e solicite inspeção na sessão com acesso ou recarga do MCP.
- **Ferramentas CLI diretas:** para deploys web estáticos na Cloudflare, prefira sempre o Wrangler CLI direto em vez de automação lenta em interface de navegador, conferindo antes o nome do worker e o diretório no `wrangler.jsonc`.
- **Fidelidade estrita aos fatos:** nunca afirme ter lido, testado ou alterado algo no disco ou no Roblox Studio sem ter observado diretamente na saída das ferramentas da sessão.
