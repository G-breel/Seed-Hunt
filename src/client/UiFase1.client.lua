--!strict
-- StarterPlayerScripts.SeedHunt.UiFase1: HUD Level + Diamond + Tombol Aksi & Modal Inventori 3 Tab (Bibit, Panen, Alat) + Toko Alat.
-- Mengikuti spec imports/chatgpt-ui-spec-20261227.md dan seluruh teks memakai key Strings.t(...) / LocalizationTable.

local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local SeedRarity = require(Shared:WaitForChild("SeedRarity")) :: any
local RemoteRegistry = require(Shared:WaitForChild("RemoteRegistry")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any

local isIdLang = string.sub(string.lower(LocalizationService.RobloxLocaleId), 1, 2) == "id"

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local assetsFolder = ReplicatedStorage:FindFirstChild("Assets")
local iconsFolder = assetsFolder and assetsFolder:FindFirstChild("Icons")

local function getIcon(name: string): string
	if iconsFolder then
		local sv = iconsFolder:FindFirstChild(name)
		if sv and sv:IsA("StringValue") then
			return sv.Value
		end
	end
	return ""
end

local PANEL_TOP = Color3.fromRGB(34, 46, 60)
local PANEL_BOT = Color3.fromRGB(49, 65, 76)
local ORANGE = Color3.fromHex("FF9A3C")
local CREAM = Color3.fromHex("FFF4DC")
local SECONDARY = Color3.fromHex("D2DFE5")
local GOLD = Color3.fromHex("FFD23F")
local DANGER = Color3.fromHex("9D3442")
local DARK_TEXT = Color3.fromHex("24201A")
local WHITE = Color3.new(1, 1, 1)

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(className) :: any
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function stylePanel(frame: Frame)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	}, frame)
	make("UIGradient", {
		Color = ColorSequence.new(PANEL_TOP, PANEL_BOT),
		Rotation = 90,
	}, frame)
end

local gui = make("ScreenGui", {
	Name = "SeedHudExt",
	ResetOnSpawn = false,
	DisplayOrder = 15,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

-- Kiri atas: Level + Diamond + Nav
local chipBar = make("Frame", {
	Name = "HudExtBar",
	Position = UDim2.fromOffset(10, 8),
	Size = UDim2.fromOffset(250, 96),
	BackgroundTransparency = 1,
}, gui)

local levelChip = make("Frame", {
	Size = UDim2.fromOffset(112, 44),
	BackgroundColor3 = Color3.fromHex("314856"),
}, chipBar)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, levelChip)

local levelLabel = make("TextLabel", {
	Size = UDim2.new(1, -12, 0, 26),
	Position = UDim2.fromOffset(6, 4),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextColor3 = WHITE,
	Text = "Lv.1",
}, levelChip)

local xpTrack = make("Frame", {
	Position = UDim2.fromOffset(6, 32),
	Size = UDim2.new(1, -12, 0, 8),
	BackgroundColor3 = Color3.fromRGB(26, 36, 44),
}, levelChip)
make("UICorner", { CornerRadius = UDim.new(0, 4) }, xpTrack)
local xpFill = make("Frame", {
	Size = UDim2.fromScale(0.2, 1),
	BackgroundColor3 = GOLD,
}, xpTrack)
make("UICorner", { CornerRadius = UDim.new(0, 4) }, xpFill)

local diamondChip = make("Frame", {
	Position = UDim2.fromOffset(120, 0),
	Size = UDim2.fromOffset(112, 44),
	BackgroundColor3 = Color3.fromHex("314856"),
}, chipBar)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, diamondChip)
make("ImageLabel", {
	Position = UDim2.fromOffset(8, 8),
	Size = UDim2.fromOffset(28, 28),
	BackgroundTransparency = 1,
	Image = getIcon("diamond"),
}, diamondChip)
local diamondLabel = make("TextLabel", {
	Position = UDim2.fromOffset(40, 0),
	Size = UDim2.new(1, -46, 1, 0),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = WHITE,
	Text = "0",
}, diamondChip)

