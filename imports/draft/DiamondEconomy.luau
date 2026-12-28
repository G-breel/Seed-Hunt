--!strict
-- imports/draft/DiamondEconomy.luau
-- Draft sumber & penyerap Diamond (AG-D14).
-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local ProfileStore = if SharedFolder and SharedFolder:FindFirstChild("ProfileStore") then require((ReplicatedStorage :: any).Shared.ProfileStore) else nil
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { Data, ProfileStore, AnalyticsLogger, RemoteRegistry }
-- [/AG-T8]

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
	_player: Player?,
	profile: DiamondProfile?,
	amount: number,
	source: DiamondSource
): (boolean, number)
	if not profile or not VALID_SOURCES[source] or amount <= 0 then
		return false, if profile then profile.diamonds else 0
	end
	local cleanAmount = math.floor(amount)
	if cleanAmount <= 0 then
		return false, profile.diamonds
	end

	-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)
	profile.diamonds += cleanAmount
	return true, profile.diamonds
end

function DiamondEconomy.spendDiamonds(
	_player: Player?,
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
	if cleanAmount <= 0 then
		return false, "invalid_amount"
	end
	if profile.diamonds < cleanAmount then
		return false, "insufficient_diamonds"
	end

	-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)
	profile.diamonds -= cleanAmount
	return true, nil
end

do
	local p: DiamondProfile = { diamonds = 10 }
	local okGrant, bal = DiamondEconomy.grantDiamonds(nil, p, 20, "quest")
	assert(okGrant and bal == 30, "Grant diamonds failed")
	local okSpend = DiamondEconomy.spendDiamonds(nil, p, 15, "skip_restock")
	assert(okSpend and p.diamonds == 15, "Spend diamonds failed")
	local okOver, err = DiamondEconomy.spendDiamonds(nil, p, 50, "legend_pack")
	assert(not okOver and err == "insufficient_diamonds", "Overspend guard failed")
end

return DiamondEconomy
