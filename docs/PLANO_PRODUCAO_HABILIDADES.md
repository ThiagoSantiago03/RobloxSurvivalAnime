# Plano de produção · habilidades das 50 cartas

**Proposta para revisão por Thiago e Léo.** Este documento detalha a habilidade base, duas opções de evolução e a família de implementação de cada carta. O [diagnóstico do catálogo existente](PROPOSTA_HABILIDADES_E_BUILDS.md) registra o estado observado no Studio. Valores qualitativos servem de referência para a primeira rodada de balanceamento. Nenhuma habilidade é considerada implementada só por ter nome ou VFX.

## Fluxo de produção aprovado

| Ordem | Entrega | Quando está pronta |
|---|---|---|
| 1 · Habilidades base | Criar a habilidade específica de cada um dos 50 personagens, tomando os golpes e comportamentos dos animes como referência. Implementar primeiro os gatilhos, alvos, trajetórias, estados, dano e resposta dos inimigos. Usar feedback provisório durante os testes. | Cada carta funciona no Comum e pode ser testada em uma build de cinco. O comportamento reconhecível acontece no servidor. |
| 2 · Cartas de nível | Criar as opções exibidas ao subir de nível na run. Implementar as duas evoluções previstas por carta e as opções gerais. A interface informa a habilidade afetada e o que muda. | O draft oferece três opções válidas, aplica a escolha certa, mantém o AFK e limpa evoluções ao encerrar. As melhorias são testadas em combinações de cinco cartas. |
| 3 · Animações específicas | Animar o efeito de cada golpe a partir da referência do anime. O efeito surge próximo ao avatar, como no Gatling do Luffy. Sincronizar feixes, projéteis, partículas e som com os eventos de combate, mantendo a locomoção normal do avatar. | O jogador reconhece quem lançou, para onde foi o golpe e quando ele acertou. O visual continua legível quando várias cartas ativam juntas. |
| 4 · Balanceamento | Calibrar dano, recarga, alcance, proteção, controle, raridades e frequência das evoluções depois de testar as habilidades com sua apresentação. | Builds de horda, elite e sobrevivência são comparadas no desktop até a Wave 10. Registrar resultados de uma e duas runs simultâneas. |

Esta é a ordem do projeto. As cinco evoluções já implementadas ficam como piloto do fluxo. A próxima entrega retoma a etapa 1. Os valores usados para tornar as habilidades testáveis são provisórios até a etapa 4.

## 1. Fechar a habilidade base de cada carta

Cada carta ocupa um dos cinco slots. Ofensiva, Defensiva e Buff expressam seu papel. Distância, arco e área descrevem alcance ou geometria. Passivas e reações são formas de ativação. A carta já funciona no tier Comum. Raridade ajusta parâmetros de potência dentro dos tetos de cada efeito. O balanceamento parte das cartas Comuns antes de comparar tiers.

## 2. Definir as escolhas por nível

As duas evoluções por carta são candidatas ao draft, não recompensas simultâneas. Elas só entram no sorteio se a habilidade estiver equipada e o efeito puder mudar um parâmetro ainda disponível. Na primeira rodada, cada evolução específica pode ser adquirida uma vez por run. As duas podem coexistir quando modificam propriedades diferentes. O rótulo mostra qual carta muda e o valor atual e resultante onde houver um número relevante. O efeito termina com a run.

