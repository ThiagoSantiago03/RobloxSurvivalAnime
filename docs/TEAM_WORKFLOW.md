# TEAM_WORKFLOW.md — Protocolo de Trabalho em Dupla (2 Devs + 2 Agentes Sem Conflito)

Este documento define como o **Administrador (Dev A / Host)** e o **Parceiro (Dev B / Amigo)** trabalham em paralelo com seus respectivos agentes (**Antigravity** e/ou **GPT**) sem sobrescrever arquivos no GitHub nem scripts no *Team Create* do Roblox Studio.

---

## 1. Regra de Ouro: Posse Exclusiva de Pastas e Módulos (Zero Colisão)

Dois agentes **nunca** devem editar o mesmo arquivo `.luau`, a mesma tela de UI ou o mesmo documento ao mesmo tempo.  
Divida o projeto por **trilhas independentes** alinhadas ao [`docs/ROADMAP.md`](./ROADMAP.md):

| Trilha / Frente | Responsável Sugerido | Pastas / Módulos Exclusivos | Agentes (`.agents/skills/`) |
| :--- | :--- | :--- | :--- |
| **Trilha A — Core, Mapa, Combate & QA Integrador** | **Dev A (Host + Antigravity com Roblox Studio MCP)** | `Workspace` (8 Bases, Hub, Arenas), `Lighting`, `Server/Combat/*`, `Server/Waves/*`, `Client/Combat/*`, `memory/*` (consolidação final) | `agente-mapa-arenas-3d`, `agente-combate-waves`, `agente-qa-studio`, `agente-memoria-arquiteto` |
| **Trilha B — Cartas, Economia, Meta & UI** | **Dev B (Amigo + Antigravity / GPT)** | `Shared/Config/CardCatalog*`, `Shared/Config/RarityConfig*`, `Server/Cards/*`, `Server/Economy/*`, `Server/Social/*`, `StarterGui/*`, `Client/UI/*` | `agente-cartas-gacha`, `agente-economia-monetizacao`, `agente-ui-ux-roblox` |

> **Contratos Compartilhados (`Shared/Network/Remotes.luau` e `Shared/Config/GameConstants.luau`):**  
> Alterações em contratos compartilhados são propostas em PR/branch e integradas pelo **Dev A (Host)** no Studio, atualizando `memory/CURRENT_STATE.md` e `docs/ROADMAP.md` para manter a memória única.

---

## 2. Fluxo no GitHub (Código Local e Documentação)

1. **Antes de começar qualquer tarefa:**
   ```bash
   git pull origin main
   git checkout -b feat/<seu-nome>-<modulo>
   ```
2. **Leia a memória atualizada** (`memory/CURRENT_STATE.md`, `memory/LOCKED_MODULES.md`, `memory/ERRORS_AND_LESSONS.md`).
3. **Trabalhe somente nos arquivos da sua Trilha.**
4. **Atualize um resumo da sua entrega** (ou peça ao seu agente para listar o que mudou e eventuais lições aprendidas).
5. **Envie via Pull Request / Merge na `main`:** nunca faça *force push* na `main`.

---

## 3. Fluxo no Roblox Studio (Team Create)

1. **Team Create habilitado** nas configurações da experiência (`Sobrevivência de Anime`, `placeId: 99560341100249`).
2. **Colaboração por Script separado:**
   - Ative **Script Editing / Drafts** no Roblox Studio para que alterações em scripts fiquem isoladas até o *Commit Draft*.
   - **Nunca** abra e edite o mesmo Script/LocalScript/ModuleScript que o outro desenvolvedor está editando no momento.
   - Antes de criar ou modificar instâncias no Studio, confirme que o alvo não está marcado como `PRONTO / LOCKED` em `memory/LOCKED_MODULES.md`.
3. **Consolidação e QA no Studio:**
   - Após cada marco ser entregue no GitHub e aplicado no Studio, o **Dev A (Host)** executa o checklist de `agente-qa-studio` (`start_stop_play`, `get_console_output`, `screen_capture`), atualiza `memory/CURRENT_STATE.md` / `docs/ROADMAP.md` e, com autorização do Administrador, trava o módulo concluído em `memory/LOCKED_MODULES.md`.

## Donos da entrega de arena e HUD desktop

Thiago (A) responde por geometria das bases e hub, identificação do dono, posição de spawn, validação de início e HUD da run. Léo (B) responde por dock de cartas, exposição dos menus por contexto e mercado de pacotes no hub. O contrato entre as trilhas é o estado de combate e a identificação da base atribuída. Consultar docs/ROADMAP.md para critérios de aceite.
