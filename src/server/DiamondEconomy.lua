--!strict
-- ServerScriptService.SeedHunt.DiamondEconomy
-- Draft sumber & penyerap Diamond (AG-D14).
-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(script.Parent.Data)
local ProfileStore = require(ReplicatedStorage.Shared.ProfileStore)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local _ = { Data, ProfileStore, AnalyticsLogger, RemoteRegistry }

export type DiamondSource = "login" | "achievement" | "milestone" | "robux" | "quest" | "promo" | "competition"
export type DiamondSink = "skip_restock" | "legend_pack" | "cosmetic"

export type DiamondProfile = {
	diamonds: number,
}

local DiamondEconomy = {}

-- Harga default selaras Balance.md (skip restock 15, paket Legenda 80); kosmetik 100-1000.
DiamondEconomy.SinkCosts = {
	skip_restock = 15,
	legend_pack = 80,
	cosmetic_min = 100,
	cosmetic_max = 1000,
}

local VALID_SOURCES: { [string]: boolean } = {
	login = true,
	achievement = true,
	milestone = true,
	robux = true,
	quest = true,
	promo = true,
	competition = true,
}

local VALID_SINKS: { [string]: boolean } = {
	skip_restock = true,
	legend_pack = true,
	cosmetic = true,
}

function DiamondEconomy.grantDiamonds(
	player: Player?,
	profile: DiamondProfile?,
	amount: number,
	source: DiamondSource
): (boolean, number)
	if not profile or not VALID_SOURCES[source] or amount <= 0 or amount ~= amount then
		return false, if profile then profile.diamonds else 0
	end
	local cleanAmount = math.floor(amount)
	if cleanAmount <= 0 then
		return false, profile.diamonds
	end

	profile.diamonds += cleanAmount
	if AnalyticsLogger and player then
		AnalyticsLogger.logEconomy(player, "Source", "Diamonds", cleanAmount, profile.diamonds, "DiamondSource:" .. source)
	end
	return true, profile.diamonds
end

function DiamondEconomy.spendDiamonds(
	player: Player?,
	profile: DiamondProfile?,
	amount: number,
	sink: DiamondSink
): (boolean, string?)
	if not profile then
		return false, "profile_not_ready"
	end
	if not VALID_SINKS[sink] then
		return false, "invalid_sink"
	end
	local cleanAmount = math.floor(amount)
	if cleanAmount <= 0 or cleanAmount ~= cleanAmount then
		return false, "invalid_amount"
	end
	if sink == "skip_restock" and cleanAmount ~= DiamondEconomy.SinkCosts.skip_restock then
		return false, "invalid_sink_cost"
	elseif sink == "legend_pack" and cleanAmount ~= DiamondEconomy.SinkCosts.legend_pack then
		return false, "invalid_sink_cost"
	elseif sink == "cosmetic" and (cleanAmount < DiamondEconomy.SinkCosts.cosmetic_min or cleanAmount > DiamondEconomy.SinkCosts.cosmetic_max) then
		return false, "invalid_sink_cost"
	end
	if profile.diamonds < cleanAmount then
		return false, "insufficient_diamonds"
	end

	profile.diamonds -= cleanAmount
	if AnalyticsLogger and player then
		AnalyticsLogger.logEconomy(player, "Sink", "Diamonds", cleanAmount, profile.diamonds, "DiamondSink:" .. sink)
	end
	return true, nil
end

do
	local p: DiamondProfile = { diamonds = 10 }
	local okGrant, bal = DiamondEconomy.grantDiamonds(nil, p, 20, "quest")
	assert(okGrant and bal == 30, "Grant diamonds failed")
	local okSpend = DiamondEconomy.spendDiamonds(nil, p, 15, "skip_restock")
	assert(okSpend and p.diamonds == 15, "Spend diamonds failed")
	local okBadCost, errCost = DiamondEconomy.spendDiamonds(nil, p, 50, "legend_pack")
	assert(not okBadCost and errCost == "invalid_sink_cost", "Sink cost guard failed")
	local okOver, err = DiamondEconomy.spendDiamonds(nil, p, 80, "legend_pack")
	assert(not okOver and err == "insufficient_diamonds", "Overspend guard failed")
end

return DiamondEconomy
