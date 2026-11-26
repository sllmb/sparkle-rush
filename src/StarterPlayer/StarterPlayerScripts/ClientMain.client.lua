--[[
	ClientMain.client.lua
	Point d'entrée côté client : connecte l'UI aux RemoteEvents serveur.
	Pour le MVP, ce fichier reste un squelette — l'UI réelle (ScreenGui) sera ajoutée
	en semaine 4 selon le planning du cadrage (docs/CADRAGE.md).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer

-- TODO (semaine 1-2) : une fois HarvestRequest créé côté serveur, l'appeler ici
-- quand le joueur interagit avec un nœud de récolte, par ex. :
--
-- local harvestRemote = ReplicatedStorage:WaitForChild("HarvestRequest")
-- someNode.ProximityPrompt.Triggered:Connect(function()
--     harvestRemote:FireServer("Petale")
-- end)

print("[ClientMain] Sparkle Rush — client prêt pour", localPlayer.Name)
