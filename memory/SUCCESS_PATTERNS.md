# SUCCESS_PATTERNS.md — Memória Procedural e Padrões Comprovados

Este arquivo registra **técnicas, fluxos de trabalho e decisões arquiteturais** que já deram resultados concretos e eficientes neste projeto, para que sejam reutilizados consistentemente.

---

## Padrões Comprovados neste Projeto

### [SUC-001] Deploy estático direto via Wrangler CLI com pasta espelho `_deploy/`
- **Contexto:** Publicação da página de arquitetura interativa e assets visuais.
- **Padrão:** Manter um diretório dedicado de build estático (`_deploy/` contendo `index.html` e `assets/`) e publicar diretamente via Wrangler CLI para o Worker Cloudflare (`https://roblox-survival-anime.contatoplataformadelta.workers.dev`).
- **Benefício:** Elimina cliques lentos em painel web, garante entrega rápida e mantém separação clara entre arquivos-fonte (`arquitetura_jogo.html`) e bundle publicado (`_deploy/`). *(Nota: respeitar [ERR-003] conferindo o nome do Worker antes do comando.)*

### [SUC-002] Documentação visual interativa autocontida (`arquitetura_jogo.html`)
- **Contexto:** Alinhamento do fluxo do jogo com o Administrador.
- **Padrão:** Consolidar o fluxograma interativo (11 etapas clicáveis + filtros por categoria), inspetor didático com exemplos práticos, catálogo visual de 5 animes × 5 raridades com VFX em CSS e resumo integral do GDD em uma única página HTML responsiva.
- **Benefício:** O Administrador consegue validar mecânicas, core loop e progressão visualmente antes de gastar esforço construindo scripts e UI no Roblox Studio.

### [SUC-003] Fallback vetorial SVG inline quando há limite de cota de imagem
- **Contexto:** Carta do Gojo (`GOJO_SVG` em `arquitetura_jogo.html`).
- **Padrão:** Quando uma ferramenta de geração de imagem atinge o limite de cota, substituir imediatamente por SVG vetorial estilizado com gradientes/filtros CSS por raridade em vez de deixar placeholder vazio ou quebrar o layout.
- **Benefício:** Mantém 100% da consistência visual do catálogo sem atrasar o projeto.

### [SUC-004] Escopo enxuto de produção no Roblox: Cartas 2D + VFX em Arena
- **Contexto:** `GDD.md §3` e `§4` (~50 personagens de anime × 5 raridades).
- **Padrão:** Não modelar nem riggar 50 personagens 3D completos. O avatar do jogador se movimenta livremente sem animações travadas de ataque, enquanto as cartas equipadas (até 5 slots) disparam habilidades automaticamente em torno do avatar com VFX dedicados (projéteis à distância e efeitos de proximidade corpo a corpo).
- **Benefício:** Reduz drasticamente o custo de produção 3D/animação, evita bugs de *animation lock* no movimento estilo *Brotato* e escala com facilidade até 50+ habilidades.

### [SUC-005] Otimização nativa para servidor de 8 Bases Amplas
- **Contexto:** `GDD.md §1` e `§5`.
- **Padrão:** Definir limites rígidos de **mínimo e máximo de monstros por wave** em cada base e evitar teleporte individual por onda (cada jogador já luta dentro da própria base ampla).
- **Benefício:** Garante estabilidade de FPS e uso controlado de memória/rede no Roblox mesmo com 8 jogadores ativos simultaneamente em ondas altas.

### [SUC-006] Bloqueio rígido de artefatos validados + validação antes de supor
- **Contexto:** Governança entre Administrador e agentes de IA.
- **Padrão:** Separar explicitamente artefatos `PRONTO / LOCKED` (`memory/LOCKED_MODULES.md`), registrar lacunas abertas antes da fase de implementação e exigir pergunta explícita ao Administrador sempre que faltar definição no GDD.
- **Benefício:** Zero retrabalho por suposição errada e preservação total do que o Administrador já aprovou.

