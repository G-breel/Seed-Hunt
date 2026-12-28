--!strict
-- imports/draft/WeeklyJudging.luau
-- Draft penjurian mingguan UTC (Senin 00:00 UTC: lock -5m, judge, distribusi hadiah, reset petak) (AG-D19).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local CompetitionScoring = if SharedFolder and SharedFolder:FindFirstChild("CompetitionScoring") then require((ReplicatedStorage :: any).Shared.CompetitionScoring) else nil
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { CompetitionScoring, Data, RemoteRegistry }
-- [/AG-T8]

export type Submission = {
	userId: number,
	totalCoinsEarned: number,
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
	weekId: string,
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
local EPOCH_MONDAY_OFFSET = 345600 -- 1970-01-05 00:00:00 UTC adalah Senin

local lockState = false
local activeWeekId = ""
local submissions: { [number]: Submission } = {}
local pendingRewards: { [number]: { PendingReward } } = {}
local rewardedWeeks: { [string]: boolean } = {}

local function computeBracket(totalCoins: number): string
	if totalCoins >= 50000 then
		return "Master"
	elseif totalCoins >= 15000 then
		return "Berlian"
	elseif totalCoins >= 5000 then
		return "Emas"
	elseif totalCoins >= 1000 then
		return "Perak"
	end
	return "Perunggu"
end

-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
local PARTICIPATION_REWARDS: { [string]: { coins: number, diamonds: number } } = {
	Perunggu = { coins = 15, diamonds = 5 },
	Perak = { coins = 20, diamonds = 5 },
	Emas = { coins = 25, diamonds = 5 },
	Berlian = { coins = 35, diamonds = 5 },
	Master = { coins = 50, diamonds = 5 },
}

local TOP_BONUSES: { [string]: { [number]: { coins: number, diamonds: number } } } = {
	Perunggu = { [1] = { coins = 120, diamonds = 10 }, [2] = { coins = 80, diamonds = 7 }, [3] = { coins = 50, diamonds = 5 } },
	Perak = { [1] = { coins = 210, diamonds = 13 }, [2] = { coins = 140, diamonds = 9 }, [3] = { coins = 95, diamonds = 6 } },
	Emas = { [1] = { coins = 350, diamonds = 17 }, [2] = { coins = 240, diamonds = 12 }, [3] = { coins = 160, diamonds = 8 } },
	Berlian = { [1] = { coins = 550, diamonds = 22 }, [2] = { coins = 380, diamonds = 15 }, [3] = { coins = 260, diamonds = 10 } },
	Master = { [1] = { coins = 850, diamonds = 28 }, [2] = { coins = 600, diamonds = 20 }, [3] = { coins = 420, diamonds = 13 } },
}

function WeeklyJudging.getWeekId(now: number?): string
	local ts = now or os.time()
	local weekNum = math.floor((ts - EPOCH_MONDAY_OFFSET) / WEEK_SECONDS)
	return "W" .. tostring(weekNum)
end

function WeeklyJudging.submitPlot(sub: Submission): boolean
	if lockState then
		return false
	end
	submissions[sub.userId] = sub
	return true
end

function WeeklyJudging.lockCompetition(weekId: string?): string
	lockState = true
	activeWeekId = weekId or WeeklyJudging.getWeekId()
	return activeWeekId
end

function WeeklyJudging.judgeAll(): { BracketWinner }
	local grouped: { [string]: { Submission } } = {
		Perunggu = {},
		Perak = {},
		Emas = {},
		Berlian = {},
		Master = {},
	}
	for _, sub in submissions do
		local br = computeBracket(sub.totalCoinsEarned)
		table.insert(grouped[br], sub)
	end

	local winners: { BracketWinner } = {}
	for bracket, list in grouped do
		table.sort(list, function(a, b)
			return a.harvestScore > b.harvestScore
		end)
		local part = PARTICIPATION_REWARDS[bracket]
		for rank, sub in list do
			local bonus = TOP_BONUSES[bracket][rank]
			local coins = part.coins + (if bonus then bonus.coins else 0)
			local diamonds = part.diamonds + (if bonus then bonus.diamonds else 0)
			local badgeId = if rank <= 3 then string.format("lencana_%s_%d", string.lower(bracket), rank) else nil
			table.insert(winners, {
				userId = sub.userId,
				bracket = bracket,
				rank = rank,
				score = sub.harvestScore,
				coinsReward = coins,
				diamondsReward = diamonds,
				badgeId = badgeId,
			})
		end
	end

	return winners
end

function WeeklyJudging.distributeRewards(winners: { BracketWinner }, weekId: string?): number
	local wId = weekId or activeWeekId
	if rewardedWeeks[wId] then
		return 0
	end
	rewardedWeeks[wId] = true

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	local granted = 0
	for _, w in winners do
		pendingRewards[w.userId] = pendingRewards[w.userId] or {}
		table.insert(pendingRewards[w.userId], {
			weekId = wId,
			bracket = w.bracket,
			rank = w.rank,
			coins = w.coinsReward,
			diamonds = w.diamondsReward,
			badgeId = w.badgeId,
		})
		granted += 1
	end
	return granted
end

function WeeklyJudging.resetPlots(): ()
	table.clear(submissions)
	lockState = false
end

function WeeklyJudging.isLocked(): boolean
	return lockState
end

function WeeklyJudging.popPendingRewards(userId: number): { PendingReward }
	local list = pendingRewards[userId] or {}
	pendingRewards[userId] = nil
	return list
end

do
	WeeklyJudging.resetPlots()
	assert(WeeklyJudging.submitPlot({ userId = 1, totalCoinsEarned = 6000, harvestScore = 4100 }), "Submit should succeed when unlocked")
	assert(WeeklyJudging.submitPlot({ userId = 2, totalCoinsEarned = 8000, harvestScore = 4500 }), "Submit 2 failed")
	local wId = WeeklyJudging.lockCompetition("W_TEST")
	assert(not WeeklyJudging.submitPlot({ userId = 3, totalCoinsEarned = 0, harvestScore = 100 }), "Submit must fail when locked")
	local res = WeeklyJudging.judgeAll()
	assert(#res == 2 and res[1].userId == 2 and res[1].rank == 1 and res[1].coinsReward == 375, "Judging rank/reward order wrong")
	local count = WeeklyJudging.distributeRewards(res, wId)
	assert(count == 2 and WeeklyJudging.distributeRewards(res, wId) == 0, "Weekly reward distribution must be idempotent")
	WeeklyJudging.resetPlots()
	assert(not WeeklyJudging.isLocked(), "Reset must unlock next week")
end

return WeeklyJudging