local function makeNavButton(x: number, iconName: string, textKey: string): TextButton
	local btn = make("TextButton", {
		Position = UDim2.fromOffset(x, 52),
		Size = UDim2.fromOffset(112, 44),
		BackgroundColor3 = ORANGE,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = DARK_TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = Strings.t(textKey),
	}, chipBar)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, btn)
	make("UIPadding", { PaddingLeft = UDim.new(0, 32), PaddingRight = UDim.new(0, 6) }, btn)
	local img = getIcon(iconName)
	if img ~= "" then
		make("ImageLabel", {
			Position = UDim2.fromOffset(-26, 10),
			Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 1,
			Image = img,
		}, btn)
	end
	return btn
end

local invBtn = makeNavButton(0, "tas", "tools_bag_title")
local toolBtn = makeNavButton(120, "toko", "tool_shop_title")

local buffLabel = make("TextLabel", {
	Position = UDim2.fromOffset(0, 102),
	Size = UDim2.fromOffset(240, 22),
	BackgroundColor3 = Color3.fromRGB(34, 46, 60),
	BackgroundTransparency = 0.15,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = GOLD,
	Text = "",
	Visible = false,
}, chipBar)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, buffLabel)

-- Modal Inventori 3 Tab (Bibit, Panen, Alat)
local invModal = make("Frame", {
	Name = "InventoryModal",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.84, 0, 0.76, 0),
	Visible = false,
	Active = true,
	ZIndex = 20,
}, gui)
stylePanel(invModal)
make("UISizeConstraint", { MaxSize = Vector2.new(760, 540) }, invModal)

make("TextLabel", {
	Size = UDim2.new(1, -56, 0, 36),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = WHITE,
	Text = Strings.t("bag_title"),
}, invModal)

local closeInvBtn = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = DANGER,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextColor3 = WHITE,
	Text = "X",
}, invModal)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, closeInvBtn)

local tabBar = make("Frame", {
	Position = UDim2.fromOffset(0, 48),
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundTransparency = 1,
}, invModal)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, tabBar)

local activeTab: "Bibit" | "Panen" | "Alat" = "Bibit"
local tabButtons: { [string]: TextButton } = {}
local invList = make("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 102),
	Size = UDim2.new(1, 0, 1, -102),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 6,
}, invModal)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, invList)

