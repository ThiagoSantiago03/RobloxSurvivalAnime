# ERRORS_AND_LESSONS.md — Hipocampo de Erros e Lições Aprendidas

Este arquivo funciona como a **memória aversiva** do projeto: registra falhas reais, armadilhas de ferramentas, limites operacionais e correções do Administrador para que **nenhum agente repita o mesmo erro**.

> **Regra de ouro:** Sempre leia este arquivo no boot antes de agir e registre aqui qualquer novo erro ou correção imediatamente ao final da tarefa.

---

## Registro de Erros Reais e Lições do Projeto

### [ERR-001] Nunca inserir sugestões não aprovadas dentro do `GDD.md`
- **Fase / Contexto:** Consolidação inicial do Game Design Document (`GDD.md`).
- **O que aconteceu:** Tentativa ou risco de adicionar ideias/sugestões próprias da IA diretamente no corpo oficial do `GDD.md` sem aprovação prévia do usuário.
- **Causa Raiz:** Tratar o `GDD.md` como rascunho livre da IA em vez de contrato oficial das decisões validadas pelo Administrador do Jogo.
- **Regra Preventiva:**
  - `GDD.md` é **`PRONTO / LOCKED`**.
  - **NUNCA** escrever sugestões, balanceamentos inventados ou mecânicas não validadas diretamente no `GDD.md`.
  - Ideias novas devem ser apresentadas separadamente ao Administrador para aprovação (e registradas no `DECISIONS_LOG.md` apenas após o "sim" explícito).

---

### [ERR-002] Não desperdiçar turnos clicando em UI de navegador quando a CLI resolve direto
- **Fase / Contexto:** Deploy web da página de arquitetura (`arquitetura_jogo.html`) na Cloudflare.
- **O que aconteceu:** Gasto desnecessário de tempo/turnos interagindo com interface web do painel no navegador para publicar arquivos estáticos.
- **Causa Raiz:** Falta de prioridade para automação via linha de comando quando já existe CLI autenticada no ambiente.
- **Regra Preventiva:**
  - Para deploys na Cloudflare, usar **diretamente o Wrangler CLI** (`wrangler deploy` a partir da configuração validada), nunca automação frágil de cliques em browser UI salvo bloqueio explícito que exija login interativo.

---

### [ERR-003] Confusão entre `wrangler pages` vs. `wrangler deploy` gerou `oblox-urvival-nime` vs. `roblox-survival-anime`
- **Fase / Contexto:** Publicação estática na Cloudflare (`wrangler.jsonc` e `_deploy/`).
- **O que aconteceu:** O uso incorreto/confusão entre `wrangler pages` e `wrangler deploy` resultou em divergência de nomes de projeto/worker: o `wrangler.jsonc` local ficou com `"name": "oblox-urvival-nime"` (primeiras letras de cada palavra removidas), enquanto a URL oficial ao vivo do projeto é `https://roblox-survival-anime.contatoplataformadelta.workers.dev` (worker `roblox-survival-anime`).
- **Causa Raiz:** Diferença de comportamento e parâmetros entre subcomandos (`wrangler pages deploy` vs. `wrangler deploy` com `assets.directory`) e falta de conferência do campo `"name"` no `wrangler.jsonc` antes do deploy.
- **Regra Preventiva:**
  - Antes de qualquer comando Wrangler, inspecionar `wrangler.jsonc` (`name` e `assets.directory`) e confirmar explicitamente com o Administrador se o deploy deve mirar `roblox-survival-anime`.
  - Nunca editar `wrangler.jsonc` sem autorização do Administrador (`LOCKED`), mas sempre alertar sobre o `"name": "oblox-urvival-nime"` presente no arquivo antes de executar um novo `wrangler deploy`.
  - Não misturar `wrangler pages` com configuração de Cloudflare Workers Assets (`assets.directory: "_deploy"`).

---

