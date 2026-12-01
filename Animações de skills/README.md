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
- **Status no Studio:** Integrado e validado com malhas oficiais, áudio 4s e leque horizontal (centro + arcos laterais) em `ReplicatedStorage.SkillVFX.Luffy.Gatling` (`src/ReplicatedStorage/SkillVFX/Luffy/Gatling.luau`) + `Client.Skills.SkillVFXController`.
- **Assets fonte preservados aqui:** `GATLING-ROBLOX.blend`, `GATLING-PREVIEW-COM-SOM.mp4`, `meshes/{Fist,ElasticArm}.fbx|.obj|.mtl` e `audio/GATLING-4s-ORIGINAL.wav|.mp3` (arquivos demo antigos já removidos para não confundir).
- **Asset IDs publicados e autorizados para o `universeId: 10779473165`:**
  - **Punho (`meshes/Fist.fbx`):** `assetId = 97249615665781` (`MeshId = rbxassetid://72692898198628`, escala `0.01` = `1.275 × 0.634 × 0.912` studs, alinhado por `BLENDER_FIST_ROTATION` no `Gatling.luau`).
  - **Braço Elástico (`meshes/ElasticArm.fbx`):** `assetId = 108394427193795` (`MeshId = rbxassetid://70882345844829`, template `ElasticArmTemplate`).
  - **Áudio 4s (`audio/GATLING-4s-ORIGINAL.wav`):** `assetId = 137190628816385` (`Gatling.SoundId`, `4.0s` validado em Playtest).

*(Obs.: arquivos `.blend1` de autosave do Blender podem ser mantidos apenas locais via `.gitignore` para não inflar o repositório.)*
