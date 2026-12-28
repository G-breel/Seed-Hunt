--!strict
-- Panel Sosial: kirim hadiah, ambil hadiah masuk, lapor & blokir pemain. Tanpa teks bebas yang tampil ke pemain lain.
-- Klien hanya memanggil remote dan menampilkan galat server; semua validasi ada di server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local Panel = require(script.Parent:WaitForChild("Panel")) :: any

local make, label, button = Panel.make, Panel.label, Panel.button
local ROW_BG = Color3.fromRGB(255, 232, 190)
local DETAIL_MAX = 200 -- sama dengan ReportBlock.MAX_REASON_LENGTH
local REASONS = { "spam", "scam", "harassment", "exploit", "other" }
local me = Players.LocalPlayer :: Player

local pickedUser: number? = nil
local pickedItem: string? = nil
local pickedFruit: string? = nil
local pickedReason: string? = nil
local detailText = ""
local activeTrade: any = nil
local busy = false

local function call(name: string, ...: any): (boolean, any)
	local rf = RemoteRegistry.getRemote(name)
	if busy or not (rf and rf:IsA("RemoteFunction")) then
		return false, "notready"
	end
	busy = true
	local called, ok, res = pcall(rf.InvokeServer, rf, ...)
	busy = false
	if not called then
		return false, "notready"
	end
	return ok == true, res
end

-- Server membatasi byte (#detail > 200 ditolak); potong di batas karakter UTF-8, bukan di tengahnya.
local function cutBytes(s: string): string
	if #s <= DETAIL_MAX then
		return s
	end
	local n = DETAIL_MAX
	while n > 0 and bit32.band(string.byte(s, n + 1), 0xC0) == 0x80 do
		n -= 1 -- byte n+1 lanjutan: karakter terpotong, mundur
	end
	return string.sub(s, 1, n)
end

local function toastErr(err: any)
	State.toast("err_" .. tostring(err))
end

-- Daftar pilihan satu-baris-satu-tombol; terpilih berwarna oranye.
local function pickList(parent: Instance, order: number, titleKey: string, emptyKey: string, entries: { { id: any, text: string } }, selected: any, onPick: (any) -> ())
	label({ LayoutOrder = order, Size = UDim2.new(1, -8, 0, 28), TextXAlignment = Enum.TextXAlignment.Left, Text = Strings.t(titleKey) }, parent)
	if #entries == 0 then
		label({ LayoutOrder = order + 1, Size = UDim2.new(1, -8, 0, 36), TextSize = 16, Text = Strings.t(emptyKey) }, parent)
		return
	end
	local box = make("Frame", { LayoutOrder = order + 1, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = ROW_BG }, parent)
	Panel.round(box, 14)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, box)
	make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, box)
	for i, e in entries do
		local b = button({
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 44),
			TextSize = 18,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundColor3 = if e.id == selected then Panel.ORANGE else Panel.GREY,
			Text = e.text,
		}, box)
		b.Activated:Connect(function()
			onPick(e.id)
			State.changed:Fire()
		end)
	end
end

local function playerEntries(): { { id: any, text: string } }
	local list = {}
	for _, p in Players:GetPlayers() do
		if p ~= me then
			table.insert(list, { id = p.UserId, text = p.DisplayName })
		end
	end
	return list
end

-- Pemain terpilih yang sudah keluar dilepas agar tidak dikirim lagi.
local function checkPicked()
	if pickedUser and not Players:GetPlayerByUserId(pickedUser) then
		pickedUser = nil
	end
end

