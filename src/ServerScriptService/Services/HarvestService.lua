--[[
	HarvestService
	Gère la récolte d'ingrédients. Le MVP suppose un modèle simple : un joueur
	déclenche une récolte (clic/ProximityPrompt sur un nœud) et reçoit un ingrédient
	après un délai, modulé par l'upgrade "VitesseRecolte".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local HarvestService = {}

local function getHarvestSpeedBonus(profile)
	local level = profile.upgrades.VitesseRecolte or 0
	return 1 + (level * GameConfig.Upgrades.VitesseRecolte.effect)
end

local function getInventoryCap(profile)
	local level = profile.upgrades.CapaciteInventaire or 0
	return 50 + (level * GameConfig.Upgrades.CapaciteInventaire.effect)
end

-- Appelé par un RemoteEvent côté serveur quand le joueur interagit avec un nœud.
function HarvestService:Harvest(player, ingredientName)
	local profile = DataService:Get(player)
	local config = GameConfig.Ingredients[ingredientName]
	if not profile or not config then
		return false, "Ingrédient inconnu"
	end

	local totalInInventory = 0
	for _, qty in pairs(profile.inventory) do
		totalInInventory += qty
	end

	if totalInInventory >= getInventoryCap(profile) then
		return false, "Inventaire plein"
	end

	-- Le délai réel de récolte (réduit par l'upgrade) doit être vérifié côté serveur
	-- avant d'appeler Harvest, pour éviter qu'un client triche en spammant l'event.
	-- Voir TODO dans Main.server.lua : ajouter un cooldown par joueur.

	profile.inventory[ingredientName] = (profile.inventory[ingredientName] or 0) + 1

	return true
end

-- Exposé pour que l'UI client puisse afficher le temps de récolte réel.
function HarvestService:GetHarvestTime(player, ingredientName)
	local profile = DataService:Get(player)
	local config = GameConfig.Ingredients[ingredientName]
	if not profile or not config then
		return nil
	end

	return config.harvestTime / getHarvestSpeedBonus(profile)
end

return HarvestService
