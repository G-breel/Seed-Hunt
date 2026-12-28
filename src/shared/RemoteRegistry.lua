--!strict
-- ReplicatedStorage.Shared.RemoteRegistry
-- Registry terpusat seluruh RemoteEvent & RemoteFunction untuk modul draft Seed Hunt (AG-T3).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

export type RemoteKind = "RemoteEvent" | "RemoteFunction"

export type RemoteSpec = {
	name: string,
	kind: RemoteKind,
	from: string,
}

local RemoteRegistry = {}

RemoteRegistry.FOLDER_NAME = "SeedHuntRemotes"

RemoteRegistry.Registry = {
	{ name = "GetSeedShopStock", kind = "RemoteFunction", from = "SeedShop" },
	{ name = "BuySeed", kind = "RemoteFunction", from = "SeedShop" },
	{ name = "GetToolCatalog", kind = "RemoteFunction", from = "ToolShop" },
	{ name = "BuyTool", kind = "RemoteFunction", from = "ToolShop" },
	{ name = "UseTool", kind = "RemoteFunction", from = "Garden" },
	{ name = "ClaimSafetyNetSeed", kind = "RemoteFunction", from = "SafetyNet" },
	{ name = "CanBuyRandomItem", kind = "RemoteFunction", from = "PolicyCheck" },
	{ name = "SkipRestockDiamonds", kind = "RemoteFunction", from = "DiamondEconomy" },
	{ name = "ClaimLoginStreak", kind = "RemoteFunction", from = "LoginStreak" },
	{ name = "ClaimDailyQuest", kind = "RemoteFunction", from = "DailyQuests" },
	{ name = "RedeemPromoCode", kind = "RemoteFunction", from = "CodeRedeemSystem" },
	{ name = "ClaimAchievement", kind = "RemoteFunction", from = "AchievementsConfig" },
	{ name = "WeatherChanged", kind = "RemoteEvent", from = "WeatherSystem" },
	{ name = "WeatherAnnounce", kind = "RemoteEvent", from = "WeatherSystem" },
	{ name = "ProposeTrade", kind = "RemoteFunction", from = "TradeSystem" },
	{ name = "AddTradeItem", kind = "RemoteFunction", from = "TradeSystem" },
	{ name = "TradeUpdate", kind = "RemoteEvent", from = "TradeSystem" },
	{ name = "ConfirmTrade", kind = "RemoteFunction", from = "TradeSystem" },
	{ name = "CancelTrade", kind = "RemoteEvent", from = "TradeSystem" },
	{ name = "GetLeaderboardTop", kind = "RemoteFunction", from = "LeaderboardStore" },
	{ name = "CompetitionStatus", kind = "RemoteEvent", from = "WeeklyJudging" },
	{ name = "SendGift", kind = "RemoteFunction", from = "GiftingSystem" },
	{ name = "ClaimPendingGifts", kind = "RemoteFunction", from = "GiftingSystem" },
	{ name = "GiftNotification", kind = "RemoteEvent", from = "GiftingSystem" },
	{ name = "ReportPlayer", kind = "RemoteFunction", from = "ReportBlock" },
	{ name = "BlockPlayer", kind = "RemoteFunction", from = "ReportBlock" },
	{ name = "JoinForestQueue", kind = "RemoteFunction", from = "ForestMatchmaking" },
	{ name = "HarvestWildSeed", kind = "RemoteFunction", from = "WildSeeds" },
	{ name = "CombatAttack", kind = "RemoteFunction", from = "CombatSystem" },
	{ name = "PvPEvent", kind = "RemoteEvent", from = "PvPSystem" },
	{ name = "ValidateMoveSync", kind = "RemoteEvent", from = "ServerValidation" },
	{ name = "EventStateChanged", kind = "RemoteEvent", from = "EventSystem" },
	{ name = "GetEventState", kind = "RemoteFunction", from = "EventSystem" },
} :: { RemoteSpec }

local specsByName: { [string]: RemoteSpec } = {}
for _, spec in RemoteRegistry.Registry do
	specsByName[spec.name] = spec
end

local memoryFolder: Folder? = nil

local function ensureFolder(): Folder
	local existing = ReplicatedStorage:FindFirstChild(RemoteRegistry.FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		return existing
	end
	if memoryFolder then
		return memoryFolder
	end
	local folder = Instance.new("Folder")
	folder.Name = RemoteRegistry.FOLDER_NAME
	folder.Parent = ReplicatedStorage
	memoryFolder = folder
	return folder
end

function RemoteRegistry.setupRemotes(): Folder
	local folder = ensureFolder()
	for _, spec in RemoteRegistry.Registry do
		if not folder:FindFirstChild(spec.name) then
			local inst = Instance.new(spec.kind)
			inst.Name = spec.name
			inst.Parent = folder
		end
	end
	return folder
end

function RemoteRegistry.getRemote(name: string): Instance?
	assert(specsByName[name] ~= nil, "Unregistered remote name: " .. name)
	local folder = ReplicatedStorage:FindFirstChild(RemoteRegistry.FOLDER_NAME)
	if not folder then
		return nil
	end
	return folder:FindFirstChild(name)
end

do
	assert(#RemoteRegistry.Registry >= 25, "RemoteRegistry must cover all module endpoints")
	assert(specsByName.BuySeed ~= nil and specsByName.ConfirmTrade ~= nil and specsByName.CombatAttack ~= nil, "Core remote missing")
end

return RemoteRegistry