| Carta | Papel principal | Habilidade base proposta | Evolução A | Evolução B | Família |
|---|---|---|---|---|---|
| Goku | Ofensiva · elites | Dispara um feixe em linha reta que para no primeiro inimigo. Atravessar, obtida no draft, permite atingir o segundo inimigo na mesma linha. | Atravessar: 1 → 2 alvos na mesma linha | Feixe largo: aumenta largura sem aumentar o teto | Linha |
| Naruto | Ofensiva · aproximação | Rasengan de curto alcance explode no contato e empurra inimigos comuns para longe do jogador. | Impacto maior: aumenta o raio no ponto de contato | Recuo: amplia o empurrão em comuns | Impacto |
| Luffy | Ofensiva · multiacerto | Rajada frontal de golpes curtos. Os impactos compartilham um teto de ativações de efeitos por lançamento. | Rajada longa: adiciona um golpe, preservando o limite de ativações | Leque aberto: aumenta o ângulo frontal | Arco |
| Gojo | Ofensiva · agrupamento | Esfera lenta puxa inimigos comuns próximos do trajeto e explode no fim. Chefes recebem dano sem deslocamento. | Atração ampla: aumenta o raio de puxão em comuns | Percurso longo: aumenta a distância antes da explosão | Projétil |
| Tanjiro | Ofensiva · varredura | Varre um arco largo à frente e aplica Queimadura no último corte. | Brasa duradoura: acrescenta um pulso de Queimadura | Arco amplo: aumenta a cobertura lateral | Arco |
| Vegeta | Ofensiva · elites | Carrega um disparo concentrado em um corredor estreito; recompensa alinhar um alvo durável durante a carga. | Carga rápida: reduz a preparação do disparo | Núcleo dourado: reforça o primeiro alvo dentro do corredor | Linha |
| Gohan | Defensiva · reação | Ao sofrer dano, Masenko repele inimigos próximos com recarga própria. Abre espaço e não cancela o dano recebido. | Masenko amplo: aumenta o raio do contra-ataque | Reação rápida: reduz intervalo entre reações | Reação |
| Piccolo | Ofensiva · perfuração | Linha estreita. Atinge até dois inimigos alinhados com dano integral por alvo. | Perfuração extra: 2 → 3 alvos | Foco: aumenta o alcance e estreita a linha | Linha |
| Frieza | Ofensiva · hordas | Marca uma região e detona após atraso. Premia prender inimigos na área antes do impacto. | Detonação rápida: reduz o aviso até a explosão | Supernova ampla: aumenta o raio sem antecipar o impacto | Zona |
| Trunks | Defensiva · guarda | Alterna um corte curto com uma janela breve de redução do próximo golpe recebido. | Guarda longa: estende a janela do próximo bloqueio | Corte largo: aumenta o arco do golpe que abre a guarda | Arco + proteção |
| Sasuke | Ofensiva · finalização | Chidori atinge o alvo à frente sem mover o jogador e causa dano adicional se ele estiver com vida baixa. | Execução precoce: eleva o limiar do bônus de finalização | Chidori longo: aumenta o alcance da faixa | Linha |
| Kakashi | Buff · preparação | Marca a ameaça mais próxima. O próximo acerto de outra carta consome a Marca para um bônus limitado. | Marca duradoura: estende o prazo de consumo | Impacto marcado: reforça o bônus do próximo acerto elegível | Marca |
| Itachi | Ofensiva · zona | Cria uma mancha de chamas negras no chão. Inimigos que cruzam a mancha recebem Queimadura. | Chamas persistentes: estende a duração da zona | Piso ardente: aumenta o raio da zona | Zona |
| Minato | Buff · mobilidade | Concede um impulso curto de velocidade após um intervalo de deslocamento contínuo. Sem teleporte. | Passo rápido: reduz o tempo em movimento necessário | Passo longo: prolonga o impulso | Passiva |
| Madara | Ofensiva · hordas | Meteoro de recarga longa atinge a maior concentração próxima, com área de impacto visível antes da queda. | Cratera ampla: aumenta a área do impacto | Meteoro veloz: reduz o tempo até a queda | Zona |
| Zoro | Ofensiva · varredura | Três arcos simultâneos abrem um leque largo. Cada inimigo recebe apenas um impacto por lançamento. | Leque amplo: aumenta o ângulo coberto | Corte longo: aumenta alcance dos arcos sem duplicar acertos | Arco |
| Sanji | Ofensiva · pressão | Chutes sucessivos focam um alvo em curta distância. O último aplica Queimadura se o alvo continuar ao alcance. | Cinzas: adiciona um pulso à Queimadura do último chute | Sequência firme: aumenta o alcance de confirmação do último chute | Arco |
| Ace | Ofensiva · corredor | Punho flamejante percorre uma faixa e deixa um rastro breve de Queimadura. | Rastro largo: aumenta a cobertura lateral | Rastro duradouro: estende a zona de Queimadura | Linha + zona |
| Law | Buff · marca coletiva | Abre uma zona que aplica Marca a um número limitado de inimigos. Ataques das demais cartas aproveitam a preparação. | Sala ampla: aumenta a área de aplicação | Marca múltipla: aumenta o teto de alvos marcados em um | Marca |
| Shanks | Ofensiva · oportunista | Onda cortante tem bônus contra alvos sob Lentidão, sem remover o efeito. | Pressão contínua: melhora o bônus contra alvos lentos | Onda larga: aumenta a largura do corte | Linha |
| Yuji | Ofensiva · impacto | A cada terceiro Kokusen, o golpe produz um impacto reforçado. Contador visível e reiniciado com a run. | Ritmo de impacto: golpe reforçado a cada 2 ativações em vez de 3 | Impacto amplo: aumenta o raio do golpe reforçado | Impacto |
| Megumi | Ofensiva · dispersão | Nue lança uma descarga que salta entre inimigos distintos; perde força em cada salto. | Salto extra: adiciona um alvo distinto | Condutividade: reduz a perda de força por salto | Corrente |
| Sukuna | Ofensiva · zona pessoal | Cria uma zona breve de cortes ao redor do jogador. A área acompanha o movimento enquanto durar. | Santuário largo: aumenta o raio acompanhado pelo jogador | Ritual longo: estende a duração mantendo intervalo entre cortes | Zona |
| Yuta | Defensiva · barreira | Rika cria um escudo temporário. Se for quebrado por dano inimigo, libera um disparo de resposta em alcance curto. | Barreira firme: aumenta a absorção | Rebote longo: aumenta o alcance da resposta ao rompimento | Proteção |
| Nobara | Ofensiva · propagação | O prego consome Marca no alvo principal para emitir uma onda de dano secundário, sem reaplicar a Marca. | Ressonância ampla: aumenta o raio do pulso secundário | Ressonância forte: melhora o dano do pulso sem disparar nova reação | Marca |
| Nezuko | Defensiva · recuperação | Quando a vida cai abaixo do limiar, cura uma fração da vida perdida e abre espaço com uma explosão curta. Recarga longa. | Recuperação maior: aumenta a cura dentro do teto | Chama protetora: aumenta o raio da explosão defensiva | Reação |
| Zenitsu | Ofensiva · velocidade | Uma sequência rápida de cortes percorre uma faixa estreita, sem deslocar o jogador. Favorece reposicionamento para alinhar alvos. | Faixa longa: aumenta o comprimento sem mudar a posição do jogador | Sequência rápida: reduz o intervalo entre os cortes do mesmo lançamento | Linha |
| Inosuke | Ofensiva · pressão lateral | Duas lâminas cobrem lados opostos do jogador, útil contra flancos que a varredura frontal não alcança. | Flanco aberto: aumenta o ângulo dos dois arcos laterais | Presas longas: aumenta o alcance lateral | Arco |
| Rengoku | Ofensiva · impacto em área | Libera uma onda de fogo e ganha dano adicional contra inimigos já sob Queimadura, com teto por lançamento. | Eco de brasas: reforça o bônus contra alvo já queimando | Onda quente: aumenta o raio sem aplicar Queimadura nova | Impacto |
| Giyu | Defensiva · interceptação | Calmaria bloqueia projéteis comuns que cruzam um círculo breve. Ataques de contato e golpes de chefe continuam exigindo esquiva. | Calmaria prolongada: aumenta a duração | Círculo amplo: aumenta o raio de interceptação | Proteção |
| Ichigo | Ofensiva · onda | Lâmina larga atravessa linhas de inimigos com dano decrescente por alvo, cobrindo mais largura que Piccolo. | Onda larga: aumenta a largura do corte | Fôlego do corte: reduz a perda de dano por alvo atravessado | Linha |
| Rukia | Buff · controle | Aplica Lentidão em área. Inimigos comuns muito próximos do centro ficam imóveis por um instante. | Frio persistente: aumenta a duração da Lentidão | Núcleo gelado: amplia a área central de imobilização de comuns | Zona |
| Byakuya | Ofensiva · órbita | Pétalas orbitam o jogador por um período curto e atingem quem entra no anel. Cada alvo tem intervalo próprio entre acertos. | Órbita larga: afasta o anel do jogador | Pétalas persistentes: estende a duração sem reduzir o intervalo por alvo | Zona |
| Kenpachi | Buff · risco | Com vida baixa, aumenta o dano de curta distância da build dentro de um teto. O bônus termina ao recuperar vida. | Fúria antecipada: eleva o limiar de vida que ativa a passiva | Fúria concentrada: aumenta o bônus dentro do limite | Passiva |
| Aizen | Buff · contenção | Fixa uma zona escura que reduz a velocidade de inimigos comuns e cria uma abertura para o restante da build. | Contenção ampla: aumenta a área | Pressão persistente: aumenta o tempo da zona | Zona |
| Sung Jinwoo | Ofensiva · invocação | Invoca uma sombra temporária que ataca apenas inimigos da sua arena. A carta tem limite de invocações ativas. | Sombra duradoura: estende a invocação ativa | Sombra veloz: reduz o intervalo de ataque sem aumentar o número de invocações | Invocação |
| Igris | Defensiva · reação | O guardião reduz o próximo dano de contato dentro de uma janela e contra-ataca o agressor em alcance curto. | Guarda firme: aumenta a redução do golpe de contato | Resposta longa: aumenta o alcance do contra-ataque | Reação |
| Denji | Ofensiva · sustentação | Contato contínuo da serra acumula acertos. Ao completar a sequência, recupera uma pequena fração de vida, com teto por janela. | Serra ritmada: reduz acertos necessários para cura, respeitando o teto por janela | Corte longo: aumenta a tolerância de alcance durante a sequência | Arco |
| Power | Ofensiva · pressão | Martelo faz uma explosão curta e empurra inimigos comuns nas bordas, útil para desfazer um cerco. | Martelo amplo: aumenta a área do impacto | Onda de recuo: aumenta o empurrão de comuns nas bordas | Impacto |
| Makima | Ofensiva · prioridade | Bang prioriza o alvo de maior vida máxima ao alcance, útil para focar elites em meio à horda. | Alcance de pressão: aumenta o alcance de seleção prioritária | Impacto focado: reforça o acerto contra elites e chefes | Impacto |
| Gon | Ofensiva · carga | Carrega Jajanken enquanto há alvo ao alcance. A força recompensa manter posição de risco durante a preparação. | Preparação rápida: reduz o tempo de carga | Jajanken amplo: aumenta o raio da explosão | Impacto |
| Killua | Buff · mobilidade | Ficar sem receber dano por um intervalo concede velocidade temporária, com recarga própria. | Arranque cedo: reduz o tempo sem sofrer dano necessário | Arranque longo: aumenta a duração da velocidade bônus | Passiva |
| Kurapika | Buff · alvo prioritário | Prende um inimigo comum e aplica Marca. Chefes recebem apenas a Marca sob o limite global. | Correntes longas: aumenta o alcance de seleção | Vínculo firme: prolonga a prisão de comuns, mantendo a regra de chefe | Marca |
| Deku | Ofensiva · abertura | Onda de pressão larga tem alcance médio e empurra inimigos comuns próximos. Útil para abrir um corredor de fuga. | Pressão larga: aumenta a cobertura do corredor | Recuo maior: aumenta o empurrão de comuns | Linha |
| Bakugo | Ofensiva · explosão | Detona um grupo na borda do alcance; o centro da explosão causa mais dano que a periferia. | Centro amplo: amplia a região de dano máximo | Segunda pressão: causa um pulso menor no mesmo ponto, sem repetir reações | Impacto |
| Todoroki | Buff · alternância | Alterna um lançamento de gelo que causa Lentidão e outro de fogo que aplica Queimadura. Indicador mostra a fase. | Gelo persistente: estende a Lentidão sem alterar o turno de fogo | Fogo persistente: acrescenta um pulso de Queimadura sem alterar o turno de gelo | Zona |
| Saitama | Ofensiva · explosão contra elite | Golpe de recarga longa concentra dano no primeiro alvo e libera uma onda secundária de impacto moderado. | Onda longa: aumenta alcance secundário sem duplicar o impacto principal | Impacto concentrado: aumenta o primeiro acerto e encurta a onda secundária | Impacto |
| Genos | Ofensiva · canalização | Canaliza um feixe térmico contínuo por uma janela curta. O dano cresce contra o mesmo alvo até um teto fixo. | Feixe estável: permite sustentar a canalização por mais tempo | Aquecimento rápido: atinge o teto da rampa com menos pulsos | Linha |
| Levi | Ofensiva · alvo isolado | Giro de lâminas prioriza inimigos isolados e ganha um bônus quando não há outros alvos junto ao principal. | Alvo isolado: reforça o bônus de isolamento | Giro preciso: estende o alcance de aquisição sem mudar o raio que define isolamento | Arco |
| Asta | Defensiva · proteção | Uma janela antimagia reduz o próximo dano de projétil. A carta não silencia chefes nem cancela golpes de contato. | Antimagia longa: prolonga a janela de guarda | Barreira firme: aumenta a redução do próximo projétil dentro do teto | Proteção |

