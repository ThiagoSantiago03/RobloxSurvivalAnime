--!strict
-- Adaptador do MainHUD: consome o perfil/menus existentes e preserva a HUD funcional da Trilha A.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Integration = {}
local initialized = false

function Integration.Init(gui: ScreenGui)
	if initialized then return end
	initialized = true
	local player = Players.LocalPlayer
	local pg = player:WaitForChild("PlayerGui")
	local events = gui:WaitForChild("Events")
	local function fire(name: string, ...: any)
		local event = events:FindFirstChild(name)
		if event and event:IsA("BindableEvent") then event:Fire(...) end
	end

	-- O dock antigo só é criado depois da inicialização dos menus/perfil.
	local oldDock = pg:WaitForChild("TrilhaBCardsDock", 30)
	if not oldDock then warn("[MainHUD] Inicialização da Trilha B indisponível; HUD antiga preservada.") return end
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local CardCatalog = require(Shared.Config.CardCatalog)
	local RarityConfig = require(Shared.Config.RarityConfig)
	local Remotes = require(Shared.Network.Remotes)
	local Profile = require(script.Parent.ClientProfileState)
	local Cards = require(script.Parent.CardMenuController)
	local Packs = require(script.Parent.PacksGachaController)
	local Store = require(script.Parent.StorefrontController)
	local Hub = require(script.Parent.HubMenusController)
	local Trading = require(script.Parent.TradingController)
	local Endgame = require(script.Parent.EndgameController)

	local buttonClicked = events:WaitForChild("ButtonClicked") :: BindableEvent
	buttonClicked.Event:Connect(function(name: string)
		if name == "Inventario" then Cards.OpenTab("Loadout")
		elseif name == "Index" then Cards.OpenTab("Index")
		elseif name == "Loja" then Store.Open()
		elseif name == "Pacotes" then Packs.Open()
		elseif name == "Missoes" then Hub.OpenTab("Missions")
		elseif name == "Base" or name == "Praca" then
			local remote = ReplicatedStorage:FindFirstChild("HUDTravel")
			if remote and remote:IsA("RemoteFunction") then
				task.spawn(function()
					local ok, success, message = pcall(function() return remote:InvokeServer(name) end)
					if ok and success then require(script.Parent.UIController).CloseAll()
					else warn("[MainHUD] " .. tostring(if ok then message else success)) end
				end)
			end
		elseif name == "Fusao" then Cards.OpenTab("Fusion")
		elseif name == "Roleta" then Hub.OpenTab("Wheel")
		elseif name == "Trocas" then Trading.Open()
		elseif name == "Chefes" then Endgame.Open() end
	end)

	local slotKeys: { [number]: string } = {}
	Profile.OnUpdated(function(snapshot: any)
		local byUid = {}
		for _, card in ipairs(snapshot.cardsInventory or {}) do byUid[card.uid] = card end
		for i = 1, 5 do
			local uid = (snapshot.equippedLoadout or {})[i]
			local inst = uid and byUid[uid]
			local def = inst and CardCatalog.GetCard(inst.cardId)
			local rarity = inst and RarityConfig.GetTier(inst.rarityTier)
			local key = if inst then tostring(uid) .. ":" .. tostring(inst.rarityTier) else "empty"
			if slotKeys[i] ~= key then
				slotKeys[i] = key
				if def and rarity then
					fire("SetSlot", i, def.displayName, rarity.displayName, def.imageId or def.portraitImage, rarity.color)
				else fire("SetSlot", i) end
			end
		end
	end)

	Remotes.GetEvent("PlayerRunStatsUpdated").OnClientEvent:Connect(function(payload: any)
		if typeof(payload) ~= "table" then return end
		if payload.level ~= nil then fire("SetLevel", payload.level) end
		if payload.totalGold ~= nil then fire("SetGold", payload.totalGold) end
		if payload.bestWave ~= nil then fire("SetRecord", payload.bestWave) end
	end)

	-- Desativa somente a apresentação antiga do dock; menus continuam inicializados.
	if oldDock:IsA("ScreenGui") then oldDock.Enabled = false end
	gui:SetAttribute("IntegrationReady", true)

	-- Não desativar TrilhaAHUD inteira: contém onda, boss, início/encerramento e draft.
	task.spawn(function()
		local legacy = pg:WaitForChild("TrilhaAHUD", 30)
		if not legacy then return end
		-- Só oculta o banner de prontidão; ondas e bosses continuam visíveis.
		local function watchLabel(child: Instance)
			if not child:IsA("TextLabel") then return end
			local function update()
				local ready = string.find(child.Text, "Pronta para Wave", 1, true) ~= nil
				if ready or child:GetAttribute("LeoReadyBanner") then
					child:SetAttribute("LeoReadyBanner", true)
					local holder = child.Parent
					if holder and holder:IsA("GuiObject") then holder.Visible = not ready end
				end
			end
			child:GetPropertyChangedSignal("Text"):Connect(update)
			update()
		end
		for _, child in legacy:GetDescendants() do watchLabel(child) end
		legacy.DescendantAdded:Connect(watchLabel)
		local runButton: TextButton? = nil
		for _, child in legacy:GetDescendants() do
			if child:IsA("TextButton") and string.find(child.Text, "INICIAR RUN", 1, true) then runButton = child break end
		end
		if not runButton then warn("[MainHUD] Botão da run não encontrado; painel antigo preservado.") return end
		local oldPanel = runButton.Parent :: Frame
		local controls = Instance.new("Frame")
		controls.Name = "RunControls"
		controls.AnchorPoint = Vector2.new(1, 1)
		controls.Position = UDim2.new(1, -14, 1, -16)
		controls.Size = UDim2.fromOffset(240, 44)
		controls.BackgroundTransparency = 1
		controls.Parent = gui
		runButton.Parent = controls
		runButton.Name = "RunAction"
		runButton.Position = UDim2.fromOffset(0, 0)
		runButton.Size = UDim2.fromScale(1, 1)
		runButton.Font = Enum.Font.FredokaOne
		-- O objeto original conserva suas conexões e a visibilidade por base atribuída.
		local status = gui:FindFirstChild("Status")
		local face = status and status:FindFirstChild("Face")
		for _, child in oldPanel:GetChildren() do
			if child:IsA("Frame") and face then
				child.Name = "RunXP"
				child.Parent = face
				child.Position = UDim2.fromOffset(12, 117)
				child.Size = UDim2.fromOffset(304, 5)
				break
			end
		end
		oldPanel.Visible = false
		local scale = Instance.new("UIScale")
		scale.Parent = controls
		local cameraConnection: RBXScriptConnection? = nil
		local function resize()
			local camera = workspace.CurrentCamera
			if camera then scale.Scale = math.clamp(math.min(camera.ViewportSize.Y / 850, camera.ViewportSize.X / 1280), 0.4, 1.15) end
		end
		local function cameraChanged()
			if cameraConnection then cameraConnection:Disconnect() end
			local camera = workspace.CurrentCamera
			if camera then cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize) end
			resize()
		end
		workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(cameraChanged)
		cameraChanged()
	end)

	local board = gui:FindFirstChild("Board")
	local face = board and board:FindFirstChild("Face")
	if face then
		for _, slot in face:GetChildren() do
			if slot:IsA("Frame") and string.match(slot.Name, "^Slot%d+$") then
				local button = Instance.new("TextButton")
				button.Name = "OpenLoadout"
				button.Text = ""
				button.BackgroundTransparency = 1
				button.Size = UDim2.fromScale(1, 1)
				button.ZIndex = 8
				button.Parent = slot
				button.Activated:Connect(function() Cards.OpenTab("Loadout") end)
			end
		end
	end
	print("[MainHUD] Integrada: vida/cartas no rodapé, menus à esquerda e 15 raridades.")
end

return Integration
