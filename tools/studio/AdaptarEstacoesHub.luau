local hub = workspace.Map.HubCentral
local plaza = hub.HubPlaza
assert(hub:FindFirstChild("MountainVillage"), "Monte a vila circular primeiro")
local wood = Color3.fromRGB(100,57,40)
local dark = Color3.fromRGB(52,37,29)
local stone = Color3.fromRGB(131,119,98)
local roof = Color3.fromRGB(58,54,49)
local gold = Color3.fromRGB(221,169,92)
local paper = Color3.fromRGB(252,230,190)

local additions = Instance.new("Model")
additions.Name = "VillageStationDecor"

local function decor(name, size, frame, material, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = frame
	p.Material = material
	p.Color = color
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Parent = additions
	return p
end

local function styleLabel(anchor, title, subtitle, offset)
	local gui = anchor.StationLabel
	gui.Size = UDim2.fromOffset(154,42)
	gui.StudsOffset = Vector3.new(0,offset,0)
	gui.MaxDistance = 36
	gui.AlwaysOnTop = false
	local frame = gui.Frame
	frame.BackgroundColor3 = dark
	frame.BackgroundTransparency = .15
	frame.Title.Text = title
	frame.Title.TextColor3 = paper
	frame.Subtitle.TextColor3 = gold
	if subtitle then frame.Subtitle.Text = subtitle end
	for _, object in frame:GetDescendants() do
		if object:IsA("UIStroke") then
			object.Color = if object.Parent == frame then gold else dark
			object.Thickness = 1
		end
	end
end

for _, name in {"PortalBossRush","PortalBossRaid"} do
	local portal = plaza[name]
	portal.Material = Enum.Material.Cobblestone
	portal.Color = stone
	for _, beam in plaza[name.."_Arch"]:GetChildren() do
		if beam:IsA("BasePart") then
			beam.Material = Enum.Material.Wood
			beam.Color = wood
		end
	end
	local gateway = CFrame.new(portal.Position.X,0,portal.Position.Z)
	for _, side in {-1,1} do
		decor("PortalRoof",Vector3.new(14,.5,3.1),
			gateway*CFrame.new(0,17.65,side*1.35)*CFrame.Angles(side*math.rad(20),0,0),Enum.Material.Slate,roof)
		decor("PortalLantern",Vector3.new(1.2,1.7,1.2),
			gateway*CFrame.new(side*4.6,14.8,0),Enum.Material.SmoothPlastic,gold)
	end
	decor("PortalRidge",Vector3.new(14.5,.55,.72),gateway*CFrame.new(0,18.24,0),Enum.Material.Slate,roof)
	if name == "PortalBossRush" then
		styleLabel(portal,"Boss Rush","Desafio solo",10.5)
	else
		styleLabel(portal,"Boss Raid","Desafio em equipe",10.5)
	end
end

local market = plaza.MercadinhoCentral
market.Material = Enum.Material.WoodPlanks
market.Color = wood
market.StationLabel.Enabled = false

local ranking = plaza.LeaderboardMonument
ranking.Material = Enum.Material.Cobblestone
ranking.Color = stone
decor("MonumentCap",Vector3.new(11.7,.55,11.7),
	CFrame.new(ranking.Position + Vector3.new(0,ranking.Size.Y/2+.275,0)),Enum.Material.Slate,roof)
styleLabel(ranking,"Classificação","Recordes de ondas",5.5)

local wheel = plaza.RoletaSazonal
wheel.Material = Enum.Material.WoodPlanks
wheel.Color = dark
for _, object in wheel.Roleta3DModel:GetDescendants() do
	if object:IsA("BasePart") and object.Material == Enum.Material.Neon then
		object.Material = Enum.Material.Metal
		object.Color = gold
	end
end
styleLabel(wheel,"Roda de Giro",nil,13.2)

local previous = hub:FindFirstChild(additions.Name)
if previous then previous:Destroy() end
additions.Parent = hub
return "Mercado, classificação, roda e dois portais adaptados"
