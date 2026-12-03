# Menus internos no estilo da MainHUD

Entrega de apresentação de 03/12/2026, na branch feat/leo-trilha-b. O checkpoint de continuidade fica em [CHECKPOINT_LEO.md](CHECKPOINT_LEO.md).

## Mudanças

- Tema compartilhado azul cartoon: títulos e botões em FredokaOne, contornos escuros, cantos arredondados, gradientes discretos, texto mais legível e feedback de hover/clique.
- Cartas mantém equipagem de cinco slots, fusão/auto-fusão e o mesmo Index acessível pelo atalho lateral.
- Index tem grade de 50 personagens, progresso histórico de 750 variações, busca por nome/anime, filtros Todos/Descobertos e painel selecionável com quinze raridades e atributos reais do catálogo.
- Loja preserva pacotes, chances, pity, resultados e ações 1x/3x/10x. Rótulo de compra corrigido de R$ para Robux, sem alterar valores ou compras.
- Trocas preserva tokens, compra por ouro/Robux, convites, ofertas e confirmação. Seu teste nesta entrega foi a abertura e apresentação do estado sem outro jogador.
- Passe/Ranking mantém Missões, Passe, Roleta e Ranking. Roleta 2D usa azul/ciano/dourado, mantendo ponteiro verde, animação, chances e todos os fluxos existentes. A roda 3D não foi alterada.

Os cinco atalhos laterais, vida e board da MainHUD continuam na posição/tamanho já aprovados. Servidores, remotes, configurações de economia e scripts da Trilha A não foram modificados.

## Fontes e sincronização

Modificados: Client/UI/UITheme, CardMenuController, PacksGachaController e HubMenusController. Novo: Client/UI/CollectionIndexView.

CardMenuController tinha uma diferença anterior entre disco e Studio. Foi usada a versão atual do Studio como base, preservando a diferença existente e alterando somente a delegação do Index. Não substituir outros módulos divergentes em lote.

O componente aceita imagem real do catálogo quando houver imageId/portraitImage; como o catálogo atual não fornece retratos para todos, usa inicial nas cartas descobertas e interrogação nas restantes. Nenhuma arte de personagem foi inventada nem declarada como pronta. O print do Pesque um Anime ainda é necessário para comparação exata; a entrega segue uma apresentação de coleção, sem alegar cópia da referência.

## Verificações

Play Solo: inicialização sem novos erros de script; Index com cinquenta tiles; busca goku com dois resultados (inclui Goku Black), busca inexistente com estado vazio; filtro de descobertos com três itens do perfil de teste; clique no Tier 15 atualizando atributos reais; cinco atalhos abrindo uma janela por vez; X fechando Index. Capturas de Index, Loja, Trocas e Roleta inspecionadas; abas Missões/Ranking/Roleta navegadas por cliques. Dados e perfil de teste usam o fallback em memória do Studio.

Tamanho/checksum normalizados entre disco e Studio conferidos nos cinco módulos alterados. Essa conferência é estática; não substitui teste funcional. Avisos já existentes: DataStore sem API Services, versão do plugin MCP e asset 203785492 de tipo incompatível. Não foram feitas compras reais, troca multiplayer ou validação mobile. Studio devolvido a Edit, sem save explícito/publicação do Place.