local function claimGifts(silentEmpty: boolean)
	local ok, res = call("ClaimPendingGifts")
	if not ok then
		toastErr(res)
	elseif typeof(res) == "table" and #res > 0 then
		State.toast("social_claimed", #res)
	elseif not silentEmpty then
		State.toast("social_no_gifts")
	end
end

local function renderGift(content: ScrollingFrame, snap: any)
	checkPicked()
	pickList(content, 1, "social_players", "social_no_players", playerEntries(), pickedUser, function(id)
		pickedUser = id
	end)
	local items = {}
	for id, qty in (snap and snap.items) or {} do
		if qty > 0 then
			table.insert(items, { id = id, text = string.format("%s x%d", Strings.t("item_" .. id), qty) })
		end
	end
	table.sort(items, function(a, b)
		return a.id < b.id
	end)
	pickList(content, 3, "social_items", "social_no_items", items, pickedItem, function(id)
		pickedItem = id
	end)
	local send = button({ LayoutOrder = 5, Size = UDim2.new(1, -8, 0, 52), Text = Strings.t("social_send") }, content)
	send.Activated:Connect(function()
		if not (pickedUser and pickedItem) then
			State.toast("social_pick_both")
			return
		end
		local ok, err = call("SendGift", pickedUser, pickedItem, 1)
		if ok then
			State.toast("social_sent")
		else
			toastErr(err)
		end
	end)
	local claim = button({ LayoutOrder = 6, Size = UDim2.new(1, -8, 0, 52), BackgroundColor3 = Panel.GREEN, Text = Strings.t("social_claim") }, content)
	claim.Activated:Connect(function()
		claimGifts(false)
	end)
end

local function renderReport(content: ScrollingFrame, snap: any)
	checkPicked()
	pickList(content, 1, "social_players", "social_no_players", playerEntries(), pickedUser, function(id)
		pickedUser = id
	end)
	local reasons = {}
	for _, r in REASONS do
		table.insert(reasons, { id = r, text = Strings.t("social_reason_" .. r) })
	end
	pickList(content, 3, "social_reason", "social_reason", reasons, pickedReason, function(id)
		pickedReason = id
	end)
	local box = make("TextBox", {
		LayoutOrder = 5,
		Size = UDim2.new(1, -8, 0, 44),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.BuilderSansBold,
		TextSize = 18,
		TextColor3 = Panel.BROWN,
		PlaceholderText = Strings.t("social_detail"),
		ClearTextOnFocus = false,
		Text = detailText,
	}, content)
	Panel.round(box, 14)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if #box.Text > DETAIL_MAX then
			box.Text = cutBytes(box.Text)
		end
		detailText = box.Text
	end)
	local report = button({ LayoutOrder = 6, Size = UDim2.new(1, -8, 0, 52), BackgroundColor3 = Panel.RED, Text = Strings.t("social_report") }, content)
	report.Activated:Connect(function()
		if not pickedUser then
			State.toast("social_pick_player")
			return
		elseif not pickedReason then
			State.toast("social_pick_reason")
			return
		end
		local detail = cutBytes(detailText)
		local ok, err = call("ReportPlayer", pickedUser, pickedReason, if detail == "" then nil else detail)
		if ok then
			detailText = ""
			State.toast("social_reported")
			State.changed:Fire()
		else
			toastErr(err)
		end
	end)
	-- Tombol blokir/buka blokir mengikuti daftar blokir dari snapshot server.
	local blocked = pickedUser ~= nil and snap ~= nil and snap.blockedUsers ~= nil and snap.blockedUsers[tostring(pickedUser)] ~= nil
	local blockBtn = button({
		LayoutOrder = 7,
		Size = UDim2.new(1, -8, 0, 52),
		BackgroundColor3 = Panel.GREY,
		Text = Strings.t(if blocked then "social_unblock" else "social_block"),
	}, content)
	blockBtn.Activated:Connect(function()
		if not pickedUser then
			State.toast("social_pick_player")
			return
		end
		local ok, err = call("BlockPlayer", pickedUser, blocked)
		if ok then
			State.toast(if blocked then "social_unblocked" else "social_blocked")
		else
			toastErr(err)
		end
	end)
end

local function formatOffers(offers: { any }?): string
	if not offers or #offers == 0 then return "-" end
	local parts: { string } = {}
	for _, o in offers do
		local sid = Config.ParseKey(o.itemKey)
		table.insert(parts, string.format("%s x%d", Strings.t("seed_" .. sid), o.quantity or 1))
	end
	return table.concat(parts, ", ")
end

