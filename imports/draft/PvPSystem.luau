--!strict
-- imports/draft/PvPSystem.luau
-- Draft sistem PvP zona hutan: zona aman vs PvP, bracket level +-1, cooldown 30s, drop 10% koin (bukan item) (AG-D28).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { Data, AnalyticsLogger, RemoteRegistry }
-- [/AG-T8]

export type PvPPlayerState = {
	userId: number,
	level: number,
	position: Vector3,
	coins: number,
	protectedUntil: number,
}

export type SafeZoneSphere = {
	center: Vector3,
	radius: number,
}

local PvPSystem = {}

PvPSystem.LEVEL_TOLERANCE = 1
PvPSystem.RESPAWN_COOLDOWN_SECONDS = 30
PvPSystem.COIN_DROP_RATE = 0.10

PvPSystem.SafeZones = {
	{ center = Vector3.new(0, 0, 0), radius = 35 }, -- Spawn hutan & sekitar gerbang
} :: { SafeZoneSphere }

function PvPSystem.isInSafeZone(position: Vector3): boolean
	for _, zone in PvPSystem.SafeZones do
		if (position - zone.center).Magnitude <= zone.radius then
			return true
		end
	end
	return false
end

function PvPSystem.canAttackPlayer(attacker: PvPPlayerState, target: PvPPlayerState, now: number?): (boolean, string?)
	if attacker.userId == target.userId then
		return false, "self_target"
	end
	local ts = now or os.time()
	if PvPSystem.isInSafeZone(attacker.position) or PvPSystem.isInSafeZone(target.position) then
		return false, "in_safe_zone"
	end
	if target.protectedUntil > ts or attacker.protectedUntil > ts then
		return false, "respawn_protection"
	end
	if math.abs(attacker.level - target.level) > PvPSystem.LEVEL_TOLERANCE then
		return false, "level_gap_too_wide"
	end
	return true, nil
end

-- Saat kalah PvP: hanya 10% koin jatuh (tidak pernah menjatuhkan bibit/item), lalu dapat proteksi 30 detik.
function PvPSystem.pvpDeath(victim: PvPPlayerState, killer: PvPPlayerState?, now: number?): number
	local ts = now or os.time()
	local droppedCoins = math.floor(math.max(0, victim.coins) * PvPSystem.COIN_DROP_RATE)

	-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)
	victim.coins = math.max(0, victim.coins - droppedCoins)
	victim.protectedUntil = ts + PvPSystem.RESPAWN_COOLDOWN_SECONDS
	if killer then
		killer.coins += droppedCoins
	end

	return droppedCoins
end

do
	local a: PvPPlayerState = { userId = 1, level = 5, position = Vector3.new(100, 0, 0), coins = 200, protectedUntil = 0 }
	local b: PvPPlayerState = { userId = 2, level = 6, position = Vector3.new(105, 0, 0), coins = 500, protectedUntil = 0 }
	local safeB: PvPPlayerState = { userId = 3, level = 5, position = Vector3.new(5, 0, 0), coins = 100, protectedUntil = 0 }
	local highC: PvPPlayerState = { userId = 4, level = 9, position = Vector3.new(105, 0, 0), coins = 100, protectedUntil = 0 }

	assert(PvPSystem.canAttackPlayer(a, b, 1000) == true, "Equal bracket outside safe zone must allow PvP")
	assert(not PvPSystem.canAttackPlayer(a, safeB, 1000), "Safe zone must block PvP")
	assert(not PvPSystem.canAttackPlayer(a, highC, 1000), "Level diff >1 must block PvP")

	local dropped = PvPSystem.pvpDeath(b, a, 1000)
	assert(dropped == 50 and b.coins == 450 and a.coins == 250, "10% coin drop math failed")
	assert(not PvPSystem.canAttackPlayer(a, b, 1010), "30s respawn cooldown must protect victim")
end

return PvPSystem