### Evoluções gerais e interações entre cartas

- **Vida máxima**, **Velocidade de movimento** e **Dano direto** formam o conjunto geral inicial. Vida máxima preserva o déficit atual de HP. Velocidade usa teto junto de passivas como Minato. Dano direto não multiplica pulsos secundários ou absorção de escudo. Antes de ativar o lote, aprovar valores e limites dessas opções.
- O draft continua com três escolhas. Gerar opções únicas de chaves válidas e preencher com o conjunto geral quando faltar compatibilidade. Definir um fallback de melhorias gerais repetíveis com limites seguros para assegurar três escolhas em runs avançadas. O AFK escolhe dentre as opções exibidas.
- **Marca:** um acerto direto de outra carta consome a marca do inimigo atingido. No piloto, um lançamento recebe no máximo um bônus de Marca. Os efeitos derivados não abrem outra reação.
- **Lentidão** renova duração dentro do teto e usa o maior efeito vigente. O empurrão e a imobilização das propostas ficam restritos a comuns. **Queimadura** tem intervalo fixo entre pulsos e limite de instâncias por alvo. A primeira rodada usa uma instância renovável por alvo e jogador. Rengoku verifica se o alvo já estava queimando antes do próprio impacto.
- Testar **Goku + Kakashi + Gojo + Giyu + Minato** como build de alinhamento e proteção. Testar **Tanjiro + Rengoku + Rukia + Piccolo + Yuta** como build de horda com defesa. Cada carta precisa contribuir mesmo fora da sinergia sugerida.

