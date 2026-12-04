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
source = source.replace('Name = "Cartas", Text = "CARTAS"', 'Name = "Inventario", Text = "INVENTÁRIO"')
source = source.replace('Name = "PasseRank", Text = "PASSE/RANK"', 'Name = "Missoes", Text = "MISSÕES"')
source = source.replace('local CELL_W, CELL_H, GAP_X, GAP_Y = 92, 98, 10, 8', 'local CELL_W, CELL_H, GAP_X, GAP_Y = 92, 88, 10, 8')
source = source.replace('for i, spec in ipairs(Config.BUTTONS) do', 'for i, spec in ipairs(Config.BUTTONS) do', 1)
source = source.replace('\t\t{ Name = "Missoes",', '\t\t{ Name = "Base", Text = "BASE", Emoji = "⌂", Image = "", Color = Color3.fromRGB(56, 189, 248) },\n\t\t{ Name = "Praca", Text = "PRAÇA", Emoji = "⌖", Image = "", Color = Color3.fromRGB(74, 222, 128) },\n\t\t{ Name = "Missoes",', 1)
toggle = r"""
-- A aba fica fora da grade para continuar acessível com o menu recolhido.
local menuToggle = new("TextButton", {
    Name = "MenuToggle", Text = "≡  OCULTAR", Font = Config.FONT,
    TextSize = 14, TextColor3 = C.WHITE, BackgroundColor3 = C.PANEL,
    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, -160),
    Size = UDim2.fromOffset(150, 34), ZIndex = 8,
}, gui)
corner(menuToggle, 10)
stroke(menuToggle, 3)
addScale(menuToggle)
local menuExpanded = true
menuToggle.Activated:Connect(function()
    menuExpanded = not menuExpanded
    buttonsRoot.Visible = menuExpanded
    menuToggle.Text = if menuExpanded then "≡  OCULTAR" else "≡  MOSTRAR"
    gui:SetAttribute("MenuExpanded", menuExpanded)
end)
gui:SetAttribute("MenuExpanded", true)
"""
source = source.replace('local badges = {}', toggle + '\nlocal badges = {}', 1)
source = source.replace('u.Scale = (u.Parent == buttonsRoot) and s * 0.85 or s', 'u.Scale = (u.Parent == buttonsRoot or u.Parent == menuToggle) and s * 0.85 or s')
source = source.replace('local s = math.clamp(math.min(cam.ViewportSize.Y / 850, cam.ViewportSize.X / 1280), 0.4, 1.15)', 'local s = math.clamp(math.min(cam.ViewportSize.Y / 850, cam.ViewportSize.X / 1280), 0.4, 1.15)\n\tmenuToggle.Position = UDim2.new(0, 14, 0.5, 40 - (rows * CELL_H + (rows - 1) * GAP_Y) * s * 0.85 / 2 - 24 * s)')
travel_icons = r'''
	if spec.Name == "Base" or spec.Name == "Praca" then
		local art = new("Frame", {Name = "TravelIcon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(58, 54)}, face)
		local function shape(x, y, w, h, color, radius)
			local item = new("Frame", {BorderSizePixel = 0, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color}, art)
			corner(item, radius or 3) stroke(item, 2) return item
		end
		if spec.Name == "Base" then
			shape(13, 15, 32, 29, Color3.fromRGB(255, 225, 146), 3).Rotation = 45
			shape(10, 25, 38, 26, Color3.fromRGB(255, 244, 208), 3)
			shape(24, 34, 12, 17, Color3.fromRGB(54, 108, 188), 2)
		else
			shape(5, 37, 48, 15, Color3.fromRGB(115, 222, 255), 8)
			shape(26, 15, 6, 25, Color3.fromRGB(220, 250, 255), 3)
			shape(14, 23, 30, 10, Color3.fromRGB(115, 222, 255), 5)
			shape(25, 6, 8, 11, Color3.fromRGB(160, 237, 255), 4)
		end
	else
		icon(face, spec.Image, spec.Emoji, {
			Position = UDim2.new(0.5, 0, 0, 35),
			Size = UDim2.fromOffset(62, 62),
		})
	end
'''
source = source.replace('\ticon(face, spec.Image, spec.Emoji, {\n\t\tPosition = UDim2.new(0.5, 0, 0, 35),\n\t\tSize = UDim2.fromOffset(62, 62),\n\t})', travel_icons, 1)
target = root / 'src/StarterPlayer/StarterPlayerScripts/Client/MainHUD.client.luau'
import re
button_block = source.split('BUTTONS = {', 1)[1].split('STATUS_ICONS', 1)[0]
assert re.findall(r'Name = "([^"]+)"', button_block) == ['Inventario', 'Index', 'Loja', 'Pacotes', 'Trocas', 'Base', 'Praca', 'Missoes']
assert 's * 0.85' in source
target.write_text(source, encoding='utf-8', newline='\n')
print('MainHUD adaptado: demonstração desativada, ícones reais e vida no rodapé.')
