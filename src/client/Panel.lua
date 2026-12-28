--!strict
-- Helper bersama UI klien: tombol menu HUD (kolom kanan) + panel modal bertab. Dipakai ulang oleh semua menu.
-- Panel.addMenuButton(textKey, onClick) menambah satu tombol; Panel.create(titleKey, tabs) membuat panel.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Strings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Strings")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any

local Panel = {}

Panel.CREAM = Color3.fromHex("FFF4DC")
Panel.ORANGE = Color3.fromHex("FF9A3C")
Panel.BROWN = Color3.fromHex("6B4423")
Panel.GREY = Color3.fromHex("C9BFA8")
Panel.GREEN = Color3.fromHex("4CAF50")
Panel.RED = Color3.fromHex("D9534F")

function Panel.make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class) :: any
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end
local make = Panel.make

function Panel.round(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

function Panel.stroke(parent: Instance, color: Color3, thickness: number)
	make("UIStroke", { Color = color, Thickness = thickness }, parent)
end

function Panel.label(props: { [string]: any }, parent: Instance): TextLabel
	local merged: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = Enum.Font.BuilderSansBold,
		TextColor3 = Panel.BROWN,
		TextSize = 20,
		Text = "",
	}
	for k, v in props do
		merged[k] = v
	end
	return make("TextLabel", merged, parent)
end

-- Tombol besar bulat, tinggi minimal 44px (target sentuh).
function Panel.button(props: { [string]: any }, parent: Instance): TextButton
	local merged: { [string]: any } = {
		Size = UDim2.fromOffset(120, 44),
		BackgroundColor3 = Panel.ORANGE,
		Font = Enum.Font.BuilderSansBold,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.45,
		TextStrokeColor3 = Panel.BROWN,
		TextSize = 20,
		AutoButtonColor = true,
	}
	for k, v in props do
		merged[k] = v
	end
	local b = make("TextButton", merged, parent)
	Panel.round(b, 14)
	return b
end

local playerGui = (Players.LocalPlayer :: Player):WaitForChild("PlayerGui")
local gui = make("ScreenGui", {
	Name = "SeedPanels",
	ResetOnSpawn = false,
	DisplayOrder = 20,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

-- Peluncur menu: kolom tombol di kanan atas (jauh dari tombol lompat), di bawah modal toko/tas (order 10/15).
local launchGui = make("ScreenGui", {
	Name = "SeedLauncher",
	ResetOnSpawn = false,
	DisplayOrder = 9,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)
local launcher = make("Frame", {
	Name = "Launcher",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 8),
	Size = UDim2.fromOffset(96, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
}, launchGui)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, launcher)
-- Potret: bar atas selebar layar, jadi turun di bawah banner event (y 128-164).
local function placeLauncher()
	local v = launchGui.AbsoluteSize
	launcher.Position = UDim2.new(1, -10, 0, if v.Y > v.X then 172 else 8)
end
launchGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeLauncher)
placeLauncher()

local buttonCount = 0
function Panel.addMenuButton(textKey: string, onClick: () -> ()): TextButton
	buttonCount += 1
	local b = Panel.button({
		LayoutOrder = buttonCount,
		Size = UDim2.fromOffset(96, 48),
		TextSize = 18,
		TextScaled = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = Strings.t(textKey),
	}, launcher)
	Panel.stroke(b, Panel.CREAM, 3)
	b.Activated:Connect(onClick)
	return b
end

local panels: { any } = {}

-- tabs: { { id, key, render = (content: ScrollingFrame, snap: any) -> () } }. Dirender ulang tiap State berubah.
function Panel.create(titleKey: string, tabs: { any })
	local frame = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.85),
		BackgroundColor3 = Panel.CREAM,
		Visible = false,
		Active = true,
	}, gui)
	Panel.round(frame, 24)
	Panel.stroke(frame, Panel.ORANGE, 4)
	make("UISizeConstraint", { MaxSize = Vector2.new(640, 520), MinSize = Vector2.new(280, 300) }, frame)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 12),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 14),
		PaddingRight = UDim.new(0, 14),
	}, frame)

	Panel.label({
		Size = UDim2.new(1, -60, 0, 44),
		Font = Enum.Font.FredokaOne,
		TextSize = 30,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = Strings.t(titleKey),
	}, frame)
	local closeBtn = Panel.button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = Panel.RED,
		Text = "X",
	}, frame)

	local tabBar = make("Frame", {
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
	}, frame)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabBar)
	local content = make("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 104),
		Size = UDim2.new(1, 0, 1, -104),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 6,
	}, frame)
	make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, content)

	local self = { frame = frame }
	local active = tabs[1]
	local buttons: { [string]: TextButton } = {}

	local function render()
		for _, c in content:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for id, b in buttons do
			b.BackgroundColor3 = if id == active.id then Panel.ORANGE else Panel.GREY
		end
		active.render(content, State.get())
	end

	for i, tab in tabs do
		local b = Panel.button({
			LayoutOrder = i,
			Size = UDim2.new(1 / #tabs, -6, 1, 0),
			TextSize = 16,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = Strings.t(tab.key),
		}, tabBar)
		b.Activated:Connect(function()
			active = tab
			render()
		end)
		buttons[tab.id] = b
	end

	function self.close()
		frame.Visible = false
		if GuiService.SelectedObject and GuiService.SelectedObject:IsDescendantOf(frame) then
			GuiService.SelectedObject = nil
		end
	end
	function self.open()
		for _, p in panels do
			p.close()
		end
		frame.Visible = true
		render()
		if UserInputService.GamepadEnabled then
			GuiService.SelectedObject = closeBtn
		end
	end
	function self.toggle()
		if frame.Visible then
			self.close()
		else
			self.open()
		end
	end
	closeBtn.Activated:Connect(self.close)
	UserInputService.InputBegan:Connect(function(input)
		if frame.Visible and input.KeyCode == Enum.KeyCode.ButtonB then
			self.close()
		end
	end)
	State.changed.Event:Connect(function()
		-- Jangan bangun ulang saat pemain mengetik di kotak teks panel ini.
		local focused = UserInputService:GetFocusedTextBox()
		if frame.Visible and not (focused and focused:IsDescendantOf(frame)) then
			render()
		end
	end)
	table.insert(panels, self)
	return self
end

return Panel
