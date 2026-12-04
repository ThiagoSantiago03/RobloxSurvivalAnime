# Habilidades e builds · proposta para as 50 cartas

Auditoria no Roblox Studio em Edit em 04/12/2026, Place 99560341100249. Proposta preliminar para revisão conjunta. Os efeitos propostos abaixo ainda não foram implementados. O catálogo atual continua como referência de nomes e IDs.

Para a matriz revisada de habilidades base, evoluções de nível e ordem de implementação, consulte o [plano de produção das 50 cartas](PLANO_PRODUCAO_HABILIDADES.md).

## O que existe hoje

- 50/50 cartas têm nome de habilidade, parâmetros e autoataque cadastrado. São 20 Melee, 16 Ranged e 14 AoE.
- O AutoCast procura o inimigo mais próximo ao alcance. Melee e Ranged aplicam dano ao alvo escolhido. AoE aplica dano aos inimigos no raio em torno desse alvo. A descrição de uma carta pode mencionar perfuração, queimadura ou congelamento sem que o AutoCast execute esse efeito.
- O roteador encontrado registra VFX dedicados para Gomu Gatling e Hinokami Kagura. São dois efeitos audiovisuais de habilidade, sem comportamento de combate exclusivo implementado nesse caminho. As demais cartas usam a apresentação genérica.
- O caminho de cartas auditado não distingue cartas passivas, defensivas ou de suporte. Modificadores já existentes no draft são buffs da run.

## Proposta de regras

1. Cada carta tem um papel principal e um gatilho legível. Ofensivas lançam automaticamente com alvo válido, defensivas respondem a dano ou abrem janelas de proteção, suportes preparam inimigos e passivas usam condição ou estado da run. Todas ocupam um dos cinco slots.
2. Usar inicialmente três efeitos compartilhados: **Marca**, consumida por um próximo acerto de outra carta, **Lentidão**, que controla distância, e **Queimadura**, que causa dano em pulsos. Bosses recebem dano e Marcas dentro de limites próprios. Travar ou empurrar bosses fica fora da primeira rodada.
3. Cada efeito tem origem, duração, limite e política explícita de renovação. Acertos secundários de sinergia não disparam novas reações. Estado de buffs, contadores e invocações pertence à run e é limpo no encerramento.
4. Raridade melhora potência ou frequência dentro de tetos por efeito. Gatilhos, formatos e condições já existem no Comum. Drafts ampliam escolhas ao oferecer melhorias que aproveitam o kit equipado. Os números e a curva por tier ficam para playtest.
5. Aliados e inimigos de outras bases ficam fora do alcance da build. O servidor resolve alvos, dano, escudos e estados. HUD e VFX mostram o gatilho, o que aconteceu e a recarga quando ela for relevante.

## Como a habilidade evolui durante a run

A carta equipada ocupa um dos cinco slots e concede um comportamento base completo. As categorias principais são **Ofensiva**, **Defensiva** e **Buff**. Suporte, controle e passivas entram no grupo Buff quando esse é o papel principal. **À distância**, corpo a corpo e área descrevem alcance ou formato. Uma carta pode ser ofensiva à distância, e uma defesa também pode responder a projéteis. Passivo descreve o gatilho, não o papel principal.

A escolha por nível concede uma **melhoria temporária da run**. Ela pode modificar uma habilidade equipada compatível ou melhorar um atributo do jogador. Não ocupa slot nem altera a carta na coleção. A raridade continua sendo progressão da carta, com potência e frequência calibradas separadamente das transformações do draft.

| Habilidade base | Melhoria por nível | Consequência no combate |
|---|---|---|
| Goku · Kamehameha percorre uma linha reta e para no primeiro inimigo | Atravessar · Kamehameha | Atinge o primeiro inimigo, continua na mesma linha dentro do alcance original e para no segundo. Sem segundo alvo, o feixe segue até o limite do alcance. Cada inimigo é atingido uma vez por lançamento. |
| Giyu · Calmaria bloqueia projéteis comuns numa janela curta | Calmaria prolongada | A janela de proteção dura mais. Ataques de contato e golpes de chefe continuam exigindo esquiva. |
| Kakashi · Marca prepara um alvo para a próxima carta ofensiva | Marca duradoura | A Marca permanece disponível por mais tempo e ainda é consumida uma vez. A melhoria ganha valor se a build tem golpes mais lentos. |
| Qualquer build | Vida máxima | Ajuda a sobreviver sem depender de uma habilidade específica e serve como alternativa a evoluções direcionadas. |

