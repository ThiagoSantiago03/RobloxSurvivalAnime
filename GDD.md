# Game Design Document (GDD) — Roblox Survival Anime (Título Provisório)

> **Status:** Em rascunho (sendo preenchido iterativamente)  
> **Plataforma:** Roblox  
> **Gênero:** Arena Survivor / Roguelite (*Brotato-like*) com temática Anime

---

## 1. Visão Geral e Conceito
- **Elevator Pitch:** Mistura do ritmo de sobrevivência em arena de *Brotato* com personagens, habilidades e estética de anime no Roblox.
- **Estrutura de Servidor (Bases):** O servidor comporta **8 bases de jogadores**. Ao entrar no mapa, o jogador é alocado automaticamente a uma base própria.
- **Diferencial da Base:** As bases são maiores do que o padrão comum de jogos de base no Roblox para comportar o **combate em tempo real** diretamente dentro delas.
- **Público-alvo:** *(A definir)*

## 2. Core Loop (Ciclo Principal)
1. **Alocação na Base e Pacote Inicial:** O jogador entra no servidor, é alocado automaticamente a uma das 8 bases e recebe **1 pacote comum inicial** (chance muito baixa de raridades altas; normalmente entrega uma carta Comum).
2. **Equipar e Iniciar a Run:** O jogador equipa a carta obtida e inicia a Wave 1 dentro da própria base. Com a carta inicial, espera-se que avance cerca de **5 a 10 ondas** antes de morrer.
3. **Combate por Ondas (Waves):** Hordas de monstros spawnam dentro da base/arena; o jogador precisa sobreviver durante o tempo determinado de cada onda enquanto coleta **dinheiro** dropado pelos monstros derrotados.
4. **Entre Ondas (Level-Up Draft por XP):** Cada monstro abatido concede **XP** além de ouro; ao subir de nível, no fim da wave abre-se uma janela rápida para escolher **1 entre 3 buffs** válidos por **toda a run atual**. Se o jogador subir múltiplos níveis na mesma onda, as janelas aparecem em sequência imediata, cada uma com **timer/cooldown** (se o jogador estiver AFK, escolhe aleatoriamente 1 das 3 opções para o jogo seguir).
5. **Fim da Run e Compra de Pacotes:** Quando o jogador perde toda a vida, utiliza o dinheiro acumulado na run para comprar novos pacotes no **mercadinho da base** (ou em um **mercado central** do mapa), conseguindo cartas mais fortes/raras para alcançar ondas mais altas.

## 3. Sistema de Pacotes e Cartas (Substitui Personagens 3D)
- **Abertura de Pacotes:** O jogador abre pacotes de cartas (estilo pacotes colecionáveis / TCG) para obter cartas aleatórias de personagens de anime.
- **Raridades e Atributos:** Cada carta possui atributos básicos próprios; o jogo suporta cerca de **15 raridades por carta** (começando por **Comum → Raro → Elite → Lendária → Mítica** e tiers superiores), garantindo uma progressão gigante onde quanto maior a raridade, maiores são os atributos e mais forte fica a habilidade concedida.
- **Catálogo e Index de Cartas:**
  - Base de personagens (ex.: **50 personagens de anime = 50 habilidades únicas**), onde **cada personagem existe em todos os tiers de raridade** (ex.: os 50 no rank Comum, os mesmos 50 no rank Raro, até o rank máximo).
  - **Index (Coleção):** Tela que exibe todas as cartas e raridades do jogo; ao obter uma carta nova, ela é desbloqueada no Index mostrando seus atributos e a diferença de poder entre raridades.
- **Fusão de Cartas (3 → 1):** Ao juntar **3 cartas iguais** da mesma raridade (ex.: 3x Goku Comum), o jogador pode fundi-las para obter **1 carta da raridade seguinte** (ex.: 1x Goku Raro).
- **Sistema de *Pity* (Garantia Progressiva):** A cada X pacotes abertos (ex.: 100 pacotes comuns, comprados com ouro do jogo ou com Robux), o pacote seguinte (ex.: 101º) passa a ter chance elevada/garantida de entregar uma carta de raridade maior.
- **Escopo de Produção Enxuto:** Não é necessário criar modelos 3D completos de cada personagem de anime — o foco visual fica na **arte da carta** e nos **VFX das habilidades** em arena.

