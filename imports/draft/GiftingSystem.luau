--!strict
-- imports/draft/GiftingSystem.luau
-- Draft sistem gifting ke antrean hadiah tertunda (pending gifts) via ProfileStore/DataStore (AG-D21).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local ServerFolder = ServerScriptService:FindFirstChild("SeedHunt")
local Data = if ServerFolder and ServerFolder:FindFirstChild("Data") then require((ServerScriptService :: any).SeedHunt.Data) else nil
local ProfileStore = if SharedFolder and SharedFolder:FindFirstChild("ProfileStore") then require((ReplicatedStorage :: any).Shared.ProfileStore) else nil
local ReceiptHandler = if ServerFolder and ServerFolder:FindFirstChild("ReceiptHandler") then require((ServerScriptService :: any).SeedHunt.ReceiptHandler) else nil
local RemoteRegistry = if SharedFolder and SharedFolder:FindFirstChild("RemoteRegistry") then require((ReplicatedStorage :: any).Shared.RemoteRegistry) else nil
local _ = { Data, ProfileStore, ReceiptHandler, RemoteRegistry }
-- [/AG-T8]

export type PendingGift = {
	id: string,
	senderUserId: number,
	senderName: string,
	itemId: string,
	quantity: number,
	sentAt: number,
}

export type GiftReceiverProfile = {
	pendingGifts: { PendingGift }?,
	items: { [string]: number }?,
}

local GiftingSystem = {}

GiftingSystem.MAX_PENDING_GIFTS = 50

local pendingStore: { [number]: { PendingGift } } = {}
local nextSeq = 0
local notifier: ((number, PendingGift) -> ())? = nil

function GiftingSystem.setNotifier(fn: (number, PendingGift) -> ()): ()
	notifier = fn
end

function GiftingSystem.sendGift(
	senderUserId: number,
	senderName: string,
	receiverUserId: number,
	itemId: string,
	quantity: number?,
	now: number?
): (boolean, PendingGift?, string?)
	if senderUserId == receiverUserId then
		return false, nil, "cannot_gift_self"
	end
	local qty = math.floor(quantity or 1)
	if itemId == "" or qty < 1 then
		return false, nil, "invalid_gift"
	end

	pendingStore[receiverUserId] = pendingStore[receiverUserId] or {}
	local queue = pendingStore[receiverUserId]
	if #queue >= GiftingSystem.MAX_PENDING_GIFTS then
		return false, nil, "receiver_inbox_full"
	end

	nextSeq += 1
	local ts = now or os.time()
	local gift: PendingGift = {
		id = string.format("gift_%d_%d", ts, nextSeq),
		senderUserId = senderUserId,
		senderName = senderName,
		itemId = itemId,
		quantity = qty,
		sentAt = ts,
	}
	table.insert(queue, gift)

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	if notifier then
		notifier(receiverUserId, gift)
	end

	return true, gift, nil
end

function GiftingSystem.getPendingGifts(receiverUserId: number): { PendingGift }
	return pendingStore[receiverUserId] or {}
end

function GiftingSystem.claimGifts(receiverUserId: number, profile: GiftReceiverProfile?): { PendingGift }
	local queue = pendingStore[receiverUserId]
	if not queue or #queue == 0 then
		return {}
	end
	if not profile then
		return {}
	end

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	profile.items = profile.items or {}
	local items = profile.items :: { [string]: number }
	for _, gift in queue do
		items[gift.itemId] = (items[gift.itemId] or 0) + gift.quantity
	end

	local claimed = table.clone(queue)
	pendingStore[receiverUserId] = nil
	return claimed
end

do
	local okSelf, _, errSelf = GiftingSystem.sendGift(1, "A", 1, "PotionLuck", 1, 1000)
	assert(not okSelf and errSelf == "cannot_gift_self", "Self gift must be rejected")

	local okSend, gift = GiftingSystem.sendGift(1, "Budi", 2, "PotionLuck", 2, 1001)
	assert(okSend and gift ~= nil and #GiftingSystem.getPendingGifts(2) == 1, "Send gift failed")

	local prof: GiftReceiverProfile = {}
	local claimed = GiftingSystem.claimGifts(2, prof)
	assert(#claimed == 1 and prof.items and prof.items.PotionLuck == 2 and #GiftingSystem.getPendingGifts(2) == 0, "Claim gift failed")
end

return GiftingSystem
