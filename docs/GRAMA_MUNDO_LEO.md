# Grama do mundo — Léo

Aplicada via MCP em Edit em 03/12/2026, por pedido de Léo. Referência de estilo interpretada como campo verde estilizado de jogo de anime; a referência visual anterior não estava disponível nesta sessão.

- Place: 99560341100249. Modelo independente: Workspace.WorldGrass_Leo.
- Campo: 2048 × 2048 studs, material Grass, RGB(103,157,63), superfície a Y=0,085. Piso das arenas a Y=1.
- 771 tufos de três lâminas, distribuídos de forma determinística nas áreas livres; 2.314 peças no total, incluindo o campo. Sem colisão, toque, consulta física ou sombras; todas ancoradas.
- Exclusão das arenas com margem de 5 studs, centro do hub com raio de 103 studs e pontos atingidos por raycast contra Workspace.Map.
- Scripts de combate, mapa existente, Terrain e Baseplate não foram alterados. Não houve save/publicação explícita nem Play Solo; custo em runtime ainda não foi medido.
- Verificação estrutural: zero peças com colisões/consultas/toques ativos ou sem ancoragem; camada abaixo das arenas.
- Duas capturas em Edit retornaram imagem branca. Não foi possível validar visualmente o resultado por screenshot; validar na viewport do usuário antes de aprovar.
- A primeira inspeção tentou GetBoundingBox em Workspace.Map, que é Folder, e falhou. A leitura foi corrigida para consultar diretamente os ArenaFloor. Não houve escrita nessa falha.
- Reprodução: tools/studio/AdicionarGramaMundoLeo.luau. O script recusa duplicar o modelo existente. Reversão: remover somente Workspace.WorldGrass_Leo.

## Correção de cintilação — 03/12/2026
Léo relatou desaparecimento/cintilação conforme ângulo e zoom. Inspeção encontrou campo a 0,085 stud da Baseplate opaca e sua Texture (transparência 0,8). A aparência da Baseplate e de suas texturas foi ocultada (Transparency=1), preservando colisão, posição e dimensões. Transparências originais estão em atributos LeoGrass_OriginalTransparency para reversão. O campo passou a ter 2 studs de espessura para baixo, mantendo sua superfície e os tufos na mesma altura. Aplicação idempotente: tools/studio/CorrigirSobreposicaoGramaLeo.luau, após o script de criação. Verificação estrutural confirma Baseplate transparente com colisão e superfície da grama a 0,085. A confirmação visual em ângulos/zoom depende da viewport do usuário; screenshot MCP permanece indisponível. Para reverter a grama, também restaurar as transparências dos objetos pelos atributos salvos.