local function clearList(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function renderInventory()
	local snap = State.get()
	clearList(invList)
	for name, btn in tabButtons do
		btn.BackgroundColor3 = if name == activeTab then ORANGE else CREAM
	end
	if not snap then
		return
	end

	local order = 0
	if activeTab == "Bibit" then
		for _, seedId in Config.Order do
			local qty = snap.seeds and snap.seeds[seedId] or 0
			if qty > 0 then
				order += 1
				local row = make("Frame", {
					LayoutOrder = order,
					Size = UDim2.new(1, -8, 0, 56),
					BackgroundColor3 = Color3.fromRGB(55, 72, 86),
				}, invList)
				make("UICorner", { CornerRadius = UDim.new(0, 10) }, row)
				local rDef = SeedRarity.getSeed(seedId)
				local labelText = string.format("%s (%s) ×%d", Strings.t("seed_" .. seedId), if rDef then Strings.t("rarity_" .. Config.Seeds[seedId].rarity) else "", qty)
				make("TextLabel", {
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -24, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.SourceSans,
					TextSize = 18,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = CREAM,
					Text = labelText,
				}, row)
			end
		end
	elseif activeTab == "Panen" then
		for key, qty in snap.harvest or {} do
			if qty > 0 then
				order += 1
				local seedId, muts = Config.ParseKey(key)
				local mutList: { string } = {}
				for m in muts do
					table.insert(mutList, Strings.t("mut_" .. m))
				end
				local suffix = if #mutList > 0 then (" [" .. table.concat(mutList, ", ") .. "]") else ""
				local row = make("Frame", {
					LayoutOrder = order,
					Size = UDim2.new(1, -8, 0, 56),
					BackgroundColor3 = Color3.fromRGB(55, 72, 86),
				}, invList)
				make("UICorner", { CornerRadius = UDim.new(0, 10) }, row)
				make("TextLabel", {
					Position = UDim2.fromOffset(12, 0),
					Size = UDim2.new(1, -24, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.SourceSans,
					TextSize = 18,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = CREAM,
					Text = string.format("%s%s ×%d", Strings.t("seed_" .. seedId), suffix, qty),
				}, row)
			end
		end
	elseif activeTab == "Alat" then
		local useToolRemote = RemoteRegistry.getRemote("UseTool")
		local function invokeUse(id: string)
			if not (useToolRemote and useToolRemote:IsA("RemoteFunction")) then return end
			local called, ok, err = pcall(useToolRemote.InvokeServer, useToolRemote, id)
			if not called then
				State.toast("err_notready")
			elseif ok then
				State.toast("tool_used")
			else
				State.toast("err_" .. tostring(err))
			end
		end
		local function addToolRow(id: string, qtyText: string, canUse: boolean)
			order += 1
			local row = make("Frame", {
				LayoutOrder = order,
				Size = UDim2.new(1, -8, 0, 56),
				BackgroundColor3 = Color3.fromRGB(55, 72, 86),
			}, invList)
			make("UICorner", { CornerRadius = UDim.new(0, 10) }, row)
			local labelText = Strings.t("item_" .. id) .. (if qtyText ~= "" then " " .. qtyText else "")
			make("TextLabel", {
				Position = UDim2.fromOffset(12, 0),
				Size = UDim2.new(1, -110, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				TextSize = 17,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = CREAM,
				Text = labelText,
			}, row)
			if canUse then
				local btn = make("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(88, 38),
					BackgroundColor3 = ORANGE,
					Font = Enum.Font.GothamBold,
					TextSize = 15,
					TextColor3 = DARK_TEXT,
					Text = Strings.t("tool_use"),
				}, row)
				make("UICorner", { CornerRadius = UDim.new(0, 8) }, btn)
				btn.Activated:Connect(function()
					invokeUse(id)
				end)
			end
		end

		addToolRow("KalengSiram", "", true)
		if snap.ownedTools and snap.ownedTools.Cangkul then
			addToolRow("Cangkul", "✓", false)
		end
		for toolId, uses in snap.toolUses or {} do
			if uses > 0 then
				addToolRow(toolId, "×" .. tostring(uses), true)
			end
		end
		for itemId, qty in snap.items or {} do
			if qty > 0 then
				addToolRow(itemId, "×" .. tostring(qty), true)
			end
		end
	end

	if order == 0 then
		make("TextLabel", {
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundTransparency = 1,
			Font = Enum.Font.SourceSans,
			TextSize = 18,
			TextColor3 = SECONDARY,
			Text = Strings.t("bag_empty"),
		}, invList)
	end
end

local TAB_SPECS = {
	{ id = "Bibit", key = "shop_title" },
	{ id = "Panen", key = "bag_title" },
	{ id = "Alat", key = "tool_shop_title" },
}
for i, spec in TAB_SPECS do
	local btn = make("TextButton", {
		LayoutOrder = i,
		Size = UDim2.fromOffset(120, 44),
		BackgroundColor3 = CREAM,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = DARK_TEXT,
		Text = Strings.t(spec.key),
	}, tabBar)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, btn)
	btn.Activated:Connect(function()
		activeTab = spec.id :: any
		renderInventory()
	end)
	tabButtons[spec.id] = btn
end

-- Modal Toko Alat
local toolModal = make("Frame", {
	Name = "ToolShopModal",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.78, 0, 0.75, 0),
	Visible = false,
	Active = true,
	ZIndex = 20,
}, gui)
stylePanel(toolModal)
make("UISizeConstraint", { MaxSize = Vector2.new(700, 520) }, toolModal)

make("TextLabel", {
	Size = UDim2.new(1, -56, 0, 36),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	TextSize = 24,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = WHITE,
	Text = Strings.t("tool_shop_title"),
}, toolModal)

local closeToolBtn = make("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromOffset(44, 44),
	BackgroundColor3 = DANGER,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	TextColor3 = WHITE,
	Text = "X",
}, toolModal)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, closeToolBtn)

local toolList = make("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 52),
	Size = UDim2.new(1, 0, 1, -52),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ScrollBarThickness = 6,
}, toolModal)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, toolList)

