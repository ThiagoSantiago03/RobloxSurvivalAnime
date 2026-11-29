# DECISIONS_LOG.md — Memória Episódica de Decisões do Projeto

Este arquivo registra **todas as decisões oficiais aprovadas** no `GDD.md` (com justificativa e impacto técnico) e as **lacunas abertas que exigem resposta do Administrador** antes de serem implementadas.

> **Regra:** Nenhuma decisão `APROVADA` pode ser revertida sem ordem explícita do Administrador. Nenhum item `EM ABERTO` pode ser chutado durante a implementação.

---

## 1. Decisões Aprovadas (Fonte: `GDD.md`)

| ID | Área | Decisão Oficial Aprovada | Justificativa / Impacto Técnico | Fonte |
| :--- | :--- | :--- | :--- | :--- |
| **DEC-001** | Conceito & Gênero | Jogo Roblox **Arena Survivor / Roguelite (*Brotato-like*)** com temática Anime (título provisório: *Roblox Survival Anime* / Place: *Sobrevivência de Anime*). | Define ritmo frenético de desvio + disparo automático por ondas com meta-progressão fora da run. | `GDD.md §1` |
| **DEC-002** | Arquitetura do Servidor | Servidor compartilhado com **8 bases de jogadores** alocadas automaticamente ao entrar; cada base é **ampla o bastante para comportar o combate em tempo real dentro dela**. | Elimina teleporte a cada run normal; exige planejamento espacial do mapa para 8 arenas visíveis + Hub Central sem perda de performance. | `GDD.md §1, §2, §8` |
| **DEC-003** | Entrada & Curva Inicial | Novo jogador recebe **1 pacote comum inicial** (chance muito baixa de raridades altas; normalmente entrega 1 carta Comum), equipa na base e inicia Wave 1 com expectativa de avançar **5 a 10 ondas** na 1ª run. | Baliza a curva inicial de HP/dano dos monstros nas Waves 1–10 e o custo do primeiro pacote pós-run. | `GDD.md §2` |
| **DEC-004** | Sistema de Cartas (Sem 50 Avatares 3D) | Coleção de ~**50 personagens de anime = 50 habilidades únicas** em **5 raridades** (**Comum → Raro → Elite → Lendária → Mítica**). Cada personagem existe em todos os tiers. Foco em **arte da carta + VFX**. | Economia massiva de modelagem 3D; arquitetura orientada a dados (`CardCatalog` + `AbilityModules` escaláveis por raridade). | `GDD.md §3` |
| **DEC-005** | Fusão, Pity & Index | **Fusão 3 → 1** (3 cartas iguais da mesma raridade geram 1 da raridade seguinte); **Index** colecionável com comparativo entre raridades; **Sistema de Pity** progressivo (ex.: 100 pacotes comuns garantem chance elevada/garantida no 101º). | Garante valor para duplicatas comuns e caminho alcançável para jogadores Free-to-Play. | `GDD.md §3, §10` |
| **DEC-006** | Combate Auto-Cast & 5 Slots | Até **5 cartas equipáveis** ("mão"); disparo **automático** periódico mirando o **monstro mais próximo** (melee por proximidade + ranged por projétil/raio); **sem animações travadas no avatar**. | Separa movimentação do jogador (100% responsiva) da execução das habilidades no servidor/VFX no cliente. | `GDD.md §4` |
| **DEC-007** | Liberdade de Builds (Sem Sinergia Travada) | **Sem bônus obrigatórios por franquia/grupo** (ex.: não exigir "5 Saiyajins"). | Evita meta engessado e estimula combinações criativas livres entre animes diferentes. | `GDD.md §4` |
| **DEC-008** | Waves Infinitas + Teto de Monstros + Boss 10/10 | **Sem teto de ondas** (dispensa modo Endless separado); cada wave tem tempo determinado e limite **mínimo/máximo de monstros**; inimigos **melee e ranged** escalando HP/dano; **Boss a cada 10 waves** (10, 20, 30...). | O teto de monstros por base protege o servidor contra *lag* com 8 bases ativas em ondas altas. | `GDD.md §5` |
| **DEC-009** | Economia & Lojinha Dinâmica Temporária | Monstros dropam **moedas de ouro** escaladas pela onda; ouro compra pacotes fora da luta. A **Lojinha Dinâmica entre waves** entrega **apenas buffs temporários da run**; progressão permanente fica nas **cartas** (avatar sem variáveis paralelas complexas). | Simplifica muito o balanceamento e mantém o ritmo rápido entre ondas. | `GDD.md §6` |
| **DEC-010** | Preservação Total (Sem Rebirth) | **Não haverá Rebirth** nem reset parcial/total de cartas. | Protege 100% a coleção conquistada pelo jogador e evita frustração. | `GDD.md §7` |
| **DEC-011** | Hub Central & Roleta Sazonal | Hub no centro do mapa concentra NPC de pacotes e **Roleta Sazonal** (recompensas de temporada + **1 giro gratuito periódico** + giros extras por Robux). | Cria ponto de encontro social e retenção diária/periódica no centro do mapa. | `GDD.md §7, §10` |
| **DEC-012** | Endgame & Ranking | **Boss Rush** solo (sequência de chefes), **Boss Raid Cooperativa (até 5 jogadores)** em arena teleportada dedicada, e **Leaderboard por maior wave** premiando **Top 3 ou Top 5**. | Oferece metas de longo prazo solo, co-op e competitiva sem exigir PvP direto. | `GDD.md §7, §8` |
| **DEC-013** | Trading com Tokens de Troca | Jogadores podem trocar cartas, mas cada troca exige **Tokens de Troca** (custo muito alto em ouro do jogo ou compra com Robux). | Impede que veteranos quebrem a progressão de iniciantes com doações gratuitas de cartas Míticas. | `GDD.md §8, §10` |
| **DEC-014** | Monetização & Passe de Batalha | Pacotes avançados com Robux (ex.: *Pacote Ultimate*), **Gamepass 2x Ouro (+100%)** (~100 Robux, a calibrar), giros pagos na Roleta, Tokens de Troca, **Missões Diárias** e **Passe Sazonal (Trilha Grátis + Trilha Paga com exclusivas)**. | Monetização justa com equilíbrio F2P preservado via ouro e Pity. | `GDD.md §10` |
| **DEC-015** | Conveniências QoL (Candidatas) | Registradas como sugestões no GDD para calibração: *Multi-Open (3x/10x)*, *Auto-Fusão*, *Expansão de Inventário* e *Luck Boost* temporário. | Confirmar priorização e valores exatos com o Administrador na Fase de Monetização. | `GDD.md §10` |
| **DEC-016** | Lojinha / Level-Up Entre Waves (XP + Draft + Timer AFK) | Inimigos mortos dão **X de XP**. Ao subir de nível, no fim da wave abre-se uma janela com **3 opções de buff** (escolhe 1, dura a **run inteira**). Se subir N níveis (ex.: 3), abre N janelas em sequência imediata. Cada janela possui **timer/cooldown**: se o jogador estiver AFK, escolhe **aleatoriamente 1 das 3** e o jogo segue. | Substitui compra com moeda entre waves por **Level-Up Draft automático com fila de níveis e fallback AFK** (`RunLevelService` + `LevelUpDraftGui`). | Admin (`2026-11-28`) |
| **DEC-017** | Câmera em 3ª Pessoa Padrão | A câmera oficial do jogo será **terceira pessoa padrão do Roblox**. | Desbloqueia escala das 8 bases e controle de personagem sem precisar de câmera top-down customizada. | Admin (`2026-11-28`) |
| **DEC-018** | ~15 Raridades por Carta | O jogo terá cerca de **15 raridades por carta** (expandindo das 5 iniciais para ~15 tiers), garantindo progressão gigante. | `RarityConfig` deve suportar lista extensível de ~15 tiers com multiplicadores e cores/VFX próprios. | Admin (`2026-11-28`) |
| **DEC-019** | Premiações Finais na Reta Final | As premiações exatas do **Leaderboard** e da **Boss Raid** serão definidas **somente quando o jogo estiver praticamente completo**. | Mantém ganchos configuráveis/provisórios sem bloquear implementação e testes das demais fases (`OPEN-004` adiado para `Milestone 6.4`). | Admin (`2026-11-29`) |

