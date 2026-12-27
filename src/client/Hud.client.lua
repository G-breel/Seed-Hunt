--!strict
-- HUD: koin, jumlah panen, petunjuk tutorial, hotbar bibit, dan toast.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local PlantModel = require(script.Parent:WaitForChild("PlantModel")) :: any

local upgradeRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Upgrade") :: RemoteFunction
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local CREAM = Color3.fromHex("FFF4DC")
local ORANGE = Color3.fromHex("FF9A3C")
local BROWN = Color3.fromHex("6B4423")
local GOLD = Color3.fromHex("FFD23F")

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class) :: any
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function round(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent: Instance, color: Color3, thickness: number): UIStroke
	return make("UIStroke", {
		Color = color,
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function label(props: { [string]: any }, parent: Instance): TextLabel
	local merged: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = Enum.Font.BuilderSansBold,
		TextColor3 = BROWN,
		TextSize = 22,
		Text = "",
	}
	for k, v in props do
		merged[k] = v
	end
	return make("TextLabel", merged, parent)
end

-- ScreenGui dalam safe area, dengan satu frame akar yang diskalakan untuk layar kecil.
local function screen(name: string, order: number): (ScreenGui, Frame, UIScale)
	local gui = make("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		DisplayOrder = order,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)
	local root = make("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, gui)
	local scale = make("UIScale", {}, root)
	return gui, root, scale
end

local gui, root, scale = screen("SeedHud", 1)
local toastGui, toastRoot, toastScale = screen("SeedToast", 30)

-- Atas tengah: koin, panen, petunjuk
local top = make("Frame", {
	Name = "Top",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 6),
	Size = UDim2.fromOffset(340, 54),
	BackgroundColor3 = CREAM,
	Active = true,
}, root)
round(top, 27)
stroke(top, ORANGE, 3)

local coin = make("Frame", {
	Position = UDim2.fromOffset(12, 10),
	Size = UDim2.fromOffset(34, 34),
	BackgroundColor3 = GOLD,
}, top)
round(coin, 17)
stroke(coin, ORANGE, 3)

local coinLabel = label({
	Position = UDim2.fromOffset(54, 0),
	Size = UDim2.new(0, 120, 1, 0),
	Font = Enum.Font.BuilderSansBold,
	TextSize = 28,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "...",
}, top)

-- Tombol tas: ketuk untuk buka, ketuk lagi untuk tutup.
local bagButton = make("TextButton", {
	Name = "Bag",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(156, 46),
	BackgroundColor3 = Color3.new(1, 1, 1),
	Text = "",
}, top)
round(bagButton, 20)
stroke(bagButton, ORANGE, 2)

local bagLabel = label({
	Position = UDim2.new(0, 0, 0.5, -22),
	Size = UDim2.new(1, 0, 0, 22),
	TextSize = 19,
}, bagButton)

local plantsLabel = label({
	Position = UDim2.new(0, 0, 0.5, 0),
	Size = UDim2.new(1, 0, 0, 22),
	TextSize = 17,
}, bagButton)

local upgradeButton = make("TextButton", {
	Name = "Upgrade",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 8, 0.45, 0),
	Size = UDim2.fromOffset(200, 44),
	BackgroundColor3 = ORANGE,
	Font = Enum.Font.FredokaOne,
	TextColor3 = Color3.new(1, 1, 1),
	TextSize = 18,
	TextWrapped = true,
	Text = "",
	Visible = false,
}, root)
round(upgradeButton, 14)
local upgradeBorder = stroke(upgradeButton, BROWN, 3)

local hint = label({
	Name = "Hint",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 64),
	Size = UDim2.fromOffset(340, 30),
	BackgroundTransparency = 0.1,
	BackgroundColor3 = ORANGE,
	TextColor3 = Color3.new(1, 1, 1),
	Font = Enum.Font.FredokaOne,
	TextSize = 15,
	TextWrapped = true,
	Visible = false,
	Active = true,
}, root)
round(hint, 12)
make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, hint)

