--!strict
-- imports/draft/SafetyNet.luau
-- Draft anti-macet ekonomi: jika koin < harga bibit termurah DAN inventori + kebun kosong, beri 1 Wortel gratis (AG-D11).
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

export type SafetyProfile = {
	coins: number,
	seeds: { [string]: number }?,
	harvest: { [string]: number }?,
	plantedCount: number?,
}

type SessionState = {
	lastGrantedAt: number,
	totalGranted: number,
}

local SafetyNet = {}

SafetyNet.FREE_SEED_ID = "Wortel"
SafetyNet.CHEAPEST_SEED_PRICE = 15
SafetyNet.COOLDOWN_SECONDS = 600 -- 10 menit
SafetyNet.MAX_PER_SERVER_LIFE = 5 -- batas per siklus hidup server (in-memory, bukan lintas rejoin)

local sessionTracker: { [string]: SessionState } = {}

local function keyFor(player: Player?): string
	return if player then tostring(player.UserId) else "offline_test"
end

local function hasAnyItem(tbl: { [string]: number }?): boolean
	if not tbl then
		return false
	end
	for _, qty in tbl do
		if qty > 0 then
			return true
		end
	end
	return false
end

function SafetyNet.checkSafetyNet(player: Player?, profile: SafetyProfile?, now: number?): boolean
	if not profile then
		return false
	end
	if profile.coins >= SafetyNet.CHEAPEST_SEED_PRICE then
		return false
	end
	if (profile.plantedCount or 0) > 0 or hasAnyItem(profile.seeds) or hasAnyItem(profile.harvest) then
		return false
	end

	local ts = now or os.time()
	local state = sessionTracker[keyFor(player)]
	if state then
		if state.totalGranted >= SafetyNet.MAX_PER_SERVER_LIFE then
			return false
		end
		if (ts - state.lastGrantedAt) < SafetyNet.COOLDOWN_SECONDS then
			return false
		end
	end

	return true
end

function SafetyNet.grantFreeSeed(player: Player?, profile: SafetyProfile?, now: number?): (boolean, string?)
	if not SafetyNet.checkSafetyNet(player, profile, now) then
		return false, "not_eligible"
	end

	local ts = now or os.time()
	local k = keyFor(player)
	local state = sessionTracker[k] or { lastGrantedAt = 0, totalGranted = 0 }
	state.lastGrantedAt = ts
	state.totalGranted += 1
	sessionTracker[k] = state

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	local p = profile :: SafetyProfile
	p.seeds = p.seeds or {}
	local seeds = p.seeds :: { [string]: number }
	seeds[SafetyNet.FREE_SEED_ID] = (seeds[SafetyNet.FREE_SEED_ID] or 0) + 1

	return true, SafetyNet.FREE_SEED_ID
end

function SafetyNet.clearSession(player: Player?): ()
	sessionTracker[keyFor(player)] = nil
end

do
	local p: SafetyProfile = { coins = 10, seeds = {}, harvest = {}, plantedCount = 0 }
	assert(SafetyNet.checkSafetyNet(nil, p, 1000), "Eligible safety net should return true")
	local ok, seedId = SafetyNet.grantFreeSeed(nil, p, 1000)
	assert(ok and seedId == "Wortel" and p.seeds and p.seeds.Wortel == 1, "Grant free seed failed")
	p.seeds.Wortel = 0
	assert(not SafetyNet.checkSafetyNet(nil, p, 1200), "Cooldown 10m must block immediate repeat")
	assert(SafetyNet.checkSafetyNet(nil, p, 1700), "After 10m cooldown should be eligible again")
	SafetyNet.clearSession(nil)
end

return SafetyNet