local function renderTrade(content: ScrollingFrame, snap: any)
	checkPicked()
	if activeTrade and activeTrade.state == "active" then
		local isA = activeTrade.partyA and activeTrade.partyA.userId == me.UserId
		local mine = if isA then activeTrade.partyA else activeTrade.partyB
		local theirs = if isA then activeTrade.partyB else activeTrade.partyA
		label({ LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 28), TextXAlignment = Enum.TextXAlignment.Left, Text = Strings.t("trade_yours") .. ": " .. formatOffers(mine and mine.offers) }, content)
		label({ LayoutOrder = 2, Size = UDim2.new(1, -8, 0, 28), TextXAlignment = Enum.TextXAlignment.Left, Text = Strings.t("trade_theirs") .. ": " .. formatOffers(theirs and theirs.offers) }, content)
		local fruits = {}
		for key, qty in (snap and snap.harvest) or {} do
			if qty > 0 then
				local sid = Config.ParseKey(key)
				table.insert(fruits, { id = key, text = string.format("%s x%d", Strings.t("seed_" .. sid), qty) })
			end
		end
		table.sort(fruits, function(a, b) return a.id < b.id end)
		pickList(content, 3, "comp_pick", "comp_no_harvest", fruits, pickedFruit, function(id) pickedFruit = id end)
		local addBtn = button({ LayoutOrder = 5, Size = UDim2.new(1, -8, 0, 44), Text = Strings.t("trade_add") }, content)
		addBtn.Activated:Connect(function()
			if not pickedFruit then State.toast("comp_pick_first") return end
			local ok, err = call("AddTradeItem", activeTrade.tradeId, pickedFruit, 1)
			if not ok then toastErr(err) end
		end)
		local accBtn = button({
			LayoutOrder = 6,
			Size = UDim2.new(1, -8, 0, 48),
			BackgroundColor3 = if mine and mine.confirmed then Panel.GREY else Panel.GREEN,
			Text = Strings.t(if mine and mine.confirmed then "trade_waiting" else "trade_accept"),
		}, content)
		accBtn.Activated:Connect(function()
			local ok, res = call("ConfirmTrade", activeTrade.tradeId)
			if not ok then toastErr(res) end
		end)
		local cancelBtn = button({ LayoutOrder = 7, Size = UDim2.new(1, -8, 0, 44), BackgroundColor3 = Panel.RED, Text = Strings.t("trade_cancel") }, content)
		cancelBtn.Activated:Connect(function()
			local ev = RemoteRegistry.getRemote("CancelTrade")
			if ev and ev:IsA("RemoteEvent") then ev:FireServer(activeTrade.tradeId) end
			activeTrade = nil
			State.changed:Fire()
		end)
		return
	end

	pickList(content, 1, "social_players", "social_no_players", playerEntries(), pickedUser, function(id) pickedUser = id end)
	local fruits = {}
	for key, qty in (snap and snap.harvest) or {} do
		if qty > 0 then
			local sid = Config.ParseKey(key)
			table.insert(fruits, { id = key, text = string.format("%s x%d", Strings.t("seed_" .. sid), qty) })
		end
	end
	table.sort(fruits, function(a, b) return a.id < b.id end)
	pickList(content, 3, "comp_pick", "comp_no_harvest", fruits, pickedFruit, function(id) pickedFruit = id end)
	local propBtn = button({ LayoutOrder = 5, Size = UDim2.new(1, -8, 0, 52), Text = Strings.t("trade_propose") }, content)
	propBtn.Activated:Connect(function()
		if not pickedUser then State.toast("social_pick_player") return end
		local ok, res = call("ProposeTrade", pickedUser, pickedFruit, 1)
		if not ok then toastErr(res) end
	end)
end

local panel = Panel.create("social_title", {
	{ id = "gift", key = "social_tab_gift", render = renderGift },
	{ id = "trade", key = "social_tab_trade", render = renderTrade },
	{ id = "report", key = "social_tab_report", render = renderReport },
})
Panel.addMenuButton("social_title", panel.toggle)

task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild(RemoteRegistry.FOLDER_NAME)
	local tradeEv = folder:WaitForChild("TradeUpdate")
	if tradeEv and tradeEv:IsA("RemoteEvent") then
		tradeEv.OnClientEvent:Connect(function(payload: any)
			if typeof(payload) ~= "table" then return end
			if payload.state == "completed" then
				activeTrade = nil
				State.toast("trade_done")
			elseif payload.state == "cancelled" or payload.state == "expired" then
				activeTrade = nil
				State.toast("trade_cancelled")
			else
				activeTrade = payload
			end
			State.changed:Fire()
		end)
	end
end)

-- Daftar pemain berubah -> segarkan panel yang sedang terbuka.
Players.PlayerAdded:Connect(function()
	State.changed:Fire()
end)
Players.PlayerRemoving:Connect(function()
	task.defer(State.changed.Fire, State.changed)
end)

-- Hadiah masuk: toast lalu ambil otomatis (server yang menambah barang).
task.spawn(function()
	local folder = ReplicatedStorage:WaitForChild(RemoteRegistry.FOLDER_NAME)
	local giftEvent = folder:WaitForChild("GiftNotification")
	if not giftEvent:IsA("RemoteEvent") then
		return
	end
	giftEvent.OnClientEvent:Connect(function(g: any)
		if typeof(g) ~= "table" or typeof(g.itemId) ~= "string" then
			return
		end
		State.toast("social_gift_in", tostring(g.senderName), Strings.t("item_" .. g.itemId), tonumber(g.quantity) or 1)
		-- Otomatis: tanpa toast galat; bila sibuk, coba sekali lagi setelah busy bebas.
		for _ = 1, 2 do
			local ok, res = call("ClaimPendingGifts")
			if ok then
				if typeof(res) == "table" and #res > 0 then
					State.toast("social_claimed", #res)
				end
				break
			elseif res ~= "notready" then
				break
			end
			task.wait(1)
		end
	end)
end)
