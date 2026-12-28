--!strict
-- StarterPlayerScripts.SeedHunt.Controls: mengaktifkan Input Action System, ProximityPrompt, PreferredInput, & HighlightManager.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Soil = require(Shared:WaitForChild("Soil")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local Controls = require(script.Parent:WaitForChild("Controls")) :: any
local HighlightManager = require(script.Parent:WaitForChild("HighlightManager")) :: any
local MutationVisuals = require(script.Parent:WaitForChild("MutationVisuals")) :: any

local _keepRefs = { HighlightManager, MutationVisuals }
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local plantRemote = Remotes:WaitForChild("Plant") :: RemoteFunction
local harvestRemote = Remotes:WaitForChild("Harvest") :: RemoteFunction
local sellRemote = Remotes:WaitForChild("Sell") :: RemoteFunction

local player = Players.LocalPlayer

local function findNearestRipeId(): number?
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local lahan = State.lahan()
	local plants = lahan and lahan:FindFirstChild("Plants")
	if not (root and root:IsA("BasePart") and lahan and plants) then
		return nil
	end
	local okRect, _, top = pcall(Soil.rects, lahan)
	if not okRect then
		return nil
	end
	local now = workspace:GetServerTimeNow()
	local bestId: number? = nil
	local bestDist = 10
	for _, plant in plants:GetChildren() do
		local id = tonumber(plant.Name)
		local t = plant:GetAttribute("t")
		local g = plant:GetAttribute("g")
		local x = plant:GetAttribute("x")
		local z = plant:GetAttribute("z")
		if id and typeof(t) == "number" and typeof(g) == "number" and g > 0 and typeof(x) == "number" and typeof(z) == "number" then
			if (now - t) >= g then
				local dist = (Soil.world(lahan, top, x, z) - root.Position).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestId = id
				end
			end
		end
	end
	return bestId
end

local map = workspace:FindFirstChild("Map")
if map then
	local tokoCounter = map:FindFirstChild("Toko") and map.Toko:FindFirstChild("Counter")
	if tokoCounter and tokoCounter:IsA("BasePart") then
		Controls.ensurePrompt(tokoCounter, Strings.t("act_shop"), Strings.t("shop_title"), 16)
	end
	local lapakCounter = map:FindFirstChild("Lapak") and map.Lapak:FindFirstChild("Counter")
	if lapakCounter and lapakCounter:IsA("BasePart") then
		Controls.ensurePrompt(lapakCounter, Strings.t("act_sell"), Strings.t("sell_title"), 16)
	end
end

Controls.bind({
	getSelectedSeed = function()
		return State.selected()
	end,
	getLahan = function()
		return State.lahan()
	end,
	onPlantAt = function(x: number, z: number, seedId: string)
		local called, ok, code = pcall(plantRemote.InvokeServer, plantRemote, x, z, seedId)
		if not called then
			State.toast("err_notready")
		elseif not ok then
			State.toast("err_" .. tostring(code))
		end
	end,
	onHarvestNearest = function()
		local id = findNearestRipeId()
		if not id then return end
		local called, ok, code = pcall(harvestRemote.InvokeServer, harvestRemote, id)
		if not called then
			State.toast("err_notready")
		elseif not ok then
			State.toast("err_" .. tostring(code))
		end
	end,
	onInteractStall = function()
		local called, ok, res, mutated = pcall(sellRemote.InvokeServer, sellRemote)
		if not called then
			State.toast("err_notready")
		elseif ok and (mutated or 0) > 0 then
			State.toast("sell_mut", res, mutated)
		elseif ok then
			State.toast("sell_done", res)
		else
			State.toast("err_" .. tostring(res))
		end
	end,
	onPreferredInputChanged = function(mode: Enum.PreferredInput)
		player:SetAttribute("PreferredInput", mode.Name)
	end,
})
