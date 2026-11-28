--!strict
-- LoadoutService.luau
-- Gerencia os até 5 slots equipados do jogador (sem bônus/trava por franquia — DEC-007).
-- Integra-se diretamente à Trilha A via StarterLoadoutProvider.RegisterExternalProvider.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CardCatalog = require(Shared.Config.CardCatalog)
local GameConstants = require(Shared.Config.GameConstants)
local GameTypes = require(Shared.Types.GameTypes)
local StarterLoadoutProvider = require(Shared.Config.StarterLoadoutProvider)
local TrilhaBRemotes = require(Shared.Network.TrilhaBRemotes)

local DataService = require(script.Parent.DataService)

local LoadoutService = {}

local initialized = false

local function findCardInstance(profile: DataService.PlayerProfile, uid: string): DataService.CardInstance?
	for _, inst in ipairs(profile.cardsInventory) do
		if inst.uid == uid then
			return inst
		end
	end
	return nil
end

function LoadoutService.EquipCard(player: Player, instanceUid: string, slotIndex: number?): (boolean, string)
	if type(instanceUid) ~= "string" or instanceUid == "" then
		return false, "ID de carta inválido."
	end

	local profile = DataService.GetProfile(player)
	if not profile then
		return false, "Perfil não carregado."
	end

	local instance = findCardInstance(profile, instanceUid)
	if not instance then
		return false, "Carta não encontrada no inventário."
	end

	if not CardCatalog.HasCard(instance.cardId) then
		return false, "Carta desconhecida no catálogo."
	end

	-- Remove de outro slot se já estiver equipada em outro lugar
	local existingSlot: number? = nil
	for idx, equippedUid in ipairs(profile.equippedLoadout) do
		if equippedUid == instanceUid then
			existingSlot = idx
			break
		end
	end

	local updated = false
	local resultMsg = "Carta equipada!"

	DataService.UpdateProfile(player, function(p)
		if slotIndex ~= nil then
			if type(slotIndex) ~= "number" or slotIndex < 1 or slotIndex > GameConstants.MAX_EQUIPPED_CARDS or math.floor(slotIndex) ~= slotIndex then
				resultMsg = "Slot inválido (máximo 5 slots)."
				return false
			end

			if existingSlot then
				if slotIndex <= #p.equippedLoadout then
					if existingSlot == slotIndex then
						resultMsg = "Carta já está nesse slot."
						return false
					end
					p.equippedLoadout[existingSlot], p.equippedLoadout[slotIndex] =
						p.equippedLoadout[slotIndex], p.equippedLoadout[existingSlot]
				else
					table.remove(p.equippedLoadout, existingSlot)
					table.insert(p.equippedLoadout, instanceUid)
				end
			else
				if slotIndex <= #p.equippedLoadout then
					p.equippedLoadout[slotIndex] = instanceUid
				else
					if #p.equippedLoadout >= GameConstants.MAX_EQUIPPED_CARDS then
						resultMsg = "Todos os 5 slots já estão ocupados."
						return false
					end
					table.insert(p.equippedLoadout, instanceUid)
				end
			end
		else
			if existingSlot then
				resultMsg = "Carta já está equipada."
				return false
			end
			if #p.equippedLoadout >= GameConstants.MAX_EQUIPPED_CARDS then
				resultMsg = "Limite de 5 cartas equipadas atingido."
				return false
			end
			table.insert(p.equippedLoadout, instanceUid)
		end

		updated = true
		return true
	end)

	return updated, resultMsg
end

function LoadoutService.UnequipSlot(player: Player, slotIndex: number): (boolean, string)
	if type(slotIndex) ~= "number" or math.floor(slotIndex) ~= slotIndex then
		return false, "Slot inválido."
	end

	local removed = false
	DataService.UpdateProfile(player, function(p)
		if slotIndex < 1 or slotIndex > #p.equippedLoadout then
			return false
		end
		table.remove(p.equippedLoadout, slotIndex)
		removed = true
		return true
	end)

	if removed then
		return true, "Carta desequipada."
	end
	return false, "Slot vazio."
end

function LoadoutService.GetEquippedSkillSlots(player: Player): { GameTypes.CardSkillSlot }
	local profile = DataService.GetProfile(player)
	if not profile then
		return { StarterLoadoutProvider.GetDefaultStarterSlot() }
	end

	local slots: { GameTypes.CardSkillSlot } = {}
	for _, uid in ipairs(profile.equippedLoadout) do
		local inst = findCardInstance(profile, uid)
		if inst then
			local slot = CardCatalog.BuildSkillSlot(inst.cardId, inst.rarityTier)
			if slot then
				table.insert(slots, slot)
			end
		end
		if #slots >= GameConstants.MAX_EQUIPPED_CARDS then
			break
		end
	end

	-- Mantém compatibilidade durante prototipagem antes da abertura do 1º pacote inicial
	if #slots == 0 then
		return { StarterLoadoutProvider.GetDefaultStarterSlot() }
	end

	return slots
end

function LoadoutService.Init()
	if initialized then
		return
	end
	initialized = true

	TrilhaBRemotes.Init()
	DataService.Init()

	-- Registra nossa fonte real na ponte criada pela Trilha A
	StarterLoadoutProvider.RegisterExternalProvider(function(player: Player)
		return LoadoutService.GetEquippedSkillSlots(player)
	end)

	local equipFn = TrilhaBRemotes.GetFunction("EquipCard")
	equipFn.OnServerInvoke = function(player: Player, instanceUid: any, slotIndex: any)
		local ok, msg = LoadoutService.EquipCard(player, instanceUid, slotIndex)
		return { success = ok, message = msg }
	end

	local unequipFn = TrilhaBRemotes.GetFunction("UnequipSlot")
	unequipFn.OnServerInvoke = function(player: Player, slotIndex: any)
		local ok, msg = LoadoutService.UnequipSlot(player, slotIndex)
		return { success = ok, message = msg }
	end
end

return LoadoutService
