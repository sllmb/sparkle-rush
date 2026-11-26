--[[
	GameConfig
	Toutes les valeurs d'équilibrage du jeu au même endroit.
	Objectif : pouvoir ajuster l'économie sans fouiller dans la logique des services.
]]

local GameConfig = {}

-- Ingrédients récoltables
GameConfig.Ingredients = {
	Petale = { basePrice = 1, harvestTime = 2 },
	Huile = { basePrice = 3, harvestTime = 4 },
	Essence = { basePrice = 7, harvestTime = 6 },
}

-- Recettes de produits (nom -> {ingrédients requis, prix de vente})
GameConfig.Recipes = {
	SavonParfume = {
		requires = { Petale = 2, Huile = 1 },
		sellPrice = 12,
		craftTime = 3,
	},
	CremeVisage = {
		requires = { Huile = 2, Essence = 1 },
		sellPrice = 25,
		craftTime = 4,
	},
	ParfumSignature = {
		requires = { Petale = 3, Huile = 2, Essence = 2 },
		sellPrice = 60,
		craftTime = 5,
	},
}

-- Upgrades achetables avec la monnaie du jeu ("Paillettes")
GameConfig.Upgrades = {
	VitesseRecolte = { baseCost = 50, costGrowth = 1.15, effect = 0.1 },
	CapaciteInventaire = { baseCost = 75, costGrowth = 1.2, effect = 5 },
	NouvelleZone = { baseCost = 500, costGrowth = 1.0, effect = 1 },
}

-- Rebirth : seuil de monnaie totale gagnée pour débloquer, et multiplicateur gagné
GameConfig.Rebirth = {
	thresholds = { 1000, 5000, 20000, 75000, 250000 },
	multiplierPerRebirth = 0.5, -- +50% de gains par rebirth
}

-- IDs Roblox à remplacer une fois les Gamepasses/Dev Products créés dans le Creator Hub
GameConfig.MonetizationIds = {
	GamepassAutoCollect = 0,
	GamepassDoubleGains = 0,
	DevProductPaillettesPack = 0,
}

return GameConfig
