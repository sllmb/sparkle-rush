--[[
	RebirthService
	Réinitialise la progression du joueur (monnaie, inventaire, produits, upgrades)
	contre un multiplicateur de gains permanent et croissant.

	`totalEarned` n'est JAMAIS réinitialisé : c'est le compteur "à vie" utilisé pour
	déterminer si le joueur a atteint le palier suivant. C'est une distinction
	importante entre deux rôles différents d'une même donnée : `currency` = ce que
	le joueur peut dépenser maintenant, `totalEarned` = son historique de réussite.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local RebirthService = {}

-- nil si le joueur a atteint le dernier palier défini (MVP : paliers fixes et
-- limités, voir GameConfig.Rebirth.thresholds ; une formule pour des paliers
-- infinis est une amélioration possible pour une V2).
function RebirthService:GetNextThreshold(player)
	local profile = DataService:Get(player)
	if not profile then
		return nil
	end

	local nextIndex = profile.rebirths + 1
	return GameConfig.Rebirth.thresholds[nextIndex]
end

function RebirthService:CanRebirth(player)
	local profile = DataService:Get(player)
	if not profile then
		return false, "Profil non chargé"
	end

	local threshold = self:GetNextThreshold(player)
	if not threshold then
		return false, "Palier maximum atteint pour le moment"
	end

	if profile.totalEarned < threshold then
		return false, "Pas encore assez gagné pour ce palier"
	end

	return true
end

function RebirthService:TryRebirth(player)
	local canDo, err = self:CanRebirth(player)
	if not canDo then
		return false, err
	end

	local profile = DataService:Get(player)
	profile.currency = 0
	profile.inventory = {}
	profile.products = {}
	profile.upgrades = {}
	profile.rebirths += 1
	-- profile.totalEarned n'est volontairement pas touché (voir commentaire en tête
	-- de fichier).

	return true
end

return RebirthService
