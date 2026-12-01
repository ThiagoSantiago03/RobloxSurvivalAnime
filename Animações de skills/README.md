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
- **Status no Studio:** Integrado em `ReplicatedStorage.SkillVFX.Luffy.Gatling` + `Client.Skills.SkillVFXController` + `TrilhaBClientInit`.
- **Fallback nativo ativo:** Enquanto a malha/áudio oficiais aguardam upload no Creator Hub, o módulo já executa a animação completa de 12 trajetórias com o punho procedural (`Fist_NativeFallback`), braços elásticos e anéis de impacto de ar.
- **Pendências manuais / Open Cloud para upgrade final:**
  1. **Malha 3D (`meshes/Fist.fbx`):** importar pelo *3D Importer* do Studio (mantendo `+X` apontando para os nós dos dedos, escala ~`1.275 × 0.634 × 0.912`), renomear para `FistTemplate` e mover para dentro de `ReplicatedStorage.SkillVFX.Luffy.Gatling`.
  2. **Áudio (`audio/GATLING-4s-ORIGINAL.wav`):** enviar pelo criador dono da experiência (`Sanntiag03` / `users/3752933888`) ou autorizar o asset para o `universeId: 10779473165` e colar o ID em `Gatling.SoundId` dentro de `ReplicatedStorage.SkillVFX.Luffy.Gatling` (e no espelho `src/ReplicatedStorage/SkillVFX/Luffy/Gatling.luau`).

*(Obs.: arquivos `.blend1` de autosave do Blender podem ser mantidos apenas locais via `.gitignore` para não inflar o repositório.)*
