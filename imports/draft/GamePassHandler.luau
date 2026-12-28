--!strict
-- imports/draft/GamePassHandler.luau
-- Draft handler GamePass (cached UserOwnsGamePassAsync + retry) & katalog DevProduct (AG-D20).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

local MarketplaceService = game:GetService("MarketplaceService")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local _ = { AnalyticsLogger }
-- [/AG-T8]

export type PassName = "PetakEkstra" | "Speed2x" | "SprinklerVIP"
export type DevProductName = "Diamond100" | "Diamond500" | "PotionPack"

export type PassBenefits = {
	extraPlots: number,
	growthSpeedMultiplier: number,
	sprinklerArea: number,
}

local GamePassHandler = {}

-- Placeholder ID (0 = belum dipublish di Creator Dashboard).
GamePassHandler.PassIds = {
	PetakEkstra = 0,
	Speed2x = 0,
	SprinklerVIP = 0,
} :: { [PassName]: number }

GamePassHandler.DevProductIds = {
	Diamond100 = 0,
	Diamond500 = 0,
	PotionPack = 0,
} :: { [DevProductName]: number }

GamePassHandler.MAX_RETRIES = 3
GamePassHandler.RETRY_DELAY_SECONDS = 0.5

local passCache: { [number]: { [PassName]: boolean } } = {}

function GamePassHandler.grantPassOverride(player: Player, passName: PassName, owned: boolean): ()
	passCache[player.UserId] = passCache[player.UserId] or {}
	passCache[player.UserId][passName] = owned
end

function GamePassHandler.clearCache(player: Player): ()
	passCache[player.UserId] = nil
end

function GamePassHandler.ownsPass(player: Player, passName: PassName): boolean
	local passId = GamePassHandler.PassIds[passName]
	if not passId or passId <= 0 then
		local cached = passCache[player.UserId]
		return if cached and cached[passName] then true else false
	end

	local cached = passCache[player.UserId]
	if cached and cached[passName] ~= nil then
		return cached[passName]
	end

	for attempt = 1, GamePassHandler.MAX_RETRIES do
		local ok, result = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
		end)
		if ok then
			passCache[player.UserId] = passCache[player.UserId] or {}
			passCache[player.UserId][passName] = result == true
			return result == true
		end
		if attempt < GamePassHandler.MAX_RETRIES then
			task.wait(GamePassHandler.RETRY_DELAY_SECONDS * attempt)
		end
	end

	return false
end

function GamePassHandler.getPassBenefits(player: Player): PassBenefits
	local hasExtra = GamePassHandler.ownsPass(player, "PetakEkstra")
	local hasSpeed = GamePassHandler.ownsPass(player, "Speed2x")
	local hasVipSprinkler = GamePassHandler.ownsPass(player, "SprinklerVIP")

	return {
		extraPlots = if hasExtra then 2 else 0,
		growthSpeedMultiplier = if hasSpeed then 2.0 else 1.0,
		sprinklerArea = if hasVipSprinkler then 5 else 3,
	}
end

-- Helper aman agar petak kompetisi spesial mengabaikan pengali berbayar (aturan CC-6c).
function GamePassHandler.getCompetitionBenefits(): PassBenefits
	return {
		extraPlots = 0,
		growthSpeedMultiplier = 1.0,
		sprinklerArea = 3,
	}
end

do
	local comp = GamePassHandler.getCompetitionBenefits()
	assert(comp.growthSpeedMultiplier == 1.0 and comp.extraPlots == 0, "Competition plots must ignore paid multipliers")
	assert(GamePassHandler.PassIds.PetakEkstra ~= nil and GamePassHandler.DevProductIds.Diamond100 ~= nil, "Missing catalog keys")
end

return GamePassHandler
