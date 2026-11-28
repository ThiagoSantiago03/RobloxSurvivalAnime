--!strict
-- UIController.luau
-- Orquestrador exclusivo de painéis modais no cliente (evita sobreposição em PC e Mobile).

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

return UIController
