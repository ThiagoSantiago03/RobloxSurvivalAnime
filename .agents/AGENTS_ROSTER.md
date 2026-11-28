# Roster Oficial de Agentes — Roblox Survival Anime (Sobrevivência de Anime)

> **Projeto:** Sobrevivência de Anime (`placeId: 99560341100249`, `universeId: 10779473165`, `studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e`)  
> **Skills auto-descobertas em:** `.agents/skills/<nome>/SKILL.md`  
> **Fonte de verdade de design:** [GDD.md](../GDD.md)

---

## 1. Regras Obrigatórias para Todos os Agentes

Todo agente ativado por Skill, `invoke_subagent` ou `swarm` neste projeto **DEVE** cumprir estas 5 diretrizes sem exceção:

1. **Boot de Memória antes de agir:** ler `memory/CURRENT_STATE.md`, `memory/LOCKED_MODULES.md` e `memory/ERRORS_AND_LESSONS.md` (além de `memory/BRAIN_INDEX.md`, `memory/DECISIONS_LOG.md` e `docs/ROADMAP.md` quando pertinente).
2. **Imutabilidade de Módulos `LOCKED`:** NUNCA alterar, mover ou sobrescrever qualquer arquivo no disco ou instância/script no Roblox Studio marcado como `LOCKED` ou `PRONTO` em `memory/LOCKED_MODULES.md` sem autorização explícita do Administrador do Jogo (o usuário). Em particular, `GDD.md`, `arquitetura_jogo.html`, `assets/*`, `_deploy/*` e `wrangler.jsonc` são protegidos.
3. **Perguntar ao Administrador na dúvida:** se houver lacuna no GDD ou ambiguidade técnica/de balanceamento (ex.: moeda da lojinha entre waves, taxas exatas de drop/Pity, câmera 3ª pessoa vs top-down, recompensas exatas de Leaderboard/Raid), **PARAR e perguntar ao Administrador** antes de implementar.
4. **Registro obrigatório pós-tarefa:** registrar erros, bloqueios e lições em `memory/ERRORS_AND_LESSONS.md`, padrões aprovados em `memory/SUCCESS_PATTERNS.md` e progresso em `memory/CURRENT_STATE.md`. Só marcar algo como `LOCKED` após QA aprovado e autorização do Administrador.
5. **Cuidado com o MCP `Roblox_Studio`:**
   - Sempre checar `list_roblox_studios` e `get_studio_state` antes de editar.
   - Ler antes de editar (`search_game_tree`, `inspect_instance`, `script_read`, `script_search`).
   - Usar `multi_edit` (`datamodel_type: "Edit"`) para scripts e chunking com `task.wait()` (~1000 itens por lote) no `execute_luau` para não congelar o Studio nem derrubar o MCP.
   - **Nota de Ambiente (`swarm` / `subagent`):** ferramentas do servidor MCP `Roblox_Studio` ficam expostas apenas na sessão principal/Coordenador (workers isolados do swarm recebem bloqueio `server Roblox_Studio is not allowed in this context`). Quando trabalhar via worker isolado, edite os scripts `.luau`/planos localmente e solicite ao Coordenador ou à Sessão Principal a aplicação/teste via MCP no Studio.

---

## 2. Mapa Rápido do Roster

