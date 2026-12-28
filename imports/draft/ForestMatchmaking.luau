--!strict
-- imports/draft/ForestMatchmaking.luau
-- Draft matchmaking hutan ke Place terpisah (MemoryStore queue + ReserveServer + TeleportAsync, bracket level +-2) (AG-D25).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local MemoryStoreService = game:GetService("MemoryStoreService")
local TeleportService = game:GetService("TeleportService")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { RemoteRegistry }
-- [/AG-T8]

export type QueueEntry = {
	userId: number,
	level: number,
	joinedAt: number,
}

export type MatchGroup = {
	players: { number },
	minLevel: number,
	maxLevel: number,
}

local ForestMatchmaking = {}

ForestMatchmaking.MAX_PLAYERS_PER_SERVER = 12
ForestMatchmaking.LEVEL_BRACKET_DELTA = 2
ForestMatchmaking.QUEUE_TTL_SECONDS = 300
ForestMatchmaking.FOREST_PLACE_ID = 0 -- placeholder sampai sub-place Hutan dibuat

local localQueue: { [number]: QueueEntry } = {}

function ForestMatchmaking.joinQueue(userId: number, level: number, now: number?): boolean
	local ts = now or os.time()
	local entry: QueueEntry = {
		userId = userId,
		level = math.max(1, math.floor(level)),
		joinedAt = ts,
	}
	localQueue[userId] = entry

	pcall(function()
		local map = MemoryStoreService:GetSortedMap("SeedHunt_ForestQueue")
		map:SetAsync(tostring(userId), entry, ForestMatchmaking.QUEUE_TTL_SECONDS, entry.level)
	end)
	return true
end

function ForestMatchmaking.leaveQueue(userId: number): ()
	localQueue[userId] = nil
	pcall(function()
		local map = MemoryStoreService:GetSortedMap("SeedHunt_ForestQueue")
		map:RemoveAsync(tostring(userId))
	end)
end

function ForestMatchmaking.findMatch(minPlayers: number?): { MatchGroup }
	local required = minPlayers or 2
	local entries: { QueueEntry } = {}
	for _, entry in localQueue do
		table.insert(entries, entry)
	end
	table.sort(entries, function(a, b)
		if a.level ~= b.level then
			return a.level < b.level
		end
		return a.joinedAt < b.joinedAt
	end)

	local groups: { MatchGroup } = {}
	local idx = 1
	while idx <= #entries do
		local anchor = entries[idx]
		local maxLvl = anchor.level + ForestMatchmaking.LEVEL_BRACKET_DELTA
		local members: { number } = { anchor.userId }
		local cursor = idx + 1
		while cursor <= #entries and #members < ForestMatchmaking.MAX_PLAYERS_PER_SERVER do
			if entries[cursor].level <= maxLvl then
				table.insert(members, entries[cursor].userId)
				cursor += 1
			else
				break
			end
		end

		if #members >= required then
			table.insert(groups, {
				players = members,
				minLevel = anchor.level,
				maxLevel = maxLvl,
			})
			for _, uid in members do
				ForestMatchmaking.leaveQueue(uid)
			end
			idx = cursor
		else
			idx += 1
		end
	end

	return groups
end

function ForestMatchmaking.teleportGroup(players: { Player }, placeId: number?): (boolean, string?)
	local targetPlace = placeId or ForestMatchmaking.FOREST_PLACE_ID
	if targetPlace <= 0 or #players == 0 then
		return false, "invalid_place_or_players"
	end

	local okReserve, accessCode = pcall(function()
		return TeleportService:ReserveServer(targetPlace)
	end)
	if not okReserve or type(accessCode) ~= "string" then
		return false, "reserve_server_failed"
	end

	local options = Instance.new("TeleportOptions")
	options.ReservedServerAccessCode = accessCode

	local okTp, errTp = pcall(function()
		TeleportService:TeleportAsync(targetPlace, players, options)
	end)
	return okTp, if okTp then nil else tostring(errTp)
end

do
	ForestMatchmaking.joinQueue(1, 3, 1000)
	ForestMatchmaking.joinQueue(2, 5, 1001)
	ForestMatchmaking.joinQueue(3, 12, 1002)
	local matches = ForestMatchmaking.findMatch(2)
	assert(#matches == 1 and #matches[1].players == 2, "Level bracket +-2 should match lvl 3 and lvl 5 only")
	ForestMatchmaking.leaveQueue(3)
end

return ForestMatchmaking
