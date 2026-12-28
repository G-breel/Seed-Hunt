--!strict
-- ServerScriptService.SeedHunt.WeeklyJudging
-- Penjurian mingguan: deadline Sabtu 13:00 UTC (Config.CompetitionAnchor), kunci -5m, finalisasi +10m.
-- Skor di OrderedDataStore lb_w<idx>; hadiah dikirim ke profil pemain lewat pesan ProfileStore.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CompetitionScoring = require(ReplicatedStorage.Shared.CompetitionScoring)
local Config = require(ReplicatedStorage.Shared.Config)
local Data = require(script.Parent.Data)
local DiamondEconomy = require(script.Parent.DiamondEconomy)
local LiveConfig = require(script.Parent.LiveConfig)

export type Submission = {
	userId: number,
	bracket: CompetitionScoring.BracketId,
	harvestScore: number,
}

export type BracketWinner = {
	userId: number,
	bracket: string,
	rank: number,
	score: number,
	coinsReward: number,
	diamondsReward: number,
	badgeId: string?,
}

export type PendingReward = {
	kind: "competition",
	week: number,
	bracket: string,
	rank: number,
	coins: number,
	diamonds: number,
	badgeId: string?,
}

local WeeklyJudging = {}

WeeklyJudging.LOCK_BEFORE_SECONDS = 300 -- kunci 5 menit sebelum deadline
WeeklyJudging.FINALIZE_AFTER_SECONDS = 600

local WEEK_SECONDS = 604800
local TICK_SECONDS = 30
local LOCK_TTL_SECONDS = 600
local BRACKET_BASE = 100000 -- nilai ODS = nomor bracket * BRACKET_BASE + skor
local serverId = HttpService:GenerateGUID(false)
local lastDone = -1 -- minggu terakhir yang diketahui server ini sudah final

-- Minggu idx berjalan dari deadline sebelumnya sampai WeeklyJudging.deadline(idx).
function WeeklyJudging.weekIndex(now: number): number
	return math.floor((now - Config.CompetitionAnchor) / WEEK_SECONDS)
end

function WeeklyJudging.deadline(week: number): number
	return Config.CompetitionAnchor + (week + 1) * WEEK_SECONDS
end

-- Terkunci dari deadline - 5 menit sampai finalisasi (deadline + 10 menit).
function WeeklyJudging.isLocked(now: number): boolean
	local into = (now - Config.CompetitionAnchor) % WEEK_SECONDS
	return into >= WEEK_SECONDS - WeeklyJudging.LOCK_BEFORE_SECONDS or into < WeeklyJudging.FINALIZE_AFTER_SECONDS
end

-- Minggu terbaru yang sudah boleh difinalisasi; -1 kalau belum ada.
function WeeklyJudging.dueWeek(now: number): number
	return WeeklyJudging.weekIndex(now - WeeklyJudging.FINALIZE_AFTER_SECONDS) - 1
end

function WeeklyJudging.encode(totalCoins: number, score: number): number
	local bracket = CompetitionScoring.getBracket(totalCoins)
	local index = 1
	for i, def in CompetitionScoring.Brackets do
		if def.id == bracket then index = i end
	end
	return index * BRACKET_BASE + math.clamp(math.floor(score), 0, BRACKET_BASE - 1)
end

