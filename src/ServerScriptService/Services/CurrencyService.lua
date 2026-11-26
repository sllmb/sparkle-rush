--[[
	CurrencyService
	Gère les gains/dépenses de "Paillettes" (monnaie du jeu).
	Toute modification de monnaie doit passer par ce service pour garder une seule
	source de vérité (et éviter les bugs de duplication).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local CurrencyService = {}

local function getRebirthMultiplier(profile)
	return 1 + (profile.rebirths * GameConfig.Rebirth.multiplierPerRebirth)
end

function CurrencyService:GetBalance(player)
	local profile = DataService:Get(player)
	return profile and profile.currency or 0
end

-- `reason` sert uniquement au debug/logs (ex: "vente:SavonParfume")
function CurrencyService:Add(player, amount, reason)
	local profile = DataService:Get(player)
	if not profile or amount <= 0 then
		return
	end

	local finalAmount = amount * getRebirthMultiplier(profile)
	profile.currency += finalAmount
	profile.totalEarned += finalAmount

	-- Point d'extension : notifier le client pour mettre à jour l'UI, émettre un
	-- signal analytics, etc. Laissé simple pour le MVP.
end

function CurrencyService:TrySpend(player, amount)
	local profile = DataService:Get(player)
	if not profile or profile.currency < amount then
		return false
	end

	profile.currency -= amount
	return true
end

return CurrencyService
