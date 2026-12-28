--!strict
-- imports/draft/CompetitionScoring.luau
-- Draft rumus skor kompetisi mingguan + 5 bracket berbasis total koin + hadiah GPT-BT (AG-D5).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt
-- Catatan: bracket ditentukan oleh totalCoinsEarned, ranking di dalam bracket memakai skor log10 panen.

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local LeaderboardStore = if ServerFolder and ServerFolder:FindFirstChild("LeaderboardStore") then require((ServerScriptService :: any).SeedHunt.LeaderboardStore) else nil
local _ = { LeaderboardStore }
-- [/AG-T8]

export type BracketId = "Perunggu" | "Perak" | "Emas" | "Berlian" | "Master"

export type HarvestScoreInput = {
	sellPrice: number,
	rarityMultiplier: number?,
	mutationMultiplier: number?,
}

export type RewardBundle = {
	coins: number,
	diamonds: number,
	badgeId: string?,
}

export type BracketDef = {
	id: BracketId,
	minCoins: number,
	maxCoins: number,
	participation: RewardBundle,
	topBonuses: { [number]: RewardBundle },
}

local CompetitionScoring = {}

CompetitionScoring.Brackets = {
	{
		id = "Perunggu" :: BracketId,
		minCoins = 0,
		maxCoins = 999,
		participation = { coins = 15, diamonds = 5, badgeId = nil },
		topBonuses = {
			[1] = { coins = 120, diamonds = 10, badgeId = "lencana_perunggu_1" },
			[2] = { coins = 80, diamonds = 7, badgeId = "lencana_perunggu_2" },
			[3] = { coins = 50, diamonds = 5, badgeId = "lencana_perunggu_3" },
		},
	},
	{
		id = "Perak" :: BracketId,
		minCoins = 1000,
		maxCoins = 4999,
		participation = { coins = 20, diamonds = 5, badgeId = nil },
		topBonuses = {
			[1] = { coins = 210, diamonds = 13, badgeId = "lencana_perak_1" },
			[2] = { coins = 140, diamonds = 9, badgeId = "lencana_perak_2" },
			[3] = { coins = 95, diamonds = 6, badgeId = "lencana_perak_3" },
		},
	},
	{
		id = "Emas" :: BracketId,
		minCoins = 5000,
		maxCoins = 14999,
		participation = { coins = 25, diamonds = 5, badgeId = nil },
		topBonuses = {
			[1] = { coins = 350, diamonds = 17, badgeId = "lencana_emas_1" },
			[2] = { coins = 240, diamonds = 12, badgeId = "lencana_emas_2" },
			[3] = { coins = 160, diamonds = 8, badgeId = "lencana_emas_3" },
		},
	},
	{
		id = "Berlian" :: BracketId,
		minCoins = 15000,
		maxCoins = 49999,
		participation = { coins = 35, diamonds = 5, badgeId = nil },
		topBonuses = {
			[1] = { coins = 550, diamonds = 22, badgeId = "lencana_berlian_1" },
			[2] = { coins = 380, diamonds = 15, badgeId = "lencana_berlian_2" },
			[3] = { coins = 260, diamonds = 10, badgeId = "lencana_berlian_3" },
		},
	},
	{
		id = "Master" :: BracketId,
		minCoins = 50000,
		maxCoins = math.huge,
		participation = { coins = 50, diamonds = 5, badgeId = nil },
		topBonuses = {
			[1] = { coins = 850, diamonds = 28, badgeId = "lencana_master_1" },
			[2] = { coins = 600, diamonds = 20, badgeId = "lencana_master_2" },
			[3] = { coins = 420, diamonds = 13, badgeId = "lencana_master_3" },
		},
	},
} :: { BracketDef }

local byId: { [BracketId]: BracketDef } = {}
for _, def in CompetitionScoring.Brackets do
	byId[def.id] = def
end

function CompetitionScoring.calculateScore(harvest: HarvestScoreInput): number
	local sellPrice = math.max(0, harvest.sellPrice or 0)
	local rarityMult = math.max(0, harvest.rarityMultiplier or 1.0)
	local mutMult = math.max(0, harvest.mutationMultiplier or 1.0)
	local rawValue = sellPrice * rarityMult * mutMult
	if rawValue <= 1 then
		return 0
	end
	return math.floor(math.log10(rawValue) * 1000)
end

-- Ambang bracket memakai total perolehan koin seumur hidup pemain (bukan skor log10).
function CompetitionScoring.getBracket(totalCoinsEarned: number): BracketId
	local coins = math.max(0, totalCoinsEarned)
	for _, b in CompetitionScoring.Brackets do
		if coins >= b.minCoins and coins <= b.maxCoins then
			return b.id
		end
	end
	return "Perunggu"
end

-- Total hadiah = partisipasi + bonus peringkat #1/#2/#3 (1 paket terbaik per pemain per minggu).
function CompetitionScoring.getRewards(bracket: BracketId, rank: number?): RewardBundle
	local def = byId[bracket] or CompetitionScoring.Brackets[1]
	local bonus = if rank then def.topBonuses[rank] else nil
	if bonus then
		return {
			coins = def.participation.coins + bonus.coins,
			diamonds = def.participation.diamonds + bonus.diamonds,
			badgeId = bonus.badgeId,
		}
	end
	return {
		coins = def.participation.coins,
		diamonds = def.participation.diamonds,
		badgeId = nil,
	}
end

do
	assert(CompetitionScoring.calculateScore({ sellPrice = 100, rarityMultiplier = 1, mutationMultiplier = 1 }) == 2000, "Score log10*1000 wrong")
	assert(CompetitionScoring.getBracket(999) == "Perunggu", "Bracket Perunggu wrong")
	assert(CompetitionScoring.getBracket(1000) == "Perak", "Bracket Perak wrong")
	assert(CompetitionScoring.getBracket(5000) == "Emas", "Bracket Emas wrong")
	assert(CompetitionScoring.getBracket(15000) == "Berlian", "Bracket Berlian wrong")
	assert(CompetitionScoring.getBracket(50000) == "Master", "Bracket Master wrong")
	local gold1 = CompetitionScoring.getRewards("Emas", 1)
	assert(gold1.coins == 375 and gold1.diamonds == 22 and gold1.badgeId == "lencana_emas_1", "Gold #1 reward sum wrong")
	local silverPart = CompetitionScoring.getRewards("Perak", 99)
	assert(silverPart.coins == 20 and silverPart.diamonds == 5 and silverPart.badgeId == nil, "Participation fallback wrong")
end

return CompetitionScoring
