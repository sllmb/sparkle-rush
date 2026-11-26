--[[
	ClientMain.client.lua
	Point d'entrée côté client.

	Convention pour un nœud interactif, créé visuellement dans Roblox Studio, pas en
	Luau :
	1. Ajouter un ProximityPrompt à la part du nœud.
	2. Taguer la part avec CollectionService (tag listé dans INTERACTION_TYPES
	   ci-dessous).
	3. Si le type l'exige (attributeName renseigné), ajouter l'attribut String
	   correspondant sur la part (ex: "IngredientName" pour un nœud de récolte).
	Ce script détecte automatiquement tout nœud créé/ajouté avec un de ces tags,
	sans qu'il soit nécessaire de modifier le code à chaque nouveau nœud placé dans
	la map.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Remotes = require(ReplicatedStorage.Modules.Remotes)

local localPlayer = Players.LocalPlayer

-- Un seul endroit à modifier pour ajouter un nouveau type de nœud interactif.
-- attributeName = nil : le nœud ne transporte aucune donnée, l'action est globale
-- (ex: le Rebirth, qui ne dépend d'aucun paramètre).
-- holdDuration : si renseigné, force une durée de maintien minimale sur le
-- ProximityPrompt pour éviter un déclenchement accidentel (utilisé pour le
-- Rebirth, qui réinitialise la progression du joueur).
local INTERACTION_TYPES = {
	HarvestNode = { remoteName = "HarvestRequest", attributeName = "IngredientName" },
	CraftStation = { remoteName = "CraftRequest", attributeName = "RecipeName" },
	-- Vente temporaire par point fixe (un par produit), en attendant le système de
	-- NPC clients avec file d'attente prévu dans docs/ARCHITECTURE.md.
	SellPoint = { remoteName = "SellRequest", attributeName = "ProductName" },
	UpgradeStation = { remoteName = "BuyUpgradeRequest", attributeName = "UpgradeName" },
	RebirthStation = { remoteName = "RebirthRequest", attributeName = nil, holdDuration = 3 },
}

local function setupNode(tag, config, node)
	local prompt = node:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		warn(("[ClientMain] Nœud taggé '%s' sans ProximityPrompt : %s"):format(tag, node:GetFullName()))
		return
	end

	if config.holdDuration then
		prompt.HoldDuration = config.holdDuration
	end

	local remote = Remotes.Get(config.remoteName)

	prompt.Triggered:Connect(function(triggeringPlayer)
		if triggeringPlayer ~= localPlayer then
			return
		end

		if not config.attributeName then
			remote:FireServer()
			return
		end

		local attributeValue = node:GetAttribute(config.attributeName)
		if not attributeValue then
			warn(
				("[ClientMain] Nœud '%s' sans attribut '%s' : %s"):format(tag, config.attributeName, node:GetFullName())
			)
			return
		end

		remote:FireServer(attributeValue)
	end)
end

for tag, config in pairs(INTERACTION_TYPES) do
	for _, node in ipairs(CollectionService:GetTagged(tag)) do
		setupNode(tag, config, node)
	end

	CollectionService:GetInstanceAddedSignal(tag):Connect(function(node)
		setupNode(tag, config, node)
	end)
end

print("[ClientMain] Sparkle Rush — client prêt pour", localPlayer.Name)
