--!strict
-- Banner event di HUD (EventStateChanged + GetEventState) dan panel Lomba: kirim panen ke petak spesial + papan peringkat.
-- Klien hanya memanggil remote dan menampilkan jawaban/galat server; skor di sini hanya perkiraan tampilan.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local CompetitionScoring = require(Shared:WaitForChild("CompetitionScoring")) :: any
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local Panel = require(script.Parent:WaitForChild("Panel")) :: any

local make, label, button = Panel.make, Panel.label, Panel.button
local ROW_BG = Color3.fromRGB(255, 232, 190)
local WEEK = 604800
local LOCK_BEFORE, FINALIZE_AFTER = 300, 600 -- sama dengan WeeklyJudging (hanya untuk hitung mundur)
local CATEGORIES = { "Coin" } -- Panen & WaktuMain belum pernah ditulis server; tambahkan lagi bila sudah
local LB_TTL = 30

local function remote(name: string): Instance
	return ReplicatedStorage:WaitForChild(RemoteRegistry.FOLDER_NAME):WaitForChild(name)
end

-- Banner event --------------------------------------------------------------------------------
local bannerGui = make("ScreenGui", {
	Name = "SeedEvent",
	ResetOnSpawn = false,
	DisplayOrder = 12,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, Players.LocalPlayer:WaitForChild("PlayerGui"))
local banner = make("Frame", {
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromOffset(10, 134), -- di bawah panel kiri atas agar tidak menabrak bar tengah HUD
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Panel.ORANGE,
	Visible = false,
}, bannerGui)
Panel.round(banner, 15)
Panel.stroke(banner, Panel.CREAM, 2)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, banner)
local bannerText = label({
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	TextSize = 15,
	TextColor3 = Color3.new(1, 1, 1),
}, banner)

local function showEvent(st: any)
	if typeof(st) ~= "table" or typeof(st.eventName) ~= "string" or st.eventName == "" then
		banner.Visible = false
		return
	end
	local name = Strings.t("evn_" .. st.eventName)
	local pct = tonumber(st.discountPercent) or 0
	bannerText.Text = if pct > 0 then Strings.t("ev_banner", name, pct) else Strings.t("ev_banner_plain", name)
	banner.Visible = true
end

task.spawn(function()
	local ev = remote("EventStateChanged") :: RemoteEvent
	ev.OnClientEvent:Connect(showEvent)
	local rf = remote("GetEventState") :: RemoteFunction
	for _ = 1, 5 do
		local ok, st = pcall(rf.InvokeServer, rf)
		if ok and typeof(st) == "table" then
			showEvent(st)
			return
		end
		task.wait(2)
	end
end)

-- Status kompetisi ---------------------------------------------------------------------------
local serverLockAt: number? = nil -- bila server mengirim CompetitionStatus { lockAt = epoch }
local disabled = false
local lastProbe = -math.huge
local busy = false

task.spawn(function()
	local ev = remote("CompetitionStatus") :: RemoteEvent
	ev.OnClientEvent:Connect(function(p: any)
		if typeof(p) == "table" and typeof(p.lockAt) == "number" then
			serverLockAt = p.lockAt
		end
		State.changed:Fire()
	end)
end)

local function fmtDuration(s: number): string
	s = math.max(0, math.floor(s))
	local d, h, m = s // 86400, s % 86400 // 3600, s % 3600 // 60
	if d > 0 then
		return Strings.t("comp_dur_dhm", d, h, m)
	end
	return string.format("%02d:%02d:%02d", h, m, s % 60)
end

-- Mengembalikan (terkunci/dijurikan, epoch kunci berikutnya).
local function lockInfo(now: number): (boolean, number)
	local into = (now - Config.CompetitionAnchor) % WEEK
	local judging = into >= WEEK - LOCK_BEFORE or into < FINALIZE_AFTER
	local lockAt = Config.CompetitionAnchor + (math.floor((now - Config.CompetitionAnchor) / WEEK) + 1) * WEEK - LOCK_BEFORE
	if serverLockAt and serverLockAt > now then
		lockAt = serverLockAt
	end
	return judging, lockAt
