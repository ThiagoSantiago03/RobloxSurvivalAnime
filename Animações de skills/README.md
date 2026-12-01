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

### 2. Tanjiro — `Hinokami Kagura` (`Animações de skills/Tanjiro/`)
- **Status no Studio:** Integrado e validado em Playtest com espada Nichirin (`SwordTemplate` 20 `MeshPart`s + `GripPivot` no `(0,0,0)`), animação 350° horizontal em 150 frames (`Motion.luau`), rastro de fogo (`SunfirePaintedTrail`) e áudio em `ReplicatedStorage.SkillVFX.Tanjiro.SunBreathing` (`src/ReplicatedStorage/SkillVFX/Tanjiro/SunBreathing/{init,Motion}.luau`) + `Client.Skills.SkillVFXController`.
- **Assets fonte preservados aqui:** `hinokami-kagura-made-with-Voicemod.mp3`, `SOL-ROBLOX/RESPIRACAO-DO-SOL-360.blend`, `SOL-ROBLOX/meshes/NICHIRIN-SWORD.fbx`, `SOL-ROBLOX/textures/SUN-FLAME-RIBBON.png` e `SOL-ROBLOX/preview/*` (scripts demo, `.json` de build e duplicatas antigas já removidos para não confundir).
- **Asset IDs publicados e autorizados para o `universeId: 10779473165`:**
  - **Espada Nichirin (`meshes/NICHIRIN-SWORD.fbx`):** `assetId = 94607344434813` (template `SwordTemplate` com escala `0.01` = `0.74 × 4.695 × 0.55` studs e paleta do Blender aplicada).
  - **Textura de Chamas (`textures/SUN-FLAME-RIBBON.png`):** `assetId = 116872523005487` (`SunBreathing.FlameTexture` aplicada ao `SunfirePaintedTrail`).
  - **Áudio (`hinokami-kagura-made-with-Voicemod.mp3`):** `assetId = 115414779063492` (`SunBreathing.SoundId`, `2.256s` validado em Playtest).

*(Obs.: arquivos `.blend1` de autosave do Blender podem ser mantidos apenas locais via `.gitignore` para não inflar o repositório.)*
