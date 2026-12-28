--!strict
-- imports/draft/DailyQuests.luau
-- Draft sistem misi harian: pool 8 misi GPT-BT, pilih 3 acak per tanggal UTC (12 berlian/hari) (AG-D7).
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

export type QuestGoalType = "plant" | "harvest" | "sell" | "buy_seed"
export type QuestDifficulty = "Mudah" | "Sedang" | "Susah"

export type QuestReward = {
	coins: number,
	gems: number,
}

export type DailyQuest = {
	id: string,
	titleID: string,
	titleEN: string,
	difficulty: QuestDifficulty,
	goalType: QuestGoalType,
	target: number,
	reward: QuestReward,
}

export type DailyQuestState = {
	date: string,
	progress: { [string]: number },
	claimed: { [string]: boolean },
	bonusClaimed: boolean,
}

export type QuestProfile = {
	coins: number?,
	diamonds: number?,
	items: { [string]: number }?,
	dailyQuests: DailyQuestState?,
}

export type QuestProgressInfo = {
	current: number,
	target: number,
	completed: boolean,
	claimed: boolean,
}

local DailyQuests = {}

DailyQuests.QUESTS_PER_DAY = 3
DailyQuests.ALL_CLEAR_BONUS = {
	itemId = "PetiPanenKecil",
	amount = 1,
	contents = { seeds = { Wortel = 2, Tomat = 1 } },
}

DailyQuests.Pool = {
	{ id = "plant_8", titleID = "Tanam 8 bibit.", titleEN = "Plant 8 seeds.", difficulty = "Mudah", goalType = "plant", target = 8, reward = { coins = 10, gems = 4 } },
	{ id = "harvest_6", titleID = "Panen 6 tanaman.", titleEN = "Harvest 6 crops.", difficulty = "Mudah", goalType = "harvest", target = 6, reward = { coins = 12, gems = 4 } },
	{ id = "sell_5", titleID = "Jual 5 hasil panen.", titleEN = "Sell 5 harvested crops.", difficulty = "Mudah", goalType = "sell", target = 5, reward = { coins = 12, gems = 4 } },
	{ id = "buy_4", titleID = "Beli 4 bibit di Toko Bibit.", titleEN = "Buy 4 seeds at Seed Shop.", difficulty = "Mudah", goalType = "buy_seed", target = 4, reward = { coins = 14, gems = 4 } },
	{ id = "plant_15", titleID = "Tanam 15 bibit.", titleEN = "Plant 15 seeds.", difficulty = "Sedang", goalType = "plant", target = 15, reward = { coins = 20, gems = 4 } },
	{ id = "harvest_14", titleID = "Panen 14 tanaman.", titleEN = "Harvest 14 crops.", difficulty = "Sedang", goalType = "harvest", target = 14, reward = { coins = 22, gems = 4 } },
	{ id = "sell_18", titleID = "Jual 18 hasil panen.", titleEN = "Sell 18 harvested crops.", difficulty = "Susah", goalType = "sell", target = 18, reward = { coins = 30, gems = 4 } },
	{ id = "harvest_22", titleID = "Panen 22 tanaman.", titleEN = "Harvest 22 crops.", difficulty = "Susah", goalType = "harvest", target = 22, reward = { coins = 34, gems = 4 } },
} :: { DailyQuest }

local function todayUtcString(): string
	local t = os.date("!*t") :: { year: number, month: number, day: number }
	return string.format("%04d-%02d-%02d", t.year, t.month, t.day)
end

local function hashDateSeed(dateStr: string): number
	local h = 5381
	for i = 1, #dateStr do
		h = (h * 131 + string.byte(dateStr, i)) % 2147483647
	end
	return math.max(1, h)
end

local function ensureState(profile: QuestProfile, dateStr: string): DailyQuestState
	if not profile.dailyQuests or profile.dailyQuests.date ~= dateStr then
		profile.dailyQuests = {
			date = dateStr,
			progress = {},
			claimed = {},
			bonusClaimed = false,
		}
	end
	return profile.dailyQuests :: DailyQuestState
end

