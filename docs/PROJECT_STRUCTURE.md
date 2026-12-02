# Estrutura do projeto e divisão de trabalho

**Revisão:** 2 de dezembro de 2026 · **Place ID:** `99560341100249`

| Área | Trilha A · Thiago | Trilha B · Léo |
|---|---|---|
| Mundo | `Workspace.Map`, Hub, bases, arenas e `Lighting` | Interfaces e sistemas de interação de sua área, coordenando qualquer alteração em instâncias do mapa |
| Dados compartilhados | `GameConstants`, `WaveConfig`, `StarterLoadoutProvider`, `Remotes`, `GameTypes` | Catálogo, raridades, economia, pacotes, passe, missões, trocas, roleta e `TrilhaBRemotes` |
| Servidor | `ServerMain`, alocação de bases, ondas, IA, auto-cast, XP, Boss Rush e Boss Raid | `TrilhaBServerInit`, persistência, inventário/loadout, fusão, economia, pacotes, passe, missões, ranking, trocas, monetização e roleta |
| Cliente | `ClientMain` e `Client/Controllers` | `TrilhaBClientInit`, `Client/UI` e `Client/Skills`. Coordenar os módulos em `ReplicatedStorage/SkillVFX` com o dono da entrega. |
| ServerStorage | Templates de inimigos e chefes | `ServerConfig/DropTables` |

Em `ServerScriptService/Server/Services`, a posse é por módulo. Os dois `RunHUDController` pertencem a caminhos distintos. `Client/Controllers/RunHUDController` gera `TrilhaAHUD` e `Client/UI/RunHUDController` gera `TrilhaBCardsDock`.

## Contratos entre trilhas

- `StarterLoadoutProvider.RegisterExternalProvider` recebe o loadout da Trilha B para uso pelo auto-cast da A. Valide o fallback inicial, a equipagem e a transição quando o perfil carregar.
- `TotalGold` e `BestWave` são pontos de integração entre a run e a economia persistente. `BaseIndex` identifica a base. Mudanças no significado, no momento de atualização ou no tipo precisam de revisão dos dois donos.
- `Remotes` e `TrilhaBRemotes` são inicializados pelas respectivas trilhas. Alterações de contratos compartilhados passam por PR e revisão conjunta, com integração coordenada por Thiago.

## O que o GitHub representa

`src/` contém o espelho Luau das duas trilhas na revisão de referência `768d8a9`. O Place também contém geometria, configurações de instâncias e templates que precisam da hierarquia do Studio. `Animações de skills/` guarda as fontes de VFX e suas prévias.

O fluxo de uma entrega é identificar o dono, revisar as diferenças em branch, validar no Studio no ambiente acordado e registrar commit, versão do Place, teste e pendências. Consulte [módulos travados](../memory/LOCKED_MODULES.md) e [fluxo da equipe](TEAM_WORKFLOW.md). Uma divergência no Studio abre uma revisão e conserva as duas referências até a decisão do dono.