end

-- Probe kunci kosong: server memeriksa flag lebih dulu, jadi "disabled" muncul tanpa mengubah data.
local function probe()
	local rf = ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("SubmitSpecialPlot")
	if busy or os.clock() - lastProbe < 30 or not (rf and rf:IsA("RemoteFunction")) then
		return
	end
	lastProbe = os.clock()
	task.spawn(function()
		local called, _, err = pcall(rf.InvokeServer, rf, "")
		local now = called and err == "disabled"
		if now ~= disabled then
			disabled = now
			State.changed:Fire()
		end
	end)
end

local function offLabel(content: ScrollingFrame)
	label({ LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 80), TextWrapped = true, Text = Strings.t("comp_off") }, content)
end

-- Tab Kirim -------------------------------------------------------------------------------------
local picked: string? = nil

local function estScore(key: string): number
	local seedId, muts, band = Config.ParseKey(key)
	local seed = Config.Seeds[seedId]
	if not seed then
		return 0
	end
	return CompetitionScoring.calculateScore({ sellPrice = seed.sell, mutationMultiplier = Config.Multiplier(muts, band) })
end

local function fruitName(key: string): string
	local seedId, muts, band = Config.ParseKey(key)
	local list: { string } = {}
	for m in muts do
		table.insert(list, Strings.t("mut_" .. m))
	end
	table.sort(list)
	if band ~= "N" then
		table.insert(list, Strings.t("band_" .. band)) -- B/R: ukuran memengaruhi skor
	end
	return Strings.t("seed_" .. seedId) .. (if #list > 0 then " [" .. table.concat(list, ", ") .. "]" else "")
end

local function renderSubmit(content: ScrollingFrame, snap: any)
	probe()
	if disabled then
		offLabel(content)
		return
	end
	local now = os.time()
	local judging, lockAt = lockInfo(now)
	local timer = label({ LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 28), TextSize = 22, Font = Enum.Font.FredokaOne }, content)
	task.spawn(function()
		while timer.Parent do
			local j, at = lockInfo(os.time())
			timer.Text = if j then Strings.t("comp_judging") else Strings.t("comp_lock_in_t", fmtDuration(at - os.time()))
			task.wait(1)
		end
	end)
	label({
		LayoutOrder = 2,
		Size = UDim2.new(1, -8, 0, 22),
		TextSize = 15,
		Text = Strings.t("comp_lock_at", os.date("%d/%m %H:%M", lockAt), os.date("!%d/%m %H:%M", lockAt)),
	}, content)
	label({ LayoutOrder = 3, Size = UDim2.new(1, -8, 0, 44), TextSize = 15, TextWrapped = true, Text = Strings.t("comp_formula") }, content)
	local best = snap and snap.specialPlot
	if best and typeof(best.score) == "number" then
		label({ LayoutOrder = 4, Size = UDim2.new(1, -8, 0, 24), Text = Strings.t("comp_best", best.score) }, content)
	end

	label({ LayoutOrder = 5, Size = UDim2.new(1, -8, 0, 28), TextXAlignment = Enum.TextXAlignment.Left, Text = Strings.t("comp_pick") }, content)
	local keys: { string } = {}
	for key, qty in (snap and snap.harvest) or {} do
		if qty > 0 then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	if picked and not table.find(keys, picked) then
		picked = nil
	end
	if #keys == 0 then
		label({ LayoutOrder = 6, Size = UDim2.new(1, -8, 0, 36), TextSize = 16, Text = Strings.t("comp_no_harvest") }, content)
	end
	for i, key in keys do
		local b = button({
			LayoutOrder = 10 + i,
			Size = UDim2.new(1, -8, 0, 44),
			TextSize = 17,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundColor3 = if key == picked then Panel.ORANGE else Panel.GREY,
			Text = string.format("%s x%d - %s", fruitName(key), snap.harvest[key], Strings.t("comp_est", estScore(key))),
		}, content)
		b.Activated:Connect(function()
			picked = key
			State.changed:Fire()
		end)
	end

	local submit = button({
		LayoutOrder = 6 + #keys + 20,
		Size = UDim2.new(1, -8, 0, 52),
		BackgroundColor3 = if judging then Panel.GREY else Panel.GREEN,
		Text = Strings.t("comp_submit"),
	}, content)
	submit.Activated:Connect(function()
		local rf = ReplicatedStorage:WaitForChild("Remotes"):FindFirstChild("SubmitSpecialPlot")
		if not picked then
			State.toast("comp_pick_first")
			return
		end
		if busy or not (rf and rf:IsA("RemoteFunction")) then
			State.toast("err_notready")
			return
		end
		busy = true
		local called, ok, res = pcall(rf.InvokeServer, rf, picked)
		busy = false
		if called and ok == true then
			State.toast("comp_submitted", tonumber(res) or 0)
			return
		end
		local err = if called then tostring(res) else "notready"
		if err == "disabled" then
			disabled = true
			State.changed:Fire()
		end
		State.toast("err_" .. err)
	end)
