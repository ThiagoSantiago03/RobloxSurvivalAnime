local bases = workspace.Map.Bases
for _,base in bases:GetChildren() do
	local floor = base:FindFirstChild("ArenaFloor")
	if not floor or not floor:IsA("BasePart") then continue end
	for _,name in {"RunControlPad","BaseShopStand","OwnerSign"} do
		local old = base:FindFirstChild(name)
		if old then old:Destroy() end
	end
	for _,marker in base.EnemySpawns:GetChildren() do
		if marker:IsA("BasePart") then marker.Transparency=1 marker.CanCollide=false marker.CanQuery=false marker.CanTouch=false end
	end
	base.PlayerSpawn.Transparency=1
	floor.Material=Enum.Material.Slate
	floor.Color=Color3.fromRGB(45,52,62)
	local rim=base:FindFirstChild("ArenaBorderGlow")
	if rim and rim:IsA("BasePart") then rim.Color=Color3.fromRGB(61,98,108) end
	if not floor:FindFirstChild("OwnerHologram") then
		local g=Instance.new("BillboardGui")
		g.Name="OwnerHologram" g.Size=UDim2.fromOffset(154,74) g.MaxDistance=135 g.AlwaysOnTop=false g.Enabled=false g.Parent=floor
		local portrait=Instance.new("ImageLabel") portrait.Name="Portrait" portrait.Size=UDim2.fromOffset(46,46) portrait.Position=UDim2.new(.5,-23,0,0) portrait.BackgroundColor3=Color3.fromRGB(24,36,43) portrait.Parent=g
		local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(1,0) corner.Parent=portrait
		local line=Instance.new("UIStroke") line.Color=Color3.fromRGB(120,214,224) line.Thickness=2 line.Parent=portrait
		local label=Instance.new("TextLabel") label.Name="Owner" label.Text="" label.Position=UDim2.fromOffset(0,50) label.Size=UDim2.new(1,0,0,24) label.BackgroundTransparency=1 label.Font=Enum.Font.GothamBold label.TextSize=16 label.TextColor3=Color3.new(1,1,1) label.TextStrokeTransparency=.25 label.Parent=g
	end
	local hologram = floor:FindFirstChild("OwnerHologram")
	if hologram and hologram:IsA("BillboardGui") then
		local height = if base.Name == "Base_1" then 50 else 19
		hologram.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	end
	if not base:FindFirstChild("ArenaTrim") then
		local trim=Instance.new("Folder") trim.Name="ArenaTrim" trim.Parent=base
		for side=0,3 do
			local frame=floor.CFrame*CFrame.Angles(0,math.rad(side*90),0)
			local width=if side%2==0 then floor.Size.X else floor.Size.Z
			local depth=if side%2==0 then floor.Size.Z else floor.Size.X
			for _,sign in {-1,1} do
				local rail=Instance.new("Part") rail.Name="EdgeInlay" rail.Anchored=true rail.CanCollide=false rail.CanTouch=false rail.CanQuery=false rail.Material=Enum.Material.Metal rail.Color=Color3.fromRGB(90,106,115) rail.Size=Vector3.new(width*.32,.08,1.2) rail.CFrame=frame*CFrame.new(sign*width*.27,floor.Size.Y/2+.03,depth/2-2) rail.Parent=trim
			end
		end
	end
end
return #bases:GetChildren()
