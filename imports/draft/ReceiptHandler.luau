--!strict
-- imports/draft/ReceiptHandler.luau
-- Draft MarketplaceService.ProcessReceipt idempotent via ProfileStore (AG-D12).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local ProfileStore = if SharedFolder and SharedFolder:FindFirstChild("ProfileStore") then require((ReplicatedStorage :: any).Shared.ProfileStore) else nil
local AnalyticsLogger = if ServerFolder and ServerFolder:FindFirstChild("AnalyticsLogger") then require((ServerScriptService :: any).SeedHunt.AnalyticsLogger) else nil
local _ = { Data, ProfileStore, AnalyticsLogger }
-- [/AG-T8]

export type ReceiptInfo = {
	PlayerId: number,
	PlaceIdWherePurchased: number,
	PurchaseId: string,
	ProductId: number,
	CurrencyType: Enum.CurrencyType?,
	CurrencySpent: number,
}

export type ProductGrant = {
	kind: "diamonds" | "potion_pack" | "gamepass_alt",
	amount: number,
	itemIds: { string }?,
}

export type ReceiptProfile = {
	diamonds: number?,
	items: { [string]: number }?,
	passes: { [string]: boolean }?,
	processedReceipts: { [string]: number }?, -- PurchaseId -> timestamp
}

local ReceiptHandler = {}

-- TODO: ganti dengan real DevProduct IDs sebelum publish
-- Ganti angka key dengan Developer Product ID Roblox yang sebenarnya sebelum publish.
ReceiptHandler.Products = {
	[100001] = { kind = "diamonds", amount = 100 },
	[100002] = { kind = "diamonds", amount = 500 },
	[100003] = { kind = "potion_pack", amount = 3, itemIds = { "PotionLuck", "PotionGrowth" } },
	[100004] = { kind = "gamepass_alt", amount = 1, itemIds = { "PetakEkstra" } },
} :: { [number]: ProductGrant }

local MAX_RECEIPT_HISTORY = 200
local profileResolver: ((number) -> ReceiptProfile?)? = nil

function ReceiptHandler.setProfileResolver(fn: (number) -> ReceiptProfile?): ()
	profileResolver = fn
end

local function trimHistory(processed: { [string]: number }): ()
	local keys: { string } = {}
	for k in processed do
		table.insert(keys, k)
	end
	if #keys <= MAX_RECEIPT_HISTORY then
		return
	end
	table.sort(keys, function(a, b)
		return processed[a] < processed[b]
	end)
	for i = 1, #keys - MAX_RECEIPT_HISTORY do
		processed[keys[i]] = nil
	end
end

function ReceiptHandler.handleReceipt(receiptInfo: ReceiptInfo): Enum.ProductPurchaseDecision
	local grant = ReceiptHandler.Products[receiptInfo.ProductId]
	if not grant then
		warn("[ReceiptHandler] Unknown ProductId:", receiptInfo.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt
	local profile: ReceiptProfile? = nil
	if profileResolver then
		for i = 1, 3 do
			profile = profileResolver(receiptInfo.PlayerId)
			if profile then
				break
			end
			if i < 3 then
				task.wait(1)
			end
		end
	end
	if not profile then
		local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
		if not player then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	profile.processedReceipts = profile.processedReceipts or {}
	local processed = profile.processedReceipts :: { [string]: number }
	if processed[receiptInfo.PurchaseId] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt
	if grant.kind == "diamonds" then
		profile.diamonds = (profile.diamonds or 0) + grant.amount
	elseif grant.kind == "potion_pack" and grant.itemIds then
		profile.items = profile.items or {}
		local items = profile.items :: { [string]: number }
		for _, id in grant.itemIds do
			items[id] = (items[id] or 0) + 1
		end
	elseif grant.kind == "gamepass_alt" and grant.itemIds then
		profile.passes = profile.passes or {}
		local passes = profile.passes :: { [string]: boolean }
		for _, passName in grant.itemIds do
			passes[passName] = true
		end
	end

	processed[receiptInfo.PurchaseId] = os.time()
	trimHistory(processed)

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function ReceiptHandler.bind(): ()
	MarketplaceService.ProcessReceipt = function(receiptInfo)
		return ReceiptHandler.handleReceipt(receiptInfo :: any)
	end
end

do
	local mockProfile: ReceiptProfile = { diamonds = 0 }
	ReceiptHandler.setProfileResolver(function(userId)
		return if userId == 123 then mockProfile else nil
	end)

	local receipt: ReceiptInfo = {
		PlayerId = 123,
		PlaceIdWherePurchased = 1,
		PurchaseId = "rcpt_abc",
		ProductId = 100001,
		CurrencySpent = 50,
	}
	local d1 = ReceiptHandler.handleReceipt(receipt)
	local d2 = ReceiptHandler.handleReceipt(receipt)
	assert(d1 == Enum.ProductPurchaseDecision.PurchaseGranted and d2 == Enum.ProductPurchaseDecision.PurchaseGranted, "Receipt must return PurchaseGranted")
	assert(mockProfile.diamonds == 100, "Idempotent receipt must grant diamonds exactly once")
end

return ReceiptHandler
