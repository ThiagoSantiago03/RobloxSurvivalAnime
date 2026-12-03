# Prompt para colar no ChatGPT (com o MCP do Roblox Studio ligado)

Cole o texto abaixo e, junto, o conteúdo do arquivo `MainHUD.client.lua`.

---

Preciso que você implemente um HUD novo no meu jogo do Roblox (roguelike de cartas: o personagem desvia das skills e as cartas são as habilidades, tipo Naruto, Luffy, Tanjiro).

O HUD já está pronto em código no script `MainHUD.client.lua` que estou te enviando. Ele cria tudo por código: painel de status à esquerda em cima (vida, nível, ouro, recorde de wave), 4 botões à esquerda no meio (Cartas, Index, Loja, Passe/Rank) e o board de cartas embaixo no centro. **Não mude o visual nem o estilo.** Só implemente, ligue no jogo e corrija erros.

## Passos

1. Crie um **LocalScript** chamado `MainHUD` em `StarterPlayer > StarterPlayerScripts` com o código que enviei, exatamente como está.

2. **Desative o HUD antigo.** Ache o(s) ScreenGui(s) do HUD atual (tem os textos "Vida", "Nível / Ouro Total / Recorde: Wave", os slots "Naruto", "Luffy", "Tanjiro", "Slot 4", "Slot 5" e os botões Cartas, Pacotes, Fusão 3+1, Index, Passe/Rank, Roleta, Trocas, Chefes). Coloque `Enabled = false` neles. **Não apague**, porque outros scripts podem referenciar.

3. **Ligue os botões novos nos menus que já existem.** Descubra quais scripts abriam as janelas de Cartas, Index, Loja e Passe/Rank pelos botões antigos e faça eles escutarem o evento novo:
   ```lua
   local events = game.Players.LocalPlayer.PlayerGui:WaitForChild("MainHUD"):WaitForChild("Events")
   events.ButtonClicked.Event:Connect(function(nome)
       -- nome: "Cartas", "Index", "Loja" ou "PasseRank"
   end)
   ```
   Se o jogo ainda não tem uma janela de Loja, deixe o evento pronto e me avise.

4. **Ligue os slots de cartas.** Sempre que o deck/cartas equipadas mudarem, dispare:
   ```lua
   events.SetSlot:Fire(indice, "NomeDaCarta", "Raridade", "rbxassetid://ID_opcional")
   events.SetSlot:Fire(indice) -- esvazia o slot
   ```
   Raridades aceitas: Comum, Raro, Épico, Lendário, Mítico. Depois de ligar, mude `DEMO_MODE` para `false` no topo do script.

5. **Nível, ouro e recorde de wave.** O script já lê sozinho de Attributes do Player ou de leaderstats chamados Nivel/Nível/Level, Ouro/Gold/Coins e Recorde/BestWave/Record. Veja como o jogo guarda esses valores hoje: se os nomes forem outros, adicione em `Config.BINDINGS`; se forem atualizados por RemoteEvent, dispare `SetLevel`, `SetGold` e `SetRecord` no cliente. A vida já vem direto do Humanoid.

6. **Teste em Play** e me diga se apareceu algum erro no Output. Se der erro, corrija sem redesenhar a interface.

## Observações

- Por enquanto só existem 4 botões. Os outros do HUD antigo (Pacotes, Fusão 3+1, Roleta, Trocas, Chefes) ficam fora até eu pedir. Quando eu pedir, é só adicionar uma linha em `Config.BUTTONS` e a grade se ajusta sozinha.
- Os ícones 3D estão como PNG na pasta `icones/` (cartas, index, loja, passe, vida, nivel, ouro, wave). Eu vou subir no Roblox e te passar os IDs. Quando eu passar, coloque cada ID (`rbxassetid://...`) no campo `Image` do botão correspondente ou em `Config.STATUS_ICONS` (vida = Heart, nivel = Level, ouro = Gold, wave = Record). Enquanto o campo estiver vazio o HUD usa emoji. Se o ícone aparecer em branco, o ID provavelmente é do Decal e não da Imagem: confira o ID da imagem no Asset Manager.
- `SetBadge:Fire("Cartas", true)` mostra uma bolinha vermelha "!" no botão, para avisar de novidade.
