--!strict
-- Vitrine dos produtos existentes; delega compras e regras aos controladores atuais.
local Players = game:GetService("Players")
local Theme = require(script.Parent.UITheme)
local UI = require(script.Parent.UIController)
local Packs = require(script.Parent.PacksGachaController)
local Hub = require(script.Parent.HubMenusController)
local Trading = require(script.Parent.TradingController)
local Store = {}
local initialized = false
local render: (() -> ())? = nil
local ID = "Storefront"

local function init()
	if initialized then return end
	initialized = true
	local C = Theme.Colors
	local gui = Theme.CreateScreenGui("StorefrontGui", 17)
	local backdrop = Theme.CreateFrame(gui, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Color3.fromRGB(2, 6, 23))
	backdrop.BackgroundTransparency = 0.4
	local modal = Theme.CreateFrame(backdrop, UDim2.fromScale(0.78, 0.78), UDim2.fromScale(0.5, 0.5), C.BgPanel, 20)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	local limit = Instance.new("UISizeConstraint") limit.MaxSize = Vector2.new(1000, 660) limit.Parent = modal
	Theme.AddStroke(modal, C.AccentGreen, 3)
	Theme.CreateLabel(modal, "LOJA", UDim2.fromScale(0.5, 0.09), UDim2.fromScale(0.035, 0.025), C.AccentGreen, 30, true).TextXAlignment = Enum.TextXAlignment.Left
	local close = Theme.CreateButton(modal, "X Fechar", UDim2.fromScale(0.17, 0.08), UDim2.fromScale(0.80, 0.03), C.AccentRed, 16)
	close.Name = "CloseStore" close.Activated:Connect(function() UI.CloseModal(ID) end)
	Theme.CreateLabel(modal, "Pacotes, passes e recursos do jogo", UDim2.fromScale(0.9, 0.05), UDim2.fromScale(0.035, 0.12), C.TextMuted, 16, false).TextXAlignment = Enum.TextXAlignment.Left
	local body = Theme.CreateFrame(modal, UDim2.fromScale(0.94, 0.77), UDim2.fromScale(0.03, 0.20), C.BgDeep, 16)
	local status = Theme.CreateLabel(modal, "", UDim2.fromScale(0.70, 0.06), UDim2.fromScale(0.27, 0.12), C.AccentGold, 13, false)
	render = function()
		for _, child in body:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
		local specs = {
			{ name = "Pacotes de cartas", text = "Abra pacotes, veja as chances e acompanhe seu pity.", image = "119052064338764", color = C.AccentGold, action = function() Packs.Open() end, cta = "VER PACOTES" },
			{ name = "Passe de Batalha", text = "Consulte as trilhas grátis e premium e suas recompensas.", image = "103635295965382", color = C.AccentPurple, action = function() Hub.OpenTab("BattlePass") end, cta = "VER PASSE" },
			{ name = "2x Ouro", text = "Gamepass permanente: +100% de ouro por abate.", image = "95069506773237", color = C.AccentGreen, action = function()
				if Players.LocalPlayer:GetAttribute("HasDoubleGoldPass") then status.Text = "Seu 2x Ouro já está ativo." return end
				local _, message = UI.PromptRobuxPurchase("double_gold_pass") status.Text = message
			end, cta = if Players.LocalPlayer:GetAttribute("HasDoubleGoldPass") then "JÁ ATIVO" else "VER OFERTA" },
			{ name = "Tokens de Troca", text = "Consulte seu saldo e as compras com ouro ou Robux.", image = "105553252731525", color = C.AccentCyan, action = function() Trading.Open() end, cta = "VER TOKENS" },
		}
		for i, spec in ipairs(specs) do
			local x, y = 0.025 + ((i - 1) % 2) * 0.49, 0.035 + math.floor((i - 1) / 2) * 0.49
			local tile = Theme.CreateFrame(body, UDim2.fromScale(0.46, 0.44), UDim2.fromScale(x, y), C.BgCard, 16)
			local image = Instance.new("ImageLabel") image.BackgroundTransparency = 1 image.Size = UDim2.fromScale(0.25, 0.62) image.Position = UDim2.fromScale(0.025, 0.06) image.ScaleType = Enum.ScaleType.Fit image.Image = "rbxassetid://" .. spec.image image.Parent = tile
			Theme.CreateLabel(tile, spec.name, UDim2.fromScale(0.67, 0.22), UDim2.fromScale(0.29, 0.07), spec.color, 20, true).TextXAlignment = Enum.TextXAlignment.Left
			Theme.CreateLabel(tile, spec.text, UDim2.fromScale(0.67, 0.32), UDim2.fromScale(0.29, 0.32), C.TextMuted, 13, false).TextXAlignment = Enum.TextXAlignment.Left
			local button = Theme.CreateButton(tile, spec.cta, UDim2.fromScale(0.91, 0.23), UDim2.fromScale(0.045, 0.71), spec.color, 15)
			button.Name = "Offer_" .. i button.Activated:Connect(spec.action)
		end
	end
	UI.RegisterModal(ID, gui, function() status.Text = "" if render then render() end end)
end

function Store.Open()
	init()
	UI.OpenModal(ID)
end

return Store
