--!strict
-- Panah tutorial & onboarding 2 tahap: kamera zoom ke lahan -> bibit gratis -> tanam -> panen 30 dtk -> lapak -> toko.
-- Teks memakai key dari imports/chatgpt-strings-onboarding-20261227.md via Strings.t(...) tanpa hardcode.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Soil = require(Shared:WaitForChild("Soil")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local completeRemote = Remotes:FindFirstChild("CompleteOnboarding")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local goal = Instance.new("Attachment")
goal.Name = "TutorialGoal"
goal.Parent = workspace.Terrain

local start: Attachment? = nil

local beam = Instance.new("Beam")
beam.Color = ColorSequence.new(Color3.fromHex("FF9A3C"))
beam.Transparency = NumberSequence.new(0)
beam.Width0 = 0.5
beam.Width1 = 0.5
beam.FaceCamera = true
beam.Enabled = false
beam.Attachment0 = start
beam.Attachment1 = goal
beam.Parent = workspace.Terrain

-- Dialog UI ringkas di bawah tengah layar (spec Tutorial #324D38 -> #496249)
local onbGui = Instance.new("ScreenGui")
onbGui.Name = "OnboardingPrompt"
onbGui.ResetOnSpawn = false
onbGui.DisplayOrder = 18
onbGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
onbGui.Enabled = false
onbGui.Parent = playerGui

local box = Instance.new("Frame")
box.AnchorPoint = Vector2.new(0.5, 1)
box.Position = UDim2.new(0.5, 0, 1, -112)
box.Size = UDim2.new(0.68, 0, 0, 82)
box.BackgroundColor3 = Color3.fromHex("324D38")
box.Parent = onbGui
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(540, 92)
sizeConstraint.Parent = box
local function placeBox()
	local v = onbGui.AbsoluteSize
	local portrait = v.Y > v.X
	box.Position = UDim2.new(0.5, 0, 1, if portrait then -286 else -108)
end
onbGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeBox)
placeBox()
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = box
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromHex("324D38"), Color3.fromHex("496249"))
grad.Rotation = 90
grad.Parent = box
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 14)
pad.PaddingRight = UDim.new(0, 14)
pad.PaddingTop = UDim.new(0, 10)
pad.PaddingBottom = UDim.new(0, 10)
pad.Parent = box

local msgLabel = Instance.new("TextLabel")
msgLabel.Size = UDim2.new(1, -110, 1, 0)
msgLabel.BackgroundTransparency = 1
msgLabel.Font = Enum.Font.SourceSansBold
msgLabel.TextSize = 18
msgLabel.TextColor3 = Color3.fromHex("FFF4DC")
msgLabel.TextWrapped = true
msgLabel.TextXAlignment = Enum.TextXAlignment.Left
msgLabel.Text = ""
msgLabel.Parent = box

local skipBtn = Instance.new("TextButton")
skipBtn.AnchorPoint = Vector2.new(1, 0.5)
skipBtn.Position = UDim2.new(1, 0, 0.5, 0)
skipBtn.Size = UDim2.fromOffset(96, 44)
skipBtn.BackgroundColor3 = Color3.fromHex("FF9A3C")
skipBtn.Font = Enum.Font.GothamBold
skipBtn.TextSize = 16
skipBtn.TextColor3 = Color3.fromHex("24201A")
skipBtn.Text = Strings.t("act_close")
skipBtn.Parent = box
local skipCorner = Instance.new("UICorner")
skipCorner.CornerRadius = UDim.new(0, 10)
skipCorner.Parent = skipBtn
skipBtn.Activated:Connect(function()
	onbGui.Enabled = false
	if completeRemote and completeRemote:IsA("RemoteFunction") then
		pcall(completeRemote.InvokeServer, completeRemote)
	end
end)

local function counter(name: string): Vector3?
	local map = workspace:FindFirstChild("Map")
	local shop = map and map:FindFirstChild(name)
	local part = shop and shop:FindFirstChild("Counter")
	return if part and part:IsA("BasePart") then part.Position + Vector3.new(0, part.Size.Y / 2, 0) else nil
