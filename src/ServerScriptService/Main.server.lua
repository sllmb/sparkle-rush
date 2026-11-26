--[[
	Main.server.lua
	Point d'entrée serveur : initialise les services et câble les RemoteEvents.
	Les scripts de services ne doivent JAMAIS être des Script/LocalScript : ce sont
	des ModuleScripts requis ici, pour rester testables et éviter le code dupliqué.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Data.DataService)
local CurrencyService = require(script.Parent.Services.CurrencyService)
local HarvestService = require(script.Parent.Services.HarvestService)

-- TODO (semaine 1) : créer les RemoteEvents dans ReplicatedStorage.Modules.Remotes
-- et les connecter ici, par ex. :
--
-- local harvestRemote = Instance.new("RemoteEvent")
-- harvestRemote.Name = "HarvestRequest"
-- harvestRemote.Parent = ReplicatedStorage
--
-- harvestRemote.OnServerEvent:Connect(function(player, ingredientName)
--     -- Ajouter ici un cooldown par joueur avant d'appeler HarvestService:Harvest
--     HarvestService:Harvest(player, ingredientName)
-- end)

print("[Main] Sparkle Rush — services initialisés")
