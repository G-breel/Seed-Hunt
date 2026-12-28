--!strict
-- imports/draft/CodeRedeemSystem.luau
-- Draft sistem kode redeem: 10 kode promo peluncuran GPT-KP (AG-D8).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local DataStoreService = game:GetService("DataStoreService")
local PROMO_STORE_NAME = "SeedHunt_PromoUses_v1"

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

export type CodeCategory = "Launch" | "Social" | "Event" | "Collab" | "Secret"

export type CodeReward = {
	coins: number?,
	diamonds: number?,
	items: { [string]: number }?,
	buffs: { [string]: number }?, -- buffId -> durasi detik
	badges: { string }?,
}

export type CodeEntry = {
	code: string,
	category: CodeCategory,
	reward: CodeReward,
	maxUses: number, -- 0 = tanpa batas global
	durationSeconds: number, -- 0 = permanen; >0 dihitung dari activatedAt
	activatedAt: number, -- isi epoch UTC saat rilis jika durationSeconds > 0
	enabled: boolean,
	tutorialLinked: boolean?,
}

export type CodeProfile = {
	coins: number?,
	diamonds: number?,
	items: { [string]: number }?,
	buffs: { [string]: number }?,
	badges: { [string]: boolean }?,
	redeemedCodes: { [string]: number }?,
}

export type RedeemResult = {
	success: boolean,
	reward: CodeReward?,
	error: string?,
}

local DAY = 86400

local CodeRedeemSystem = {}

