--!strict
-- imports/draft/ServerValidation.luau
-- Draft server anti-cheat validasi gerak (<=50 stud/s + toleransi), jarak serang, cooldown, & kick di 3 pelanggaran (AG-D29).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { AnalyticsLogger, RemoteRegistry }
-- [/AG-T8]

export type ViolationResult = {
	flagged: boolean,
	count: number,
	shouldKick: boolean,
}

local ServerValidation = {}

ServerValidation.MAX_SPEED_STUDS_PER_SEC = 50
ServerValidation.SPEED_TOLERANCE_FACTOR = 1.25 -- toleransi lag jaringan 25%
ServerValidation.ATTACK_RANGE_TOLERANCE = 5
ServerValidation.MAX_VIOLATIONS = 3
ServerValidation.VIOLATION_DECAY_SECONDS = 120

local WEAPON_RANGES: { [string]: number } = {
	Pedang = 7,
	Palu = 8,
	Tongkat = 10,
}

local lastPositions: { [number]: { pos: Vector3, at: number } } = {}
local lastAttackTime: { [number]: number } = {}
local violations: { [number]: { count: number, lastAt: number } } = {}

function ServerValidation.flagViolation(player: Player?, userIdOverride: number?, reason: string?, now: number?): ViolationResult
	local uid = if player then player.UserId else (userIdOverride or 0)
	local ts = now or os.time()
	local entry = violations[uid]
	if not entry or (ts - entry.lastAt) > ServerValidation.VIOLATION_DECAY_SECONDS then
		entry = { count = 0, lastAt = ts }
	end
	entry.count += 1
	entry.lastAt = ts
	violations[uid] = entry

	local kick = entry.count >= ServerValidation.MAX_VIOLATIONS
	if kick and player then
		-- Rojo wired: AnalyticsLogger (ServerScriptService.SeedHunt.AnalyticsLogger)
		player:Kick("Aktivitas tidak wajar terdeteksi (" .. (reason or "validasi") .. ").")
	end

	return {
		flagged = true,
		count = entry.count,
		shouldKick = kick,
	}
end

function ServerValidation.validateMovement(
	userId: number,
	newPos: Vector3,
	dtSeconds: number?,
	now: number?
): (boolean, string?)
	local prev = lastPositions[userId]
	local ts = now or os.time()
	lastPositions[userId] = { pos = newPos, at = ts }

	if not prev then
		return true, nil
	end
	local dt = math.max(0.05, dtSeconds or (ts - prev.at))
	local speed = (newPos - prev.pos).Magnitude / dt
	local maxAllowed = ServerValidation.MAX_SPEED_STUDS_PER_SEC * ServerValidation.SPEED_TOLERANCE_FACTOR

	if speed > maxAllowed then
		return false, "speed_exceeded"
	end
	return true, nil
end

function ServerValidation.validateAttack(
	userId: number,
	attackerPos: Vector3,
	targetPos: Vector3,
	weaponId: string,
	minCooldown: number?,
	now: number?
): (boolean, string?)
	local baseRange = WEAPON_RANGES[weaponId]
	if not baseRange then
		return false, "unknown_weapon"
	end

	local ts = now or os.clock()
	local cd = minCooldown or 0.4
	local prev = lastAttackTime[userId]
	if prev and (ts - prev) < cd then
		return false, "cooldown_violation"
	end

	local dist = (targetPos - attackerPos).Magnitude
	if dist > (baseRange + ServerValidation.ATTACK_RANGE_TOLERANCE) then
		return false, "reach_exceeded"
	end

	lastAttackTime[userId] = ts
	return true, nil
end

function ServerValidation.clearPlayer(userId: number): ()
	lastPositions[userId] = nil
	lastAttackTime[userId] = nil
	violations[userId] = nil
end

do
	ServerValidation.clearPlayer(77)
	assert(ServerValidation.validateMovement(77, Vector3.new(0, 0, 0), 1, 100) == true, "Initial pos must pass")
	assert(ServerValidation.validateMovement(77, Vector3.new(40, 0, 0), 1, 101) == true, "Normal speed must pass")
	local okFast, errFast = ServerValidation.validateMovement(77, Vector3.new(250, 0, 0), 1, 102)
	assert(not okFast and errFast == "speed_exceeded", "Teleport/speed hack must fail")

	local okReach, errReach = ServerValidation.validateAttack(77, Vector3.zero, Vector3.new(25, 0, 0), "Pedang", 0.4, 105)
	assert(not okReach and errReach == "reach_exceeded", "Long reach attack must fail")

	local f1 = ServerValidation.flagViolation(nil, 77, "speed", 110)
	local f2 = ServerValidation.flagViolation(nil, 77, "speed", 111)
	local f3 = ServerValidation.flagViolation(nil, 77, "speed", 112)
	assert(not f1.shouldKick and not f2.shouldKick and f3.shouldKick, "Kick threshold must trigger on 3rd violation")
	ServerValidation.clearPlayer(77)
end

return ServerValidation
