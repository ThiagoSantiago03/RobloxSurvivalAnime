# Checkpoint de continuidade — Léo / GPT

## Estado mais recente — Index por raridade e Pacotes restaurado

Pedido posterior de Léo: substituir o Index com painel de detalhes por grade de cartas com scroll e raridades em lista lateral, seguindo a estrutura do print enviado, mantendo o tema atual. Usar silhueta/cadeado nas combinações não descobertas. Voltar com botão Pacotes e ícone próprio.

Aplicado no Studio e espelhado nos fontes: CollectionIndexView refeito; CollectionPortrait novo (arte real quando disponível, desenho ilustrativo provisório no catálogo atual); StorefrontController novo para separar vitrine Loja de abertura Pacotes; MainHUD/MainHUDIntegration/gerador atualizados para seis atalhos; PacksGachaController com ilustrações. Ícone original gerado, salvo em Hud menus/pacotes.png e enviado como asset 119052064338764.

Testado: 50 itens/15 raridades; perfil Comum com três descobertas e 47 cadeados; rolagem da lateral e clique em Transcendente com 50 cadeados e zero itens no tier incorreto. Cliques reais em Pacotes/Loja abriram suas janelas exclusivas; vitrine → Ver Pacotes funcionou; ícone carregado. Os controles 1x/3x/10x, chances, pity e resultados foram preservados. Sem compras reais nem teste multiplayer/mobile. Studio devolvido a Edit, sem save/publicação explícitos.

Limite importante: os personagens desenhados são placeholders genéricos, não retratos finais dos cinquenta personagens. Retratos transparentes reais devem ser ligados ao catálogo para obter silhuetas específicas de cada um. Nenhuma carta foi concedida nem raridade revelada artificialmente.

Próximo passo: revisão visual por Léo e artes reais, depois validações mobile e transações em ambiente apropriado. Os registros abaixo descrevem a etapa anterior e ficam como histórico.

## Regra de continuidade solicitada por Léo em 03/12/2026

Manter checkpoint preventivo antes do esgotamento de contexto. Léo pediu pausa quando restarem aproximadamente 10% dos tokens. O agente não dispõe de medidor exato dessa porcentagem; deve registrar cedo o estado, arquivos alterados, testes e próximo passo e, se precisar pausar, dizer o motivo. Não afirmar que uma tarefa interrompida está concluída.

## Trabalho atual

Frente de Léo: aparência dos menus internos alinhada à MainHUD. Os cinco botões laterais, vida e board permanecem. O trabalho modifica somente apresentação da Trilha B, preservando serviços, regras e contratos de rede.

- UITheme: paleta azul, contornos, fonte Fredoka nos títulos/botões, gradientes discretos e feedback de hover/clique.
- CollectionIndexView: grade dos 50 personagens, descobertas históricas, progresso de 750 variações, busca por personagem/anime, filtro Todos/Descobertos, seleção e detalhes de 15 raridades com atributos reais.
- CardMenuController: adotada como base a versão atual do Studio (diferente em 50 bytes da versão local anterior). Somente o render do Index é delegado ao componente novo; equipagem/fusão preservadas.
- PacksGachaController: rótulo de compra explicita Robux em vez de R$; lógica de compra preservada.
- HubMenusController: paleta da roda 2D alinhada ao tema, com ponteiro verde mantido. Textos de compra explicitam Robux. Roda 3D e lógica de giro preservadas.

## Validações já realizadas

Play Solo inicializou os menus. Index abriu com 50 itens; busca “goku” mostrou dois resultados (Goku e Goku Black), busca inexistente exibiu estado vazio; filtro Descobertos mostrou três cartas do perfil de teste. Clique no Tier 15 atualizou os atributos reais da carta selecionada. Loja/Trocas/Passe abriram fechando a janela anterior. Navegação por Missões, Ranking e Roleta validada por cliques. Capturas do Index, Loja, Trocas e Roleta inspecionadas.

Avisos preexistentes: APIs de DataStore desabilitadas no Studio (fallback em memória), versão do plugin MCP e asset 203785492 com tipo incompatível. Não afirmar console global limpo. Não foram feitos pagamentos reais, troca com dois jogadores nem teste mobile.

