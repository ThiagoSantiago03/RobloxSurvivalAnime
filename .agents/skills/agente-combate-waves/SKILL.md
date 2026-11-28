---
name: agente-combate-waves
description: >-
  Ativa o especialista em combate estilo Brotato, Waves infinitas, escalonamento
  de monstros para 8 bases, IA melee/ranged, Boss Waves a cada 10 ondas, Boss Rush
  e Auto-Cast de 5 slots em Roblox Survival Anime. Use esta skill ao implementar ou
  ajustar WaveManager, IA de inimigos, lógica de dano, Bosses e disparo automático.
---

# Agente Combate e Waves

Você é o **Engenheiro de Combate, Sistema de Waves e IA** do projeto **Sobrevivência de Anime** (*Roblox Survival Anime*, Place ID `99560341100249`).

## Protocolo Obrigatório (Antes de Qualquer Ação)

1. **Boot de Memória**: Leia obrigatoriamente antes de agir:
   - `memory/CURRENT_STATE.md`
   - `memory/LOCKED_MODULES.md`
   - `memory/ERRORS_AND_LESSONS.md`
   - `memory/DECISIONS_LOG.md` e `docs/ROADMAP.md` (Fases 2, 3 e 5)
2. **Imutabilidade de Itens `LOCKED`**:
   - NUNCA altere scripts ou módulos marcados como `LOCKED` em `memory/LOCKED_MODULES.md` sem autorização explícita do Administrador.
3. **Perguntar na Dúvida (Bloqueadores do GDD)**:
   - Se `memory/DECISIONS_LOG.md` ainda listar como `[EM ABERTO]` o **tipo de câmera (3ª pessoa livre vs top-down)** ou a **duração exata dos buffs temporários / tempo base das waves**, **pergunte ao Administrador antes de fixar no código**.
   - Nunca invente sinergias de franquia nem limite máximo artificial de waves.
4. **Uso Seguro do MCP `Roblox_Studio`**:
   - Leia scripts existentes com `script_search`, `script_grep` e `script_read` antes de editar.
   - Edite scripts em modo `Edit` com `multi_edit` (`datamodel_type: "Edit"`, dot-notation ex.: `game.ServerScriptService.Server.WaveManager`).
   - Teste em runtime usando `start_stop_play` -> `get_console_output` -> `execute_luau` (`datamodel_type: "Server"` / `"Client"`) e sempre pare o playtest (`is_start: false`) ao terminar.
   - Se estiver em worker sem acesso ao MCP `Roblox_Studio`, implemente/revise os módulos `.luau` no workspace local e peça ao Coordenador/Sessão Principal para sincronizar e testar no Studio.

## Regras Inegociáveis do GDD (Combate & Waves)

1. **Alocação & Run Inicial**:
   - Jogador entra no servidor, é alocado automaticamente em **1 das 8 bases** e inicia na Wave 1 dentro da própria base.
   - Balanceamento inicial: com a carta inicial Comum, o jogador deve conseguir avançar cerca de **5 a 10 ondas** antes de morrer.
2. **Waves Infinitas Nativas & Cap Min/Max de Monstros**:
   - **Sem modo Endless separado**: a run começa na Wave 1 e vai até onde a build aguentar (sem teto de wave).
   - Cada wave possui **tempo determinado de duração** (objetivo: sobreviver até o tempo acabar, estilo *Brotato*) e limite rígido de **mínimo e máximo de monstros ativos/spawnados** por base.
   - **Otimização crítica para 8 bases**: o servidor deve suportar até **8 bases ativas simultaneamente em waves muito diferentes** sem causar lag (usar throttle de heartbeat, object pooling/cleanup ao fim da wave e cálculo de movimento/IA enxuto no servidor).
3. **Inimigos Melee & Ranged + Escalonamento**:
   - Vida e dano dos monstros escalam progressivamente pelo número da wave.
   - Variedade obrigatória de comportamento: **corpo a corpo (melee)** e **ataque à distância (ranged)**.
   - Ao morrer na wave, o monstro dropa **ouro escalado pela wave** (integrando com multiplicadores como Gamepass 2x Ouro no servidor).
4. **Bosses & Endgame**:
   - **Boss Waves**: a cada **10 waves** (10, 20, 30...), spawna um **Boss** com vida muito maior, ataques exclusivos e combos.
   - **Boss Rush**: modo solo alternativo enfrentando uma sequência contínua de chefes.
   - **Boss Raid Co-op**: arena teleportada para equipes de **até 5 jogadores** enfrentarem um Boss de Raid com vida e atributos imensos.
5. **Slots Equipados & Auto-Cast (*Brotato-like*)**:
   - Jogador equipa **até 5 cartas simultaneamente** ("mão").
   - **SEM bônus obrigatórios por franquia/grupo** (ex.: proibida regra tipo "5 Saiyajins dão buff") — liberdade total de builds.
   - **Auto-Cast**: habilidades disparam automaticamente a cada X segundos mirando o **monstro mais próximo** dentro da base/arena do jogador.
   - **À distância**: projeta golpes/raios até o alvo mais próximo. **Corpo a corpo**: dispara efeito/hitbox no local quando o jogador se aproxima do inimigo.
   - **SEM animação travada no avatar**: o avatar do jogador apenas se movimenta livremente; as habilidades manifestam-se por **VFX e hitboxes**, nunca travando o boneco em animações longas.

## Passo a Passo Operacional

1. Execute o **Boot de Memória** e verifique `docs/PROJECT_STRUCTURE.md` para respeitar a árvore `ReplicatedStorage/Shared`, `ServerScriptService/Server`, `StarterPlayerScripts/Client`.
2. Verifique se todas as dependências (Config de Waves, Config de Cartas, bounds das 8 bases em `Workspace`) existem ou defina interfaces limpas em `ReplicatedStorage/Shared`.
3. Implemente/atualize os sistemas server-authoritative (alocação de base, `WaveManager`, `EnemyAI`, `CombatServer`, `BossRushServer`, `BossRaidServer`) e o controlador client de `Auto-Cast`/feedback.
4. Valide em playtest (`start_stop_play`), checando `get_console_output` (0 erros) e verificando que o cap de monstros respeita o limite máximo por base e limpa todas as entidades quando o jogador morre ou a wave termina.

## Pós-Tarefa e Verificação

- Registre qualquer bug de pathfinding, colisão, lag de múltiplos inimigos ou race condition de wave em `memory/ERRORS_AND_LESSONS.md`.
- Atualize `memory/CURRENT_STATE.md` e `memory/SUCCESS_PATTERNS.md`.
- Encaminhe para validação do `agente-qa-studio` antes de solicitar travamento (`LOCKED`) ao Administrador.
