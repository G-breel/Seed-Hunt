--!strict
-- Toko bibit (ShopPrompt) dan jual panen (SellPrompt). Harga/stok hanya ditampilkan; server yang memutuskan.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local EventSystem = require(Shared:WaitForChild("EventSystem")) :: any
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local PlantModel = require(script.Parent:WaitForChild("PlantModel")) :: any

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local buyRemote = Remotes:WaitForChild("Buy") :: RemoteFunction
local sellRemote = Remotes:WaitForChild("Sell") :: RemoteFunction

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CREAM = Color3.fromHex("FFF4DC")
local ORANGE = Color3.fromHex("FF9A3C")
local BROWN = Color3.fromHex("6B4423")
local GREY = Color3.fromHex("9E9E9E")
local GREEN = Color3.fromHex("4CAF50")
local WHITE = Color3.new(1, 1, 1)

local CLOSE_DISTANCE = 20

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

local function stroke(parent: Instance, color: Color3, thickness: number)
	make("UIStroke", { Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function label(props: { [string]: any }, parent: Instance): TextLabel
	local merged: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = Enum.Font.BuilderSansBold,
		TextColor3 = BROWN,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}
	for k, v in props do
		merged[k] = v
	end
	return make("TextLabel", merged, parent)
end

local function duration(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	if s >= 3600 then
		return string.format("%d:%02d:%02d", s // 3600, s // 60 % 60, s % 60)
	end
	return string.format("%d:%02d", s // 60, s % 60)
end

-- Panel
local gui = make("ScreenGui", {
	Name = "SeedShop",
	ResetOnSpawn = false,
	DisplayOrder = 10,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = false,
}, playerGui)

local panel = make("Frame", {
	Name = "Panel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = CREAM,
	Active = true,
}, gui)
round(panel, 22)
stroke(panel, ORANGE, 5)
local scale = make("UIScale", {}, panel)

label({
	Position = UDim2.fromOffset(18, 8),
	Size = UDim2.new(1, -100, 0, 36),
	Font = Enum.Font.FredokaOne,
	TextSize = 30,
	TextColor3 = ORANGE,
	Text = Strings.t("shop_title"),
}, panel)

local restock = label({
	Position = UDim2.fromOffset(18, 44),
	Size = UDim2.new(1, -220, 0, 22),
}, panel)

local skipBtn = make("TextButton", {
	Name = "SkipRestock",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -78, 0, 38),
	Size = UDim2.fromOffset(124, 32),
	BackgroundColor3 = Color3.fromHex("3FA9F5"),
	Font = Enum.Font.FredokaOne,
	TextSize = 15,
	TextColor3 = WHITE,
	Text = Strings.t("shop_skip_restock", 15),
}, panel)
round(skipBtn, 12)
skipBtn.Activated:Connect(function()
	local rf = RemoteRegistry.getRemote("SkipRestockDiamonds")
	if not (rf and rf:IsA("RemoteFunction")) then return end
	local called, ok, err = pcall(rf.InvokeServer, rf)
	if not called then
		State.toast("err_notready")
	elseif ok then
		State.toast("shop_restocked")
	else
		State.toast("err_" .. tostring(err))
	end
end)

local close = make("TextButton", {
	Name = "Close",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 8),
	Size = UDim2.fromOffset(62, 62),
	BackgroundColor3 = ORANGE,
	Font = Enum.Font.FredokaOne,
	TextSize = 32,
	TextColor3 = WHITE,
	Text = "X",
}, panel)
round(close, 18)

local list = make("ScrollingFrame", {
	Position = UDim2.fromOffset(10, 78),
	Size = UDim2.new(1, -20, 1, -88),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = ORANGE,
}, panel)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, list)
make("UIPadding", {
	PaddingTop = UDim.new(0, 3),
	PaddingBottom = UDim.new(0, 3),
	PaddingLeft = UDim.new(0, 3),
	PaddingRight = UDim.new(0, 10),
}, list)

local function icon(seedId: string, parent: Instance)
	local view = make("ViewportFrame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(6, 8),
		Size = UDim2.fromOffset(76, 76),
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

type Row = { stock: TextLabel, buy: TextButton, price: TextLabel }
local rows: { [string]: Row } = {}
local busy = false
local refresh: () -> ()

local function buy(seedId: string)
	if busy then
		return
	end
	busy = true
	local called, ok, code = pcall(function()
		return buyRemote:InvokeServer(seedId, 1)
	end)
	busy = false
	if not called then
		State.toast("err_notready")
	elseif not ok then
		State.toast("err_" .. tostring(code))
	end
	refresh()
end

for order, seedId in Config.Order do
	local seed = Config.Seeds[seedId]
	local row = make("Frame", {
		Name = seedId,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 94),
		BackgroundColor3 = WHITE,
	}, list)
	round(row, 16)
	stroke(row, Config.RarityColor[seed.rarity], 3)
	icon(seedId, row)

	label({
		Position = UDim2.fromOffset(90, 8),
		Size = UDim2.new(1, -214, 0, 26),
		Font = Enum.Font.FredokaOne,
		TextSize = 22,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = Strings.t("seed_" .. seedId),
	}, row)

	local rarity = label({
		Position = UDim2.fromOffset(90, 36),
		Size = UDim2.fromOffset(92, 22),
		BackgroundTransparency = 0,
		BackgroundColor3 = Config.RarityColor[seed.rarity],
		TextColor3 = WHITE,
		TextStrokeTransparency = 0.5,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextSize = 15,
		Text = Strings.t("rarity_" .. seed.rarity),
	}, row)
	round(rarity, 11)

	local stock = label({
		Position = UDim2.fromOffset(90, 64),
		Size = UDim2.new(1, -214, 0, 22),
		TextSize = 16,
	}, row)

	local priceLabel = label({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 4),
		Size = UDim2.fromOffset(112, 22),
		TextXAlignment = Enum.TextXAlignment.Center,
		Text = Strings.t("shop_price", seed.price),
	}, row)

	local button = make("TextButton", {
		Name = "Buy",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -10, 1, -6),
		Size = UDim2.fromOffset(112, 60),
		BackgroundColor3 = GREEN,
		Font = Enum.Font.FredokaOne,
		TextSize = 24,
		TextColor3 = WHITE,
		Text = Strings.t("shop_buy"),
	}, row)
	round(button, 16)
	button.Activated:Connect(function()
		buy(seedId)
	end)

	rows[seedId] = { stock = stock, buy = button, price = priceLabel }
