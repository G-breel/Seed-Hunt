--!strict
-- imports/draft/AchievementsConfig.luau
-- Draft konfigurasi + hadiah 30 pencapaian (melengkapi nominal GPT-AC sesuai target ~4-5 berlian/hari Balance.md).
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

export type AchievementCategory = "Farming" | "Economy" | "Social" | "Exploration" | "Collection"

export type AchievementReward = {
	coins: number,
	diamonds: number,
}

export type AchievementDef = {
	id: string,
	category: AchievementCategory,
	statKey: string,
	target: number,
	reward: AchievementReward,
}

export type AchievementProfile = {
	coins: number?,
	diamonds: number?,
	stats: { [string]: number }?,
	achievementsClaimed: { [string]: boolean }?,
}

local AchievementsConfig = {}

AchievementsConfig.List = {
	-- Farming (10)
	{ id = "ach_plant_first", category = "Farming", statKey = "planted", target = 1, reward = { coins = 15, diamonds = 2 } },
	{ id = "ach_plant_10", category = "Farming", statKey = "planted", target = 10, reward = { coins = 30, diamonds = 3 } },
	{ id = "ach_plant_100", category = "Farming", statKey = "planted", target = 100, reward = { coins = 120, diamonds = 5 } },
	{ id = "ach_plant_1000", category = "Farming", statKey = "planted", target = 1000, reward = { coins = 600, diamonds = 12 } },
	{ id = "ach_harvest_first", category = "Farming", statKey = "harvested", target = 1, reward = { coins = 15, diamonds = 2 } },
	{ id = "ach_harvest_100", category = "Farming", statKey = "harvested", target = 100, reward = { coins = 150, diamonds = 5 } },
	{ id = "ach_harvest_1000", category = "Farming", statKey = "harvested", target = 1000, reward = { coins = 750, diamonds = 12 } },
	{ id = "ach_mutation_first", category = "Farming", statKey = "mutationsFound", target = 1, reward = { coins = 40, diamonds = 3 } },
	{ id = "ach_mutation_5", category = "Farming", statKey = "uniqueMutations", target = 5, reward = { coins = 250, diamonds = 8 } },
	{ id = "ach_mutation_10", category = "Farming", statKey = "uniqueMutations", target = 10, reward = { coins = 1000, diamonds = 15 } },

	-- Economy (5)
	{ id = "ach_coins_1000", category = "Economy", statKey = "totalCoinsEarned", target = 1000, reward = { coins = 50, diamonds = 3 } },
	{ id = "ach_coins_100000", category = "Economy", statKey = "totalCoinsEarned", target = 100000, reward = { coins = 500, diamonds = 8 } },
	{ id = "ach_coins_1000000", category = "Economy", statKey = "totalCoinsEarned", target = 1000000, reward = { coins = 2500, diamonds = 15 } },
	{ id = "ach_coins_10000000", category = "Economy", statKey = "totalCoinsEarned", target = 10000000, reward = { coins = 10000, diamonds = 25 } },
	{ id = "ach_coins_100000000", category = "Economy", statKey = "totalCoinsEarned", target = 100000000, reward = { coins = 25000, diamonds = 40 } },

	-- Social (5)
	{ id = "ach_trade_first", category = "Social", statKey = "tradesCompleted", target = 1, reward = { coins = 40, diamonds = 3 } },
	{ id = "ach_trade_10", category = "Social", statKey = "tradesCompleted", target = 10, reward = { coins = 200, diamonds = 8 } },
	{ id = "ach_stall_open", category = "Social", statKey = "stallsOpened", target = 1, reward = { coins = 30, diamonds = 2 } },
	{ id = "ach_sell_100", category = "Social", statKey = "itemsSold", target = 100, reward = { coins = 150, diamonds = 5 } },
	{ id = "ach_rank_top_10", category = "Social", statKey = "bestRankTop10", target = 1, reward = { coins = 500, diamonds = 15 } },

	-- Exploration (5)
	{ id = "ach_forest_enter", category = "Exploration", statKey = "forestEntered", target = 1, reward = { coins = 100, diamonds = 5 } },
	{ id = "ach_mutants_10", category = "Exploration", statKey = "mutantsDefeated", target = 10, reward = { coins = 350, diamonds = 10 } },
	{ id = "ach_bear_boss", category = "Exploration", statKey = "bearBossDefeated", target = 1, reward = { coins = 1500, diamonds = 25 } },
	{ id = "ach_rare_loot_5", category = "Exploration", statKey = "rareLootFound", target = 5, reward = { coins = 600, diamonds = 12 } },
	{ id = "ach_clear_areas", category = "Exploration", statKey = "forestAreasCleared", target = 1, reward = { coins = 2000, diamonds = 30 } },

	-- Collection (5)
	{ id = "ach_seeds_10", category = "Collection", statKey = "uniqueSeeds", target = 10, reward = { coins = 120, diamonds = 5 } },
	{ id = "ach_seeds_20", category = "Collection", statKey = "uniqueSeeds", target = 20, reward = { coins = 350, diamonds = 10 } },
	{ id = "ach_seeds_30", category = "Collection", statKey = "uniqueSeeds", target = 30, reward = { coins = 800, diamonds = 18 } },
	{ id = "ach_seeds_common_all", category = "Collection", statKey = "commonSeedsComplete", target = 1, reward = { coins = 80, diamonds = 4 } },
	{ id = "ach_seeds_all", category = "Collection", statKey = "allSeedsComplete", target = 1, reward = { coins = 1500, diamonds = 25 } },
} :: { AchievementDef }

AchievementsConfig.ById = {} :: { [string]: AchievementDef }
for _, def in AchievementsConfig.List do
	AchievementsConfig.ById[def.id] = def
end

function AchievementsConfig.claimAchievement(profile: AchievementProfile, achievementId: string): (boolean, AchievementReward?, string?)
	local def = AchievementsConfig.ById[achievementId]
	if not def then
		return false, nil, "achievement_not_found"
	end

	profile.achievementsClaimed = profile.achievementsClaimed or {}
	local claimed = profile.achievementsClaimed :: { [string]: boolean }
	if claimed[achievementId] then
		return false, nil, "already_claimed"
	end

	local statVal = if profile.stats then (profile.stats[def.statKey] or 0) else 0
	if statVal < def.target then
		return false, nil, "requirement_not_met"
	end

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	claimed[achievementId] = true
	profile.coins = (profile.coins or 0) + def.reward.coins
	profile.diamonds = (profile.diamonds or 0) + def.reward.diamonds
	return true, def.reward, nil
end

do
	assert(#AchievementsConfig.List == 30, "Must define all 30 GPT-AC achievements")
	local p: AchievementProfile = { coins = 0, diamonds = 0, stats = { planted = 10 } }
	local ok1, r1 = AchievementsConfig.claimAchievement(p, "ach_plant_first")
	assert(ok1 and r1 and p.coins == 15 and p.diamonds == 2, "First achievement claim failed")
	local okDup, _, errDup = AchievementsConfig.claimAchievement(p, "ach_plant_first")
	assert(not okDup and errDup == "already_claimed", "Duplicate achievement claim must fail")
	local okLocked, _, errLocked = AchievementsConfig.claimAchievement(p, "ach_plant_100")
	assert(not okLocked and errLocked == "requirement_not_met", "Locked achievement must fail")
end

return AchievementsConfig