| Agente (Skill) | Caminho da Skill | Área / Serviços Roblox | Não Pode Tocar | Quando Acionar |
| :--- | :--- | :--- | :--- | :--- |
| `agente-memoria-arquiteto` | [SKILL.md](./skills/agente-memoria-arquiteto/SKILL.md) | `GEMINI.md`, `AGENTS.md`, `memory/*`, `docs/*` | `GDD.md` (sem aval Admin), `assets/*`, código de gameplay sem pedido | Sincronizar memória, atualizar roadmap, gerenciar locks e validar decisões com Admin |
| `agente-mapa-arenas-3d` | [SKILL.md](./skills/agente-mapa-arenas-3d/SKILL.md) | `Workspace` (8 Bases Amplas, Hub Central, Arena Raid), `Lighting` | Scripts de economia/gacha, arquivos `LOCKED` | Construir/otimizar arenas, iluminação, spawns e bounds no Studio |
| `agente-combate-waves` | [SKILL.md](./skills/agente-combate-waves/SKILL.md) | `ServerScriptService/Server` (Waves, IA, Bosses), `ReplicatedStorage/Shared` (Combate), `StarterPlayerScripts` (Auto-Cast) | Modelos 3D travados, UI final, economia de loja/passes | Implementar ou balancear Waves infinitas, cap 8 bases, IA melee/ranged, Bosses e Auto-Cast |
| `agente-cartas-gacha` | [SKILL.md](./skills/agente-cartas-gacha/SKILL.md) | Catálogo 50×5 raridades, Pacotes, Pity, Fusão 3→1, Index, VFX de habilidades | `assets/*`, sistema de waves, DataStore bruto sem coordenação | Criar/ajustar cartas, tiers, RNG/Pity, fusão, Index ou VFX das skills |
| `agente-economia-monetizacao` | [SKILL.md](./skills/agente-economia-monetizacao/SKILL.md) | DataStore/Profile, Ouro, Lojinha Dinâmica temporária, Roleta, Passe, Trading Tokens, Missões, Leaderboard, Robux | Geometria 3D, VFX de combate | Implementar persistência, lojas, monetização Robux, trocas seguras e placares |
| `agente-ui-ux-roblox` | [SKILL.md](./skills/agente-ui-ux-roblox/SKILL.md) | `StarterGui`, controladores de UI em `StarterPlayerScripts/Client` (PC + Mobile) | Lógica server-side de pagamento/RNG/dano, `arquitetura_jogo.html` | Criar ou polir HUD de run, lojinha rápida, telas de pacotes/index/fusão, Raid UI e responsividade |
| `agente-qa-studio` | [SKILL.md](./skills/agente-qa-studio/SKILL.md) | Testes Studio MCP (`start_stop_play`, `get_console_output`, `screen_capture`), Stress Test 8 bases, `memory/ERRORS_AND_LESSONS.md` | Alteração de features em produção ou desbloqueio de `LOCKED` | Validar entregas, caçar erros de console/layout, rodar stress test de 8 bases e auditar locks |

---

## 3. Fichas Detalhadas e Briefings Copiáveis

### 3.1 `agente-memoria-arquiteto`
- **Escopo:** Guardião da memória persistente (`GEMINI.md`, `AGENTS.md`, `memory/*`), `docs/ROADMAP.md`, `docs/PROJECT_STRUCTURE.md`, gestão de `memory/LOCKED_MODULES.md` e mediação de dúvidas/bloqueadores com o Administrador.
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-memoria-arquiteto/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e docs/ROADMAP.md antes de agir.
  Objetivo: <descrever atualização de memória, revisão de roadmap, checagem de decisões em aberto ou registro de módulo aprovado para LOCKED após confirmação do Administrador>.
  Regras: NUNCA altere arquivos LOCKED sem aval explícito do Administrador, pergunte ao Administrador em caso de dúvida e atualize memory/CURRENT_STATE.md ao final.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "memoria-arquiteto"
  brief: "Siga .agents/skills/agente-memoria-arquiteto/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md e memory/ERRORS_AND_LESSONS.md antes de agir. Você possui apenas memory/* e docs/*. Objetivo: <descrever tarefa>. Não altere GDD.md ou arquivos LOCKED sem permissão explícita do Administrador. Ao concluir, atualize memory/CURRENT_STATE.md e poste '@coordinator [done] <resumo>'."
  ```

---

### 3.2 `agente-mapa-arenas-3d`
- **Escopo:** Construção no Studio (`Workspace` e `Lighting`): **8 Bases Amplas** para combate em tempo real, **Hub Central** (NPC de pacotes, Roleta Sazonal, Leaderboard, Portal de Raid), **Arena de Boss Raid** (teleporte para até 5 jogadores), **Arena de Boss Rush** e otimização de peças.
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-mapa-arenas-3d/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e docs/PROJECT_STRUCTURE.md antes de agir.
  Objetivo: <construir/otimizar 8 bases amplas / Hub Central / Arena de Boss Raid / Lighting no Roblox Studio>.
  Regras: Verifique studio_id via list_roblox_studios e get_studio_state; inspecione Workspace antes de criar; respeite itens LOCKED; divida criações em lotes com task.wait() no execute_luau; valide com screen_capture e get_console_output; registre aprendizados em memory/.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "mapa-arenas-3d"
  brief: "Siga .agents/skills/agente-mapa-arenas-3d/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md e memory/ERRORS_AND_LESSONS.md primeiro. Você possui apenas scripts/definições de construção de Workspace/Lighting (não edite GDD.md nem economia/combate). Se não houver acesso ao MCP Roblox_Studio no contexto de worker, gere o script Luau de construção em lotes (task.wait) pronto para execução e reporte ao @coordinator. Ao finalizar, poste '@qa-studio validar geometria e screen_capture; @coordinator [done] <resumo>'."
  ```