-- Strip cuaca tipis di bawah top bar / petunjuk
local banner = label({
	Name = "Weather",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 98),
	Size = UDim2.fromOffset(340, 24),
	BackgroundTransparency = 0.15,
	BackgroundColor3 = CREAM,
	Font = Enum.Font.FredokaOne,
	TextScaled = true,
	Visible = false,
	Active = true,
}, root)
round(banner, 12)
local bannerBorder = stroke(banner, ORANGE, 2)
make("UITextSizeConstraint", { MaxTextSize = 15 }, banner)
make("UIPadding", {
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 8),
	PaddingTop = UDim.new(0, 3),
	PaddingBottom = UDim.new(0, 3),
}, banner)

-- Panel tas
local bag = make("Frame", {
	Name = "BagPanel",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 66),
	Size = UDim2.fromOffset(340, 300),
	BackgroundColor3 = CREAM,
	Active = true,
	Visible = false,
	ZIndex = 5,
}, root)
round(bag, 18)
stroke(bag, ORANGE, 4)

label({
	Position = UDim2.fromOffset(14, 4),
	Size = UDim2.new(0, 100, 0, 30),
	Font = Enum.Font.FredokaOne,
	TextColor3 = ORANGE,
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = Strings.t("bag_title"),
}, bag)

local bagTotal = label({
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 4),
	Size = UDim2.new(1, -130, 0, 30),
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Right,
}, bag)

local bagList = make("ScrollingFrame", {
	Position = UDim2.fromOffset(8, 36),
	Size = UDim2.new(1, -16, 1, -44),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = ORANGE,
}, bag)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, bagList)
make("UIPadding", {
	PaddingTop = UDim.new(0, 2),
	PaddingBottom = UDim.new(0, 2),
	PaddingLeft = UDim.new(0, 2),
	PaddingRight = UDim.new(0, 10),
}, bagList)

local emptyLabel = label({
	Position = UDim2.fromOffset(0, 36),
	Size = UDim2.new(1, 0, 0, 40),
	Text = Strings.t("bag_empty"),
}, bag)

local BAND_COLOR = { B = ORANGE, R = Color3.fromHex("E5484D") }

local function chip(text: string, color: Color3, rainbow: boolean, order: number, parent: Instance)
	local box = make("Frame", {
		LayoutOrder = order,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, parent)
	round(box, 11)
	stroke(box, color, 2)
	make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8) }, box)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 4),
	}, box)
	local dot = make("Frame", { Size = UDim2.fromOffset(10, 10), BackgroundColor3 = color }, box)
	round(dot, 5)
	stroke(dot, BROWN, 1)
	label({
		LayoutOrder = 1,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 22),
		TextSize = 15,
		Text = text,
	}, box)
	if rainbow then
		local keys = {}
		for i = 0, 4 do
			table.insert(keys, ColorSequenceKeypoint.new(i / 4, Color3.fromHSV(i / 5, 0.35, 1)))
		end
		local gradient = ColorSequence.new(keys)
		make("UIGradient", { Color = gradient }, box)
		dot.BackgroundColor3 = Color3.new(1, 1, 1)
		make("UIGradient", { Color = gradient, Rotation = 45 }, dot)
	end
end

local bagSignature: string? = nil

