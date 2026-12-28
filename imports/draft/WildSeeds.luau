--!strict
-- imports/draft/WildSeeds.luau
-- Draft spawn & panen bibit liar per zona hutan dengan validasi atomik & respawn 2-5 menit (AG-D26).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local SeedRarity = if SharedFolder and SharedFolder:FindFirstChild("SeedRarity") then require((ReplicatedStorage :: any).Shared.SeedRarity) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { Data, SeedRarity, RemoteRegistry }
-- [/AG-T8]

export type ZoneName = "PinggirHutan" | "HutanDalam" | "GuaBos"

export type WildPoolEntry = {
	seedId: string,
	rarity: string,
	weight: number,
}

export type WildSpot = {
	spotId: string,
	zone: ZoneName,
	seedId: string?,
	rarity: string?,
	available: boolean,
	respawnAt: number,
}

export type WildProfile = {
	seeds: { [string]: number }?,
}

local WildSeeds = {}

WildSeeds.MIN_RESPAWN_SECONDS = 120 -- 2 menit
WildSeeds.MAX_RESPAWN_SECONDS = 300 -- 5 menit

WildSeeds.ZonePools = {
	PinggirHutan = {
		{ seedId = "Wortel", rarity = "Biasa", weight = 50 },
		{ seedId = "Tomat", rarity = "Biasa", weight = 30 },
		{ seedId = "Jagung", rarity = "Biasa", weight = 20 },
	},
	HutanDalam = {
		{ seedId = "Stroberi", rarity = "Langka", weight = 45 },
		{ seedId = "Labu", rarity = "Langka", weight = 40 },
		{ seedId = "Semangka", rarity = "Epik", weight = 15 },
	},
	GuaBos = {
		{ seedId = "Semangka", rarity = "Epik", weight = 65 },
		{ seedId = "Cabai", rarity = "Legenda", weight = 35 },
	},
} :: { [ZoneName]: { WildPoolEntry } }

local spots: { [string]: WildSpot } = {}
local rng = Random.new()

function WildSeeds.getZonePool(zoneName: ZoneName): { WildPoolEntry }
	return WildSeeds.ZonePools[zoneName] or {}
end

local function pickWeighted(pool: { WildPoolEntry }): WildPoolEntry?
	local total = 0
	for _, entry in pool do
		total += entry.weight
	end
	if total <= 0 then
		return nil
	end
	local roll = rng:NextNumber(0, total)
	local acc = 0
	for _, entry in pool do
		acc += entry.weight
		if roll <= acc then
			return entry
		end
	end
	return pool[#pool]
end

function WildSeeds.spawnWildSeed(zone: ZoneName, spotId: string, now: number?): WildSpot?
	local pool = WildSeeds.getZonePool(zone)
	local picked = pickWeighted(pool)
	if not picked then
		return nil
	end
	local ts = now or os.time()
	local spot: WildSpot = {
		spotId = spotId,
		zone = zone,
		seedId = picked.seedId,
		rarity = picked.rarity,
		available = true,
		respawnAt = ts,
	}
	spots[spotId] = spot
	return spot
end

function WildSeeds.harvestWild(
	_player: Player?,
	spotId: string,
	profile: WildProfile?,
	now: number?
): (boolean, string?, string?)
	local spot = spots[spotId]
	local ts = now or os.time()
	if not spot then
		return false, nil, "spot_not_found"
	end

	-- Cek apakah sudah waktunya respawn otomatis jika sebelumnya diambil.
	if not spot.available and ts >= spot.respawnAt then
		WildSeeds.spawnWildSeed(spot.zone, spotId, ts)
		spot = spots[spotId]
	end

	if not spot.available or not spot.seedId then
		return false, nil, "already_harvested"
	end

	-- First-come-first-serve atomik di server: langsung kunci spot sebelum menambah inventori.
	local rewardSeed = spot.seedId
	spot.available = false
	spot.seedId = nil
	spot.respawnAt = ts + rng:NextInteger(WildSeeds.MIN_RESPAWN_SECONDS, WildSeeds.MAX_RESPAWN_SECONDS)

	if profile then
		-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
		profile.seeds = profile.seeds or {}
		local seeds = profile.seeds :: { [string]: number }
		seeds[rewardSeed] = (seeds[rewardSeed] or 0) + 1
	end

	return true, rewardSeed, nil
end

do
	local spot = WildSeeds.spawnWildSeed("GuaBos", "spot_gua_1", 1000)
	assert(spot ~= nil and spot.available, "Wild seed spawn failed")
	local prof: WildProfile = {}
	local ok1, seed1 = WildSeeds.harvestWild(nil, "spot_gua_1", prof, 1005)
	local ok2, _, err2 = WildSeeds.harvestWild(nil, "spot_gua_1", prof, 1006)
	assert(ok1 and seed1 ~= nil and not ok2 and err2 == "already_harvested", "First-come-first-serve failed")
end

return WildSeeds