### [SUC-007] Integração desacoplada Trilha A + Trilha B no Roblox Studio
- **Contexto:** Trabalho paralelo entre os 2 desenvolvedores/agentes no mesmo Place (`Sobrevivência de Anime`).
- **Padrão:** Trilha A usa `Remotes`, `StarterLoadoutProvider.RegisterExternalProvider(...)` e atributos (`TotalGold`, `BestWave`, `BaseIndex`); Trilha B usa `TrilhaBRemotes` separado, registra o loadout real no `StarterLoadoutProvider` e escuta `TotalGold`/`BestWave` no `EconomyService` sem editar os mesmos arquivos.
- **Benefício:** Zero conflito de código entre equipes, compilação limpa no primeiro playtest conjunto e compatibilidade imediata de HUD (`TrilhaAHUD` + `TrilhaBCardsDock`).

### [SUC-008] Ponte `QA_Bridge` (`BindableFunction` restrita a `RunService:IsStudio()`) para testes automatizados via MCP
- **Contexto:** Contornar `[ERR-006]` (cache isolado de `require()` no `execute_luau`) sem expor `RemoteEvent` de debug ao cliente.
- **Padrão:** Criar `QA_Bridge` dentro de `ServerScriptService.Server` somente quando `RunService:IsStudio()` for verdadeiro, permitindo disparar Wave 10, XP, leitura de modificadores e Stress Test de 8 bases diretamente no runtime real do `ServerMain`.
- **Benefício:** Validação reproduzível em segundos (Wave 10 Boss + fila multi-nível AFK + 176 inimigos em 8 bases a 59.2 FPS) com zero impacto em produção.

### [SUC-009] Roteador Desacoplado `SkillVFXController` em `AutoCastVFX` sem Editar Trilha A `LOCKED`
- **Contexto:** Integração dos pacotes de skills 3D do Blender (`Animações de skills/Luffy/Gatling`) no cliente sem modificar `AutoCastService.luau` nem `AutoCastVFXController.luau`.
- **Padrão:** `TrilhaBClientInit` inicializa `Client.Skills.SkillVFXController`, que escuta o mesmo evento `Remotes.GetEvent("AutoCastVFX")`, identifica o jogador pela posição `origin`, aplica distância de corte (`190` studs) e `LowQuality` (`> 75` studs) para 8 bases, orienta o VFX em direção ao `target` horizontalmente sem girar/travar o avatar (`DEC-006`) e reaproveita o efeito ativo com `RefreshTarget`.
- **Benefício:** Zero colisão entre trilhas no Git/TeamCreate, suporte imediato a fallback nativo antes do upload de `.fbx`/`.wav` e cadastro plug-and-play para futuras skills (`Goku`, `Naruto`, etc.) em `SKILL_HANDLERS`.

### [SUC-010] Template `SwordTemplate` com `GripPivot` no `(0,0,0)` + Escala `0.01x` em FBX Multi-Malha do Blender
- **Contexto:** Importação do FBX `NICHIRIN-SWORD.fbx` (`94607344434813`, 20 `MeshPart`s geradas em escala `100×` do Blender) para `Tanjiro/SunBreathing`.
- **Padrão:** Inserir o `Model` FBX via `insert_asset`, criar um container `SwordTemplate` com um `GripPivot` (`Part` invisível `0.05×0.05×0.05` em `CFrame.new(0, 0, 0)` com rotação zerada) como `PrimaryPart`, reposicionar e reescalar todos os filhos `MeshPart` por `0.01` em relação à origem mantendo suas rotações originais e aplicar explicitamente a paleta RGB/material do Blender antes de clonar no cliente.
- **Benefício:** Evita o erro `[ERR-009]` ao chamar `sword:PivotTo(pose)`, preserva o centro exato da empunhadura no `(0,0,0)` para curvas geradas no Blender (`Motion.luau`) e agiliza a integração de futuras armas multi-parte.