local function renderBag(harvest: { [string]: number })
	local keys = {}
	for key, n in harvest do
		table.insert(keys, key .. "=" .. n)
	end
	table.sort(keys)
	local signature = table.concat(keys, ";")
	if signature == bagSignature then
		return -- jangan bangun ulang (posisi scroll tetap)
	end
	bagSignature = signature

	local seeds: { [string]: { n: number, value: number, chips: { [string]: number } } } = {}
	for key, n in harvest do
		local seedId, mset, band = Config.ParseKey(key)
		if not Config.Seeds[seedId] or n <= 0 then
			continue
		end
		local entry = seeds[seedId] or { n = 0, value = 0, chips = {} }
		seeds[seedId] = entry
		entry.n += n
		entry.value += (Config.Value(key) or 0) * n
		for mutId in mset or {} do
			entry.chips[mutId] = (entry.chips[mutId] or 0) + n
		end
		if BAND_COLOR[band] then
			entry.chips[band] = (entry.chips[band] or 0) + n
		end
	end

	for _, child in bagList:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local total = 0
	for order, seedId in Config.Order do
		local entry = seeds[seedId]
		if not entry then
			continue
		end
		total += entry.value
		local row = make("Frame", {
			Name = seedId,
			LayoutOrder = order,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
		}, bagList)
		round(row, 12)
		stroke(row, Config.RarityColor[Config.Seeds[seedId].rarity], 2)
		make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) }, row)
		make("UIPadding", {
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}, row)
		local head = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22) }, row)
		label({
			Size = UDim2.new(0.6, 0, 1, 0),
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = Strings.t("seed_" .. seedId) .. " ×" .. entry.n,
		}, head)
		label({
			Position = UDim2.fromScale(0.6, 0),
			Size = UDim2.new(0.4, 0, 1, 0),
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = Strings.t("bag_value", entry.value),
		}, head)

		if next(entry.chips) then
			local chips = make("Frame", {
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
			}, row)
			make("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
				Wraps = true,
			}, chips)
			for i, mutId in Config.MutOrder do
				local count = entry.chips[mutId]
				if count then
					local color = Config.Mutations[mutId].color
					local rainbow = mutId == "pelangi"
					chip(
						Strings.t("mut_" .. mutId) .. " ×" .. count,
						if typeof(color) == "Color3" then color else ORANGE,
						rainbow,
						i,
						chips
					)
				end
			end
			for i, band in { "B", "R" } do
				local count = entry.chips[band]
				if count then
					chip(Strings.t("band_" .. band) .. " ×" .. count, BAND_COLOR[band], false, 100 + i, chips)
				end
			end
		end
	end

	emptyLabel.Visible = next(seeds) == nil
	bagTotal.Text = if next(seeds) then Strings.t("bag_value", total) else ""
end

local function clock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

local toasts: Frame -- dibuat di bawah

local function refreshWeather()
	local now = workspace:GetServerTimeNow()
	local index, endsAt, nextIndex, nextStart = Config.WeatherAt(math.floor(now))
	local activeId = ReplicatedStorage:GetAttribute("weather")
	local weather, text = nil, ""
	if activeId and activeId ~= "" then
		for i, w in Config.Weathers do
			if w.id == activeId then
				weather = w
				-- Cuaca paksaan di Studio tidak punya jadwal, jadi tanpa hitung mundur.
				local left = if i == index and endsAt then clock(endsAt - now) else "--:--"
				text = Strings.t("wx_now", Strings.t("wx_" .. w.id), Strings.t("mut_" .. w.mut), Config.Mutations[w.mut].mult, left)
			end
		end
	elseif nextIndex and nextStart and nextStart > now and nextStart - now <= Config.WeatherWarn then
		weather = Config.Weathers[nextIndex]
		text = Strings.t("wx_soon", Strings.t("wx_" .. weather.id), clock(nextStart - now))
	end

	banner.Visible = weather ~= nil
	if weather then
		banner.Text = text
		bannerBorder.Color = Config.Mutations[weather.mut].color
	end
	local y = if hint.Visible then 98 else 64
	banner.Position = UDim2.new(0.5, 0, 0, y)
	local toastsY = if weather then y + 28 else 102
	toasts.Position = UDim2.new(0.5, 0, 0, toastsY)
end

bagButton.Activated:Connect(function()
	bag.Visible = not bag.Visible
	local snap = State.get()
	if bag.Visible and snap then
		renderBag(snap.harvest)
	end
end)

-- Hotbar bibit
local SLOT = 84