**Atravessar** altera o número de alvos em um trajeto. Só entra no sorteio para habilidades que declaram essa compatibilidade. Um feixe que já perfura por identidade, como a proposta de Piccolo, tem sua própria regra e seu próprio teto. Uma explosão, escudo ou buff passivo não recebe essa melhoria. O texto do draft deve nomear a habilidade afetada e mostrar o antes e depois, por exemplo, **Kamehameha · alvos máximos 1 → 2**. Se duas habilidades forem elegíveis, cada opção indica seu alvo exato.

### Como as cartas interagem entre si

- **Controle e geometria.** Um puxão de Gojo pode ajudar a colocar inimigos na linha de Goku. Com Atravessar, o segundo deles também pode ser atingido. O feixe mantém a direção escolhida no disparo.
- **Preparação e finalização.** Se Kakashi marcar o segundo inimigo, o Kamehameha melhorado pode consumir a Marca nele. Marca é avaliada por inimigo atingido, e o dano bônus não gera um novo disparo ou uma nova Marca.
- **Proteção e posicionamento.** Calmaria abre uma janela para o jogador alinhar o feixe contra inimigos que disparam de longe. O valor dessa defesa existe mesmo sem alterar o dano do Kamehameha.
- **Identidade própria.** Piccolo pode começar com perfuração, enquanto Goku começa com um único alvo e pode evoluir durante a run. Os dois continuam diferentes pelo alcance, largura, recarga e forma de evolução, a calibrar no teste.

### Regras do draft e primeiro teste

O draft continua a oferecer três opções por nível. A montagem das opções considera slots equipados, compatibilidade e limites já alcançados. Deve haver uma opção geral válida quando a seleção comportar, com melhorias gerais completando a mão quando faltarem opções específicas. A mesma melhoria não deve aparecer duplicada na mesma escolha. Mantém-se a resolução entre ondas e a escolha AFK entre as opções efetivamente exibidas.

O servidor calcula a habilidade pela sequência **carta base → melhorias da run → alvos atingidos → efeitos e reações por alvo**. As melhorias específicas pertencem à habilidade no slot daquela run. Ao encerrar ou morrer, elas são limpas junto com os demais buffs temporários.

A primeira prova deve usar Goku em quatro situações: dois inimigos alinhados sem evolução, os mesmos dois com Atravessar, um inimigo fora da linha e um segundo alvo com Marca. Confirmar também que Atravessar não aparece sem carta compatível, não persiste na próxima run e não afeta outra arena. Valores de dano, chance no draft e evoluções acima de um alvo extra ficam provisórios.

## Catálogo preliminar

