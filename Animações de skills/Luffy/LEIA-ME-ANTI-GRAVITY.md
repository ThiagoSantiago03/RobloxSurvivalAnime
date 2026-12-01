# Gatling — entrega para Anti-Gravity

Pedido: somente rajada de braços e punhos, estilo anime para Roblox, duração de 4 segundos. Referência: https://www.youtube.com/watch?v=4qyoatXLcWU, trecho 00:00–00:04. A base já existente foi reutilizada. Nesta sessão o YouTube não abriu pela ferramenta web; a inspeção visual do trecho está registrada no diário de 28/11. Não há transcrição literal de fala nesta entrega.

## Estado real em 30/11/2026

Modelagem e animação existem no Blender e foram inspecionadas pelo MCP. Malhas FBX/OBJ exportadas. Áudio substituído pelo MP3 enviado pelo usuário: `gomu-gomu-no,-gatling-gun!!!-made-with-Voicemod.mp3` (6.672 segundos). Usado somente o trecho 00:00–00:04, sem mudar velocidade ou altura. WAV mono PCM 16-bit/44.1 kHz para integração. Não foi verificado se este MP3 coincide com o áudio do link YouTube; a fonte efetiva é o arquivo fornecido. O som sintetizado anterior foi substituído.

O Studio MCP retornou zero conexões. O modelo XML e o lugar de demonstração foram gerados e analisados como XML, mas NÃO foram abertos nem testados no Roblox. Nenhum jogo existente foi modificado. Não houve upload nem publicação; os IDs de áudio e malha continuam pendentes.

## Arquivos

- `GATLING-ROBLOX.blend`: fonte animada, 120 frames/30 fps, cena `GOMU GOMU • GATLING`, frame de apresentação 62. Fonte anterior preservada na pasta acima. A coleção `EXPORT ONLY` é oculta.
- `meshes/Fist.fbx` e `.obj`: punho esculpido compartilhável, 991 vértices/1499 polígonos. Direção da pancada: eixo local +X. Exportação estática; animação é executada pelo módulo abaixo.
- `meshes/ElasticArm.fbx` e `.obj`: braço elástico, 720 vértices/702 polígonos. Comprimento no eixo local X. Alternativa de malha para refinamento futuro; o módulo atual usa cilindros nativos.
- `Gatling.rbxmx`: ModuleScript importável, inclui o controlador visual. Não contém MeshIds publicados. Sem `FistTemplate`, gera punhos simplificados de peças arredondadas; esse fallback não é idêntico ao punho esculpido no Blender.
- `Gatling-DEMO.rbxlx`: lugar separado com chão, spawn e teste na tecla G. Abri-lo não integra nada ao jogo principal. Salvar uma cópia antes de alterar.
- `Gatling.luau`: mesmo código do ModuleScript, disponível para edição pela IA.
- `Demo.client.luau`: LocalScript opcional de teste, sem dano, equipado apenas com tecla G.
- `audio/GATLING-FONTE-USUARIO.mp3`: arquivo fornecido integral, preservado.
- `audio/GATLING-4s-ORIGINAL.wav`: trecho 00:00–00:04 do MP3 fornecido pelo usuário.
- `GATLING-PREVIEW-COM-SOM.mp4`: prévia Blender com WAV sincronizado; não é captura de Roblox.

## Instrução pronta para a IA

> Integre o pacote desta pasta ao meu personagem. Leia este documento primeiro. Faça backup do jogo. Importe `Gatling.rbxmx` como `ReplicatedStorage.Gatling`. Importe `meshes/Fist.fbx` pelo importador 3D, ajuste escala e orientação conforme abaixo, renomeie a malha para `FistTemplate` e coloque-a dentro do ModuleScript. Envie `audio/GATLING-4s-ORIGINAL.wav` ao criador correto da experiência, autorize seu uso nessa experiência e configure `Gatling.SoundId` com o ID real. Ligue `Gatling.Play(character)` ao sistema de habilidades existente no cliente. O servidor do meu jogo decide cooldown, alcance, acerto e dano; não aceite esses valores do cliente. Use o RemoteEvent já existente para avisar os clientes autorizados a exibir o efeito. Teste o golpe por 4 segundos, a limpeza ao cancelar/morrer, o áudio e a exibição para outros jogadores. Não publique o jogo. Registre o resultado observado.

## Importar o punho esculpido

O fallback funciona sem upload de malhas, mas para reproduzir a escultura do Blender importe o FBX. Um único MeshPart é reutilizado por clonagem nas 12 trajetórias. O template deve ser BasePart ou Model e ter `Archivable=true`; fica armazenado dentro do ModuleScript, não em Workspace. Não precisa de rig, Humanoid nem AnimationId. A animação de objetos do Blender não é uma animação R15 do personagem.

Mantenha o eixo +X da malha apontando para os nós dos dedos. A exportação FBX converte Z-up para Y-up. Confira a direção no importador. A dimensão longa do punho fica perto de 1.275 studs, altura de .634 e largura de .912, antes de `Scale`. Não mantenha escala automática de dezenas de studs. Para Model, ajuste o pivô junto ao centro da palma; para MeshPart, use `PivotOffset` se necessário. Rotação ou escala incorreta deve ser corrigida no template, antes de testar a habilidade. O módulo orienta o eixo +X para a direção do disparo.

O braço do módulo é uma aproximação por cilindro liso e os anéis são arcos de segmentos reutilizados. O brilho do Blender não transfere automaticamente. A paridade visual entre exportação e runtime precisa de avaliação no Studio.

## API no cliente

```lua
local Gatling = require(game:GetService("ReplicatedStorage"):WaitForChild("Gatling"))
local handle = Gatling.Play(character, {
    Scale = 1,
    LowQuality = false, -- 6 trajetórias se true; 12 se false
    -- SoundId = "rbxassetid://ID_REAL_APOS_UPLOAD",
    -- Color = Color3.fromRGB(230, 164, 113),
    -- FistTemplate = templateImportado,
})
-- Interrupção antecipada:
-- handle:Cancel()
-- handle.Finished indica término ou cancelamento.
```

Execute `Play` em LocalScript. A mesma chamada no mesmo personagem cancela o efeito anterior. As peças são ancoradas e sem colisão, toque ou consulta física. O efeito acompanha HumanoidRootPart. Não modifica corpo, câmera, movimentação ou scripts existentes. O código não causa dano e não implementa cooldown. A configuração de qualidade limita o custo por instância; desempenho com vários jogadores ainda não foi medido.

No respawn ou morte, cancele o handle no sistema de habilidades. Se root/personagem forem removidos, o módulo limpa sozinho. Conecte o evento de morte do Humanoid caso queira interromper no instante em que a vida chega a zero.

## Validação pendente no Studio

Abrir o DEMO e pressionar G; repetir após término e durante morte/respawn; conferir saída sem erros e ausência de `Gatling_LocalVFX` após 4 segundos. Importar Fist.fbx e conferir orientação, tamanho e dedos. Enviar o WAV, configurar SoundId real e confirmar carregamento/permissão. Testar duas janelas cliente e replicação via sistema do jogo. Conferir qualidade reduzida e enquadramento durante jogo. Sem esses passos, considerar pacote preparado, não integração validada.

Referências de API consultadas: https://create.roblox.com/docs/reference/engine/classes/RunService.md e https://create.roblox.com/docs/reference/engine/classes/Sound.