## Fechamento da entrega

Últimos ajustes de cor da roda e nome estável CardMenuBody aplicados ao Studio. Uma nova rodada abriu os cinco atalhos e confirmou exclusividade das janelas; clique real no X fechou o Index. Não apareceram novos erros de script; os avisos preexistentes continuam. Play Solo encerrado e Studio devolvido a Edit. Conferência de tamanho/checksum normalizados dos cinco módulos realizada entre fonte local e Studio. A documentação acompanha os fontes na branch feat/leo-trilha-b, sem merge na main ou publicação do Place.

Se houver interrupção, conferir git status, refs remotas e estado do Studio antes de retomar. Próximas validações: mobile, pagamentos e persistência em ambiente apropriado, trocas com dois jogadores e substituição dos placeholders de retratos por artes reais. A referência visual exata de Pesque um Anime não foi disponibilizada: não tratar o Index como reprodução fiel dela. A regra de checkpoint foi registrada; esta entrega não foi pausada por falta de contexto.

## Trocas - ícone aprovado (2026-12-03)
Ícone do aperto de mãos materializado em Hud menus/trocas.png e enviado ao Roblox: 124669133533936. MainHUD local e gerador atualizados apenas na imagem de Trocas. Prévia aplicada no PlayerGui em Play e carregamento confirmado. Alteração permanente no script do Studio PENDENTE: stop retorna sucesso, mas Studio volta/permanece em Play antes da escrita Edit. Não afirmar persistência. Sem commit/push nesta tarefa.
Léo confirmou que a Índice deverá representar cartas dos personagens, não personagens soltos; por enquanto pediu apenas informar viabilidade, sem implementar essa mudança.

## Trocas - implementação definitiva
Atualização autorizada por Léo: ícone 124669133533936 aplicado e confirmado no LocalScript StarterPlayer.StarterPlayerScripts.Client.MainHUD em Edit. Substitui a pendência anterior. PNG em Hud menus/trocas.png; gerador mantém o ID. Prévia anterior carregou IsLoaded=true. Sem mudança de callbacks, layout ou lógica de troca. Índice permanece inalterada; representação futura por cartas foi apenas discutida. Sem publicação explícita do Place.

## 2026-12-04 - Menu simplificado e viagens da HUD (Léo)
- Pedido e confirmação: Inventário, Índice, Loja, Pacotes, Trocas (provisório), Missões, Base e Praça. Ranking somente no monumento da praça; Roleta somente na estação do mundo; Passe sem botão/acesso na vitrine.
- Inventário: abas Slots e Fusão. Índice abre separadamente, sem abas do inventário. Descobertas e arte da coleção permanecem iguais.
- Novo HUDTravel.server.luau: RemoteFunction com destinos fechados Base/Praça, base validada pelo BaseAllocationService e movimento no servidor, personagem vivo e intervalo entre pedidos. Não inicia nem encerra run; não altera os serviços da Trilha A. Novos ícones Base/casinha e Praça/fonte desenhados na UI.
- Aba Ocultar/Mostrar recolhe apenas os botões; vida, cartas e ação da run permanecem. Banner de prontidão oculto pelo adaptador; texto de wave/boss continua aparecendo.
- Testes Studio: oito botões, integração pronta; cliques reais recolher/reabrir, Inventário (Slots/Fusão), Índice (sem abas), Missões (sem Passe/Roleta/Ranking), Base e Praça. Servidor confirmou chegada ao centro da praça e à base atribuída. Destino Base_8 rejeitado sem mover. Run iniciada por clique: banner Wave 1 voltou a aparecer corretamente. Captura confirmou botões/ícones; console sem novos erros de script (avisos antigos de APIs DataStore e asset 203785492 persistem). Sem teste multiplayer/mobile, compras ou publicação explícita do Place.
- Plano futuro solicitado: trocas serão iniciadas por um item usado com outros jogadores; manter sistema/botão atual por enquanto. Não implementar nem inventar esse item nesta etapa.