## 3. Planejar a produção de jogo e de VFX

**Padrão de apresentação estilo Brotato.** As cartas ativam automaticamente. A animação pertence à habilidade, que surge perto do avatar e segue a origem, direção ou área definida no combate. O avatar mantém seu conjunto normal de locomoção e pode continuar correndo e desviando durante a ativação. O Gatling do Luffy já implementado é a referência do projeto. Feixes, golpes, escudos e invocações têm movimento próprio. Preparações e impactos são comunicados no efeito, sem animar o avatar para conjurar.

| Família | Lógica no servidor | Apresentação no cliente |
|---|---|---|
| Linha, projétil e corrente | Segmento com ordenação de alvos, projétil com tempo de viagem ou saltos entre alvos distintos. Validar alcance e arena no momento do acerto. | Beam com attachments para feixes, formas simples para projéteis e conexões breves entre alvos para saltos. |
| Arco, impacto e zona | Consulta espacial filtrada pela arena. Validar ângulo, distância, teto de alvos e intervalo por inimigo. | Trails, arcos de formas simples, círculos no chão e partículas com duração explícita. |
| Marca, proteção e reação | Acompanhar estado, origem e expiração. Resolver mitigação antes do dano final e registrar acertos elegíveis. | Indicador de Marca, pulso de barreira e confirmação visual quando o efeito protege ou é consumido. |
| Passiva e invocação | Contadores e estado por run. Invocações têm teto, dono, alvos válidos e limpeza. | Indicador discreto de passiva ativa. Sombra provisória de formas simples para validar comportamento. |