### [ERR-004] Limite de cota do `image-generator` interrompeu a arte da carta do Gojo
- **Fase / Contexto:** Geração dos assets visuais de `assets/` e do catálogo de cartas em `arquitetura_jogo.html`.
- **O que aconteceu:** A cota do gerador de imagens (`image-generator`) acabou antes de gerar a imagem da carta do Gojo (`carta_gojo`), deixando apenas 4 cartas `.jpg` geradas (`carta_goku_exemplo.jpg`, `carta_naruto.jpg`, `carta_luffy.jpg`, `carta_tanjiro.jpg`) mais as 6 cenas ilustrativas.
- **Causa Raiz:** Consumo sequencial da cota de geração sem reserva prévia para todos os 5 personagens demonstrativos.
- **Contorno Aplicado:** Criado o fallback vetorial `GOJO_SVG` inline em `arquitetura_jogo.html` (linhas 1291–1315), preservando o visual completo do catálogo 5×5 sem bloquear a entrega.
- **Regra Preventiva:**
  - Ao planejar lotes de geração de imagem, priorizar os itens essenciais e checar limites de cota antes de iniciar.
  - Sempre prever fallback vetorial (SVG/CSS) ou placeholder elegante para não travar entregas visuais por limite de cota.

---

### [ERR-005] `StudioMCP` exige recarga (reload) do MCP e `call_mcp_tool` não existe em workers isolados
- **Fase / Contexto:** Integração do workspace com o Roblox Studio via MCP `Roblox_Studio` (`studio_id: 974c9ddc-5a0a-48e8-9374-a50d1716169e`).
- **O que aconteceu:**
  1. Ao conectar ou configurar o `StudioMCP`, as ferramentas nativas não aparecem automaticamente para o agente até que o servidor MCP seja recarregado (reload).
  2. Em execução de subagentes/workers isolados do swarm (confirmado em `2026-11-28`, `#7` vs `#10`), **workers isolados não têm `call_mcp_tool`** em suas declarações e `list_resources(ServerName="Roblox_Studio")` retorna `server Roblox_Studio is not allowed in this context` — **apenas a sessão principal/coordenador com o MCP ativo consegue chamar as ferramentas do `Roblox_Studio`**.
- **Causa Raiz:** Ciclo de descoberta de ferramentas do cliente MCP (exige reload após conexão) e restrição de segurança/escopo de servidores MCP para workers isolados.
- **Regra Preventiva:**
  - Nunca assumir que o `StudioMCP` está quebrado sem verificar se houve reload do servidor MCP na sessão principal.
  - Em subagentes/workers sem `call_mcp_tool`, **nunca inventar ou adivinhar** o conteúdo do Place: reportar `[blocked]` e solicitar que a **sessão principal/coordenador com MCP ativo** execute a inspeção ou manipulação no Roblox Studio.

---

### [ERR-006] `execute_luau` em Playtest usa cache de módulos isolado da VM principal do servidor (`ServerMain` / `TrilhaBServerInit`)
- **Fase / Contexto:** Testes runtime da Trilha A (`BaseAllocationService`) e Trilha B (`DataService`, `MonetizationService`).
- **O que aconteceu:** Chamar `require(...)` dentro de `execute_luau` (`datamodel_type: "Server"`) retornou estado singleton vazio/não inicializado mesmo com `ServerMain` e `TrilhaBServerInit` rodando normalmente no jogo.
- **Causa Raiz:** `execute_luau` executa na VM do plugin `sabuiltin_Assistant.rbxm` com cache próprio de `ModuleScript`s, distinto da VM dos scripts do jogo — embora compartilhem o `DataModel` (`Remotes`, `TrilhaBRemotes`, `Player`, `Workspace`).
- **Regra Preventiva:**
  - Para testar fluxos ao vivo no Playtest via `execute_luau`, interagir pelas **interfaces públicas reais** (`Remotes`/`TrilhaBRemotes` no `datamodel_type: "Client"`, `QA_Bridge` em Studio para Trilha A, ler `Attributes` no `Player`, inspecionar `Workspace.Map.Bases.*.ActiveEnemies` e conferir `get_console_output`).
  - Ao rodar testes unitários em `execute_luau` (`Server`), **não** invocar `.Init()` se isso sobrescrever callbacks `OnServerInvoke` já registrados pela VM real no `DataModel`.