| Personagem | Hoje · habilidade cadastrada | Proposta · papel | Proposta · efeito distintivo |
|---|---|---|---|
| Goku | Kamehameha · Ranged | Ofensiva · elites | Dispara um feixe em linha reta que para no primeiro inimigo. Atravessar, obtida no draft, permite atingir o segundo inimigo na mesma linha. |
| Naruto | Rasengan · Melee | Ofensiva · aproximação | Rasengan de curto alcance explode no contato e empurra inimigos comuns para longe do jogador. |
| Luffy | Gomu Gatling · Melee + VFX dedicado | Ofensiva · multiacerto | Rajada frontal de golpes curtos. Os impactos compartilham um teto de ativações de efeitos por lançamento. |
| Gojo | Vazio Roxo · AoE | Ofensiva · agrupamento | Esfera lenta puxa inimigos comuns próximos do trajeto e explode no fim. Chefes recebem dano sem deslocamento. |
| Tanjiro | Hinokami Kagura · Melee + VFX dedicado | Ofensiva · varredura | Varre um arco largo à frente e aplica Queimadura no último corte. |
| Vegeta | Final Flash · Ranged | Ofensiva · elites | Carrega um disparo concentrado em um corredor estreito; recompensa alinhar um alvo durável durante a carga. |
| Gohan | Masenko · Ranged | Defensiva · reação | Ao sofrer dano, Masenko repele inimigos próximos com recarga própria. Abre espaço e não cancela o dano recebido. |
| Piccolo | Makankosappo · Ranged | Ofensiva · perfuração | Disparo estreito atravessa alvos alinhados sem perder força; tem limite de alvos por lançamento. |
| Frieza | Supernova · AoE | Ofensiva · hordas | Marca uma região e detona após atraso. Premia prender inimigos na área antes do impacto. |
| Trunks | Burning Attack · Melee | Defensiva · guarda | Alterna um corte curto com uma janela breve de redução do próximo golpe recebido. |
| Sasuke | Chidori · Melee | Ofensiva · finalização | Chidori atinge o alvo à frente sem mover o jogador e causa dano adicional se ele estiver com vida baixa. |
| Kakashi | Kamui Raikiri · Ranged | Suporte · preparação | Marca a ameaça mais próxima. O próximo acerto de outra carta consome a Marca para um bônus limitado. |
| Itachi | Amaterasu · AoE | Ofensiva · zona | Cria uma mancha de chamas negras no chão. Inimigos que cruzam a mancha recebem Queimadura. |
| Minato | Hiraishin · Melee | Passiva · mobilidade | Concede um impulso curto de velocidade após um intervalo de deslocamento contínuo. Sem teleporte. |
| Madara | Tengai Shinsei · AoE | Ofensiva · hordas | Meteoro de recarga longa atinge a maior concentração próxima, com área de impacto visível antes da queda. |
| Zoro | Santoryu Onigiri · Melee | Ofensiva · varredura | Três arcos simultâneos abrem um leque largo. Cada inimigo recebe apenas um impacto por lançamento. |
| Sanji | Diable Jambe · Melee | Ofensiva · pressão | Chutes sucessivos focam um alvo em curta distância. O último aplica Queimadura se o alvo continuar ao alcance. |
| Ace | Hiken · Ranged | Ofensiva · corredor | Punho flamejante percorre uma faixa e deixa um rastro breve de Queimadura. |
| Law | Gamma Knife · AoE | Suporte · marca coletiva | Abre uma zona que aplica Marca a um número limitado de inimigos. Ataques das demais cartas aproveitam a preparação. |
| Shanks | Kamusari · Ranged | Ofensiva · oportunista | Onda cortante tem bônus contra alvos sob Lentidão, sem remover o efeito. |
| Yuji | Kokusen · Melee | Ofensiva · impacto | A cada terceiro Kokusen, o golpe produz um impacto reforçado. Contador visível e reiniciado com a run. |
| Megumi | Nue Relâmpago · Ranged | Ofensiva · dispersão | Nue lança uma descarga que salta entre inimigos distintos; perde força em cada salto. |
| Sukuna | Santuário Malevolente · AoE | Ofensiva · zona pessoal | Cria uma zona breve de cortes ao redor do jogador. A área acompanha o movimento enquanto durar. |
| Yuta | Rika Beam · Ranged | Defensiva · barreira | Rika cria um escudo temporário. Se for quebrado por dano inimigo, libera um disparo de resposta em alcance curto. |
| Nobara | Ressonância · Ranged | Ofensiva · propagação | O prego consome Marca no alvo principal para emitir uma onda de dano secundário, sem reaplicar a Marca. |
| Nezuko | Sangue Explosivo · AoE | Defensiva · recuperação | Quando a vida cai abaixo do limiar, cura uma fração da vida perdida e abre espaço com uma explosão curta. Recarga longa. |
| Zenitsu | Hekireki Issen · Melee | Ofensiva · velocidade | Uma sequência rápida de cortes percorre uma faixa estreita, sem deslocar o jogador. Favorece reposicionamento para alinhar alvos. |
| Inosuke | Presas Serrilhadas · Melee | Ofensiva · pressão lateral | Duas lâminas cobrem lados opostos do jogador, útil contra flancos que a varredura frontal não alcança. |
| Rengoku | Nona Forma: Rengoku · AoE | Ofensiva · impacto em área | Libera uma onda de fogo e ganha dano adicional contra inimigos já sob Queimadura, com teto por lançamento. |
| Giyu | Calmaria · Melee | Defensiva · interceptação | Calmaria bloqueia projéteis comuns que cruzam um círculo breve. Ataques de contato e golpes de chefe continuam exigindo esquiva. |
| Ichigo | Getsuga Tensho · Ranged | Ofensiva · onda | Lâmina larga atravessa linhas de inimigos com dano decrescente por alvo, cobrindo mais largura que Piccolo. |
| Rukia | Hakka no Togame · AoE | Suporte · controle | Aplica Lentidão em área. Inimigos comuns muito próximos do centro ficam imóveis por um instante. |
| Byakuya | Senbonzakura · AoE | Ofensiva · órbita | Pétalas orbitam o jogador por um período curto e atingem quem entra no anel. Cada alvo tem intervalo próprio entre acertos. |
| Kenpachi | Nozarashi · Melee | Passiva · risco | Com vida baixa, aumenta o dano de curta distância da build dentro de um teto. O bônus termina ao recuperar vida. |
| Aizen | Kurohitsugi · AoE | Suporte · contenção | Fixa uma zona escura que reduz a velocidade de inimigos comuns e cria uma abertura para o restante da build. |
| Sung Jinwoo | Domínio do Monarca · AoE | Ofensiva · invocação | Invoca uma sombra temporária que ataca apenas inimigos da sua arena. A carta tem limite de invocações ativas. |
| Igris | Lâmina Carmesim · Melee | Defensiva · reação | O guardião reduz o próximo dano de contato dentro de uma janela e contra-ataca o agressor em alcance curto. |
| Denji | Motosserra Furiosa · Melee | Ofensiva · sustentação | Contato contínuo da serra acumula acertos. Ao completar a sequência, recupera uma pequena fração de vida, com teto por janela. |
| Power | Martelo de Sangue · Melee | Ofensiva · pressão | Martelo faz uma explosão curta e empurra inimigos comuns nas bordas, útil para desfazer um cerco. |
| Makima | Bang! · Ranged | Ofensiva · prioridade | Bang prioriza o alvo de maior vida máxima ao alcance, útil para focar elites em meio à horda. |
| Gon | Jajanken: Pedra · Melee | Ofensiva · carga | Carrega Jajanken enquanto há alvo ao alcance. A força recompensa manter posição de risco durante a preparação. |
| Killua | Kanmuru · Melee | Passiva · mobilidade | Ficar sem receber dano por um intervalo concede velocidade temporária, com recarga própria. |
| Kurapika | Correntes de Julgamento · Ranged | Suporte · alvo prioritário | Prende um inimigo comum e aplica Marca. Chefes recebem apenas a Marca sob o limite global. |
| Deku | Delaware Detroit · Ranged | Ofensiva · abertura | Onda de pressão larga tem alcance médio e empurra inimigos comuns próximos. Útil para abrir um corredor de fuga. |
| Bakugo | Howitzer Impact · AoE | Ofensiva · explosão | Detona um grupo na borda do alcance; o centro da explosão causa mais dano que a periferia. |
| Todoroki | Gelo e Fogo · AoE | Suporte · alternância | Alterna um lançamento de gelo que causa Lentidão e outro de fogo que aplica Queimadura. Indicador mostra a fase. |
| Saitama | Soco Sério · Melee | Ofensiva · explosão contra elite | Golpe de recarga longa concentra dano no primeiro alvo e libera uma onda secundária de impacto moderado. |
| Genos | Incinerar · Ranged | Ofensiva · canalização | Canaliza um feixe térmico contínuo por uma janela curta. O dano cresce contra o mesmo alvo até um teto fixo. |
| Levi | Giro DMT · Melee | Ofensiva · alvo isolado | Giro de lâminas prioriza inimigos isolados e ganha um bônus quando não há outros alvos junto ao principal. |
| Asta | Divisor Negro · Ranged | Defensiva · proteção | Uma janela antimagia reduz o próximo dano de projétil. A carta não silencia chefes nem cancela golpes de contato. |

