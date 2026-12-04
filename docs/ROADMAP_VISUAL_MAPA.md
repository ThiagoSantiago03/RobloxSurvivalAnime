# Roadmap visual · Santuários da montanha

**Place** Sobrevivência de Anime · `99560341100249`  
**Estado** Planejado · Desktop · Referência técnica Team Create v55  
**Escopo** Cenário, navegação e leitura de ondas comuns. Chefes, efeitos de entrada de chefe e mobile ficam para etapas futuras.

## Caminho crítico

```mermaid
flowchart TD
    R["Registrar Base 1 atual"] --> A["Base 1 · piso, portal e ruínas"]
    A --> T{"Onda comum legível?"}
    T -->|Ajustar| A
    T -->|Sim| H["Hub · praça, mercado e caminho"]
    H --> N{"Percurso claro e loja integrada?"}
    N -->|Ajustar| H
    N -->|Sim| E["Aplicar nas outras sete bases"]
    E --> V{"Duas runs simultâneas validadas?"}
    V -->|Ajustar| E
    V -->|Sim| G["Salvar versão e registrar no GitHub"]
```

## Direção de arte

| Elemento | Aplicação |
|---|---|
| Pedra clara envelhecida | Piso plano, juntas discretas e selo gravado rente ao chão |
| Madeira escura e telha | Portal visível do caminho e marco de orientação durante a run |
| Musgo, árvores e ruínas | Volumes fora da zona de combate, com a vista da entrada aberta |
| Lanternas âmbar | Acentos localizados. Retirar o brilho contínuo do perímetro |
| Identificação do dono | Moldura inspirada nos selos, retrato e nome a 50 studs do piso. Vaga fica sem placa |

## Ordem de execução e aceite

| Etapa | Responsável | Trabalho | Evidência para avançar |
|---|---|---|---|
| 0 · Referência | Thiago (A) | Registrar dimensões e limites do piso, chegada, faixa de spawn, holograma e câmera desktop | Capturas da entrada e do combate, lista de pontos funcionais |
| 1 · Protótipo Base 1 | Thiago (A) | Aplicar piso, retirar neon, montar portal e bordas em modelo próprio e adaptar moldura. Usar a luz existente primeiro | Capturas comparáveis e decoração removível em bloco |
| 2 · Playtest Base 1 | Thiago (A) | Testar chegando do hub, cruzando limites próprios e alheios e lutando no centro e no perímetro | Botão contextual correto, dono legível, câmera livre, inimigos alcançam o jogador e XP e ataques aparecem sobre o piso |
| 3 · Hub Central | Thiago (A), Léo (B) na interação | Montar praça, fachada da loja e caminho até a Base 1. Ajustar iluminação global com o percurso completo visível | Jogador encontra loja e portal. Léo valida o ponto de interação e acesso a pacotes exclusivo no hub |
| 4 · Outras sete bases | Thiago (A) | Replicar peças aprovadas. Variar árvores e ruínas fora das rotas e manter a geometria de combate e as alturas da identificação | Teste desktop com dois jogadores em bases diferentes, ondas simultâneas e comparação de desempenho com a referência |
| 5 · Registro | Thiago (A) | Salvar versão validada no Team Create, registrar capturas, script de montagem e resultados no GitHub | Versão rastreável e registro do que passou e do que ficou pendente |

A primeira entrega é a **Base 1 com piso, portal e ruínas, validada em uma onda comum**. A Trilha A assume cenário e navegação. A Trilha B mantém a interação da loja. O ponto de interação na praça é a entrega entre as trilhas.

## Protótipo Base 1 · Team Create v56

Aplicados piso de pedra clara, selo central, portal de madeira com lanternas, ruínas e vegetação. A decoração está em `MountainShrinePrototype` e suas 295 peças não participam de colisões, toque ou consultas físicas. Foram ocultados os acabamentos neon e a aparência das paredes de limite; a geometria funcional foi preservada. A moldura do dono usa tons quentes e mantém o deslocamento de 50 studs.

Play Solo desktop confirmou a identificação da base ocupada, o botão de início, o spawn de inimigos e o combate em curso na Wave 1. O hub neon ainda aparece ao fundo pela entrada. Chegada a pé, combate completo no perímetro e desempenho com dois jogadores seguem pendentes. Hub, outras bases e chefes ficam para etapas próprias.

## Expansão para oito arenas · Team Create v57

O cenário da Base 1 foi replicado nas bases 2 a 8 antes da revisão do Hub, conforme solicitado por Thiago. A inspeção em Edit confirmou o portal voltado para a ponte correspondente, 295 peças decorativas por arena sem colisão, toque ou consulta física, acabamento neon oculto e identificação a 50 studs em todas as bases. A Base 5 foi conferida em captura do Studio. O playtest simultâneo e a medição de desempenho seguem pendentes. O Hub e os chefes ficaram fora desta entrega.

## Vila do Hub Central · Team Create v58

A Trilha A montou um pavilhão de santuário na praça e a fachada Selos e Relíquias em torno de `HubPlaza.MercadinhoCentral`. A praça recebeu piso de pedra e perdeu o anel neon. As oito pontes ganharam madeira e lanternas nos acessos. Um caminho de pedra aponta para a Base 1. A montagem fica agrupada em `MountainVillage`.

A captura em Edit confirmou a fachada e os acessos. Uma checagem de piso por raycast nos oito eixos não detectou lacunas nos pontos amostrados. `MercadinhoCentral.ProximityPrompt` permanece habilitado no ponto existente (−34, 1,4, −26). O Léo (Trilha B) fica com o teste de compras e a regra de acesso exclusivo pelo hub. O balcão neon, a roleta e os portais de chefe ainda aparecem na composição. O Play Solo a pé e o teste simultâneo de desempenho seguem pendentes.

## Hub circular · Team Create v59

Diâmetro de 176 studs, anel de 16 studs, oito canteiros e oito passagens de 14 studs. As pontes terminam no anel e os pontos de interação da praça foram preservados. Em Edit, 5.520 amostras confirmaram piso contínuo no anel e nas ligações. Em Play Solo, o avatar percorreu ponte 1, anel, ponte 2 e praça. Teste de loja e desempenho simultâneo pendentes.

## Estações da vila · Team Create v60

O balcão do mercado passou a usar madeira e a fachada Selos e Relíquias ficou como identificação. O ranking recebeu pedra e placa compacta. A roda manteve seu modelo e recebeu acabamentos metálicos no lugar do neon. Os portais existentes receberam madeira, pedra, telhas e placas menores. Os cinco ProximityPrompts continuam habilitados e a decoração nova fica dentro da praça sem colisão. A validação foi estrutural em Edit. Compras, giro e teleporte seguem pendentes de teste funcional.
