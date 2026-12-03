-- Camada decorativa independente, aplicada em Edit via MCP em 03/12/2026.
local name='WorldGrass_Leo'
assert(not workspace:FindFirstChild(name),'Camada de grama já existe')
local model=Instance.new('Model');model.Name=name
model:SetAttribute('Owner','Leo');model:SetAttribute('Purpose','Grama decorativa do mundo')
local floor=Instance.new('Part');floor.Name='GrassField';floor.Size=Vector3.new(2048,0.08,2048);floor.Position=Vector3.new(0,0.045,0);floor.Color=Color3.fromRGB(103,157,63);floor.Material=Enum.Material.Grass;floor.Anchored=true;floor.CanCollide=false;floor.CanTouch=false;floor.CanQuery=false;floor.CastShadow=false;floor.TopSurface=Enum.SurfaceType.Smooth;floor.BottomSurface=Enum.SurfaceType.Smooth;floor.Parent=model
model.Parent=workspace
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={workspace.Map}
local rng=Random.new(3719);local added=0
local colors={Color3.fromRGB(116,174,71),Color3.fromRGB(130,184,76),Color3.fromRGB(88,147,56)}
for i=1,850 do
local x=rng:NextNumber(-820,820);local z=rng:NextNumber(-820,820)
local hit=workspace:Raycast(Vector3.new(x,60,z),Vector3.new(0,-68,0),params)
local nearArena=false
for _,base in workspace.Map.Bases:GetChildren() do local arena=base:FindFirstChild('ArenaFloor');if arena then local p=arena.CFrame:PointToObjectSpace(Vector3.new(x,0.5,z));if math.abs(p.X)<arena.Size.X/2+5 and math.abs(p.Z)<arena.Size.Z/2+5 then nearArena=true;break end end end
if not hit and not nearArena and Vector2.new(x,z).Magnitude>103 then
local cluster=Instance.new('Model');cluster.Name='GrassTuft'
local angle=rng:NextNumber(0,math.pi*2)
for blade=1,3 do local p=Instance.new('WedgePart');p.Name='Blade';local h=rng:NextNumber(0.65,1.35);p.Size=Vector3.new(0.075,h,rng:NextNumber(0.25,0.45));p.CFrame=CFrame.new(x+(blade-2)*0.16,0.085+h/2,z)*CFrame.Angles(0,angle+(blade-2)*0.75,math.rad((blade-2)*18));p.Color=colors[rng:NextInteger(1,#colors)];p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=cluster end
cluster.Parent=model;added+=1
end
if i%100==0 then task.wait()end
end
model:SetAttribute('TuftCount',added)
return {model=model:GetFullName(),tufts=added,parts=#model:GetDescendants(),groundTop=0.085}
