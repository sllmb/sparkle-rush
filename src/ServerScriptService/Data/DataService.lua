--[[
	DataService
	Charge/sauvegarde la progression du joueur via DataStoreService.
	Toute donnée persistante du jeu doit passer par ce service — aucun autre script
	ne doit appeler DataStoreService directement.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local PlayerStore = DataStoreService:GetDataStore("SparkleRush_PlayerData_v1")

local DataService = {}
DataService._cache = {} -- [player] = profileTable
DataService._loaded = {} -- [player] = true/false

local DEFAULT_PROFILE = {
	currency = 0,
	totalEarned = 0,
	rebirths = 0,
	inventory = {}, -- ingrédients bruts : { Petale = 0, Huile = 0, Essence = 0 }
	products = {}, -- produits fabriqués, prêts à vendre : { SavonParfume = 0, ... }
	upgrades = {}, -- { VitesseRecolte = 0, CapaciteInventaire = 0, NouvelleZone = 0 }
}

local function deepCopy(tbl)
	local copy = {}
	for k, v in pairs(tbl) do
		copy[k] = (type(v) == "table") and deepCopy(v) or v
	end
	return copy
end

function DataService:Get(player)
	return self._cache[player]
end

function DataService:Load(player)
	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return PlayerStore:GetAsync(key)
	end)

	if success and data then
		self._cache[player] = data
	else
		self._cache[player] = deepCopy(DEFAULT_PROFILE)
		if not success then
			warn("[DataService] Échec du chargement pour", player.Name, "-> profil par défaut utilisé")
		end
	end

	self._loaded[player] = true
end

function DataService:Save(player)
	local profile = self._cache[player]
	if not profile then
		return
	end

	local key = "Player_" .. player.UserId
	local success, err = pcall(function()
		PlayerStore:SetAsync(key, profile)
	end)

	if not success then
		warn("[DataService] Échec de la sauvegarde pour", player.Name, ":", err)
	end
end

function DataService:Release(player)
	self:Save(player)
	self._cache[player] = nil
	self._loaded[player] = nil
end

Players.PlayerAdded:Connect(function(player)
	DataService:Load(player)
end)

Players.PlayerRemoving:Connect(function(player)
	DataService:Release(player)
end)

-- Sauvegarde périodique de sécurité (toutes les 2 minutes) pour limiter la perte de
-- données en cas de crash serveur.
task.spawn(function()
	while true do
		task.wait(120)
		for _, player in ipairs(Players:GetPlayers()) do
			if DataService._loaded[player] then
				DataService:Save(player)
			end
		end
	end
end)

return DataService
