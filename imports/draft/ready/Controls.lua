--!strict
-- StarterPlayerScripts.SeedHunt.Controls
-- CC-1l: Ekstensi kontrol gamepad (ContextActionService) tanpa menduplikasi MouseButton1/Touch/ButtonR2 di Garden.client.lua atau ButtonB di Shop.client.lua.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Soil = require(Shared:WaitForChild("Soil")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local plantRemote = Remotes:WaitForChild("Plant") :: RemoteFunction
local harvestRemote = Remotes:WaitForChild("Harvest") :: RemoteFunction
local sellRemote = Remotes:WaitForChild("Sell") :: RemoteFunction

local player = Players.LocalPlayer

local ACTION_PLANT = "SeedHunt_GamepadPlant"
local ACTION_HARVEST = "SeedHunt_GamepadHarvest"
local ACTION_STALL = "SeedHunt_GamepadStall"

local HARVEST_RANGE = 8
local STALL_RANGE = 12

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local busy = false

local function isGamepadActive(): boolean
	return UserInputService:GetLastInputType().Name:match("^Gamepad") ~= nil and GuiService.SelectedObject == nil
end

local function getCharacterRoot(): BasePart?
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function aimAheadOnOwnSoil(): (number?, number?)
	local root = getCharacterRoot()
	local lahan = State.lahan()
	local soil = lahan and lahan:FindFirstChild("Soil")
	local base = lahan and lahan:FindFirstChild("Base")
	if not root or not lahan or not soil or not base or not base:IsA("BasePart") then
		return nil, nil
	end

	local exclude: { Instance } = {}
	if player.Character then
		table.insert(exclude, player.Character)
	end
	local clientPlants = workspace:FindFirstChild("ClientPlants")
	if clientPlants then
		table.insert(exclude, clientPlants)
	end
	rayParams.FilterDescendantsInstances = exclude

	local origin = root.Position + root.CFrame.LookVector * 4 + Vector3.yAxis * 5
	local hit = workspace:Raycast(origin, Vector3.yAxis * -30, rayParams)
	if not hit or not hit.Instance:IsDescendantOf(soil) then
		return nil, nil
	end
	local localPt = base.CFrame:PointToObjectSpace(hit.Position)
	return Soil.round(localPt.X), Soil.round(localPt.Z)
end

local function findNearestRipePlantId(): number?
	local root = getCharacterRoot()
	local lahan = State.lahan()
	local base = lahan and lahan:FindFirstChild("Base")
	local plants = lahan and lahan:FindFirstChild("Plants")
	if not root or not lahan or not base or not base:IsA("BasePart") or not plants then
		return nil
	end

	local okRect, _, top = pcall(Soil.rects, lahan)
	if not okRect then
		return nil
	end

	local now = workspace:GetServerTimeNow()
	local bestId: number? = nil
	local bestDist = HARVEST_RANGE

	for _, plant in plants:GetChildren() do
		local id = tonumber(plant.Name)
		local t = plant:GetAttribute("t")
		local g = plant:GetAttribute("g")
		local x = plant:GetAttribute("x")
		local z = plant:GetAttribute("z")
		if id and typeof(t) == "number" and typeof(g) == "number" and g > 0 and typeof(x) == "number" and typeof(z) == "number" then
			if (now - t) >= g then
				local worldPos = Soil.world(lahan, top, x, z)
				local dist = (worldPos - root.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestId = id
				end
			end
		end
	end

	return bestId
end

local function onPlantAction(_name: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin or not isGamepadActive() then
		return Enum.ContextActionResult.Pass
	end
	local seedId = State.selected()
	local x, z = aimAheadOnOwnSoil()
	if not seedId or not x or not z or busy then
		-- Return Pass agar ButtonA tetap bisa dipakai untuk melompat saat tidak membidik tanah sendiri.
		return Enum.ContextActionResult.Pass
	end

	busy = true
	local called, ok, code = pcall(plantRemote.InvokeServer, plantRemote, x, z, seedId)
	busy = false
	if not called then
		State.toast("err_notready")
	elseif not ok then
		State.toast("err_" .. tostring(code))
	end
	return Enum.ContextActionResult.Sink
end

local function onHarvestAction(_name: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin or not isGamepadActive() or busy then
		return Enum.ContextActionResult.Pass
	end
	local plantId = findNearestRipePlantId()
	if not plantId then
		return Enum.ContextActionResult.Pass
	end

	busy = true
	local called, ok, code = pcall(harvestRemote.InvokeServer, harvestRemote, plantId)
	busy = false
	if not called then
		State.toast("err_notready")
	elseif not ok then
		State.toast("err_" .. tostring(code))
	end
	return Enum.ContextActionResult.Sink
end

-- ButtonY menghindari bentrok dengan ButtonX (panen / default ProximityPrompt).
local function onStallAction(_name: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin or not isGamepadActive() or busy then
		return Enum.ContextActionResult.Pass
	end
	local root = getCharacterRoot()
	local map = workspace:FindFirstChild("Map")
	if not root or not map then
		return Enum.ContextActionResult.Pass
	end

	local tokoCounter = map:FindFirstChild("Toko") and map.Toko:FindFirstChild("Counter")
	local lapakCounter = map:FindFirstChild("Lapak") and map.Lapak:FindFirstChild("Counter")
	local tokoDist = if tokoCounter and tokoCounter:IsA("BasePart") then (tokoCounter.Position - root.Position).Magnitude else math.huge
	local lapakDist = if lapakCounter and lapakCounter:IsA("BasePart") then (lapakCounter.Position - root.Position).Magnitude else math.huge

	if math.min(tokoDist, lapakDist) > STALL_RANGE then
		return Enum.ContextActionResult.Pass
	end

	if lapakDist <= tokoDist then
		busy = true
		local called, ok, result, mutated = pcall(sellRemote.InvokeServer, sellRemote)
		busy = false
		if not called then
			State.toast("err_notready")
		elseif ok and (mutated or 0) > 0 then
			State.toast("sell_mut", result, mutated)
		elseif ok then
			State.toast("sell_done", result)
		else
			State.toast("err_" .. tostring(result))
		end
		return Enum.ContextActionResult.Sink
	elseif tokoCounter then
		local prompt = tokoCounter:FindFirstChildWhichIsA("ProximityPrompt")
		if prompt then
			prompt:InputHoldBegin()
			task.defer(function()
				prompt:InputHoldEnd()
			end)
			return Enum.ContextActionResult.Sink
		end
	end

	return Enum.ContextActionResult.Pass
end

local Controls = {}

function Controls.bind(): ()
	ContextActionService:BindActionAtPriority(
		ACTION_PLANT,
		onPlantAction,
		false,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.ButtonA
	)
	ContextActionService:BindAction(ACTION_HARVEST, onHarvestAction, false, Enum.KeyCode.ButtonX)
	ContextActionService:BindAction(ACTION_STALL, onStallAction, false, Enum.KeyCode.ButtonY)
end

function Controls.unbind(): ()
	ContextActionService:UnbindAction(ACTION_PLANT)
	ContextActionService:UnbindAction(ACTION_HARVEST)
	ContextActionService:UnbindAction(ACTION_STALL)
end

do
	assert(Config.LahanCount >= 1 and HARVEST_RANGE > 0, "Controls config sanity check failed")
end

return Controls