local bar = make("ScrollingFrame", {
	Name = "Hotbar",
	AnchorPoint = Vector2.new(0.5, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.X,
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 4,
}, root)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
	VerticalAlignment = Enum.VerticalAlignment.Center,
}, bar)
make("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, bar)

type Slot = { button: TextButton, count: TextLabel, border: UIStroke }
local slots: { [string]: Slot } = {}
local shown = 0

local function icon(seedId: string, parent: Instance)
	local view = make("ViewportFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, 2),
		Size = UDim2.new(1, -12, 1, -20),
		Ambient = Color3.fromRGB(180, 180, 180),
		LightDirection = Vector3.new(-1, -2, -1),
	}, parent)
	local ok, err = pcall(function()
		local model = PlantModel.build(seedId, 4)
		model.Parent = view
		local cf, size = model:GetBoundingBox()
		local camera = make("Camera", { FieldOfView = 30 }, view)
		local radius = size.Magnitude / 2
		local dist = radius / math.sin(math.rad(camera.FieldOfView / 2))
		camera.CFrame = CFrame.lookAt(cf.Position + Vector3.new(1, 0.7, 1).Unit * dist, cf.Position)
		view.CurrentCamera = camera
	end)
	if not ok then
		warn("ikon bibit gagal: " .. seedId .. " " .. tostring(err))
	end
end

local refresh: () -> ()

local function slotFor(seedId: string, order: number): Slot
	local existing = slots[seedId]
	if existing then
		return existing
	end
	local button = make("TextButton", {
		Name = seedId,
		LayoutOrder = order,
		Size = UDim2.fromOffset(SLOT, SLOT),
		BackgroundColor3 = CREAM,
		AutoButtonColor = true,
		Text = "",
		Visible = false,
	}, bar)
	round(button, 18)
	local border = stroke(button, Color3.fromHex("B07A4A"), 2)
	icon(seedId, button)

	local dot = make("Frame", {
		Position = UDim2.fromOffset(7, 7),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Config.RarityColor[Config.Seeds[seedId].rarity],
	}, button)
	round(dot, 6)

	label({
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 2, 1, -2),
		Size = UDim2.new(1, -4, 0, 18),
		TextSize = 15,
		TextScaled = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = Strings.t("seed_" .. seedId),
	}, button)

	local count = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -6, 0, 3),
		Size = UDim2.fromOffset(44, 22),
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	}, button)

	button.Activated:Connect(function()
		State.setSelected(seedId)
		refresh()
	end)

	local slot: Slot = { button = button, count = count, border = border }
	slots[seedId] = slot
	return slot
end

local function layout()
	local view = gui.AbsoluteSize
	if view.X <= 0 or view.Y <= 0 then
		return
	end
	local s = math.clamp(math.min(view.X, view.Y) / 540, 0.75, 1.15)
	scale.Scale = s
	toastScale.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
	upgradeButton.Size = UDim2.fromOffset(200, math.ceil(44 / math.min(s, 1))) -- tap target tetap >= 44 px
	toastRoot.Size = UDim2.fromScale(1 / s, 1 / s)
	bagButton.Size = UDim2.fromOffset(156, math.max(46, math.ceil(44 / s)))
	-- Panel tas berhenti di atas hotbar.
	bag.Size = UDim2.fromOffset(math.min(340, view.X / s - 16), math.clamp(view.Y / s - 180, 160, 360))

	-- Sisakan ruang untuk thumbstick (kiri bawah) dan tombol lompat (kanan bawah).
	local w = view.X / s
	local portrait = view.Y > view.X
	local maxWidth = if portrait then w - 16 else w - 360
	local content = shown * (SLOT + 8) + 8
	bar.Size = UDim2.fromOffset(math.max(math.min(content, maxWidth), SLOT + 8), SLOT + 12)
	bar.Position = UDim2.new(0.5, 0, 1, if portrait then -190 else -6)
end

