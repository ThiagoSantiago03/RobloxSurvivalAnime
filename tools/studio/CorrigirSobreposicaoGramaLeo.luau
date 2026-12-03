-- Corrige a sobreposição visual do chão sem alterar a colisão ou as alturas.
local model = assert(workspace:FindFirstChild('WorldGrass_Leo'), 'Grama ausente')
local field = assert(model:FindFirstChild('GrassField'), 'Campo ausente')
local base = assert(workspace:FindFirstChild('Baseplate'), 'Baseplate ausente')
if base:GetAttribute('LeoGrass_OriginalTransparency') == nil then
 base:SetAttribute('LeoGrass_OriginalTransparency', base.Transparency)
end
base.Transparency = 1
for _, layer in base:GetChildren() do
 if layer:IsA('Texture') or layer:IsA('Decal') then
  if layer:GetAttribute('LeoGrass_OriginalTransparency') == nil then
   layer:SetAttribute('LeoGrass_OriginalTransparency', layer.Transparency)
  end
  layer.Transparency = 1
 end
end
local top = field.Position.Y + field.Size.Y / 2
field.Size = Vector3.new(field.Size.X, 2, field.Size.Z)
field.Position = Vector3.new(field.Position.X, top - 1, field.Position.Z)
model:SetAttribute('BaseplateVisualHidden', true)
return {baseTransparency=base.Transparency,baseCollision=base.CanCollide,grassTop=field.Position.Y+field.Size.Y/2,grassThickness=field.Size.Y}
