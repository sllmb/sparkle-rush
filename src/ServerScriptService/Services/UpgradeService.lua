--[[
	UpgradeService
	Achat d'upgrades permanents (vitesse de récolte, capacité d'inventaire...).
	Le coût augmente à chaque niveau selon `costGrowth` (voir GameConfig.Upgrades) :
	coût(niveau N) = baseCost * costGrowth ^ N
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local CurrencyService = require(script.Parent.CurrencyService)
local GameConfig = require(ReplicatedStorage.Config.GameConfig)

local UpgradeService = {}

function UpgradeService:GetLevel(player, upgradeName)
	local profile = DataService:Get(player)
	if not profile then
		return 0
	end
	return profile.upgrades[upgradeName] or 0
end

function UpgradeService:GetCost(player, upgradeName)
	local config = GameConfig.Upgrades[upgradeName]
	if not config then
		return nil
	end

	local level = self:GetLevel(player, upgradeName)
	return math.floor(config.baseCost * (config.costGrowth ^ level))
end

function UpgradeService:TryBuy(player, upgradeName)
	local profile = DataService:Get(player)
	local config = GameConfig.Upgrades[upgradeName]

	if not profile or not config then
		return false, "Upgrade inconnu"
	end

	local cost = self:GetCost(player, upgradeName)
	local spent = CurrencyService:TrySpend(player, cost)
	if not spent then
		return false, "Pas assez de Paillettes"
	end

	profile.upgrades[upgradeName] = (profile.upgrades[upgradeName] or 0) + 1
	return true
end

return UpgradeService