CodeRedeemSystem.Codes = {
	SEEDHUNT1 = {
		code = "SEEDHUNT1",
		category = "Launch",
		reward = { coins = 75, diamonds = 6, items = { PotionGrowth = 1 } },
		maxUses = 0,
		durationSeconds = 0,
		activatedAt = 0,
		enabled = true,
		tutorialLinked = true,
	},
	FIRSTHARVEST = {
		code = "FIRSTHARVEST",
		category = "Launch",
		reward = { coins = 75, diamonds = 5, items = { TelurHias = 1 } },
		maxUses = 0,
		durationSeconds = 30 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	GROWTOGETHER = {
		code = "GROWTOGETHER",
		category = "Social",
		reward = { coins = 25, diamonds = 2, buffs = { BoostTumbuh1_25x = 300 } },
		maxUses = 0,
		durationSeconds = 30 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	SEEDCLUB = {
		code = "SEEDCLUB",
		category = "Social",
		reward = { coins = 25, diamonds = 2, items = { PotionLuck = 1 } },
		maxUses = 0,
		durationSeconds = 30 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	GARDENWAVE = {
		code = "GARDENWAVE",
		category = "Social",
		reward = { coins = 30, diamonds = 2 },
		maxUses = 0,
		durationSeconds = 30 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	PICKDAY = {
		code = "PICKDAY",
		category = "Event",
		reward = { coins = 15, diamonds = 1 },
		maxUses = 1000,
		durationSeconds = 7 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	CROPFEST = {
		code = "CROPFEST",
		category = "Event",
		reward = { coins = 15, diamonds = 1 },
		maxUses = 1000,
		durationSeconds = 7 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	BUDDYBLOOM = {
		code = "BUDDYBLOOM",
		category = "Collab",
		reward = { coins = 35, diamonds = 2, items = { PotionGrowth = 1 } },
		maxUses = 0,
		durationSeconds = 14 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	GROWCREW = {
		code = "GROWCREW",
		category = "Collab",
		reward = { coins = 35, diamonds = 2, items = { TelurHias = 1 } },
		maxUses = 0,
		durationSeconds = 14 * DAY,
		activatedAt = 0,
		enabled = true,
	},
	HIDDENSEED = {
		code = "HIDDENSEED",
		category = "Secret",
		reward = { coins = 60, diamonds = 5, badges = { "LencanaPenemuBibit" } },
		maxUses = 100,
		durationSeconds = 0,
		activatedAt = 0,
		enabled = true,
	},
} :: { [string]: CodeEntry }

-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
local globalUses: { [string]: number } = {}

local function normalizeCode(raw: string): string
	local trimmed = string.match(raw, "^%s*(.-)%s*$") or ""
	return string.upper(trimmed)
end

function CodeRedeemSystem.redeemCode(
	_player: Player?,
	rawCode: string,
	profile: CodeProfile?,
	now: number?
): RedeemResult
	if typeof(rawCode) ~= "string" then
		return { success = false, reward = nil, error = "invalid_code" }
	end
	local code = normalizeCode(rawCode)
	if code == "" or #code > 32 then
		return { success = false, reward = nil, error = "invalid_code" }
	end

	local entry = CodeRedeemSystem.Codes[code]
	if not entry or not entry.enabled then
		return { success = false, reward = nil, error = "code_not_found" }
	end

	local ts = now or os.time()
	if entry.durationSeconds > 0 and entry.activatedAt > 0 and ts > (entry.activatedAt + entry.durationSeconds) then
		return { success = false, reward = nil, error = "code_expired" }
	end

	local uses = globalUses[code] or 0
	if entry.maxUses > 0 then
		local okGet, remoteUses = pcall(function()
			return DataStoreService:GetDataStore(PROMO_STORE_NAME):GetAsync(code)
		end)
		if okGet and typeof(remoteUses) == "number" then
			uses = math.max(uses, remoteUses)
			globalUses[code] = uses
		end
		if uses >= entry.maxUses then
			return { success = false, reward = nil, error = "code_max_uses" }
		end
	end

	if not profile then
		return { success = false, reward = nil, error = "profile_not_ready" }
	end

	profile.redeemedCodes = profile.redeemedCodes or {}
	local redeemed = profile.redeemedCodes :: { [string]: number }
	if redeemed[code] then
		return { success = false, reward = nil, error = "already_redeemed" }
	end

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	redeemed[code] = ts
	local newUses = uses + 1
	globalUses[code] = newUses
	if entry.maxUses > 0 then
		pcall(function()
			DataStoreService:GetDataStore(PROMO_STORE_NAME):SetAsync(code, newUses)
		end)
	end

	local r = entry.reward
	if r.coins then
		profile.coins = (profile.coins or 0) + r.coins
	end
	if r.diamonds then
		profile.diamonds = (profile.diamonds or 0) + r.diamonds
	end
	if r.items then
		profile.items = profile.items or {}
		local items = profile.items :: { [string]: number }
		for itemId, qty in r.items do
			items[itemId] = (items[itemId] or 0) + qty
		end
	end
	if r.buffs then
		profile.buffs = profile.buffs or {}
		local buffs = profile.buffs :: { [string]: number }
		for buffId, dur in r.buffs do
			buffs[buffId] = math.max(buffs[buffId] or ts, ts) + dur
		end
	end
	if r.badges then
		profile.badges = profile.badges or {}
		local badges = profile.badges :: { [string]: boolean }
		for _, badgeId in r.badges do
			badges[badgeId] = true
		end
	end

	return { success = true, reward = r, error = nil }
end

do
	local totalCoins, totalDiamonds, count = 0, 0, 0
	for _, entry in CodeRedeemSystem.Codes do
		count += 1
		totalCoins += entry.reward.coins or 0
		totalDiamonds += entry.reward.diamonds or 0
	end
	assert(count == 10 and totalCoins == 390 and totalDiamonds == 28, "10 promo codes must sum to 390 coins and 28 diamonds")

	local p: CodeProfile = { coins = 0, diamonds = 0 }
	local r1 = CodeRedeemSystem.redeemCode(nil, "  seedhunt1 ", p, 1700000000)
	assert(r1.success and p.coins == 75 and p.diamonds == 6 and p.items and p.items.PotionGrowth == 1, "SEEDHUNT1 redeem failed")
	local rDup = CodeRedeemSystem.redeemCode(nil, "SEEDHUNT1", p, 1700000001)
	assert(not rDup.success and rDup.error == "already_redeemed", "Duplicate redeem must fail")

	CodeRedeemSystem.Codes.PICKDAY.activatedAt = 1700000000
	local rExp = CodeRedeemSystem.redeemCode(nil, "PICKDAY", p, 1700000000 + 8 * DAY)
	assert(not rExp.success and rExp.error == "code_expired", "Expired code must fail")
	CodeRedeemSystem.Codes.PICKDAY.activatedAt = 0

	local rMiss = CodeRedeemSystem.redeemCode(nil, "INVALID", p, 1700000000)
	assert(not rMiss.success and rMiss.error == "code_not_found", "Unknown code must fail")
end

return CodeRedeemSystem
