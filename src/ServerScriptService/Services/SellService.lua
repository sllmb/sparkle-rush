--[[
	SellService
	Vend UN produit à la fois (pas tout l'inventaire d'un coup), comme demandé.

	Version actuelle : un "point de vente" par type de produit (même convention que
	les postes de fabrication). Prévu pour être remplacé par un système de NPC
	clients avec file d'attente — voir docs/ARCHITECTURE.md, section NPC.
	Quand ce remplacement arrivera, seule la façon d'appeler SellService:Sell()
	changera ; cette fonction elle-même n'aura pas besoin de changer.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local CurrencyService = require(script.Parent.CurrencyService)
local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local SellService = {}

function SellService:Sell(player, productName)
	local profile = DataService:Get(player)
	local recipe = GameConfig.Recipes[productName]

	if not profile or not recipe then
		return false, "Produit inconnu"
	end

	local owned = profile.products[productName] or 0
	if owned < 1 then
		return false, "Aucun produit à vendre"
	end

	profile.products[productName] = owned - 1
	CurrencyService:Add(player, recipe.sellPrice, "vente:" .. productName)

	return true
end

return SellService
