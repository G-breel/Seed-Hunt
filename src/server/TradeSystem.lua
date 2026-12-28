--!strict
-- ServerScriptService.SeedHunt.TradeSystem
-- Draft sistem trade 2 pihak aman dengan ID unik, timeout 60s, max 6 item, & cooldown 3s (AG-D15).
-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)

local HttpService = game:GetService("HttpService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Data = require(script.Parent.Data)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)
local RemoteRegistry = require(ReplicatedStorage.Shared.RemoteRegistry)
local _ = { Data, AnalyticsLogger, RemoteRegistry }

export type TradeOffer = {
	itemKey: string,
	quantity: number,
}

export type TradeProfile = {
	harvest: { [string]: number },
}

export type TradeParty = {
	userId: number,
	offers: { TradeOffer },
	confirmed: boolean,
	profile: TradeProfile?,
}

export type TradeSession = {
	id: string,
	partyA: TradeParty,
	partyB: TradeParty,
	createdAt: number,
	expiresAt: number,
	state: "active" | "completed" | "cancelled" | "expired",
}

local TradeSystem = {}

TradeSystem.MAX_ITEMS_PER_SIDE = 6
TradeSystem.TIMEOUT_SECONDS = 60
TradeSystem.COOLDOWN_SECONDS = 3

local activeTrades: { [string]: TradeSession } = {}
local playerTradeMap: { [number]: string } = {}
local cooldownUntil: { [number]: number } = {}

local function getParty(trade: TradeSession, userId: number): TradeParty?
	if trade.partyA.userId == userId then
		return trade.partyA
	elseif trade.partyB.userId == userId then
		return trade.partyB
	end
	return nil
end

local function cleanupSession(trade: TradeSession)
	playerTradeMap[trade.partyA.userId] = nil
	playerTradeMap[trade.partyB.userId] = nil
	activeTrades[trade.id] = nil
end

local LiveConfig = require(script.Parent.LiveConfig)

local function isTradeEnabled(): boolean
	return LiveConfig.flag("TradeEnabled")
end

local function isExpired(trade: TradeSession, now: number): boolean
	if now > trade.expiresAt and trade.state == "active" then
		trade.state = "expired"
		cleanupSession(trade)
		return true
	end
	return trade.state ~= "active"
end

function TradeSystem.createTrade(
	userA: number,
	userB: number,
	profileA: TradeProfile?,
	profileB: TradeProfile?,
	now: number?
): (TradeSession?, string?)
	if not isTradeEnabled() then
		return nil, "trade_disabled"
	end
	if userA == userB then
		return nil, "cannot_trade_self"
	end
	local ts = now or os.time()
	if (cooldownUntil[userA] or 0) > ts or (cooldownUntil[userB] or 0) > ts then
		return nil, "trade_cooldown"
	end
	if playerTradeMap[userA] or playerTradeMap[userB] then
		return nil, "already_in_trade"
	end

	local tradeId = HttpService:GenerateGUID(false)
	local session: TradeSession = {
		id = tradeId,
		partyA = { userId = userA, offers = {}, confirmed = false, profile = profileA },
		partyB = { userId = userB, offers = {}, confirmed = false, profile = profileB },
		createdAt = ts,
		expiresAt = ts + TradeSystem.TIMEOUT_SECONDS,
		state = "active",
	}
	activeTrades[tradeId] = session
	playerTradeMap[userA] = tradeId
	playerTradeMap[userB] = tradeId
	return session, nil
end

function TradeSystem.addItem(tradeId: string, userId: number, itemKey: string, quantity: number?, now: number?): (boolean, string?)
	local trade = activeTrades[tradeId]
	local ts = now or os.time()
	if not trade or isExpired(trade, ts) then
		return false, "trade_not_active"
	end
	local party = getParty(trade, userId)
	if not party then
		return false, "not_participant"
	end
	local qty = math.floor(quantity or 1)
	if qty < 1 or qty ~= qty or itemKey == "" then
		return false, "invalid_item"
	end
	if #party.offers >= TradeSystem.MAX_ITEMS_PER_SIDE then
		return false, "max_items_reached"
	end
	if party.profile then
		local offeredAlready = 0
		for _, off in party.offers do
			if off.itemKey == itemKey then
				offeredAlready += off.quantity
			end
		end
		if (party.profile.harvest[itemKey] or 0) < (offeredAlready + qty) then
			return false, "insufficient_item"
		end
	end

	table.insert(party.offers, { itemKey = itemKey, quantity = qty })
	-- Wajib reset konfirmasi kedua pihak setiap isi trade berubah (anti-scam).
	trade.partyA.confirmed = false
	trade.partyB.confirmed = false
	return true, nil
end

function TradeSystem.confirm(tradeId: string, userId: number, now: number?): (boolean, string?)
	local trade = activeTrades[tradeId]
	local ts = now or os.time()
	if not trade or isExpired(trade, ts) then
		return false, "trade_not_active"
	end
	local party = getParty(trade, userId)
	if not party then
		return false, "not_participant"
	end
	party.confirmed = true
	return true, nil
end

local function validateStock(party: TradeParty): boolean
	if not party.profile then
		return true
	end
	local need: { [string]: number } = {}
	for _, offer in party.offers do
		need[offer.itemKey] = (need[offer.itemKey] or 0) + offer.quantity
	end
	for key, qty in need do
		if (party.profile.harvest[key] or 0) < qty then
			return false
		end
	end
	return true
end

local function canReceiveOffers(fromParty: TradeParty, toParty: TradeParty): boolean
	if not toParty.profile then
		return true
	end
	local incoming: { [string]: number } = {}
	for _, offer in fromParty.offers do
		incoming[offer.itemKey] = (incoming[offer.itemKey] or 0) + offer.quantity
	end
	local distinct = 0
	for _ in toParty.profile.harvest do
		distinct += 1
	end
	for key, addQty in incoming do
		local cur = toParty.profile.harvest[key] or 0
		if cur == 0 then
			distinct += 1
		end
		if cur + addQty > 500 or distinct > 500 then
			return false
		end
	end
	return true
end

local function transferOffers(fromParty: TradeParty, toParty: TradeParty): ()
	if not fromParty.profile or not toParty.profile then
		return
	end
	for _, offer in fromParty.offers do
		local cur = fromParty.profile.harvest[offer.itemKey] or 0
		fromParty.profile.harvest[offer.itemKey] = if cur > offer.quantity then (cur - offer.quantity) else nil :: any
		toParty.profile.harvest[offer.itemKey] = (toParty.profile.harvest[offer.itemKey] or 0) + offer.quantity
	end
end

function TradeSystem.execute(tradeId: string, now: number?): (boolean, string?)
	if not isTradeEnabled() then
		return false, "trade_disabled"
	end
	local trade = activeTrades[tradeId]
	local ts = now or os.time()
	if not trade or isExpired(trade, ts) then
		return false, "trade_not_active"
	end
	if not (trade.partyA.confirmed and trade.partyB.confirmed) then
		return false, "waiting_confirmation"
	end
	if not validateStock(trade.partyA) or not validateStock(trade.partyB) then
		trade.state = "cancelled"
		cleanupSession(trade)
		return false, "stock_validation_failed"
	end
	if not canReceiveOffers(trade.partyA, trade.partyB) or not canReceiveOffers(trade.partyB, trade.partyA) then
		trade.state = "cancelled"
		cleanupSession(trade)
		return false, "receiver_max_stacks"
	end

	-- Rojo wired: RemoteRegistry (ReplicatedStorage.Shared.RemoteRegistry)
	transferOffers(trade.partyA, trade.partyB)
	transferOffers(trade.partyB, trade.partyA)

	trade.state = "completed"
	cooldownUntil[trade.partyA.userId] = ts + TradeSystem.COOLDOWN_SECONDS
	cooldownUntil[trade.partyB.userId] = ts + TradeSystem.COOLDOWN_SECONDS
	cleanupSession(trade)
	return true, nil
end

function TradeSystem.cleanupPlayer(userId: number): ()
	local tradeId = playerTradeMap[userId]
	if tradeId then
		TradeSystem.cancel(tradeId)
	end
	cooldownUntil[userId] = nil
end

function TradeSystem.cancel(tradeId: string): ()
	local trade = activeTrades[tradeId]
	if not trade or trade.state ~= "active" then
		return
	end
	trade.state = "cancelled"
	playerTradeMap[trade.partyA.userId] = nil
	playerTradeMap[trade.partyB.userId] = nil
end

function TradeSystem.getTrade(tradeId: string): TradeSession?
	return activeTrades[tradeId]
end

function TradeSystem.getTradeForPlayer(userId: number): TradeSession?
	local id = playerTradeMap[userId]
	return if id then activeTrades[id] else nil
end

do
	local pA: TradeProfile = { harvest = { Wortel = 3 } }
	local pB: TradeProfile = { harvest = { Tomat = 2 } }
	local tr = TradeSystem.createTrade(101, 102, pA, pB, 1000)
	assert(tr ~= nil, "Trade creation failed")
	local t = tr :: TradeSession
	assert(TradeSystem.addItem(t.id, 101, "Wortel", 2, 1001), "Add item A failed")
	assert(TradeSystem.addItem(t.id, 102, "Tomat", 1, 1001), "Add item B failed")
	TradeSystem.confirm(t.id, 101, 1002)
	TradeSystem.confirm(t.id, 102, 1002)
	local okExec = TradeSystem.execute(t.id, 1003)
	assert(okExec and pA.harvest.Wortel == 1 and pA.harvest.Tomat == 1 and pB.harvest.Wortel == 2, "Trade swap failed")
	local blocked, errCd = TradeSystem.createTrade(101, 103, pA, pB, 1004)
	assert(blocked == nil and errCd == "trade_cooldown", "3s cooldown must block immediate trade")
end

return TradeSystem
