--[[
	Main.server.lua
	Point d'entrée serveur : initialise les services et câble les RemoteEvents.
	Les scripts de services ne doivent JAMAIS être des Script/LocalScript : ce sont
	des ModuleScripts requis ici, pour rester testables et éviter le code dupliqué.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Modules.Remotes)
local DataService = require(script.Parent.Data.DataService)
local CurrencyService = require(script.Parent.Services.CurrencyService)
local HarvestService = require(script.Parent.Services.HarvestService)
local CraftingService = require(script.Parent.Services.CraftingService)
local SellService = require(script.Parent.Services.SellService)
local UpgradeService = require(script.Parent.Services.UpgradeService)
local RebirthService = require(script.Parent.Services.RebirthService)

Remotes.CreateAll()

-- Anti-triche basique : on retient la dernière récolte par joueur et on refuse toute
-- requête plus rapide que le temps de récolte réel (calculé côté serveur, jamais
-- fait confiance au client). Table nettoyée à la déconnexion.
local lastHarvestAt = {}

game.Players.PlayerRemoving:Connect(function(player)
	lastHarvestAt[player] = nil
end)

local harvestRequest = Remotes.Get("HarvestRequest")

harvestRequest.OnServerEvent:Connect(function(player, ingredientName)
	if typeof(ingredientName) ~= "string" then
		return
	end

	local harvestTime = HarvestService:GetHarvestTime(player, ingredientName)
	if not harvestTime then
		return -- profil pas encore chargé, ou ingrédient invalide
	end

	local now = os.clock()
	local last = lastHarvestAt[player]

	-- Petite marge (10%) pour absorber la latence réseau sans pénaliser un joueur
	-- honnête.
	if last and (now - last) < (harvestTime * 0.9) then
		return
	end

	local success = HarvestService:Harvest(player, ingredientName)
	if success then
		lastHarvestAt[player] = now

		-- DEBUG temporaire : à retirer une fois l'UI en place (semaine 4 du
		-- planning). Permet de vérifier que la récolte s'enregistre bien, sans
		-- avoir à construire un affichage à l'écran tout de suite.
		local profile = DataService:Get(player)
		print(("[Debug] %s a récolté 1x %s (total: %d)"):format(
			player.Name,
			ingredientName,
			profile.inventory[ingredientName]
		))
	end
end)

local craftRequest = Remotes.Get("CraftRequest")

craftRequest.OnServerEvent:Connect(function(player, recipeName)
	if typeof(recipeName) ~= "string" then
		return
	end

	-- Pas de cooldown ici : CraftingService refuse déjà une fabrication si les
	-- ingrédients manquent, ce qui limite naturellement le spam (voir le
	-- commentaire en tête de CraftingService.lua).
	CraftingService:StartCraft(player, recipeName)
end)

local sellRequest = Remotes.Get("SellRequest")

sellRequest.OnServerEvent:Connect(function(player, productName)
	if typeof(productName) ~= "string" then
		return
	end

	SellService:Sell(player, productName)
end)

local buyUpgradeRequest = Remotes.Get("BuyUpgradeRequest")

buyUpgradeRequest.OnServerEvent:Connect(function(player, upgradeName)
	if typeof(upgradeName) ~= "string" then
		return
	end

	UpgradeService:TryBuy(player, upgradeName)
end)

local rebirthRequest = Remotes.Get("RebirthRequest")

rebirthRequest.OnServerEvent:Connect(function(player)
	RebirthService:TryRebirth(player)
end)

print("[Main] Sparkle Rush — services initialisés")