**Reuso confirmado:** Luffy e Tanjiro já têm VFX dedicados no Studio. Auditar duração, orientação e sincronização com os acertos antes de reutilizar. Para outras cartas, inventariar modelos e imagens que o projeto já tem, verificar permissão de uso e testar carregamento na experiência antes de incluí-los. Quando faltar um asset, começar com formas, luz, partículas e animação em Luau. Produzir imagem ou textura original quando a silhueta ou a leitura do golpe exigir. O efeito visual deve indicar o resultado calculado pelo servidor.

**Ficha antes de abrir cada tarefa de implementação:** habilidade e gatilho, origem do alvo, geometria, ordem de acerto, parâmetros do tier Comum, comportamento contra chefe, teto por alvo, duas evoluções, limpeza, asset existente ou produção necessária, dono e teste de aprovação. Se a ficha estiver incompleta, o card continua na etapa de design.

## Próxima entrega · habilidades base

Fazer um lote funcional por família de combate. Primeiro lote após o piloto: **Luffy, Tanjiro, Rengoku, Rukia, Piccolo e Yuta**. Entregar multiacerto, Queimadura, bônus contra alvo queimando, Lentidão, perfuração nativa e escudo. Reaproveitar esses comportamentos onde a matriz indicar e seguir com as 39 cartas restantes por família. Conferir no Studio a habilidade isolada e pelo menos uma combinação da build antes de avançar para o próximo lote.

