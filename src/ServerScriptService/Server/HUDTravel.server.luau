--!strict
-- Viagens da HUD: destino escolhido e validado no servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bases = require(script.Parent.Services.BaseAllocationService)
local remote = Instance.new("RemoteFunction")
remote.Name = "HUDTravel"
local lastRequest: {[Player]: number} = {}
remote.OnServerInvoke = function(player: Player, destination: any)
	if destination ~= "Base" and destination ~= "Praca" then return false, "Destino inválido." end
	local now = os.clock()
	if lastRequest[player] and now - lastRequest[player] < 0.75 then return false, "Aguarde um instante." end
	lastRequest[player] = now
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then return false, "Aguarde seu personagem." end
	local target: CFrame
	if destination == "Base" then
		local base = Bases.GetPlayerBase(player)
		if not base or base.ownerUserId ~= player.UserId then return false, "Sua base ainda não está disponível." end
		target = base.playerSpawn.CFrame + Vector3.new(0, 4, 0)
	else
		local map = workspace:FindFirstChild("Map")
		local hub = map and map:FindFirstChild("HubCentral")
		local plaza = hub and hub:FindFirstChild("HubPlaza")
		local floor = plaza and plaza:FindFirstChild("HubFloor")
		if not floor or not floor:IsA("BasePart") then return false, "Praça indisponível." end
		-- Centro da praça existente, sem alterar geometria ou iniciar/encerrar runs.
		target = CFrame.new(floor.Position + Vector3.new(0, 5, 0))
	end
	humanoid.Sit = false
	character:PivotTo(target)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	return true, ""
end
remote.Parent = ReplicatedStorage
Players.PlayerRemoving:Connect(function(player) lastRequest[player] = nil end)
