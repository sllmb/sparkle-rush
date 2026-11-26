--[[
	ClientMain.client.lua
	Point d'entrée côté client.

	Convention pour les nœuds de récolte (créés visuellement dans Roblox Studio,
	pas en Luau) :
	1. Ajouter un ProximityPrompt à la part du nœud.
	2. Taguer la part avec CollectionService, tag = "HarvestNode".
	3. Ajouter un attribut String "IngredientName" sur la part (ex: "Petale").
	Ce script détecte automatiquement tout nœud créé/ajouté avec ce tag, sans qu'il
	soit nécessaire de modifier le code à chaque nouveau nœud placé dans la map.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Remotes = require(ReplicatedStorage.Modules.Remotes)

local localPlayer = Players.LocalPlayer
local harvestRequest = Remotes.Get("HarvestRequest")

local HARVEST_NODE_TAG = "HarvestNode"

local function onPromptTriggered(prompt, triggeringPlayer)
	if triggeringPlayer ~= localPlayer then
		return
	end

	local node = prompt.Parent
	local ingredientName = node:GetAttribute("IngredientName")
	if not ingredientName then
		warn("[ClientMain] Nœud de récolte sans attribut IngredientName :", node:GetFullName())
		return
	end

	harvestRequest:FireServer(ingredientName)
end

local function setupNode(node)
	local prompt = node:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		warn("[ClientMain] Nœud taggé 'HarvestNode' sans ProximityPrompt :", node:GetFullName())
		return
	end

	prompt.Triggered:Connect(function(player)
		onPromptTriggered(prompt, player)
	end)
end

for _, node in ipairs(CollectionService:GetTagged(HARVEST_NODE_TAG)) do
	setupNode(node)
end

CollectionService:GetInstanceAddedSignal(HARVEST_NODE_TAG):Connect(setupNode)

print("[ClientMain] Sparkle Rush — client prêt pour", localPlayer.Name)
