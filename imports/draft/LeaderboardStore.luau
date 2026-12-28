--!strict
-- imports/draft/LeaderboardStore.luau
-- Draft leaderboard dual-layer: OrderedDataStore (persisten) + MemoryStore SortedMap (real-time tiap 60 dtk) (AG-D18).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { Data, RemoteRegistry }
-- [/AG-T8]

export type LeaderboardCategory = "Coin" | "Panen" | "WaktuMain"

export type RankEntry = {
	userId: number,
	score: number,
	rank: number,
}

local LeaderboardStore = {}

LeaderboardStore.Categories = { "Coin", "Panen", "WaktuMain" } :: { LeaderboardCategory }
LeaderboardStore.SYNC_INTERVAL_SECONDS = 60
LeaderboardStore.MEMORY_TTL_SECONDS = 86400 * 7

local VALID_CATEGORY: { [string]: boolean } = {
	Coin = true,
	Panen = true,
	WaktuMain = true,
}

local lastRealtimeWrite: { [string]: number } = {}
local memoryCache: { [LeaderboardCategory]: { RankEntry } } = {}

local function keyFor(userId: number, category: LeaderboardCategory): string
	return tostring(userId) .. "_" .. category
end

local function encodeScore(value: number): number
	return math.max(0, math.floor(value))
end

function LeaderboardStore.updateScore(
	player: Player,
	category: LeaderboardCategory,
	rawScore: number,
	forceSync: boolean?
): boolean
	if not VALID_CATEGORY[category] then
		return false
	end

	local now = os.time()
	local throttleKey = keyFor(player.UserId, category)
	if not forceSync and (now - (lastRealtimeWrite[throttleKey] or 0)) < LeaderboardStore.SYNC_INTERVAL_SECONDS then
		return false
	end
	lastRealtimeWrite[throttleKey] = now

	local cleanScore = encodeScore(rawScore)
	local uidStr = tostring(player.UserId)

	-- 1) Real-time MemoryStore SortedMap
	local okMem = pcall(function()
		local map = MemoryStoreService:GetSortedMap("LB_RT_" .. category)
		map:SetAsync(uidStr, cleanScore, LeaderboardStore.MEMORY_TTL_SECONDS, cleanScore)
	end)

	-- 2) Persistent OrderedDataStore
	local okDs = pcall(function()
		local ods = DataStoreService:GetOrderedDataStore("LB_ODS_" .. category)
		ods:SetAsync(uidStr, cleanScore)
	end)

	return okMem or okDs
end

function LeaderboardStore.getTop(category: LeaderboardCategory, count: number?): { RankEntry }
	if not VALID_CATEGORY[category] then
		return {}
	end
	local limit = math.clamp(count or 25, 1, 100)
	local results: { RankEntry } = {}

	local okMem, items = pcall(function()
		local map = MemoryStoreService:GetSortedMap("LB_RT_" .. category)
		return map:GetRangeAsync(Enum.SortDirection.Descending, limit)
	end)

	if okMem and type(items) == "table" and #items > 0 then
		for idx, item in items :: { { key: string, value: number } } do
			table.insert(results, {
				userId = tonumber(item.key) or 0,
				score = item.value,
				rank = idx,
			})
		end
		memoryCache[category] = results
		return results
	end

	-- Fallback ke OrderedDataStore jika MemoryStore kosong/gagal.
	local okDs, pages = pcall(function()
		local ods = DataStoreService:GetOrderedDataStore("LB_ODS_" .. category)
		return ods:GetSortedAsync(false, limit)
	end)
	if okDs and pages then
		local page = (pages :: DataStorePages):GetCurrentPage()
		for idx, row in page do
			table.insert(results, {
				userId = tonumber(row.key) or 0,
				score = row.value,
				rank = idx,
			})
		end
		memoryCache[category] = results
		return results
	end

	return memoryCache[category] or {}
end

function LeaderboardStore.getPlayerRank(player: Player, category: LeaderboardCategory): number?
	local top100 = LeaderboardStore.getTop(category, 100)
	local targetId = player.UserId
	for _, entry in top100 do
		if entry.userId == targetId then
			return entry.rank
		end
	end
	return nil
end

do
	assert(encodeScore(123.9) == 123 and encodeScore(-5) == 0, "Score encoding must floor to non-negative integer")
	assert(#LeaderboardStore.Categories == 3, "Must support Coin, Panen, WaktuMain")
end

return LeaderboardStore