## 4. Combate, Slots e Habilidades (Estilo *Brotato*)
- **Slots Equipáveis:** O jogador pode equipar **até 5 cartas** simultaneamente no seu personagem ("mão" equipada).
- **Liberdade de Builds (Decisão de Design):** Não haverá bônus obrigatórios por franquia/grupo (ex.: "5 Saiyajins"), para evitar engessar o meta em builds copiadas e incentivar a criatividade na combinação livre de habilidades.
- **Disparo Automático (Auto-Cast):** Durante a wave, as habilidades das cartas equipadas são ativadas **automaticamente de tantos em tantos segundos** ao redor do personagem, mirando o **monstro mais próximo** (como as armas do *Brotato*).
- **Habilidades Corpo a Corpo e à Distância:**
  - *À distância:* Projetam golpes/raios na direção do inimigo mais próximo (ex.: Goku → *Kamehameha*).
  - *Corpo a corpo:* Quando o jogador se aproxima do inimigo, a própria habilidade gera um VFX/animação de golpe no local.
- **Sem Animação Travada no Avatar:** O avatar do jogador apenas se movimenta pela base/arena; não precisa executar animações de luta para cada carta equipada.
- **Exemplos de Cartas/Habilidades:**
  - *Goku:* Dispara *Kamehameha* no inimigo mais próximo.
  - *Naruto:* Dispara sua habilidade característica no inimigo mais próximo.

## 5. Inimigos, Waves e Otimização
- **Sistema de Waves (Progressão Infinita Nativa):** Cada onda possui um **tempo determinado** de duração e um limite definido de **mínimo e máximo de monstros** que podem spawnar. Não há limite máximo de ondas na run (dispensando um modo *Endless* separado) — o jogador avança da onda 1 até onde sua build e suas cartas aguentarem.
- **Otimização de Servidor (8 Bases):** O teto máximo de monstros por onda é essencial para evitar *lag* no Roblox, considerando até **8 bases ativas simultaneamente** em ondas diferentes (inclusive ondas muito avançadas).
- **Escalonamento e Variedade de Inimigos:** Os monstros escalam atributos conforme as ondas (mais **vida** e mais **dano**) e variam entre comportamento **corpo a corpo** e **ataque à distância**.
- **Objetivo da Onda:** Sobreviver até o tempo da onda acabar (estilo *survival* / *Brotato*).
- **Chefes (Boss Waves):** A cada **10 waves** (10, 20, 30...), spawna um **Boss** com muito mais vida, habilidades exclusivas e combos para pressionar o jogador.

## 6. Loja, Economia e Buffs de Run (Level-Up)
- **Economia por Abate:** Cada monstro derrotado dropa **moedas de ouro** (para compra de pacotes fora da run) e **XP** (para evoluir durante a run atual), ambos escalando conforme a wave.
- **Mercado de Pacotes (Meta-Economia):** O dinheiro coletado nas runs é gasto fora da luta para comprar novos pacotes de cartas (no mercadinho da própria base ou em um mercado no centro do mapa).
- **Seleção de Buffs Entre Waves (Level-Up Draft com Timer AFK):**
  - Quando o jogador sobe de nível com o XP dos monstros, ao fim da onda abre-se uma janela com **3 opções de buff** para escolher **1** (válido até o fim da run atual).
  - Subiu vários níveis na mesma wave (ex.: 3 níveis)? Escolhe 1 de 3 e imediatamente aparecem as próximas 3 opções em sequência até esvaziar a fila de níveis.
  - Cada janela possui **timer/cooldown** para evitar travar jogadores AFK: se o tempo acabar, o sistema escolhe aleatoriamente 1 das 3 opções e inicia a próxima onda.
  - **Diretriz de Balanceamento:** Progressão permanente concentrada nas **cartas**; buffs do Level-Up Draft são **temporários apenas da run** e o avatar não possui variáveis paralelas complexas.