end

function refresh()
	if not gui.Enabled then
		return
	end
	local snap = State.get()
	if not snap then
		return
	end
	local now = workspace:GetServerTimeNow()
	local window = Config.StockWindow(math.floor(now))
	local roll = snap.shopRoll or 0
	local stocks = Config.StockFor(window + roll)
	local bought = if snap.bought and snap.bought.w == window and (snap.bought.r or 0) == roll then snap.bought else {}

	restock.Text = Strings.t("shop_restock", duration((window + 1) * Config.RestockSeconds - now))

	for seedId, row in rows do
		local unitPrice = EventSystem.discountedPrice(Config.Seeds[seedId].price, math.floor(now))
		row.price.Text = Strings.t("shop_price", unitPrice)
		local left = math.max(0, (stocks[seedId] or 0) - (bought[seedId] or 0))
		row.stock.Text = Strings.t("shop_stock", left)
		row.buy.Text = Strings.t(if left > 0 then "shop_buy" else "shop_soldout")
		-- Koin kurang: abu-abu tapi tetap bisa ditekan supaya muncul pesan dari server.
		local canBuy = left > 0 and snap.coins >= unitPrice
		row.buy.BackgroundColor3 = if canBuy then GREEN else GREY
		row.buy.Active = left > 0
		row.buy.AutoButtonColor = left > 0
	end
end

local camera = workspace.CurrentCamera

local function layout()
	local view = gui.AbsoluteSize
	if view.X <= 0 or view.Y <= 0 then
		view = camera.ViewportSize
	end
	local s = math.clamp(math.min(view.X, view.Y) / 540, 0.75, 1.15)
	scale.Scale = s
	panel.Size = UDim2.fromOffset(math.min(460, view.X / s - 16), math.min(560, view.Y / s - 12))
end

gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

local counter: BasePart? = nil

local function hide()
	gui.Enabled = false
	counter = nil
	if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(gui) then
		GuiService.SelectedObject = nil
	end
end

local function show(prompt: ProximityPrompt)
	counter = if prompt.Parent and prompt.Parent:IsA("BasePart") then prompt.Parent else nil
	gui.Enabled = true
	layout()
	refresh()
	if UserInputService:GetLastInputType().Name:match("^Gamepad") then
		GuiService.SelectedObject = close
	end

	-- Countdown dan tutup otomatis kalau pemain menjauh.
	task.spawn(function()
		local opened = counter
		while gui.Enabled and counter == opened do
			local character = player.Character
			local hrp = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if opened and hrp and (hrp.Position - opened.Position).Magnitude > CLOSE_DISTANCE then
				hide()
				break
			end
			refresh()
			task.wait(0.5)
		end
	end)
end

close.Activated:Connect(hide)

UserInputService.InputBegan:Connect(function(input)
	if gui.Enabled and input.KeyCode == Enum.KeyCode.ButtonB then
		hide()
	end
end)

local selling = false

local function sell()
	if selling then
		return
	end
	selling = true
	local called, ok, result, mutated = pcall(function()
		return sellRemote:InvokeServer()
	end)
	selling = false
	if not called then
		State.toast("err_notready")
	elseif ok and (mutated or 0) > 0 then
		State.toast("sell_mut", result, mutated)
	elseif ok then
		State.toast("sell_done", result)
	else
		State.toast("err_" .. tostring(result))
	end
end

local PROMPT_KEYS = { ShopPrompt = "act_shop", SellPrompt = "act_sell" }
ProximityPromptService.PromptShown:Connect(function(prompt)
	local key = PROMPT_KEYS[prompt.Name]
	if key then
		prompt.ActionText = Strings.t(key)
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ShopPrompt" then
		if not gui.Enabled then
			show(prompt)
		end
	elseif prompt.Name == "SellPrompt" then
		sell()
	elseif prompt.Name == "ForestPrompt" then
		State.toast("forest_locked")
	end
end)

if typeof(State.changed) == "Instance" then
	State.changed.Event:Connect(function()
		refresh()
	end)
else
	State.changed:Connect(function()
		refresh()
	end)
end