function WeeklyJudging.decode(userId: number, value: number): Submission
	return {
		userId = userId,
		bracket = CompetitionScoring.Brackets[value // BRACKET_BASE].id,
		harvestScore = value % BRACKET_BASE,
	}
end

local function weekStore(week: number): OrderedDataStore
	return DataStoreService:GetOrderedDataStore("lb_w" .. week)
end

-- now = waktu server saat permintaan diterima. Yield.
function WeeklyJudging.submitPlot(userId: number, totalCoins: number, score: number, now: number): (boolean, string?)
	if WeeklyJudging.isLocked(now) then return false, "locked" end
	local ok, err = pcall(function()
		weekStore(WeeklyJudging.weekIndex(now)):SetAsync(tostring(userId), WeeklyJudging.encode(totalCoins, score))
	end)
	if not ok then
		warn("[WeeklyJudging] skor gagal disimpan: " .. tostring(err))
		return false, "store"
	end
	return true
end

function WeeklyJudging.judgeAll(submissions: { Submission }): { BracketWinner }
	local grouped: { [string]: { Submission } } = {}
	for _, sub in submissions do
		grouped[sub.bracket] = grouped[sub.bracket] or {}
		table.insert(grouped[sub.bracket], sub)
	end

	local winners: { BracketWinner } = {}
	for bracket, list in grouped do
		table.sort(list, function(a, b)
			if a.harvestScore ~= b.harvestScore then return a.harvestScore > b.harvestScore end
			return a.userId < b.userId -- seri: urutan harus sama kalau finalisasi diulang
		end)
		for rank, sub in list do
			local reward = CompetitionScoring.getRewards(sub.bracket, rank)
			table.insert(winners, {
				userId = sub.userId,
				bracket = bracket,
				rank = rank,
				score = sub.harvestScore,
				coinsReward = reward.coins,
				diamondsReward = reward.diamonds,
				badgeId = reward.badgeId,
			})
		end
	end
	return winners
end

local function holdLock(): boolean
	local owner = MemoryStoreService:GetHashMap("CompetitionLock"):UpdateAsync("finalize", function(old: any)
		if old ~= nil and old ~= serverId then return nil end
		return serverId
	end, LOCK_TTL_SECONDS)
	return owner == serverId
end

-- false = belum semua terkirim; aman diulang karena WeeklyJudging.claim idempotent per minggu.
-- shortcut: satu pesan (UpdateAsync) per peserta dari satu server, ganti ke klaim-saat-masuk kalau peserta > ribuan.
function WeeklyJudging.distributeRewards(
	winners: { BracketWinner },
	week: number,
	send: (number, PendingReward) -> boolean,
	keepLock: () -> boolean
): boolean
	for i, w in winners do
		if i % 50 == 0 and not keepLock() then return false end
		local sent = send(w.userId, {
			kind = "competition",
			week = week,
			bracket = w.bracket,
			rank = w.rank,
			coins = w.coinsReward,
			diamonds = w.diamondsReward,
			badgeId = w.badgeId,
		})
		if not sent then return false end
	end
	return true
end

-- Masukkan hadiah ke data pemain, sekali per minggu (minggu difinalisasi berurutan).
function WeeklyJudging.claim(player: Player?, data: any, reward: PendingReward): boolean
	if reward.week <= (data.competitionWeek or -1) then return false end
	data.competitionWeek = reward.week
	data.coins += reward.coins
	DiamondEconomy.grantDiamonds(player, data, reward.diamonds, "competition")
	if reward.badgeId then
		data.badges = data.badges or {}
		data.badges[reward.badgeId] = true
	end
	if data.specialPlot and data.specialPlot.week == reward.week then data.specialPlot = nil end
	return true
end

local function loadSubmissions(week: number): { Submission }
	local list: { Submission } = {}
	local pages = weekStore(week):GetSortedAsync(false, 100)
	while true do
		for _, row in pages:GetCurrentPage() do
			local userId = tonumber(row.key)
			if userId then table.insert(list, WeeklyJudging.decode(userId, row.value)) end
		end
		if pages.IsFinished then return list end
		pages:AdvanceToNextPageAsync()
	end
end

-- Finalisasi paling banyak satu minggu per panggilan; minggu yang terlewat dikejar berurutan.
function WeeklyJudging.tick(now: number)
	local due = WeeklyJudging.dueWeek(now)
	if lastDone >= due or not LiveConfig.flag("CompetitionEnabled") then return end
	if not holdLock() then return end

	local state = DataStoreService:GetDataStore("Competition")
	local done = state:GetAsync("lastFinalizedWeek") or -1
	if done < due then
		local week = done + 1
		local winners = WeeklyJudging.judgeAll(loadSubmissions(week))
		if not WeeklyJudging.distributeRewards(winners, week, Data.sendMessage, holdLock) then return end
		done = state:UpdateAsync("lastFinalizedWeek", function(old: any)
			return math.max(old or -1, week)
		end)
	end
	lastDone = done
end

function WeeklyJudging.startScheduler(clock: (() -> number)?)
	local now = clock or os.time
	task.spawn(function()
		while true do
			local ok, err = pcall(function() WeeklyJudging.tick(now()) end)
			if not ok then warn("[WeeklyJudging] finalisasi gagal, dicoba lagi: " .. tostring(err)) end
			task.wait(TICK_SECONDS)
		end
	end)
end

do
	local d = WeeklyJudging.deadline(0)
	local t = os.date("!*t", d)
	assert(t.wday == 7 and t.hour == 13 and t.min == 0 and t.sec == 0, "deadline harus Sabtu 13:00 UTC")
	assert(WeeklyJudging.weekIndex(d - 1) == 0 and WeeklyJudging.weekIndex(d) == 1, "indeks minggu salah")
	assert(not WeeklyJudging.isLocked(d - 301) and WeeklyJudging.isLocked(d - 300), "kunci -5m salah")
	assert(WeeklyJudging.isLocked(d) and WeeklyJudging.isLocked(d + 599) and not WeeklyJudging.isLocked(d + 600), "buka +10m salah")
	assert(WeeklyJudging.dueWeek(d + 599) == -1 and WeeklyJudging.dueWeek(d + 600) == 0, "jadwal finalisasi salah")
end

return WeeklyJudging
