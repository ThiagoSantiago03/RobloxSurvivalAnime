from pathlib import Path

root = Path(__file__).resolve().parents[1]
source = (root / 'Hud menus/MainHUD.client.lua').read_text(encoding='utf-8')
source = source.replace('DEMO_MODE = true,', 'DEMO_MODE = false,', 1)
source = source.replace('Gold = { "Ouro",', 'Gold = { "TotalGold", "Ouro",', 1)
source = source.replace('Position = UDim2.fromOffset(14, 14),\n\tSize = UDim2.fromOffset(328, 132),', 'AnchorPoint = Vector2.new(0, 1),\n\tPosition = UDim2.new(0, 14, 1, -12),\n\tSize = UDim2.fromOffset(328, 132),', 1)
source = source.replace('local function setSlot(i, name, rarity, image)', 'local function setSlot(i, name, rarity, image, rarityColor)', 1)
source = source.replace('local col = Config.RARITY[rarityName] or Config.RARITY["Comum"]', 'local col = rarityColor or Config.RARITY[rarityName] or Config.RARITY["Comum"]', 1)
source = source.replace('local s = math.clamp(cam.ViewportSize.Y / 850, 0.55, 1.15)', 'local s = math.clamp(math.min(cam.ViewportSize.Y / 850, cam.ViewportSize.X / 1280), 0.4, 1.15)', 1)
ids = {'Cartas':'105553252731525','Index':'124913974688159','Loja':'137140634904217','PasseRank':'103635295965382'}
lines = source.splitlines()
for i, line in enumerate(lines):
    for name, asset in ids.items():
        if 'Name = "'+name+'"' in line:
            lines[i] = line.replace('Image = ""', 'Image = "rbxassetid://'+asset+'"')
    for name, asset in {'Heart':'127802114823977','Level':'121530753301000','Gold':'95069506773237','Record':'122543354241554'}.items():
        if line.lstrip().startswith(name+' = { Emoji ='):
            lines[i] = line.replace('Image = ""', 'Image = "rbxassetid://'+asset+'"')
source = '\n'.join(lines)+'\n'
source = source.replace('\t\t{ Name = "PasseRank",', '\t\t{ Name = "Fusao", Text = "FUSÃO", Emoji = "", Image = "rbxassetid://105553252731525", Color = Color3.fromRGB(129, 110, 238) },\n\t\t{ Name = "Roleta", Text = "ROLETA", Emoji = "", Image = "rbxassetid://122543354241554", Color = Color3.fromRGB(236, 90, 165) },\n\t\t{ Name = "Trocas", Text = "TROCAS", Emoji = "", Image = "rbxassetid://105553252731525", Color = Color3.fromRGB(51, 190, 180) },\n\t\t{ Name = "Chefes", Text = "CHEFES", Emoji = "", Image = "rbxassetid://122543354241554", Color = Color3.fromRGB(248, 109, 87) },\n\t\t{ Name = "PasseRank",', 1)
source = source.replace('DisplayOrder = 10,', 'DisplayOrder = 10,\n\tIgnoreGuiInset = false,', 1)
source = '\n'.join(line for line in source.splitlines() if not any('Name = "'+name+'"' in line for name in ('Fusao', 'Roleta', 'Chefes'))) + '\n'
source = source.replace('\t\t{ Name = "Trocas",', '\t\t{ Name = "Pacotes", Text = "PACOTES", Emoji = "", Image = "rbxassetid://119052064338764", Color = Color3.fromRGB(255, 174, 43) },\n\t\t{ Name = "Trocas",', 1)
source = source.replace('u.Scale = s', 'u.Scale = (u.Parent == buttonsRoot) and s * 0.85 or s', 1)
source += '\n-- Integração com os sistemas reais, sem substituir módulos da Trilha A.\nrequire(script.Parent:WaitForChild("UI"):WaitForChild("MainHUDIntegration")).Init(gui)\n'
source = source.replace('Name = "Trocas", Text = "TROCAS", Emoji = "", Image = "rbxassetid://105553252731525"', 'Name = "Trocas", Text = "TROCAS", Emoji = "", Image = "rbxassetid://124669133533936"', 1)
target = root / 'src/StarterPlayer/StarterPlayerScripts/Client/MainHUD.client.luau'
import re
button_block = source.split('BUTTONS = {', 1)[1].split('STATUS_ICONS', 1)[0]
assert re.findall(r'Name = "([^"]+)"', button_block) == ['Cartas', 'Index', 'Loja', 'Pacotes', 'Trocas', 'PasseRank']
assert 's * 0.85' in source
target.write_text(source, encoding='utf-8', newline='\n')
print('MainHUD adaptado: demonstração desativada, ícones reais e vida no rodapé.')
