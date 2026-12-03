# Estado da Trilha B — Léo / GPT

Atualizado em 03/12/2026. Este registro é da frente de Léo; não substitui o histórico de Thiago nem aprova novas mecânicas.

## Ambiente de trabalho

- Workspace: `D:\Rogue like anime\trabalho-leo`.
- Branch: `feat/leo-trilha-b`, criada da `main` em `b055d6c`.
- Clone completo com 56 scripts Luau. `git fetch origin` funciona neste clone.
- A cópia antiga foi removida após comparação e backup. Ajustes locais de Tanjiro e notas anteriores estão em `D:\Rogue like anime\backup-ajustes-leo-20261203.zip`, conferidos por SHA256. Não foram restaurados nem enviados nesta entrega, por orientação de Léo para adiar o Tanjiro.
- Cubo de teste e TXT temporário foram removidos do Studio e da main. Não permanecem como pendências.

## GitHub consultado

| Referência | Estado na consulta |
|---|---|
| `origin/main` | `b055d6c`; contém a integração das Trilhas A+B em `768d8a9` e os dois commits do TXT temporário, cujo efeito líquido é nulo. |
| `origin/feat/run-chefe-desktop` | `a084129`; nove commits próprios ainda fora da main. Chefes sem timer, HUD, início da run, identificação das bases, arenas de santuário e vila/hub. |
| `origin/docs/roadmap-pre-lancamento` | `963fab0`; revisão documental ainda fora da main. |
| `feat/leo-trilha-b` | Frente própria; esta atualização publica apenas documentação de Léo. |

As branches foram consultadas, sem merge, rebase ou substituição de scripts. Revalidar os SHAs antes de próximas mudanças.

## Divisão atual de trabalho

Fonte: `docs/TEAM_WORKFLOW.md`, `docs/ROADMAP.md` e `memory/CURRENT_STATE.md` em `origin/feat/run-chefe-desktop`.

- Thiago (A): geometria das oito bases e hub, identificação do dono, spawn, validação de início e HUD da run. Histórico registra entregas de mapa até Team Create v58 e integração das estações ao cenário.
- Léo (B): dock de cartas, menus por contexto e pacotes exclusivos no mercado do hub; validar compras, ouro, pacote inicial, equipagem e retorno à run.
- Prioridade conjunta: ciclo desktop base → run → draft → chefe da Wave 10 → derrota/retorno → progressão por cartas. Testar isolamento com dois jogadores.
- Mobile, endgame completo e lançamento continuam posteriores. IDs comerciais, persistência, calibração, áudio e prêmios seguem pendentes de validação/decisão; não são tratados como concluídos aqui.

## Inspeção atual do Studio

MCP confirmou Place `99560341100249`, Universe `10779473165`, modo Edit, sessão `6e113e9c-ce20-4e90-94b3-7b9fd9333719`.

- Oito bases presentes; `Base_1.MountainShrinePrototype` presente. Hub contém `MountainVillage` e `VillageStationDecor`, compatíveis com o cenário descrito na branch de Thiago. Isso não comprova igualdade integral entre Studio e branch.
- `Workspace.TesteLeoGPT_CuboAzul` ausente.
- Assinaturas após remover CR e espaços finais: `PacksGachaController` tem 15.919 bytes e checksum ponderado 1.640.021.629 tanto localmente quanto no Studio. É uma checagem estática, não teste funcional nem prova criptográfica de igualdade.
- `Client.UI.RunHUDController`: mesmo tamanho normalizado (6.082 bytes), porém checksum diferente (local 1.495.937.679; Studio 1.495.947.482). Preservar o Studio e revisar o diff antes de implementar o dock. Não confundir com `Client.Controllers.RunHUDController`, da Trilha A.
- Nenhum script/objeto foi modificado no Studio nesta atualização; não houve Play Solo, save ou publicação. As 16 divergências citadas nos documentos de 02/12 são históricas, não uma auditoria atual dos 56 scripts.

## Próximo passo da nossa frente

Reconciliar somente os módulos envolvidos no dock e nos pacotes com suas versões do Studio. Em seguida implementar as regras por contexto em branch própria, validar a integração com os contratos atuais da Trilha A e abrir revisão. Não sincronizar o Studio em lote usando a main antiga, não restaurar o Tanjiro automaticamente e não substituir arquivos de Thiago com cópias locais.

## Observação de ferramentas

Uma tentativa de comparar o retorno integral dos scripts via JSON falhou ao interpretar caracteres de controle. Foi feita checagem limitada por assinatura normalizada; a diferença do dock permanece explicitamente em aberto.

- Publicação: o Git local consegue buscar referências, mas o push falhou porque credential-manager/askpass não iniciou (NtCreateDirectoryObject / acesso negado). A publicação desta documentação usa o conector GitHub. Identidade de commit configurada somente neste clone, reutilizando o autor do teste anterior.