---

### [ERR-007] `screen_capture` captura quadro escuro quando a janela do Studio está minimizada/sem foco
- **Fase / Contexto:** Verificação visual de `Workspace.Map` via `screen_capture`.
- **O que aconteceu:** Capturas retornaram imagem cinza-escura sólida apenas com o gizmo de orientação no canto superior direito.
- **Causa Raiz:** Janela de viewport do Roblox Studio minimizada, sem foco gráfico ou oclusa no sistema operacional.
- **Regra Preventiva:**
  - Nunca assumir que a geometria não existe baseado apenas em `screen_capture` escuro: validar via `search_game_tree`, coordenadas reais do jogador em Playtest (`CHAR_POS`) e solicitar janela do Studio visível/em foco quando precisar de inspeção visual por imagem.

---

### [ERR-008] Retries de `DataStoreService` em Studio sem API Services atrasam carregamento inicial (`1.2s`)
- **Fase / Contexto:** Testes iniciais de `DataService.LoadProfile` e `LeaderboardService` em Play Solo sem *API Services* habilitados no Place.
- **O que aconteceu:** `GetDataStore()` / `GetOrderedDataStore()` tiveram sucesso mesmo com APIs desabilitadas, e `:GetAsync()` / `:GetSortedAsync()` falharam com `"Studio access to APIs is not allowed"` (`StudioAccessToApisNotAllowed`), disparando múltiplos retries com backoff exponencial antes do fallback em memória.
- **Causa Raiz:** O helper `withRetry` tratava erro de permissão do Studio como falha transitória de rede.
- **Regra Preventiva:**
  - Quando `RunService:IsStudio()` e o erro contiver `"Studio access to APIs is not allowed"` ou `"StudioAccessToApisNotAllowed"`, interromper retries imediatamente na 1ª falha e acionar o fallback em memória para manter o Play Solo instantâneo.

---

### [ERR-009] `Model:PivotTo()` com `PrimaryPart` e `PivotOffset = identity` anula rotação interna do `MeshPart`
- **Fase / Contexto:** Integração do punho `Fist.fbx` (`assetId = 97249615665781`) como `Model FistTemplate` dentro de `ReplicatedStorage.SkillVFX.Luffy.Gatling`.
- **O que aconteceu:** O `FistMesh` foi colocado dentro de `FistTemplate` (`Model`) girado em `180°` em `Y`, mas com `PrimaryPart = FistMesh` e `PivotOffset = CFrame.new()`. Ao chamar `lane.hand:PivotTo(aim * CFrame.Angles(0, math.pi / 2, 0))`, o Roblox definiu o `CFrame` do `PrimaryPart` diretamente para o argumento de `PivotTo()`, anulando os `180°` e deixando os nós dos dedos apontando para trás e o pulso para frente. Além disso, no FBX importado via Open Cloud, a largura dos 4 nós veio em `Z` (`0.912`) e altura em `Y` (`0.634`), exigindo roll de `-90°` em `X` para deixar os dedos em pé na vertical.
- **Causa Raiz:** Depender de rotação pré-aplicada no `PrimaryPart` sem ajustar `PivotOffset` nem checar os vetores em runtime após `PivotTo()`.
- **Regra Preventiva:**
  - Aplicar offsets de orientação específicos de malha importada (`BLENDER_FIST_ROTATION = CFrame.Angles(0, -math.pi/2, 0) * CFrame.Angles(-math.pi/2, 0, 0)`) explicitamente no código de posicionamento (separado de `NATIVE_FIST_ROTATION`), e sempre validar os vetores `RightVector`, `UpVector` e `LookVector` em Playtest após `PivotTo()`.

---

## Modelo para Novos Registros

```markdown
### [ERR-XXX] Título curto e objetivo do erro
- **Fase / Contexto:** Onde ocorreu
- **O que aconteceu:** Descrição factual do problema observado
- **Causa Raiz:** Por que aconteceu
- **Regra Preventiva:** O que fazer / evitar a partir de agora
```
