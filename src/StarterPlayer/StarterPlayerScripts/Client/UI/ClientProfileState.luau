--!strict
-- ClientProfileState.luau
-- Mantém o cache reativo local do perfil sincronizado com TrilhaBRemotes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local ClientProfileState = {}

local currentSnapshot: { [string]: any }? = nil
local listeners: { ({ [string]: any }) -> () } = {}
local initialized = false

local function notifyAll(snap: { [string]: any })
	for _, cb in ipairs(listeners) do
		task.spawn(cb, snap)
	end
end

function ClientProfileState.GetSnapshot(): { [string]: any }?
	return currentSnapshot
end

function ClientProfileState.OnUpdated(callback: ({ [string]: any }) -> ())
	table.insert(listeners, callback)
	if currentSnapshot then
		task.spawn(callback, currentSnapshot)
	end
end

function ClientProfileState.Refresh()
	task.spawn(function()
		local fn = TrilhaBRemotes.GetFunction("GetProfileSnapshot")
		local ok, snap = pcall(function()
			return fn:InvokeServer()
		end)
		if ok and type(snap) == "table" then
			currentSnapshot = snap
			notifyAll(snap)
		end
	end)
end

function ClientProfileState.Init()
	if initialized then
		return
	end
	initialized = true

	task.spawn(function()
		local ev = TrilhaBRemotes.GetEvent("ProfileUpdated")
		ev.OnClientEvent:Connect(function(snap: any)
			if type(snap) == "table" then
				currentSnapshot = snap
				notifyAll(snap)
			end
		end)
		ClientProfileState.Refresh()
	end)
end

return ClientProfileState
