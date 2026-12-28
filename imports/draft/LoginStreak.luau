--!strict
-- imports/draft/LoginStreak.luau
-- Draft sistem login streak 7 hari (AG-D6, diselaraskan dengan GPT-BT: 545 koin + 25 berlian/minggu).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local ProfileStore = if SharedFolder and SharedFolder:FindFirstChild("ProfileStore") then require((ReplicatedStorage :: any).Shared.ProfileStore) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { Data, ProfileStore, RemoteRegistry }
-- [/AG-T8]

export type StreakReward = {
	day: number,
	coins: number,
	diamonds: number,
	itemId: string?,
	itemAmount: number,
	buffId: string?,
	buffDurationSeconds: number?,
	label: string,
}

export type StreakProfile = {
	loginStreak: number,
	lastLogin: string, -- "YYYY-MM-DD" UTC
	coins: number?,
	diamonds: number?,
	items: { [string]: number }?,
	buffs: { [string]: number }?,
}

export type StreakCheckResult = {
	day: number,
	reward: StreakReward,
	isReset: boolean,
	canClaim: boolean,
}

local LoginStreak = {}

LoginStreak.MAX_DAYS = 7

LoginStreak.WEEKLY_CHEST_CONTENTS = {
	seeds = { Wortel = 3, Tomat = 2 },
	items = { PotionGrowth = 1 },
}

LoginStreak.Rewards = {
	[1] = { day = 1, coins = 25, diamonds = 2, itemAmount = 0, label = "25 Koin + 2 Berlian" },
	[2] = { day = 2, coins = 45, diamonds = 2, itemAmount = 0, label = "45 Koin + 2 Berlian" },
	[3] = { day = 3, coins = 60, diamonds = 3, itemId = "TelurHias", itemAmount = 1, label = "60 Koin + 3 Berlian + 1 Telur Hias" },
	[4] = { day = 4, coins = 70, diamonds = 3, itemId = "PotionGrowth", itemAmount = 1, label = "70 Koin + 3 Berlian + 1 Potion Growth" },
	[5] = {
		day = 5,
		coins = 90,
		diamonds = 4,
		itemAmount = 0,
		buffId = "BoostTumbuh1_25x",
		buffDurationSeconds = 600,
		label = "90 Koin + 4 Berlian + Boost Tumbuh 1.25x (10m)",
	},
	[6] = { day = 6, coins = 110, diamonds = 4, itemId = "PotionLuck", itemAmount = 1, label = "110 Koin + 4 Berlian + 1 Potion Luck" },
	[7] = { day = 7, coins = 145, diamonds = 7, itemId = "PetiPanenMingguan", itemAmount = 1, label = "145 Koin + 7 Berlian + 1 Peti Panen Mingguan" },
} :: { StreakReward }

local function utcDateString(timestamp: number): string
	local t = os.date("!*t", timestamp) :: { year: number, month: number, day: number }
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

local function parseUtcDayNumber(dateStr: string): number?
	local y, m, d = string.match(dateStr, "^(%d%d%d%d)-(%d%d)-(%d%d)$")
	if not y or not m or not d then
		return nil
	end
	local epoch = os.time({ year = tonumber(y) :: number, month = tonumber(m) :: number, day = tonumber(d) :: number, hour = 0 })
	return math.floor(epoch / 86400)
end

function LoginStreak.checkStreak(profile: StreakProfile, now: number?): StreakCheckResult
	local ts = now or os.time()
	local todayStr = utcDateString(ts)
	local todayNum = parseUtcDayNumber(todayStr) :: number
	local lastNum = if profile.lastLogin and profile.lastLogin ~= "" then parseUtcDayNumber(profile.lastLogin) else nil

	if lastNum == todayNum then
		local claimedDay = math.clamp(profile.loginStreak, 1, LoginStreak.MAX_DAYS)
		return {
			day = claimedDay,
			reward = LoginStreak.Rewards[claimedDay],
			isReset = false,
			canClaim = false,
		}
	end

	local isConsecutive = (lastNum ~= nil) and (todayNum - (lastNum :: number) == 1)
	local isReset = (lastNum ~= nil) and not isConsecutive
	local nextDay = if isConsecutive then ((profile.loginStreak % LoginStreak.MAX_DAYS) + 1) else 1

	return {
		day = nextDay,
		reward = LoginStreak.Rewards[nextDay],
		isReset = isReset,
		canClaim = true,
	}
end

function LoginStreak.claimReward(profile: StreakProfile, now: number?): (boolean, StreakReward?, string?)
	local ts = now or os.time()
	local status = LoginStreak.checkStreak(profile, ts)
	if not status.canClaim then
		return false, nil, "already_claimed"
	end

	local reward = status.reward
	profile.loginStreak = status.day
	profile.lastLogin = utcDateString(ts)

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	if reward.coins > 0 then
		profile.coins = (profile.coins or 0) + reward.coins
	end
	if reward.diamonds > 0 then
		profile.diamonds = (profile.diamonds or 0) + reward.diamonds
	end
	if reward.itemId and reward.itemAmount > 0 then
		profile.items = profile.items or {}
		local items = profile.items :: { [string]: number }
		items[reward.itemId] = (items[reward.itemId] or 0) + reward.itemAmount
	end
	if reward.buffId and reward.buffDurationSeconds then
		profile.buffs = profile.buffs or {}
		local buffs = profile.buffs :: { [string]: number }
		buffs[reward.buffId] = math.max(buffs[reward.buffId] or ts, ts) + reward.buffDurationSeconds
	end

	return true, reward, nil
end

do
	local totalCoins, totalDiamonds = 0, 0
	for _, r in LoginStreak.Rewards do
		totalCoins += r.coins
		totalDiamonds += r.diamonds
	end
	assert(totalCoins == 545 and totalDiamonds == 25, "7-day login budget must equal 545 coins and 25 diamonds")

	local day1Ts = os.time({ year = 2026, month = 12, day = 1, hour = 12 })
	local day2Ts = day1Ts + 86400
	local day4Ts = day1Ts + 86400 * 3

	local p: StreakProfile = { loginStreak = 0, lastLogin = "", coins = 0, diamonds = 0 }
	local ok1, r1 = LoginStreak.claimReward(p, day1Ts)
	assert(ok1 and r1 and r1.day == 1 and p.coins == 25 and p.diamonds == 2, "Day 1 claim failed")
	local okSame = LoginStreak.claimReward(p, day1Ts + 3600)
	assert(not okSame, "Double claim on same UTC day must fail")
	local ok2, r2 = LoginStreak.claimReward(p, day2Ts)
	assert(ok2 and r2 and r2.day == 2 and p.coins == 70 and p.diamonds == 4, "Day 2 consecutive failed")
	local chkMiss = LoginStreak.checkStreak(p, day4Ts)
	assert(chkMiss.isReset and chkMiss.day == 1, "Missed day should reset streak to 1")
end

return LoginStreak
