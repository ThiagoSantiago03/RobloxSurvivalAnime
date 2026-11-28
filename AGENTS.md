# AGENTS.md — Constituição Operacional Multi-Agente

**Workspace:** `d:\RobloxSurvivalAnime`  
**Projeto:** Roblox Survival Anime (*Sobrevivência de Anime*)  
**Place Roblox Studio:** `Sobrevivência de Anime` (`placeId`: `99560341100249` | `universeId`: `10779473165` | `studio_id`: `974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
**Deploy Web Oficial:** `https://roblox-survival-anime.contatoplataformadelta.workers.dev`

Este arquivo define as regras inegociáveis para **todos os agentes, subagentes, skills e sessões automatizadas** que operarem neste repositório.

## 1. Sequência Obrigatória de Boot (Antes de Qualquer Ação)

Todo agente deve iniciar sua execução lendo obrigatoriamente estes 4 arquivos na ordem:

1. `memory/BRAIN_INDEX.md` — Mapa cognitivo geral (arquivos, serviços Luau, Studio, web e equipe).
2. `memory/CURRENT_STATE.md` — Estado atual real do workspace, Roblox Studio e bloqueios ativos.
3. `memory/LOCKED_MODULES.md` — Inventário estrito do que está `PRONTO / LOCKED` e proibido de editar.
4. `memory/ERRORS_AND_LESSONS.md` — Histórico de erros reais do projeto que não podem se repetir.

Leituras complementares obrigatórias conforme a tarefa:
- `memory/DECISIONS_LOG.md` e `GDD.md` — Para alinhamento integral de mecânicas e decisões fechadas.
- `memory/SUCCESS_PATTERNS.md` — Para reutilizar fluxos validados.
- `docs/ROADMAP.md` e `docs/PROJECT_STRUCTURE.md` — Para ordem de fases e hierarquia de código/Studio.
- `.agents/AGENTS_ROSTER.md` e `.agents/skills/*/SKILL.md` — Para respeitar fronteiras de especialidade entre agentes.

## 2. Regra Estrita de Imutabilidade (`PRONTO` / `LOCKED`)

- Tudo o que estiver marcado como `PRONTO` ou `LOCKED` em `memory/LOCKED_MODULES.md` — **no sistema de arquivos ou dentro do Roblox Studio** — **NÃO PODE SER MODIFICADO, MOVIDO, SOBRESCRITO OU APAGADO** sem **permissão explícita do Administrador do Jogo (usuário)**.
- Arquivos de referência já consolidados (`GDD.md`, `arquitetura_jogo.html`, `assets/*`, `_deploy/*`, `wrangler.jsonc`, `roblox-survival-anime.zip`) e instâncias já existentes no Place do Roblox Studio são protegidos por padrão.
- **Jamais grave sugestões não aprovadas no `GDD.md`.**
- Ao receber instrução que colida com um item `LOCKED`, interrompa a modificação daquele item e peça autorização explícita ao Administrador.

## 3. Regra de Dúvidas e Bloqueadores (Perguntar Antes de Chutar)

- **Zero suposições silenciosas:** se houver ambiguidade técnica, conflito entre documentos ou decisão de game design marcada como em aberto no `GDD.md` / `memory/DECISIONS_LOG.md`, **PARE e PERGUNTE ao Administrador do Jogo** antes de codar ou configurar no Studio.
- Nunca invente probabilidades, custos de economia, recompensas de Ranking/Raid ou estilo de câmera sem aprovação prévia.

## 4. Atualização Obrigatória da Memória Após o Trabalho

Antes de finalizar sua entrega ou reportar conclusão, todo agente **DEVE** atualizar (ou repassar explicitamente ao guardião de memória, quando não tiver posse de escrita sobre `memory/`):

1. `memory/CURRENT_STATE.md` — Novo estado dos artefatos, scripts, testes e Studio.
2. `memory/LOCKED_MODULES.md` — Inclusão de novos itens `PRONTO / LOCKED` apenas após validação/aprovação do Administrador.
3. `memory/ERRORS_AND_LESSONS.md` — Qualquer erro, falha de MCP/CLI, limite de cota ou correção recebida.
4. `memory/SUCCESS_PATTERNS.md` — Práticas e soluções que provaram eficácia.
5. `memory/DECISIONS_LOG.md` — Novas decisões tomadas pelo Administrador durante a tarefa.

## 5. Regras de Execução no Roblox Studio & Ferramentas

- **Escopo enxuto e fiel ao GDD:** 8 bases amplas simultâneas, foco em cartas 2D + VFX de habilidades (sem avatares 3D para 50 personagens), combate auto-cast com até 5 slots sem sinergia obrigatória por franquia, sem Rebirth, progressão infinita com teto min/max de monstros por wave e Boss a cada 10 ondas.
- **Verificação prévia no Studio:** quando operando com ferramentas do `Roblox_Studio` MCP, sempre executar leitura/inspeção (`get_studio_state`, `search_game_tree`, `inspect_instance`) antes de qualquer escrita, garantindo que objetos existentes não sejam corrompidos.
- **Bloqueio de MCP em contexto isolado:** se `call_mcp_tool` / `Roblox_Studio` não estiver disponível no contexto do agente ou exigir reload do `StudioMCP`, declare o bloqueio exatamente como observado sem simular resultados do Studio.
- **Coordenação entre agentes:** respeite a divisão de posse de arquivos definida pelo coordenador ou em `.agents/AGENTS_ROSTER.md` para evitar edições concorrentes no mesmo arquivo.