function refresh()
	local snap = State.get()
	if not snap then
		return
	end

	coinLabel.Text = tostring(snap.coins)

	local total = 0
	for _, n in snap.harvest do
		total += n
	end
	bagLabel.Text = Strings.t("hud_bag", total)
	plantsLabel.Text = Strings.t("hud_plants", snap.planted, snap.cap)

	local maxed = snap.capLevel >= Config.MaxCapLevel
	local cost = if maxed then 0 else Config.CapCost(snap.capLevel + 1)
	local enabled = not maxed and snap.coins >= cost
	upgradeButton.Visible = true
	upgradeButton.Text = if maxed then Strings.t("hud_capmax") else Strings.t("act_upgrade", Config.CapStep, cost)
	-- Tetap bisa ditekan saat koin kurang supaya muncul toast err_money.
	upgradeButton.AutoButtonColor = enabled
	upgradeButton.BackgroundColor3 = if enabled then ORANGE else Color3.fromHex("9E9E9E")
	upgradeBorder.Color = if enabled then BROWN else Color3.fromHex("6E6E6E")

	local step = snap.tutorial
	hint.Visible = step < 4
	if step < 4 then
		hint.Text = Strings.t("tut_" .. step)
	end
	if bag.Visible then
		renderBag(snap.harvest)
	end

	local selected = State.selected()
	local visible = 0
	for order, seedId in Config.Order do
		local n = snap.seeds[seedId] or 0
		if n > 0 then
			local slot = slotFor(seedId, order)
			slot.button.Visible = true
			slot.count.Text = "x" .. n
			local on = seedId == selected
			slot.border.Color = if on then ORANGE else Color3.fromHex("B07A4A")
			slot.border.Thickness = if on then 6 else 2
			visible += 1
		elseif slots[seedId] then
			slots[seedId].button.Visible = false
		end
	end
	if visible ~= shown then
		shown = visible
		layout()
	end
end

-- Toast
toasts = make("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 102),
	Size = UDim2.fromOffset(380, 200),
	BackgroundTransparency = 1,
}, toastRoot)
make("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, toasts)

local toastCount = 0
local lastToast: TextLabel? = nil

local function showToast(key: string, ...: any)
	local text = Strings.t(key, ...)
	-- Teks sama beruntun (mis. spam tombol) tidak ditumpuk.
	if lastToast and lastToast.Parent and lastToast.Text == text then
		return
	end
	toastCount += 1
	local box = label({
		LayoutOrder = toastCount,
		Size = UDim2.fromOffset(360, 46),
		BackgroundTransparency = 0,
		BackgroundColor3 = CREAM,
		TextWrapped = true,
		TextSize = 20,
		Text = text,
	}, toasts)
	round(box, 16)
	stroke(box, ORANGE, 3)
	lastToast = box

	local boxes = {}
	for _, child in toasts:GetChildren() do
		if child:IsA("TextLabel") then
			table.insert(boxes, child)
		end
	end
	if #boxes > 3 then
		table.sort(boxes, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		boxes[1]:Destroy()
	end

	task.delay(2.5, function()
		box:Destroy()
	end)
end

-- State.changed / State.notify bisa BindableEvent atau RBXScriptSignal.
local function connect(signal: any, fn: (...any) -> ())
	if typeof(signal) == "Instance" then
		signal.Event:Connect(fn)
	else
		signal:Connect(fn)
	end
end

local upgrading = false
upgradeButton.Activated:Connect(function()
	local snap = State.get()
	if upgrading or not snap or snap.capLevel >= Config.MaxCapLevel then
		return
	end
	upgrading = true
	-- Snapshot baru datang lewat remote State, jadi hasil sukses tidak perlu diolah.
	local called, ok, code = pcall(function()
		return upgradeRemote:InvokeServer()
	end)
	upgrading = false
	if not called then
		showToast("err_notready")
	elseif not ok then
		showToast("err_" .. tostring(code))
	end
end)

connect(State.notify, showToast)
connect(State.changed, function()
	refresh()
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

layout()

-- Pilihan bibit bisa berubah dari script lain tanpa event, jadi disegarkan berkala juga.
while true do
	refresh()
	refreshWeather()
	task.wait(0.5)
end
