# Index por raridade e botão Pacotes

Entrega de 03/12/2026 na branch feat/leo-trilha-b. Pedido: adaptar a estrutura do print enviado por Léo ao estilo já existente e restaurar o acesso direto a Pacotes.

## Interface

- Menu lateral com seis atalhos: Cartas, Index, Loja, Pacotes, Trocas, Passe/Ranking. Mantida a redução de 15% nos botões.
- Index com grade de até quatro colunas, cartas altas e scroll vertical. Quinze raridades oficiais na lateral direita, também com scroll. Pesquisa e filtros Todos/Descobertos continuam disponíveis.
- Cada combinação personagem/raridade usa unlockedIndex do perfil: uma descoberta em Comum não revela tiers superiores. Percentual geral usa as 750 combinações; também aparece o progresso do tier selecionado.
- Não descobertas têm silhueta e cadeado desenhado na UI. Quando o catálogo fornecer portraitImage/imageId, usa essa imagem com máscara escura. Sem arte, CollectionPortrait usa boneco ilustrativo temporário; não representa a aparência real do personagem. Descobertas usam imagem real quando disponível ou esse placeholder colorido.
- Pacotes abre diretamente a tela existente de abertura; novo ícone de booster original em Hud menus/pacotes.png, asset 119052064338764. A ilustração também aparece nos blocos Comum/Ultimate.
- Loja agora é uma vitrine de recursos já existentes: Pacotes, Passe, 2x Ouro e Tokens. Os botões encaminham aos menus/compra existentes, sem novos produtos, custos, probabilidades ou serviços.

## Fontes

Novos módulos: Client/UI/CollectionPortrait e StorefrontController. Alterados: CollectionIndexView, MainHUDIntegration, PacksGachaController, Client/MainHUD e tools/prepare_main_hud.py. Os fontes do Studio foram lidos antes das alterações. Não substituir código da Trilha A ou outras branches.

## Validação

Play Solo: cinquenta tiles e quinze raridades; três descobertas/47 bloqueadas no Comum do perfil de teste; scroll e clique no Tier 15 resultaram em cinquenta cadeados, todos com RarityTier=15. Ícone novo IsLoaded=true. Cliques reais em Pacotes e Loja e em Ver Pacotes da vitrine abriram os destinos corretos, fechando a janela anterior. Duas ilustrações de pacote presentes. Ações 1x/3x/10x, chances, pity e resultados continuam no controlador original. Capturas do Index, Pacotes e Loja revisadas.

Sem pagamentos reais, gravação de produção, concessão de cartas ou validação multiplayer/mobile. Permanecem os avisos históricos de DataStore/plugin/asset de tipo incompatível descritos nos checkpoints anteriores. Play Solo encerrado, Studio em Edit. Registro de continuidade em CHECKPOINT_LEO.md.
