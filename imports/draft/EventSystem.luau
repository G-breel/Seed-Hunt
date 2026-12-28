--!strict
-- imports/draft/EventSystem.luau
-- Draft sistem event mingguan (rotasi otomatis) & event musiman (Ramadan, Halloween, Natal) (AG-D30).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local SeedShop = if ServerFolder and ServerFolder:FindFirstChild("SeedShop") then require((ServerScriptService :: any).SeedHunt.SeedShop) else nil
local MutationSystem = if SharedFolder and SharedFolder:FindFirstChild("MutationSystem") then require((ReplicatedStorage :: any).Shared.MutationSystem) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { SeedShop, MutationSystem, RemoteRegistry }
-- [/AG-T8]

export type EventBonuses = {
	shopDiscountPercent: number,
	mutationMultiplier: number,
	limitedSeedId: string?,
}

export type EventConfig = {
	eventName: string,
	kind: "weekly" | "seasonal",
	startTimestamp: number, -- 0 untuk rotasi mingguan otomatis
	endTimestamp: number,
	bonuses: EventBonuses,
	specialSeeds: { string },
}

local EventSystem = {}

local WEEK_SECONDS = 604800

-- Rotasi event mingguan otomatis berdasarkan indeks minggu UTC.
EventSystem.WeeklyRotation = {
	{
		eventName = "PekanDiskon20",
		kind = "weekly",
		startTimestamp = 0,
		endTimestamp = 0,
		bonuses = { shopDiscountPercent = 20, mutationMultiplier = 1, limitedSeedId = "StroberiKuning" },
		specialSeeds = { "StroberiKuning" },
	},
	{
		eventName = "PekanMutasi2x",
		kind = "weekly",
		startTimestamp = 0,
		endTimestamp = 0,
		bonuses = { shopDiscountPercent = 0, mutationMultiplier = 2, limitedSeedId = "JagungPelangi" },
		specialSeeds = { "JagungPelangi" },
	},
} :: { EventConfig }

-- Event musiman berjadwal UTC (isi timestamp tahun berjalan saat aktivasi live).
EventSystem.SeasonalEvents = {
	{
		eventName = "Ramadan",
		kind = "seasonal",
		startTimestamp = 1771372800, -- contoh slot jadwal
		endTimestamp = 1773964800,
		bonuses = { shopDiscountPercent = 10, mutationMultiplier = 2, limitedSeedId = "KurmaEmas" },
		specialSeeds = { "KurmaEmas" },
	},
	{
		eventName = "Halloween",
		kind = "seasonal",
		startTimestamp = 1792886400, -- 25 Okt 2026 UTC
		endTimestamp = 1793664000, -- 03 Nov 2026 UTC
		bonuses = { shopDiscountPercent = 15, mutationMultiplier = 2, limitedSeedId = "LabuHantu" },
		specialSeeds = { "LabuHantu" },
	},
	{
		eventName = "Natal",
		kind = "seasonal",
		startTimestamp = 1797724800, -- 20 Des 2026 UTC
		endTimestamp = 1798761600, -- 01 Jan 2027 UTC
		bonuses = { shopDiscountPercent = 20, mutationMultiplier = 2, limitedSeedId = "BibitSalju" },
		specialSeeds = { "BibitSalju" },
	},
} :: { EventConfig }

function EventSystem.isEventActive(eventName: string, now: number?): boolean
	local ts = now or os.time()
	for _, ev in EventSystem.SeasonalEvents do
		if ev.eventName == eventName and ts >= ev.startTimestamp and ts <= ev.endTimestamp then
			return true
		end
	end
	local currentWeekly = EventSystem.getCurrentWeeklyEvent(ts)
	return currentWeekly.eventName == eventName
end

function EventSystem.getCurrentWeeklyEvent(now: number?): EventConfig
	local ts = now or os.time()
	local weekIdx = (math.floor(ts / WEEK_SECONDS) % #EventSystem.WeeklyRotation) + 1
	return EventSystem.WeeklyRotation[weekIdx]
end

-- Mengembalikan event musiman aktif (prioritas) atau event mingguan saat ini.
function EventSystem.getCurrentEvent(now: number?): EventConfig
	local ts = now or os.time()
	for _, ev in EventSystem.SeasonalEvents do
		if ts >= ev.startTimestamp and ts <= ev.endTimestamp then
			return ev
		end
	end
	return EventSystem.getCurrentWeeklyEvent(ts)
end

function EventSystem.getEventBonuses(now: number?): EventBonuses
	local active = EventSystem.getCurrentEvent(now)
	return active.bonuses
end

do
	local natalTs = 1798243200 -- 26 Des 2026 UTC
	assert(EventSystem.isEventActive("Natal", natalTs), "Seasonal Natal event must be active on Dec 26")
	local ev = EventSystem.getCurrentEvent(natalTs)
	assert(ev.eventName == "Natal" and ev.bonuses.limitedSeedId == "BibitSalju", "Seasonal priority failed")

	local regularTs = 1700000000
	local weekly = EventSystem.getCurrentEvent(regularTs)
	assert(weekly.kind == "weekly" and EventSystem.getEventBonuses(regularTs).mutationMultiplier >= 1, "Weekly fallback failed")
end

return EventSystem