**Thiago · Trilha A:** lógica de combate, efeitos no servidor, integração da run e testes. **Léo · Trilha B:** apresentação do catálogo, interface do draft e VFX. Agrupar código, playtest e registro do lote em uma entrega. Registrar o que foi validado no Studio e no GitHub ao fechar o lote.

## Primeiro incremento · Team Create v79

Implementados apenas Kamehameha base e Atravessar em AutoCastService e RunLevelService, com autorização de Thiago. O feixe usa meia largura provisória de 3 studs. A primeira cópia equipada de Goku recebe a evolução no slot escolhido. Quando Goku está equipado e a melhoria ainda não foi obtida, o piloto garante uma opção Atravessar e completa a mão com duas opções gerais. Os dois alvos recebem o dano normal da carta. Sem segundo alvo, o feixe continua até o alcance da carta. A apresentação usa o evento de VFX de distância existente.

Play Solo controlado com alvos artificiais e envio da escolha pelo evento do cliente: Kamehameha base atingiu um alvo; evoluído atingiu dois alinhados; terceiro e alvo lateral ilesos. Atravessar não reapareceu após a seleção, não foi oferecida sem Goku e foi limpa na nova run. Ainda pendentes o playtest orgânico da Wave 1 à 10, a validação com dois jogadores e as demais habilidades do lote. Nenhum protótipo de QA foi persistido no mapa.

## Habilidades base do lote piloto · Team Create v80

