--[[
	CraftingService
	Transforme des ingrédients en produits finis, avec un délai (immersion).

	Point important : les ingrédients sont déduits IMMÉDIATEMENT au lancement de la
	fabrication (pas à la fin). Ça empêche un joueur de lancer 10 fabrications d'un
	coup avec seulement assez d'ingrédients pour une seule — le "verrou", c'est
	l'inventaire lui-même, pas besoin d'un système de verrou séparé.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local CraftingService = {}

local function hasEnoughIngredients(profile, requires)
	for ingredientName, amountNeeded in pairs(requires) do
		local owned = profile.inventory[ingredientName] or 0
		if owned < amountNeeded then
			return false
		end
	end
	return true
end

local function deductIngredients(profile, requires)
	for ingredientName, amountNeeded in pairs(requires) do
		profile.inventory[ingredientName] -= amountNeeded
	end
end

-- Appelé quand le joueur interagit avec un poste de fabrication.
-- Retourne true si la fabrication a bien démarré (le produit arrive après craftTime).
function CraftingService:StartCraft(player, recipeName)
	local profile = DataService:Get(player)
	local recipe = GameConfig.Recipes[recipeName]

	if not profile or not recipe then
		return false, "Recette inconnue"
	end

	if not hasEnoughIngredients(profile, recipe.requires) then
		return false, "Ingrédients insuffisants"
	end

	deductIngredients(profile, recipe.requires)

	task.delay(recipe.craftTime, function()
		-- Le joueur a pu se déconnecter pendant le délai : on vérifie que son
		-- profil existe toujours avant d'y toucher.
		local stillProfile = DataService:Get(player)
		if not stillProfile then
			return
		end

		stillProfile.products[recipeName] = (stillProfile.products[recipeName] or 0) + 1
	end)

	return true
end

return CraftingService
