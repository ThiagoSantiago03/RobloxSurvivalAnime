# Animações de Skills (Biblioteca Blender → Roblox Studio)

Esta pasta centraliza os pacotes individuais de **animação + VFX 3D + áudio** das habilidades de cada personagem (Luffy, Goku, Naruto, etc.), criados fora da engine (ex.: Blender) e integrados ao jogo sem travar o movimento do avatar (`GDD.md §4` / `DEC-006`).

---

## Como está integrado no jogo (Para Thiago & IAs)

- **Não altera arquivos `LOCKED` da Trilha A:** `AutoCastService.luau`, `AutoCastVFXController.luau`, `ClientMain`, `ServerMain` e `ReplicatedStorage.Shared` permanecem intactos.
- **No `src/` e no Roblox Studio:**
  - `ReplicatedStorage.SkillVFX.<Personagem>.<Skill>` → módulos de VFX 3D das skills (espelho em `src/ReplicatedStorage/SkillVFX/`).
  - `StarterPlayer.StarterPlayerScripts.Client.Skills.SkillVFXController` → roteador cliente (inicializado em `TrilhaBClientInit`) que escuta o evento existente `AutoCastVFX` (`skillName`) e dispara o VFX 3D correspondente mirando `payload.target` sem girar ou travar o avatar do jogador.

---

## Skills Cadastradas

### 1. Luffy — `Gomu Gatling` (`Animações de skills/Luffy/`)
- **Status no Studio:** Integrado e validado visualmente com as **malhas esculpidas oficiais do Blender** em `ReplicatedStorage.SkillVFX.Luffy.Gatling` (`FistTemplate` + `ElasticArmTemplate`) + `Client.Skills.SkillVFXController` + `TrilhaBClientInit`.
- **Asset IDs publicados via Open Cloud MCP (conta `8415403998`):**
  - **Punho (`meshes/Fist.fbx`):** `assetId = 97249615665781` (`MeshId = rbxassetid://72692898198628`, importado em escala `0.01` -> `1.275 × 0.634 × 0.912` studs, com `FistMesh` rotacionado `180°` em Y dentro do `Model FistTemplate` para alinhar nós dos dedos em `+X`).
  - **Braço Elástico (`meshes/ElasticArm.fbx`):** `assetId = 108394427193795` (`MeshId = rbxassetid://70882345844829`, template `ElasticArmTemplate` dentro do módulo `Gatling`).
  - **Áudio 4s (`audio/GATLING-4s-ORIGINAL.wav`):** `assetId = 137190628816385` (`Approved`, já configurado em `Gatling.SoundId = "rbxassetid://137190628816385"`).
- **Ação única pendente (Permissão no Universe `10779473165`):**
  - Como os assets foram publicados na conta `8415403998` e o Place pertence ao `Sanntiag03` (`users/3752933888`), o áudio `137190628816385` exibiu no Output do Studio: *"A experiência não tem permissão de acesso para usar a ID do ativo 137190628816385. Clique para compartilhar o acesso"*. Basta clicar nesse aviso no Output (ou autorizar `Use` para o `universeId: 10779473165` no Creator Hub / liberar o escopo `asset-permissions:write` no MCP). Recomendado autorizar também os modelos `97249615665781` e `108394427193795` para o universo antes da publicação.

*(Obs.: arquivos `.blend1` de autosave do Blender podem ser mantidos apenas locais via `.gitignore` para não inflar o repositório.)*