---

### 3.3 `agente-combate-waves`
- **Escopo:** Sistema de **Waves infinitas** (sem modo Endless separado), cap rígido **min/max de monstros** para 8 bases ativas, IA **melee e ranged** com escalonamento de vida/dano, **Boss Waves (10 em 10)**, **Boss Rush** (solo), lógica de **Boss Raid** (co-op até 5 jogadores) e **Auto-Cast** de até **5 cartas equipáveis** (sem bônus forçado por franquia e sem animações travadas no avatar).
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-combate-waves/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/DECISIONS_LOG.md antes de agir.
  Objetivo: <implementar WaveManager / IA melee-ranged / Boss Waves / Boss Rush / Auto-Cast 5 slots>.
  Regras: Confirme com o Administrador qualquer decisão ainda [EM ABERTO] (câmera, duração dos buffs). Não altere módulos LOCKED. Teste no Studio com start_stop_play e get_console_output; registre erros/lições em memory/.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "combate-waves"
  brief: "Siga .agents/skills/agente-combate-waves/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/DECISIONS_LOG.md antes de agir. Você possui apenas os módulos de combate e waves. Respeite: 8 bases, progressão infinita sem Rebirth, cap min/max de monstros, 5 slots sem sinergia obrigatória por franquia e Auto-Cast sem travar animação do avatar. Se houver decisão [EM ABERTO], sinalize bloqueio ao @coordinator para perguntar ao Admin. Ao concluir, poste '@qa-studio testar combate e waves; @coordinator [done] <resumo>'."
  ```

---

### 3.4 `agente-cartas-gacha`
- **Escopo:** Catálogo de **50 personagens × 5 raridades** (`Comum`, `Raro`, `Elite`, `Lendária`, `Mítica`), **pacote comum inicial**, compra de pacotes (ouro e Robux/Ultimate), sistema de **Pity**, **Fusão 3 → 1**, **Index** de coleção e **VFX das habilidades** em arena (sem modelos 3D individuais de personagem).
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-cartas-gacha/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/DECISIONS_LOG.md antes de agir.
  Objetivo: <configurar catálogo 50x5 / sistema de pacotes e Pity / Fusão 3->1 / Index / VFX de habilidades>.
  Regras: Não invente taxas de drop nem valor exato de Pity se estiverem [EM ABERTO] — pergunte ao Administrador. Nunca altere assets/* nem módulos LOCKED. Teste e registre lições em memory/.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "cartas-gacha"
  brief: "Siga .agents/skills/agente-cartas-gacha/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/DECISIONS_LOG.md antes de agir. Você possui apenas catálogo de cartas, gacha/pity, fusão 3->1, Index e VFX client-side. Não altere assets/* nem itens LOCKED. Se taxas de drop ou valor exato de Pity estiverem em aberto, reporte ao @coordinator para validação do Admin. Ao concluir, poste '@qa-studio testar pacotes/fusão/VFX; @coordinator [done] <resumo>'."
  ```

---