Trilha A. Kakashi marca um alvo por 3 s. O próximo acerto direto de outra carta consome a marca e recebe 25% a mais de dano. Goku pode consumir a marca no segundo alvo com Atravessar. Gojo usa o impacto em área existente e aproxima inimigos comuns em até 5 studs do centro. O puxão instantâneo é provisório para teste de jogabilidade; a trajetória da esfera ainda não foi implementada. Giyu ativa Calmaria por 0,65 s em um raio de 7 studs quando há inimigos na arena, com intervalo mínimo de 2 s. O bloqueio se aplica aos projéteis comuns identificados no servidor. Minato ganha +20% de velocidade base por 2 s após 2 s de deslocamento contínuo, com intervalo de 7 s entre ativações. Os valores são provisórios.

Play Solo controlado: Marca com Kamehameha (24 → 30), puxão de inimigo comum e chefe estável, bloqueio de projétil comum e passagem de projétil não comum, ativação da velocidade e remoção ao parar o combate. A simulação de deslocamento foi repetida com o servidor dono do avatar no teste isolado. A geometria e VFX dedicados de Gojo, o feedback específico de Marca, bloqueio e Minato, os drafts das quatro cartas e o playtest orgânico até a Wave 10 seguem pendentes. Atravessar continua sendo a evolução do piloto implementada.

## Primeiras evoluções do lote · Team Create v81

Atravessar segue em Goku. Entraram Marca duradoura (Kakashi, 3 → 5 s), Atração ampla (Gojo, +4 studs no raio de puxão, mesmo raio de dano), Calmaria prolongada (Giyu, 0,65 → 1 s) e Passo longo (Minato, 2 → 3 s de impulso). Valores de piloto. O draft sorteia uma evolução entre cartas equipadas elegíveis e completa três escolhas com opções gerais. Cada evolução fica no slot escolhido durante a run e deixa de aparecer depois da aquisição. Duplicatas do mesmo personagem não aumentam sua chance no sorteio.

Play Solo controlado confirmou oferta compatível, três opções, aplicação no slot, ausência de repetição e reset para as cinco cartas. A verificação foi pelo estado do servidor; a medição em combate de cada efeito evoluído segue pendente, assim como opções secundárias, VFX específicos e a run até a Wave 10.

## Produção em lotes de cinco · Team Create v82

Etapa 1. Lote 1: Goku, Kakashi, Gojo, Giyu e Minato (piloto). Lote 2: Luffy, Tanjiro, Rengoku, Rukia e Piccolo. Dez cartas com comportamento base específico em teste. A regra atual é entregar cinco por lote. Esta fila substitui o agrupamento anterior de seis.

Luffy distribui o dano em três socos, com nova verificação frontal nos dois posteriores. Tanjiro atinge um arco e renova uma queimadura com pulsos de meio segundo. Rengoku ganha 25% de dano no impacto contra cada alvo queimando. Rukia reduz a velocidade dos comuns em área, com breve imobilização no centro. Piccolo atravessa dois alvos alinhados desde a base. Estes valores são provisórios. Reuso dos eventos de VFX existentes e locomoção livre.

Play Solo controlado com alvos artificiais no mesmo teste: Luffy totalizou 20 de dano em sequência; Piccolo acertou dois alinhados e poupou o lateral; Tanjiro poupou o alvo atrás e aplicou dano periódico; o golpe de Rengoku passou de 31 para 39 contra alvo queimando; Rukia imobilizou o centro, reduziu a velocidade na borda, preservou a velocidade do chefe e restaurou a dos comuns ao encerrar. Playtest orgânico e simultâneo permanecem pendentes.

| Lote pendente | Cartas |
|---|---|
| 7 | Inosuke, Ichigo, Byakuya, Kenpachi, Aizen |
| 8 | Sung Jinwoo, Igris, Denji, Power, Makima |
| 9 | Gon, Killua, Kurapika, Deku, Bakugo |
| 10 | Todoroki, Saitama, Genos, Levi, Asta |

## Lote 3 · Team Create v83

