--!strict
-- imports/draft/ready/Onboarding.lua
-- CC-1i + CC-1j: Onboarding flow lengkap (Server + Client pair)
-- Mengextends existing `src/client/Onboarding.client.lua` (Beam panah) + `src/client/Hud.client.lua` (`hint` banner)
-- dan menambah `tutorialDone: boolean` + zoom kamera & highlight Pak Tani NPC.

-- ============================================================================
-- BAGIAN 1: SERVER PATCH (Data.lua + Remotes.lua + Main.server.lua / Garden.lua)
-- ============================================================================
--[[
-- 1. Di `src/server/Data.lua` -> `template()`:
		tutorial = 0,
		tutorialDone = false, -- CC-1i: deteksi first-time player
--    Dan di `migrate(d)`:
		if d.tutorialDone == nil then
			d.tutorialDone = (d.tutorial or 0) >= 4
		end

-- 2. Di `src/server/Remotes.lua` -> `Remotes.snapshot(player, data)`:
		tutorial = data.tutorial,
		tutorialDone = data.tutorialDone == true,

-- 3. Di `src/server/Remotes.lua` -> `Remotes.step(data, from)`:
		function Remotes.step(data: any, from: number)
			if data.tutorial == from then
				data.tutorial = from + 1
				if data.tutorial >= 4 then
					data.tutorialDone = true
				end
			end
		end

-- 4. Tambah RemoteFunction di `Shop.lua` / `Garden.lua` agar tombol "Lewati" di onboarding valid server-side:
		Remotes.handle("CompleteOnboarding", function(player, data)
			data.tutorial = 4
			data.tutorialDone = true
			Remotes.push(player)
			return true
		end)
]]

-- ============================================================================
-- BAGIAN 2: CLIENT SCRIPT (StarterPlayerScripts.SeedHunt.Onboarding.client.lua)
-- ============================================================================
-- Ganti/extend isi `src/client/Onboarding.client.lua` dengan script berikut.
-- Catatan: `Hud.client.lua` sudah menampilkan `hint` label (`tut_0`..`tut_3`) berdasarkan `snap.tutorial < 4`.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Soil = require(Shared:WaitForChild("Soil")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any

local player = Players.LocalPlayer

-- Beam panah existing (dipertahankan di Terrain agar aman dari StreamingEnabled)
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

local introPlayed = false
local pakTaniHighlight: Highlight? = nil

local function findPakTani(): Model?
	local map = workspace:FindFirstChild("Map")
	local npc = (map and map:FindFirstChild("PakTani")) or workspace:FindFirstChild("PakTani")
	return if npc and npc:IsA("Model") then npc else nil
end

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

-- Step intro sekali saat first-time player masuk: lock kamera ke Pak Tani / Lahan -> highlight -> bebaskan kamera.
local function playFirstTimeIntro(): ()
	if introPlayed then
		return
	end
	introPlayed = true

	local camera = workspace.CurrentCamera
	local lahan = State.lahan()
	local pakTani = findPakTani()
	local focusPos = if pakTani
		then pakTani:GetPivot().Position
		elseif lahan then lahan:GetPivot().Position
		else nil

	if pakTani then
		local hl = Instance.new("Highlight")
		hl.FillColor = Color3.fromHex("FFD23F")
		hl.OutlineColor = Color3.fromHex("FF9A3C")
		hl.FillTransparency = 0.65
		hl.Parent = pakTani
		pakTaniHighlight = hl
	end

	State.toast("tut_0")

	if camera and focusPos then
		local prevType = camera.CameraType
		camera.CameraType = Enum.CameraType.Scriptable
		local targetCf = CFrame.lookAt(focusPos + Vector3.new(0, 8, -14), focusPos + Vector3.new(0, 2, 0))
		local tween = TweenService:Create(camera, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = targetCf,
		})
		tween:Play()
		tween.Completed:Wait()
		task.wait(1.4)
		camera.CameraType = if prevType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else prevType
	end
end

-- Alur langkah: lahan/bibit (step 0) -> tanam & panen (step 1) -> lapak (step 2) -> toko (step 3) -> selesai (4)
local function target(): Vector3?
	local snap = State.get()
	if not snap or snap.tutorialDone then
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
	local snap = State.get()
	if snap and not snap.tutorialDone and not introPlayed then
		task.spawn(playFirstTimeIntro)
	end
	if snap and snap.tutorialDone and pakTaniHighlight then
		pakTaniHighlight:Destroy()
		pakTaniHighlight = nil
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local point = target()
	if root and point then
		if start == nil or start.Parent ~= root then
			local newAtt = Instance.new("Attachment")
			newAtt.Parent = root
			start = newAtt
			beam.Attachment0 = start
		end
		goal.WorldPosition = point + Vector3.new(0, 0.5, 0)
		beam.Enabled = true
	else
		beam.Enabled = false
	end
	local _ = Strings
	task.wait(0.25)
end