end

-- Tab Peringkat ---------------------------------------------------------------------------------
local category = CATEGORIES[1]
local lbCache: { [string]: { t: number, list: { any } } } = {}
local fetching: { [string]: boolean } = {}
local names: { [number]: string } = {}

local function fetchLb(cat: string)
	local rf = remote("GetLeaderboardTop") :: RemoteFunction
	fetching[cat] = true
	task.spawn(function()
		local called, ok, list = pcall(rf.InvokeServer, rf, cat, 10)
		lbCache[cat] = { t = os.clock(), list = if called and ok == true and typeof(list) == "table" then list else {} }
		fetching[cat] = false
		State.changed:Fire()
	end)
end

local function renderLb(content: ScrollingFrame, _snap: any)
	local bar = make("Frame", { LayoutOrder = 1, Size = UDim2.new(1, -8, 0, 44), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
	for i, cat in CATEGORIES do
		local b = button({
			LayoutOrder = i,
			Size = UDim2.new(1 / #CATEGORIES, -6, 1, 0),
			TextSize = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundColor3 = if cat == category then Panel.ORANGE else Panel.GREY,
			Text = Strings.t("lb_cat_" .. cat),
		}, bar)
		b.Activated:Connect(function()
			category = cat
			State.changed:Fire()
		end)
	end
	local cached = lbCache[category]
	if not fetching[category] and (not cached or os.clock() - cached.t > LB_TTL) then
		fetchLb(category)
	end
	if not cached then
		label({ LayoutOrder = 2, Size = UDim2.new(1, -8, 0, 36), TextSize = 16, Text = Strings.t("lb_loading") }, content)
		return
	end
	if #cached.list == 0 then
		label({ LayoutOrder = 2, Size = UDim2.new(1, -8, 0, 36), TextSize = 16, Text = Strings.t("lb_empty") }, content)
	end
	for i, e in cached.list do
		local uid = tonumber(e.userId) or 0
		local row = label({
			LayoutOrder = 1 + i,
			Size = UDim2.new(1, -8, 0, 44),
			BackgroundTransparency = 0,
			BackgroundColor3 = ROW_BG,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = string.format("#%d  %s  -  %d", tonumber(e.rank) or i, names[uid] or "...", tonumber(e.score) or 0),
		}, content)
		Panel.round(row, 12)
		make("UIPadding", { PaddingLeft = UDim.new(0, 12) }, row)
		if not names[uid] then
			task.spawn(function()
				local ok, n = pcall(Players.GetNameFromUserIdAsync, Players, uid)
				names[uid] = if ok then n else tostring(uid)
				if row.Parent then
					row.Text = string.format("#%d  %s  -  %d", tonumber(e.rank) or i, names[uid], tonumber(e.score) or 0)
				end
			end)
		end
	end
end

local panel = Panel.create("comp_title", {
	{ id = "submit", key = "comp_tab_submit", render = renderSubmit },
	{ id = "lb", key = "comp_tab_lb", render = renderLb },
})
Panel.addMenuButton("comp_menu", panel.toggle)
ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "CompPrompt" then
		panel.open()
	end
end)