## 7. Meta-Progressão, Endgame e Ranking
- **Área Central do Mapa (Hub):** Concentra o NPC de compra de pacotes e a **Roleta Sazonal**, cujas recompensas mudam por temporada e oferecem chance de itens/cartas muito raras (com 1 giro gratuito diário ou a cada X horas).
- **Preservação da Coleção (Sem Rebirth):** **Decisão de Design:** Não haverá sistema de *Rebirth* com reset de cartas (nem parcial), para não desanimar o jogador nem apagar a coleção e as builds montadas.
- **Ranking / Leaderboard (Por Maior Wave):** Placar competitivo baseado no recorde de **waves alcançadas** (ex.: Wave 500 = Top 1, Wave 400 = Top 2). Os **3 ou 5 primeiros colocados** recebem premiação no jogo *(prêmios exatos definidos apenas quando o jogo estiver praticamente completo)*.
- **Endgame — Boss Rush:** Modo alternativo ao ciclo normal de waves para testar builds avançadas contra uma sequência de chefes.

## 8. Multiplayer / Co-op (Boss Raid e Trocas)
- **Servidor Social de 8 Bases:** Os jogadores compartilham o mesmo mapa com suas bases visíveis.
- **Boss Raid Cooperativa (Até 5 Jogadores):** Arena dedicada onde o jogador é teletransportado e pode parear com amigos ou outros jogadores em equipes de **até 5 pessoas** para enfrentar um **Boss de Raid** com vida e atributos imensos.
- **Recompensa de Raid:** Ao derrotar o Boss da Raid, a equipe recebe uma premiação grande *(recompensa exata definida apenas quando o jogo estiver praticamente completo)*.
- **Sistema de Trocas (Trading com Tokens):** Os jogadores podem trocar cartas entre si, porém cada troca exige **Tokens de Troca** para evitar desequilíbrios na progressão (como veteranos doando cartas raríssimas livremente para iniciantes). Os tokens custam uma quantia bem alta de moedas de ouro do jogo ou podem ser comprados com Robux.

## 9. Câmera, Direção de Arte, UI e Áudio
- **Câmera Oficial:** **Terceira pessoa padrão** do Roblox (permite visibilidade ampla da base e movimentação fluida estilo *Brotato* com bases abertas no topo).
- **Direção de Arte, Público-alvo e Áudio:** *(A definir na etapa de polimento final)*.

## 10. Monetização e Retenção
- **Moeda / Pacotes com Robux:** Compra de moeda do jogo (ou moeda premium) com Robux e/ou compra direta de **pacotes avançados** (ex.: *Pacote Ultimate*), que possuem chance muito maior de dropar cartas de anime de alta raridade.
- **Gamepass de Bônus de Moedas (2x Ouro / +100%):** Passe permanente (ex.: ~100 Robux, valor a calibrar) que dobra a quantidade de moedas de ouro ganhas por monstro abatido nas ondas.
- **Roleta Sazonal (Giros Pagos):** Além do giro gratuito periódico, o jogador pode comprar giros extras na Roleta Sazonal por uma quantia X de Robux quantas vezes quiser.
- **Tokens de Troca (Trading):** Venda de Tokens de Troca por Robux (como alternativa ao custo alto em moedas de ouro).
- **Conveniência e Qualidade de Vida (Sugestões):**
  - *Multi-Open / Abertura Rápida* de pacotes (abrir 3x ou 10x de uma vez).
  - *Auto-Fusão* (fundir automaticamente 3 cartas repetidas).
  - *Expansão de Inventário* de cartas e *Luck Boost* (bônus temporário de sorte nos pacotes).
- **Equilíbrio Free-to-Play:** Pacotes mais raros e cartas fortes também podem ser alcançados jogando (acumulando moedas de ouro nas waves) e pelo **sistema de *pity*** após X pacotes abertos.
- **Missões Diárias e Desafios:** Tarefas recorrentes (ex.: sobreviver a X ondas, derrotar Y monstros, abrir pacotes) para recompensar ouro/pacotes e manter o engajamento diário.
- **Passe de Batalha Sazonal (Grátis + Pago):**
  - *Trilha Grátis:* Mais simples, com menos prêmios e exige mais tempo de jogo para completar.
  - *Trilha Paga (Premium):* Recompensas melhores, prêmios sazonais e possíveis **cartas únicas/exclusivas** daquela temporada.