end

local function soilCentre(): Vector3?
	local lahan = State.lahan()
	local soil = lahan and lahan:FindFirstChild("Soil")
	local part = soil and soil:FindFirstChildWhichIsA("BasePart")
	return if part then part.Position + Vector3.new(0, part.Size.Y / 2, 0) else nil
end

local function firstPlant(): (Vector3?, Instance?)
	local lahan = State.lahan()
	local plants = lahan and lahan:FindFirstChild("Plants")
	if not lahan or not plants or not lahan:FindFirstChild("Base") then
		return nil, nil
	end
	local first: Instance? = nil
	for _, plant in plants:GetChildren() do
		if not first or (tonumber(plant.Name) or math.huge) < (tonumber(first.Name) or math.huge) then
			first = plant
		end
	end
	if not first then
		return nil, nil
	end
	local x, z = first:GetAttribute("x"), first:GetAttribute("z")
	local ok, _, top = pcall(Soil.rects, lahan)
	if not ok or typeof(x) ~= "number" or typeof(z) ~= "number" then
		return nil, nil
	end
	return Soil.world(lahan, top, x, z), first
end

local introPlayed = false
local function playIntroCamera()
	if introPlayed then
		return
	end
	introPlayed = true
	local camera = workspace.CurrentCamera
	local lahan = State.lahan()
	if not camera or not lahan then
		return
	end
	local sp = lahan:FindFirstChild("Spawn")
	local focus = soilCentre() or lahan:GetPivot().Position
	local fromPos = if sp and sp:IsA("BasePart")
		then sp.Position + Vector3.new(0, 14, 0) - sp.CFrame.LookVector * 6
		else focus + Vector3.new(0, 14, -18)
	local prevType = camera.CameraType
	camera.CameraType = Enum.CameraType.Scriptable
	local tween = TweenService:Create(
		camera,
		TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = CFrame.lookAt(fromPos, focus) }
	)
	tween:Play()
	tween.Completed:Wait()
	task.wait(0.9)
	camera.CameraType = if prevType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else prevType
end

local function targetAndKey(): (Vector3?, string?)
	local snap = State.get()
	if not snap or snap.tutorialDone or (snap.tutorial or 0) >= 4 then
		return nil, nil
	end
	local step = snap.tutorial or 0
	if step == 0 then
		if State.selected() then
			return soilCentre(), "on_plant"
		elseif (snap.seeds and (snap.seeds.Wortel or 0) > 0) then
			return soilCentre(), "on_plot"
		else
			return counter("Toko"), "on_buy_first"
		end
	elseif step == 1 then
		local pos, plant = firstPlant()
		local ripe = false
		if plant then
			local t = plant:GetAttribute("t")
			local g = plant:GetAttribute("g")
			if typeof(t) == "number" and typeof(g) == "number" and (workspace:GetServerTimeNow() - t) >= g then
				ripe = true
			end
		end
		return pos, if ripe then "on_harvest" else "on_grow"
	elseif step == 2 then
		return counter("Lapak"), "on_sell"
	elseif step == 3 then
		return counter("Toko"), "on_buy_again"
	end
	return nil, nil
end

while true do
	local snap = State.get()
	if snap and not snap.tutorialDone and (snap.tutorial or 0) == 0 and not introPlayed then
		task.spawn(playIntroCamera)
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local point, promptKey = targetAndKey()
	if promptKey then
		msgLabel.Text = Strings.t(promptKey)
		onbGui.Enabled = true
	else
		onbGui.Enabled = false
	end

	if root and point then
		if not start or start.Parent ~= root then
			local new = Instance.new("Attachment")
			new.Parent = root
			start = new
			beam.Attachment0 = start
		end
		goal.WorldPosition = point + Vector3.new(0, 0.5, 0)
		beam.Enabled = true
	else
		beam.Enabled = false
	end
	task.wait(0.25)
end