local function refreshToolShop()
	clearList(toolList)
	local getCatalog = RemoteRegistry.getRemote("GetToolCatalog")
	local buyTool = RemoteRegistry.getRemote("BuyTool")
	if not (getCatalog and getCatalog:IsA("RemoteFunction") and buyTool and buyTool:IsA("RemoteFunction")) then
		return
	end
	local okCall, okData, catalog = pcall(getCatalog.InvokeServer, getCatalog)
	if not okCall or not okData or typeof(catalog) ~= "table" then
		return
	end
	for i, entry in catalog :: { any } do
		local row = make("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, -8, 0, 72),
			BackgroundColor3 = Color3.fromRGB(55, 72, 86),
		}, toolList)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, row)
		local displayName = Strings.t("item_" .. tostring(entry.id))
		if displayName == ("item_" .. tostring(entry.id)) then
			displayName = if isIdLang then tostring(entry.nameID or entry.id) else tostring(entry.nameEN or entry.nameID or entry.id)
		end
		make("TextLabel", {
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.new(1, -132, 0, 26),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = WHITE,
			Text = displayName,
		}, row)
		make("TextLabel", {
			Position = UDim2.fromOffset(12, 34),
			Size = UDim2.new(1, -132, 0, 30),
			BackgroundTransparency = 1,
			Font = Enum.Font.SourceSans,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = SECONDARY,
			TextWrapped = true,
			Text = if isIdLang then tostring(entry.descriptionID or "") else tostring(entry.nameEN or entry.descriptionID or ""),
		}, row)
		local buyBtn = make("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(108, 44),
			BackgroundColor3 = ORANGE,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = DARK_TEXT,
			Text = string.format("%s (%d)", Strings.t("tool_buy"), entry.price or 0),
		}, row)
		make("UICorner", { CornerRadius = UDim.new(0, 10) }, buyBtn)
		buyBtn.Activated:Connect(function()
			local called, bought, err = pcall(buyTool.InvokeServer, buyTool, entry.id, 1)
			if not called or not bought then
				State.toast("err_" .. tostring(err or "notready"))
			end
		end)
	end
end

invBtn.Activated:Connect(function()
	toolModal.Visible = false
	invModal.Visible = not invModal.Visible
	if invModal.Visible then
		renderInventory()
	end
end)
closeInvBtn.Activated:Connect(function()
	invModal.Visible = false
end)

toolBtn.Activated:Connect(function()
	invModal.Visible = false
	toolModal.Visible = not toolModal.Visible
	if toolModal.Visible then
		task.spawn(refreshToolShop)
	end
end)
closeToolBtn.Activated:Connect(function()
	toolModal.Visible = false
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ToolPrompt" then
		invModal.Visible = false
		toolModal.Visible = true
		task.spawn(refreshToolShop)
	end
end)

local function fmtSec(s: number): string
	local m = math.max(0, math.ceil(s))
	return string.format("%d:%02d", m // 60, m % 60)
end

local function updateBuffs(snap: any)
	local tools = snap and snap.activeTools
	if typeof(tools) ~= "table" then
		buffLabel.Visible = false
		return
	end
	local now = os.time()
	local parts: { string } = {}
	local gExp = math.max(tools.growthPotionUntil or 0, tools.sprinklerUntil or 0, tools.fertilizerUntil or 0, tools.waterUntil or 0)
	if gExp > now then
		local mult = if (tools.growthPotionUntil or 0) > now then 2.0
			elseif (tools.sprinklerUntil or 0) > now then 1.5
			elseif (tools.fertilizerUntil or 0) > now then (tools.fertilizerMult or 1.2)
			else 1.2
		table.insert(parts, Strings.t("tool_boost_growth", mult, fmtSec(gExp - now)))
	end
	if (tools.luckPotionUntil or 0) > now then
		table.insert(parts, Strings.t("tool_boost_luck", fmtSec((tools.luckPotionUntil or 0) - now)))
	end
	buffLabel.Visible = #parts > 0
	buffLabel.Text = table.concat(parts, " | ")
end

local function syncHud(snap: any)
	if not snap then
		return
	end
	diamondLabel.Text = tostring(snap.diamonds or 0)
	local lv = 1 + (snap.capLevel or 0)
	levelLabel.Text = "Lv." .. tostring(lv)
	local prog = math.clamp(((snap.planted or 0) / math.max(1, snap.cap or 6)), 0.1, 1)
	xpFill.Size = UDim2.fromScale(prog, 1)
	updateBuffs(snap)
	if invModal.Visible then
		renderInventory()
	end
end

State.changed.Event:Connect(function()
	syncHud(State.get())
end)
syncHud(State.get())

task.spawn(function()
	while true do
		task.wait(1)
		local snap = State.get()
		if snap then updateBuffs(snap) end
	end
end)
