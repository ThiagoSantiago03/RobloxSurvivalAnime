-- OPCIONAL: LocalScript em StarterPlayerScripts. Tecla G para testar.
local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local Gatling=require(game:GetService("ReplicatedStorage"):WaitForChild("Gatling"))
local current
UserInputService.InputBegan:Connect(function(input,processed)
	if processed or input.KeyCode~=Enum.KeyCode.G then return end
	local character=Players.LocalPlayer.Character
	if not character or (current and not current.Finished) then return end
	current=Gatling.Play(character)
end)
