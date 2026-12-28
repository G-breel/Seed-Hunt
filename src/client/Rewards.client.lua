--!strict
-- Panel Hadiah: Login Streak, Misi Harian, Pencapaian, Kode Promo. Hanya memanggil remote dan menampilkan balasan server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Strings = require(Shared:WaitForChild("Strings")) :: any
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any
local AchievementsConfig = require(Shared:WaitForChild("AchievementsConfig")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local Panel = require(script.Parent:WaitForChild("Panel")) :: any

local make, label, button = Panel.make, Panel.label, Panel.button
local ROW_BG = Color3.fromRGB(255, 232, 190)
local CODE_MAX = 32

-- Pesan galat server -> key Strings. Kode promo punya key sendiri; sisanya err_<kode>.
local function errKey(err: any): string
	return "err_" .. tostring(err)
end

local busy = false
-- Satu klaim pada satu waktu; sukses -> toast, state baru datang lewat push server.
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

local function claim(name: string, ...: any)
	local ok, err = call(name, ...)
	State.toast(if ok then "rewards_claimed" else errKey(err))
end

local function row(parent: Instance, order: number, height: number): Frame
	local r = make("Frame", { LayoutOrder = order, Size = UDim2.new(1, -8, 0, height), BackgroundColor3 = ROW_BG }, parent)
	Panel.round(r, 14)
	return r
end

local function rewardText(coins: number?, diamonds: number?): string
	local parts = {}
	if (coins or 0) > 0 then
		table.insert(parts, Strings.t("rewards_coins", { count = coins }))
	end
	if (diamonds or 0) > 0 then
		table.insert(parts, Strings.t("daily_reward_diamonds", { count = diamonds }))
	end
	return table.concat(parts, "  ")
end

-- Tombol klaim di kanan baris; aktif hanya bila bisa diklaim.
local function claimButton(r: Frame, enabled: boolean, doneKey: string, onClick: () -> ())
	local b = button({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(104, 44),
		TextSize = 16,
		TextWrapped = true,
		BackgroundColor3 = if enabled then Panel.GREEN else Panel.GREY,
		Text = Strings.t(if enabled then "daily_claim" else doneKey),
		Active = enabled,
		AutoButtonColor = enabled,
	}, r)
	if enabled then
		b.Activated:Connect(onClick)
	end
end

local function renderStreak(content: ScrollingFrame, snap: any)
	local rw = snap and snap.rewards
	if not rw then
		return
	end
	local grid = make("Frame", { LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, content)
	make("UIGridLayout", { CellSize = UDim2.new(0.25, -6, 0, 92), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	for i, d in rw.days do
		local done = i < rw.day or (i == rw.day and not rw.canClaim)
		local now = i == rw.day and rw.canClaim
		local cell = make("Frame", {
			LayoutOrder = i,
			BackgroundColor3 = if now then Panel.ORANGE elseif done then Panel.GREY else ROW_BG,
		}, grid)
		Panel.round(cell, 14)
		label({ Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 4), TextSize = 18, Text = Strings.t("daily_day_" .. i) }, cell)
		label({
			Size = UDim2.new(1, -8, 0, 40),
			Position = UDim2.fromOffset(4, 30),
			TextSize = 14,
			TextWrapped = true,
			Text = rewardText(d.coins, d.diamonds),
		}, cell)
		if done then
			label({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, -22), TextSize = 14, Text = Strings.t("daily_claimed") }, cell)
		end
	end
	local b = button({
		LayoutOrder = 2,
		Size = UDim2.new(1, -8, 0, 52),
		BackgroundColor3 = if rw.canClaim then Panel.GREEN else Panel.GREY,
		Text = Strings.t(if rw.canClaim then "daily_claim" else "daily_claimed"),
		Active = rw.canClaim,
		AutoButtonColor = rw.canClaim,
	}, content)
	if rw.canClaim then
		b.Activated:Connect(function()
			claim("ClaimLoginStreak")
		end)
	end
end

local function renderQuests(content: ScrollingFrame, snap: any)
	for i, q in (snap and snap.rewards and snap.rewards.quests) or {} do
		local r = row(content, i, 84)
		label({
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.new(1, -132, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = Strings.t("quest_" .. q.id .. "_desc"),
		}, r)
		local track = make("Frame", { Position = UDim2.fromOffset(12, 36), Size = UDim2.new(1, -132, 0, 12), BackgroundColor3 = Panel.GREY }, r)
		Panel.round(track, 6)
		local fill = make("Frame", { Size = UDim2.fromScale(math.clamp(q.current / math.max(1, q.target), 0, 1), 1), BackgroundColor3 = Panel.GREEN }, track)
		Panel.round(fill, 6)
		label({
			Position = UDim2.fromOffset(12, 52),
			Size = UDim2.new(1, -132, 0, 24),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = string.format("%d/%d   %s", q.current, q.target, rewardText(q.coins, q.gems)),
		}, r)
		claimButton(r, q.current >= q.target and not q.claimed, if q.claimed then "daily_claimed" else "rewards_locked", function()
			claim("ClaimDailyQuest", q.id)
		end)
	end
end

local function achValue(snap: any, statKey: string): number
	local v = snap.achValues and snap.achValues[statKey]
	return if typeof(v) == "number" then v else 0
end

local function renderAchievements(content: ScrollingFrame, snap: any)
	if not snap then
		return
	end
	local claimed = snap.achievementsClaimed or {}
	local list = {}
	for _, def in AchievementsConfig.List do
		local v = achValue(snap, def.statKey)
		-- 1 = bisa klaim, 2 = belum, 3 = sudah diklaim
		local rank = if claimed[def.id] then 3 elseif v >= def.target then 1 else 2
		table.insert(list, { def = def, v = v, rank = rank })
	end
	table.sort(list, function(a, b)
		return a.rank < b.rank
	end)
	for i, e in list do
		local def = e.def
		local r = row(content, i, 84)
		label({
			Position = UDim2.fromOffset(12, 6),
			Size = UDim2.new(1, -132, 0, 24),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = Strings.t(def.id .. "_name"),
		}, r)
		label({
			Position = UDim2.fromOffset(12, 30),
			Size = UDim2.new(1, -132, 0, 20),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = Strings.t(def.id .. "_desc"),
		}, r)
		label({
			Position = UDim2.fromOffset(12, 52),
			Size = UDim2.new(1, -132, 0, 24),
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = string.format("%d/%d   %s", math.min(e.v, def.target), def.target, rewardText(def.reward.coins, def.reward.diamonds)),
		}, r)
		claimButton(r, e.rank == 1, if e.rank == 3 then "daily_claimed" else "rewards_locked", function()
			claim("ClaimAchievement", def.id)
		end)
	end
end

local codeText = "" -- bertahan antar render ulang saat state berubah
local CODE_ERR = {
	invalid_code = "err_invalid_code",
	code_not_found = "err_code_not_found",
	code_expired = "err_code_expired",
	already_redeemed = "err_already_redeemed",
	code_max_uses = "err_code_max_uses",
}

local function renderCode(content: ScrollingFrame)
	local box = make("TextBox", {
		LayoutOrder = 1,
		Size = UDim2.new(1, -8, 0, 52),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.BuilderSansBold,
		TextSize = 22,
		TextColor3 = Panel.BROWN,
		PlaceholderText = Strings.t("code_placeholder"),
		PlaceholderColor3 = Panel.GREY,
		ClearTextOnFocus = false,
		Text = codeText,
	}, content)
	Panel.round(box, 14)
	Panel.stroke(box, Panel.ORANGE, 2)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		if #box.Text > CODE_MAX then
			box.Text = string.sub(box.Text, 1, CODE_MAX)
		end
		codeText = box.Text
	end)
	local b = button({ LayoutOrder = 2, Size = UDim2.new(1, -8, 0, 52), Text = Strings.t("code_redeem") }, content)
	b.Activated:Connect(function()
		local code = string.sub(string.match(box.Text, "^%s*(.-)%s*$") :: string, 1, CODE_MAX)
		if code == "" then
			State.toast("err_invalid_code")
			return
		end
		local ok, res = call("RedeemPromoCode", code)
		if ok then
			codeText = ""
			box.Text = ""
			State.toast("code_ok")
			return
		end
		local err = if typeof(res) == "table" then res.error else res
		State.toast(CODE_ERR[err] or errKey(err))
	end)
end

local panel = Panel.create("rewards_title", {
	{ id = "streak", key = "rewards_tab_streak", render = renderStreak },
	{ id = "quest", key = "rewards_tab_quest", render = renderQuests },
	{ id = "ach", key = "rewards_tab_ach", render = renderAchievements },
	{ id = "code", key = "rewards_tab_code", render = renderCode },
})
Panel.addMenuButton("rewards_title", panel.toggle)
