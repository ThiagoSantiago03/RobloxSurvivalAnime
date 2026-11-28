# Roblox Survival Anime (*Sobrevivência de Anime*)

> **Guia Rápido para Desenvolvedores e Agentes de IA (Antigravity / GPT)**  
> Se você recebeu o link deste repositório para continuar ou colaborar no projeto, **leia primeiro os arquivos indicados abaixo** antes de propor ou editar qualquer código.

---

## 1. Sobre o Projeto
**Sobrevivência de Anime** é um jogo no **Roblox** que mistura o combate de sobrevivência em arena estilo ***Brotato*** com **coleção de cartas de anime** e progressão infinita por ondas (*waves*).

- **Place no Roblox Studio:** `Sobrevivência de Anime` (`placeId: 99560341100249` | `universeId: 10779473165`)
- **Arquitetura Visual Online (Cloudflare):** https://roblox-survival-anime.contatoplataformadelta.workers.dev
- **Premissa Principal:**
  - Servidor com **8 bases amplas simultâneas** (cada base comporta combate em tempo real).
  - O jogador equipa **até 5 cartas** de personagens de anime (sem sinergia obrigatória por franquia e sem animações travadas no avatar).
  - As habilidades das cartas disparam **automaticamente** mirando o monstro mais próximo enquanto o jogador desvia em **câmera 3ª pessoa padrão**.
  - Inimigos dropam **Ouro** (para comprar pacotes pós-run) e **XP** (para *Level-Up Draft* entre waves com 3 opções de buff para a run inteira e timer AFK).
  - **~15 raridades por carta**, **Fusão `3 → 1`**, **Index**, **Pity**, **Sem Rebirth**, **Boss a cada 10 waves**, **Boss Rush**, **Boss Raid cooperativa (até 5 jogadores)**, **Roleta Sazonal**, **Passe de Batalha (Grátis + Pago)**, **Trading com Tokens** e **Leaderboard**.

---

## 2. Leitura Obrigatória para Qualquer Agente (Boot Sequence)

Ao abrir este repositório no **Antigravity** (ou passar o link para outro agente como o **GPT**), siga exatamente esta ordem de leitura:

1. [`GEMINI.md`](./GEMINI.md) e [`AGENTS.md`](./AGENTS.md) — **Constituição e regras globais do projeto** (inclui regra estrita de imutabilidade e pergunta obrigatória antes de supor).
2. [`memory/BRAIN_INDEX.md`](./memory/BRAIN_INDEX.md) — Mapa completo de arquivos, serviços do Roblox Studio e deploy.
3. [`memory/CURRENT_STATE.md`](./memory/CURRENT_STATE.md) — Estado real atual no disco e no Roblox Studio.
4. [`memory/LOCKED_MODULES.md`](./memory/LOCKED_MODULES.md) — Lista de arquivos e objetos do Studio marcados como **`PRONTO / LOCKED`** (proibido alterar sem permissão do Administrador).
5. [`memory/ERRORS_AND_LESSONS.md`](./memory/ERRORS_AND_LESSONS.md) — Erros já cometidos no projeto e armadilhas proibidas.
6. [`memory/DECISIONS_LOG.md`](./memory/DECISIONS_LOG.md) — Decisões fechadas pelo Administrador e itens ainda em aberto.
7. [`GDD.md`](./GDD.md) — Documento oficial de Game Design.
8. [`docs/ROADMAP.md`](./docs/ROADMAP.md) e [`docs/PROJECT_STRUCTURE.md`](./docs/PROJECT_STRUCTURE.md) — Roadmap detalhado (Fases 0 a 6) e estrutura de pastas/serviços Roblox.
9. [`docs/TEAM_WORKFLOW.md`](./docs/TEAM_WORKFLOW.md) — **Regras de colaboração entre os 2 desenvolvedores e seus agentes sem conflito de arquivos.**
10. [`.agents/AGENTS_ROSTER.md`](./.agents/AGENTS_ROSTER.md) e `.agents/skills/*/SKILL.md` — 7 agentes especialistas prontos por área de desenvolvimento.

---

## 3. Regras de Ouro do Projeto
- **Imutabilidade (`PRONTO / LOCKED`):** Nunca altere, mova ou sobrescreva nada marcado como `LOCKED` em `memory/LOCKED_MODULES.md` sem autorização explícita do Administrador do Jogo (`Thiago Santiago`).
- **Perguntar Antes de Chutar:** Qualquer dúvida de game design ou ponto marcado como `OPEN-*` em `memory/DECISIONS_LOG.md` deve ser perguntado ao Administrador antes de implementar.
- **Zero Sobrescrita Entre Parceiros:** Cada desenvolvedor/agente atua apenas nas suas pastas e milestones atribuídos em [`docs/TEAM_WORKFLOW.md`](./docs/TEAM_WORKFLOW.md), usando branches separadas no Git e *Drafts* / scripts distintos no *Team Create* do Roblox Studio.

<!-- LÉO ESTEVE AQUI -->
