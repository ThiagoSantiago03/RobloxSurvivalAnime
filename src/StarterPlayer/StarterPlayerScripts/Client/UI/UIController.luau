--!strict
-- UIController.luau
-- Orquestrador exclusivo de painéis modais no cliente (evita sobreposição em PC e Mobile)
-- + helper centralizado para solicitações de compra Robux via MonetizationService.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local UIController = {}

type ModalEntry = {
	gui: LayerCollector,
	onOpen: (() -> ())?,
	onClose: (() -> ())?,
}

local modals: { [string]: ModalEntry } = {}
local currentModal: string? = nil

function UIController.RegisterModal(id: string, gui: LayerCollector, onOpen: (() -> ())?, onClose: (() -> ())?)
	modals[id] = {
		gui = gui,
		onOpen = onOpen,
		onClose = onClose,
	}
	gui.Enabled = false
end

function UIController.CloseAll()
	for id, entry in pairs(modals) do
		if entry.gui.Enabled then
			entry.gui.Enabled = false
			if entry.onClose then
				entry.onClose()
			end
		end
	end
	currentModal = nil
end

function UIController.OpenModal(id: string)
	local target = modals[id]
	if not target then
		return
	end

	for otherId, entry in pairs(modals) do
		if otherId ~= id and entry.gui.Enabled then
			entry.gui.Enabled = false
			if entry.onClose then
				entry.onClose()
			end
		end
	end

	target.gui.Enabled = true
	currentModal = id
	if target.onOpen then
		target.onOpen()
	end
end

function UIController.CloseModal(id: string)
	local target = modals[id]
	if not target then
		return
	end
	target.gui.Enabled = false
	if currentModal == id then
		currentModal = nil
	end
	if target.onClose then
		target.onClose()
	end
end

function UIController.ToggleModal(id: string)
	if currentModal == id then
		UIController.CloseModal(id)
	else
		UIController.OpenModal(id)
	end
end

function UIController.GetOpenModal(): string?
	return currentModal
end

function UIController.PromptRobuxPurchase(productKey: string): (boolean, string)
	local ok, res = pcall(function()
		return TrilhaBRemotes.GetFunction("RequestRobuxPurchase"):InvokeServer(productKey)
	end)
	if not ok or type(res) ~= "table" then
		return false, "Erro ao consultar catálogo Robux."
	end

	if res.canPrompt and type(res.assetId) == "number" and res.assetId > 0 then
		local lp = Players.LocalPlayer
		if res.kind == "GamePass" then
			MarketplaceService:PromptGamePassPurchase(lp, res.assetId)
		else
			MarketplaceService:PromptProductPurchase(lp, res.assetId)
		end
		return true, "Abrindo janela de compra do Roblox..."
	end

	return false, res.message or "Produto aguardando publicação no Creator Hub."
end

return UIController