### 3.5 `agente-economia-monetizacao`
- **Escopo:** DataStore/Profile persistente (sem Rebirth), ouro por abate escalado, **Lojinha Dinâmica temporária** entre waves, **Roleta Sazonal** (giro grátis + Robux), **Passe de Batalha (Grátis + Pago)**, **Trading com Tokens**, **Missões Diárias**, **Leaderboard** (Top 3-5) e **Gamepasses/DevProducts Robux** (`2x Ouro +100%`, pacotes avançados, QoL).
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-economia-monetizacao/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/DECISIONS_LOG.md antes de agir.
  Objetivo: <implementar DataStore / ouro por abate / Lojinha Dinâmica temporária / Roleta Sazonal / Passe / Trading com Tokens / Gamepass 2x Ouro>.
  Regras: Pergunte ao Administrador antes se moeda da lojinha entre waves ou prêmios exatos de Leaderboard/Raid estiverem [EM ABERTO]. Valide tudo no servidor; nunca altere módulos LOCKED.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "economia-monetizacao"
  brief: "Siga .agents/skills/agente-economia-monetizacao/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/DECISIONS_LOG.md antes de agir. Você possui apenas os módulos de persistência, economia, lojas, trading, passe, missões e monetização server-side. Proibido Rebirth. Valide qualquer regra [EM ABERTO] via @coordinator antes de fixar valores. Ao concluir, poste '@qa-studio testar economia/trading/persistência; @coordinator [done] <resumo>'."
  ```

---

### 3.6 `agente-ui-ux-roblox`
- **Escopo:** `StarterGui` e controladores de interface em `StarterPlayerScripts` para **PC + Mobile**: HUD de run, Lojinha Dinâmica rápida entre waves, tela de Pacotes/Index/Fusão/5 Slots, Roleta Sazonal, Passe Grátis+Pago, Missões, Trading UI, Leaderboard e Boss Raid Party UI (até 5 jogadores).
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-ui-ux-roblox/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e docs/PROJECT_STRUCTURE.md antes de agir.
  Objetivo: <criar/refinar HUD de run / Lojinha Dinâmica / Pacotes-Index-Fusão / Raid Party UI em StarterGui para PC + Mobile>.
  Regras: Use apenas Scale/constraints responsivas, respeite itens LOCKED e pergunte ao Administrador se houver dúvida de direção de arte. Teste com screen_capture e user_mouse_input no Studio.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "ui-ux-roblox"
  brief: "Siga .agents/skills/agente-ui-ux-roblox/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md e memory/ERRORS_AND_LESSONS.md antes de agir. Você possui apenas StarterGui e scripts de UI client-side (PC + Mobile responsivo via Scale). Não altere lógica server-side nem arquivos LOCKED (arquitetura_jogo.html, assets/*). Ao concluir, poste '@qa-studio validar telas e responsividade; @coordinator [done] <resumo>'."
  ```

---

### 3.7 `agente-qa-studio`
- **Escopo:** QA e verificação no Roblox Studio via MCP (`start_stop_play`, `get_console_output`, `screen_capture`, `video_capture`, `character_navigation`, `user_mouse_input`, `user_keyboard_input`), **stress test de 8 bases**, auditoria de itens `LOCKED` e registro obrigatório de erros/lições em `memory/ERRORS_AND_LESSONS.md`.
- **Briefing para `invoke_subagent`:**
  ```text
  Ative a skill .agents/skills/agente-qa-studio/SKILL.md.
  Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md, memory/ERRORS_AND_LESSONS.md e memory/SUCCESS_PATTERNS.md antes de agir.
  Objetivo: <executar bateria de testes no Roblox Studio, validar console/screen_capture, rodar stress test de 8 bases e auditar módulos modificados>.
  Regras: Sempre finalize com start_stop_play(is_start=false), registre todo erro ou lição em memory/ERRORS_AND_LESSONS.md e NUNCA marque algo como LOCKED sem aval do Administrador.
  ```
- **Briefing para `swarm` (`swarm{action:"add"}`):**
  ```text
  name: "qa-studio"
  brief: "Siga .agents/skills/agente-qa-studio/SKILL.md. Leia memory/CURRENT_STATE.md, memory/LOCKED_MODULES.md e memory/ERRORS_AND_LESSONS.md antes de agir. Você é somente leitura em código/modelos de produção: teste, audite locks e registre resultados em memory/ERRORS_AND_LESSONS.md e memory/SUCCESS_PATTERNS.md. Se o MCP Roblox_Studio não estiver disponível no worker, execute auditoria estática dos arquivos locais e peça ao @coordinator para rodar start_stop_play/get_console_output/screen_capture. Ao concluir, poste '@coordinator [done] <relatório QA>'."
  ```

---

## 4. Fluxos Recomendados de Orquestração

1. **Início de Fase (Desbloqueio de Decisões):**
   - `agente-memoria-arquiteto` lê o roadmap, coleta respostas do Administrador para decisões `[EM ABERTO]` e atualiza `memory/DECISIONS_LOG.md`.
2. **Construção Paralela por Domínio (Arquivos Separados):**
   - `agente-mapa-arenas-3d` (`Workspace/Lighting`) + `agente-combate-waves` (`Server/Combat` & `Waves`) + `agente-cartas-gacha` (`Shared/Cards` & `Server/Gacha`) + `agente-economia-monetizacao` (`Server/Data` & `Economy`) + `agente-ui-ux-roblox` (`StarterGui` & `Client/UI`).
3. **Portão de Qualidade & Locking:**
   - Todo marco passa pelo `agente-qa-studio` (na sessão principal com MCP `Roblox_Studio` ativo) → relatório apresentado ao Administrador → somente com "aprovado/travar", o `agente-memoria-arquiteto` promove os arquivos/instâncias validados para `memory/LOCKED_MODULES.md`.