---

## 2. Decisões em Aberto (Bloqueadores — Perguntar ao Administrador)

> **Atenção:** Nenhum agente pode implementar as mecânicas dependentes dos itens abaixo sem antes obter a resposta oficial do Administrador do Jogo.

| ID | Bloqueador / Lacuna | O que precisa ser decidido pelo Administrador | Impacto na Implementação |
| :--- | :--- | :--- | :--- |
| **OPEN-002** | **Nomes das ~15 Raridades, Drop Rates & Pity** | Quais os **nomes/ordem exata das ~15 raridades**, as **chances (%)** no Pacote Inicial, Pacote Comum (ouro), Pacote Avançado/Ultimate (Robux), Roleta Sazonal e o número exato do **Pity**? | Define `RarityConfig`, `PackConfig`, tabelas de drop server-side e UI de chances (`Milestones 3.3, 4.1`). |
| **OPEN-003** | **Direção de Arte Final, Público-alvo & Áudio** | *(Câmera já resolvida em `DEC-017`: 3ª pessoa padrão).* Falta definir público-alvo e trilha/SFX finais (`GDD.md §1, §9`). | Define polimento final (`Milestone 6.2`), não bloqueia Fases 0–5. |
| **OPEN-004** | **Premiações Exatas de Leaderboard & Boss Raid** | **Adiado por `DEC-019`:** definir apenas quando o jogo estiver praticamente completo. | Não bloqueia mais o andamento atual; calibrar na reta final antes da publicação (`Milestone 6.4`). |