function DailyQuests.getDailyQuests(dateStr: string?): { DailyQuest }
	local d = dateStr or todayUtcString()
	local rng = Random.new(hashDateSeed(d))

	local indices: { number } = {}
	for i = 1, #DailyQuests.Pool do
		table.insert(indices, i)
	end
	for i = #indices, 2, -1 do
		local j = rng:NextInteger(1, i)
		indices[i], indices[j] = indices[j], indices[i]
	end

	local selected: { DailyQuest } = {}
	for i = 1, DailyQuests.QUESTS_PER_DAY do
		table.insert(selected, DailyQuests.Pool[indices[i]])
	end
	return selected
end

function DailyQuests.recordProgress(profile: QuestProfile, goalType: QuestGoalType, amount: number, dateStr: string?): ()
	if amount <= 0 then
		return
	end
	local d = dateStr or todayUtcString()
	local state = ensureState(profile, d)
	for _, quest in DailyQuests.getDailyQuests(d) do
		if quest.goalType == goalType then
			local cur = state.progress[quest.id] or 0
			state.progress[quest.id] = math.min(quest.target, cur + amount)
		end
	end
end

function DailyQuests.checkProgress(quest: DailyQuest, profile: QuestProfile, dateStr: string?): QuestProgressInfo
	local d = dateStr or todayUtcString()
	local state = ensureState(profile, d)
	local current = math.min(quest.target, state.progress[quest.id] or 0)
	local claimed = state.claimed[quest.id] == true
	return {
		current = current,
		target = quest.target,
		completed = current >= quest.target,
		claimed = claimed,
	}
end

function DailyQuests.claimQuest(questId: string, profile: QuestProfile, dateStr: string?): (boolean, QuestReward?, boolean, string?)
	local d = dateStr or todayUtcString()
	local state = ensureState(profile, d)
	local active = DailyQuests.getDailyQuests(d)

	local targetQuest: DailyQuest? = nil
	for _, q in active do
		if q.id == questId then
			targetQuest = q
			break
		end
	end
	if not targetQuest then
		return false, nil, false, "quest_not_active_today"
	end

	local info = DailyQuests.checkProgress(targetQuest, profile, d)
	if info.claimed then
		return false, nil, false, "already_claimed"
	end
	if not info.completed then
		return false, nil, false, "not_completed"
	end

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	state.claimed[questId] = true
	profile.coins = (profile.coins or 0) + targetQuest.reward.coins
	profile.diamonds = (profile.diamonds or 0) + targetQuest.reward.gems

	local allClaimed = true
	for _, q in active do
		if not state.claimed[q.id] then
			allClaimed = false
			break
		end
	end

	local bonusGranted = false
	if allClaimed and not state.bonusClaimed then
		state.bonusClaimed = true
		bonusGranted = true
		profile.items = profile.items or {}
		local items = profile.items :: { [string]: number }
		local chestId = DailyQuests.ALL_CLEAR_BONUS.itemId
		items[chestId] = (items[chestId] or 0) + DailyQuests.ALL_CLEAR_BONUS.amount
	end

	return true, targetQuest.reward, bonusGranted, nil
end

do
	for _, q in DailyQuests.Pool do
		assert(q.reward.gems == 4, "Each daily quest must reward 4 diamonds per GPT-BT")
	end

	local qA = DailyQuests.getDailyQuests("2026-12-27")
	local qB = DailyQuests.getDailyQuests("2026-12-27")
	assert(#qA == 3 and qA[1].id == qB[1].id and qA[2].id == qB[2].id and qA[3].id == qB[3].id, "Daily quests must be deterministic")

	local p: QuestProfile = { coins = 0, diamonds = 0 }
	for _, q in qA do
		DailyQuests.recordProgress(p, q.goalType, q.target, "2026-12-27")
	end
	local bonusCount = 0
	for _, q in qA do
		local ok, _, bonus = DailyQuests.claimQuest(q.id, p, "2026-12-27")
		assert(ok, "Quest claim should succeed")
		if bonus then bonusCount += 1 end
	end
	assert(bonusCount == 1 and p.diamonds == 12 and p.items and p.items.PetiPanenKecil == 1, "All-clear 3 quests must grant 12 gems + PetiPanenKecil")
end

return DailyQuests
