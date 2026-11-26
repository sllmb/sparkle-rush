--[[
	Remotes
	Source unique de vérité pour les noms de RemoteEvents/RemoteFunctions, pour éviter
	les fautes de frappe entre client et serveur ("HarvestRequest" vs "HarvestRequet").

	Usage côté serveur (une seule fois, dans Main.server.lua) :
		local Remotes = require(ReplicatedStorage.Modules.Remotes)
		Remotes.CreateAll()

	Usage côté client/serveur ensuite :
		local harvestRequest = Remotes.Get("HarvestRequest")
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

-- Déclare ici chaque Remote utilisé par le jeu : nom -> type ("RemoteEvent" ou
-- "RemoteFunction"). Un seul endroit à modifier quand on ajoute une feature.
local DEFINITIONS = {
	HarvestRequest = "RemoteEvent", -- client -> serveur : "je récolte cet ingrédient"
	CraftRequest = "RemoteEvent", -- client -> serveur : "je fabrique cette recette"
	SellRequest = "RemoteEvent", -- client -> serveur : "je vends ce produit"
	BuyUpgradeRequest = "RemoteEvent", -- client -> serveur : "j'achète cet upgrade"
	RebirthRequest = "RemoteEvent", -- client -> serveur : "je fais un rebirth"
	PlayerStateChanged = "RemoteEvent", -- serveur -> client : snapshot monnaie/inventaire
}

local FOLDER_NAME = "Remotes"

local function getOrCreateFolder()
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
	end
	return folder
end

-- À appeler UNE SEULE FOIS côté serveur, avant tout le reste.
function Remotes.CreateAll()
	local folder = getOrCreateFolder()

	for name, instanceType in pairs(DEFINITIONS) do
		if not folder:FindFirstChild(name) then
			local instance = Instance.new(instanceType)
			instance.Name = name
			instance.Parent = folder
		end
	end
end

-- Récupère un Remote. Côté client, attend qu'il existe (le serveur peut mettre un
-- instant à les créer au démarrage).
function Remotes.Get(name)
	if not DEFINITIONS[name] then
		error(("[Remotes] '%s' n'est pas déclaré dans DEFINITIONS"):format(name))
	end

	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME)
	return folder:WaitForChild(name)
end

return Remotes
