--!strict
-- Panah tutorial: Beam dari pemain ke tujuan sesuai snapshot.tutorial.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Soil = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Soil")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any

local player = Players.LocalPlayer

-- Ujung panah ditaruh di Terrain supaya tidak ikut hilang saat tujuan di-stream keluar.
local goal = Instance.new("Attachment")
goal.Name = "TutorialGoal"
goal.Parent = workspace.Terrain

local start = Instance.new("Attachment")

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

local function firstPlant(): Vector3?
	local lahan = State.lahan()
	local plants = lahan and lahan:FindFirstChild("Plants")
	if not lahan or not plants or not lahan:FindFirstChild("Base") then
		return nil
	end
	local first: Instance? = nil
	for _, plant in plants:GetChildren() do
		if not first or (tonumber(plant.Name) or math.huge) < (tonumber(first.Name) or math.huge) then
			first = plant
		end
	end
	if not first then
		return nil
	end
	local x, z = first:GetAttribute("x"), first:GetAttribute("z")
	local ok, _, top = pcall(Soil.rects, lahan)
	if not ok or typeof(x) ~= "number" or typeof(z) ~= "number" then
		return nil
	end
	return Soil.world(lahan, top, x, z)
end

local function target(): Vector3?
	local snap = State.get()
	if not snap then
		return nil
	end
	local step = snap.tutorial
	if step == 0 then
		return if State.selected() then soilCentre() else counter("Toko")
	elseif step == 1 then
		return firstPlant()
	elseif step == 2 then
		return counter("Lapak")
	elseif step == 3 then
		return counter("Toko")
	end
	return nil
end

while true do
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local point = target()
	if root and point then
		-- karakter baru setelah respawn membawa attachment lama ikut hancur
		if start.Parent ~= root then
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