## Builds para testar

| Build | Cinco cartas | O que precisa aparecer no teste |
|---|---|---|
| Horda em corredor | Rukia, Ace, Rengoku, Levi, Giyu | Controle dá tempo para as chamas. Levi cobre inimigos que escapam e Giyu cria janela contra projéteis. |
| Foco em elite | Kakashi, Vegeta, Makima, Zoro, Yuta | Marca abre uma janela de dano concentrado. Zoro cobre a aproximação e Yuta protege durante a carga. |
| Sobrevivência em movimento | Minato, Igris, Piccolo, Byakuya, Kurapika | Mobilidade e guarda dão tempo para alinhar perfuração, atacar a ameaça marcada e controlar perseguidores. |

## Primeira rodada de implementação

- **Thiago, Trilha A** propõe o contrato de gatilhos e efeitos no servidor, testa a run desktop, o isolamento das arenas e as transições de draft e chefe.
- **Léo, Trilha B** revisa seleção de cartas, dados do catálogo, descrições, feedback no Index/HUD e VFX. Mudanças no contrato são combinadas entre as duas trilhas.
- Começar pela prova de **Goku, Atravessar e Marca de Kakashi**. Depois testar **Luffy, Tanjiro, Rengoku, Giyu, Rukia e Minato**. Quatro ou cinco cartas equipadas bastam para observar multiacerto, Queimadura, interação condicional, defesa, controle, Marca e passiva. Usar cartas Comuns primeiro e repetir com raridades distantes.
- Medir ondas 1–9 e chefe da 10 com builds diferentes. Registrar dano por carta, dano bloqueado, tempo de controle, duração da onda de chefe e clareza de gatilhos. Testar limpeza ao morrer ou reiniciar, prevenção de reações em cadeia e isolamento de duas runs. Só então expandir o catálogo em lotes.
