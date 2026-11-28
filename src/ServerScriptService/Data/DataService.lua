--[[
	DataService
	Charge/sauvegarde la progression du joueur via DataStoreService.
	Toute donnée persistante du jeu doit passer par ce service — aucun autre script
	ne doit appeler DataStoreService directement.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

-- GetDataStore() peut lui-même lever une erreur (lieu non publié, API Studio
-- désactivée...). Protégé par pcall pour que ça ne fasse pas planter tout le
-- module — et donc tout Main.server.lua qui en dépend.
local PlayerStore
do
	local success, result = pcall(function()
		return DataStoreService:GetDataStore("SparkleRush_PlayerData_v1")
	end)

	if success then
		PlayerStore = result
	else
		warn(
			"[DataService] DataStore indisponible (lieu non publié, ou 'Enable Studio Access to "
				.. "API Services' désactivé dans Game Settings > Security) — mode sans sauvegarde : "
				.. "la progression ne sera pas conservée entre deux sessions de test."
		)
	end
end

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
	-- Pas de DataStore disponible (voir plus haut) : on démarre directement avec un
	-- profil par défaut, sans tenter d'appel réseau voué à l'échec.
	if not PlayerStore then
		self._cache[player] = deepCopy(DEFAULT_PROFILE)
		self._loaded[player] = true
		return
	end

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
	if not PlayerStore then
		return
	end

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