Naruto (Rasengan de contato, impacto em área e recuo de comuns), Vegeta (carga de 0,55 s, corredor fixo, dano reduzido após o primeiro alvo), Gohan (Masenko defensivo acionado por perda de vida, com recuo de comuns próximos), Frieza (zona fixada no lançamento e detonação após 0,8 s) e Trunks (corte que abre guarda de 0,75 s, consumida no primeiro impacto do EnemyAIService para reduzir seu dano pela metade). Parâmetros provisórios, apresentação genérica e movimento livre. A guarda cobre golpes de contato e projéteis encaminhados pelo EnemyAIService.

Play Solo controlado com alvos artificiais verificou as cinco cartas: Rasengan repeliu comuns e preservou a posição do chefe, Vegeta acertou dois alvos alinhados após carregar, Frieza atingiu quem permaneceu na zona e permitiu escapar, Gohan só retaliou após perder vida, e Trunks reduziu apenas o primeiro de dois impactos. Restam 35 habilidades base. Balanceamento, animações finais, teste orgânico e multiplayer permanecem pendentes.

## Lote 4 · Team Create v84

Sasuke: Chidori causa +50% contra alvo com até 30% de vida. Itachi: Amaterasu mantém uma zona fixa por 2 s que aplica e renova Queimadura em quem entra. Madara: meteoro com aviso de 1 s sobre o inimigo ao alcance com maior concentração de vizinhos, desempate pela distância ao jogador. Zoro: cobertura frontal ampla dos três cortes, um acerto por inimigo por lançamento. Sanji: três chutes no alvo inicial; o último aplica Queimadura se acertar. Todos usam valores provisórios, com locomoção do avatar livre.

Play Solo controlado: Chidori causou 25 ou 38 conforme a vida; inimigo entrando tarde na zona recebeu Queimadura; meteoro atingiu três inimigos agrupados e poupou o mais próximo isolado; Zoro acertou frente e flancos uma vez e poupou a retaguarda; Sanji aplicou Queimadura na sequência completa e não queimou o alvo que escapou após o primeiro chute. Total: 20/50 habilidades base em teste. Animações finais e balanceamento ficam para etapas posteriores.

## Lote 5 · Team Create v85

Ace causa dano em linha e deixa um corredor incendiário por 1 s. Law marca até três alvos próximos por 3 s; cada lançamento ofensivo pode consumir uma Marca. Shanks varre uma linha e causa 30% a mais contra alvos sob Lentidão. Yuji reforça cada terceira ativação do slot com dano em área, mostra a contagem no número de dano e reinicia o contador a cada run. Megumi atinge um alvo inicial e até dois vizinhos distintos com redução de 30% por salto. Parâmetros de piloto. As animações finais e a calibragem continuam em etapas posteriores.

Play Solo controlado validou entrada tardia no rastro, Marca de Law consumida uma vez pela onda de Shanks, bônus contra alvo resfriado por Rukia, terceiro Kokusen com impacto lateral e reinício do contador, e corrente atingindo três alvos distintos e poupando o quarto. 25 de 50 habilidades base em teste.

## Lote 6 · Team Create v86

Sukuna: três pulsos em zona móvel. Yuta: escudo temporário de 18 pontos no fluxo EnemyAIService, com disparo reativo próximo após ruptura. Nobara: consome Marca no alvo e propaga dano sem gerar reações adicionais. Nezuko: abaixo ou até 35% de vida, recupera 25% da vida perdida e explode perto do avatar, com recuo em inimigos comuns e recarga de 12 s. Zenitsu: três cortes em faixa estreita sem mover o jogador. Parâmetros provisórios.

Play Solo controlado confirmou o limite da zona de Sukuna, absorção e disparo de Yuta, propagação de Nobara com Marca de Law, cura e dano de Nezuko e dano de Zenitsu aos alvos alinhados com exclusão do lateral. 30/50 habilidades base em teste. O deslocamento por recuo de Nezuko e o acompanhamento da zona durante movimento não foram medidos nessa sessão. Arte final e balanceamento seguem nas etapas posteriores.
