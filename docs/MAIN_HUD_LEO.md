# HUD de menus — estado da integração

## Ajuste solicitado em 03/12/2026

Menu lateral com somente Cartas, Index, Loja, Trocas e Passe/Ranking. Botões 15% menores, mantendo o estilo do pacote fornecido. Vida no rodapé esquerdo e cinco cartas no rodapé central; suas escalas não foram reduzidas neste ajuste.

O fonte recebido está em `Hud menus/`. O arquivo de produção é `src/StarterPlayer/StarterPlayerScripts/Client/MainHUD.client.luau`, gerado por `python tools/prepare_main_hud.py`. O gerador mantém as adaptações na reprodução; os arquivos originais foram preservados.

O adaptador `Client/UI/MainHUDIntegration.luau` liga o perfil real, todas as quinze raridades, ouro, nível, recorde e menus existentes. Desativa somente a apresentação do dock antigo. Preserva os scripts da Trilha A e suas conexões de onda, chefe, draft e botão de início; o botão original é reposicionado em runtime e a barra de XP acompanha o painel novo.

## Studio: estado observado e limite atual

A versão anterior com oito botões foi instalada no Studio em `StarterPlayer.StarterPlayerScripts.Client.MainHUD` (LocalScript) e `Client.UI.MainHUDIntegration` (ModuleScript). Play Solo confirmou inicialização, perfil real nos slots, vida, ausência do dock antigo e posicionamento em captura. A bateria de cliques dos menus foi interrompida; não declarar todos os menus funcionalmente testados.

O console desse teste também registrou API Services desabilitados (fallback em memória), aviso de versão do plugin e asset `203785492` de tipo incompatível. Esse ID não é um dos oito ícones novos. A origem não foi investigada; não declarar o console global livre de avisos.

O MCP do Roblox Studio ficou indisponível na sessão do ajuste para cinco botões. Portanto essa última alteração está apenas no fonte local/GitHub, ainda não reaplicada ou testada no Studio. O estado atual de Play/Edit e salvamento não foi reconfirmado. Não houve publicação do Place nesta entrega.

Para concluir quando o MCP voltar: ler o MainHUD atual para conferir diferenças; atualizar somente o LocalScript com o fonte de produção; preservar o adaptador já instalado, verificando sua igualdade com o local; testar os cinco menus, início/fim de run, vida, XP, equipagem e respawn. Encerrar o Play Solo após a validação.

## Ícones enviados ao Roblox

| Arquivo | Asset ID |
|---|---|
| cartas.png | 105553252731525 |
| index.png | 124913974688159 |
| loja.png | 137140634904217 |
| passe.png | 103635295965382 |
| vida.png | 127802114823977 |
| nivel.png | 121530753301000 |
| ouro.png | 95069506773237 |
| wave.png | 122543354241554 |

Trocas reutiliza o ícone de cartas. O botão Passe/Ranking abre o menu existente pela aba Passe; as abas de missões/ranking continuam no painel. A fusão continua disponível no menu de cartas; os serviços dos botões removidos não foram excluídos.
