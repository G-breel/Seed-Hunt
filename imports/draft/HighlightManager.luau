--!strict
-- imports/draft/HighlightManager.luau
-- Draft pengelola Highlight client-side (batas keras Roblox <= 31 Highlight per client) (AG-D17).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

local Players = game:GetService("Players")

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type HighlightMode = "hover" | "selected"

type PoolEntry = {
	highlight: Highlight,
	adornee: Instance?,
	mode: HighlightMode?,
}

local HighlightManager = {}

HighlightManager.MAX_HIGHLIGHTS = 31
HighlightManager.COLORS = {
	hover = Color3.fromHex("4CAF50"),
	selected = Color3.fromHex("FFD23F"),
}

local pool: { PoolEntry } = {}
local hoverTarget: Instance? = nil
local selectedTargets: { [Instance]: boolean } = {}
local container: Folder? = nil

local function getContainer(): Folder
	if container and container.Parent then
		return container
	end
	local folder = Instance.new("Folder")
	folder.Name = "_SeedHuntHighlights"
	folder.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	container = folder
	return folder
end

local function ensurePool(): ()
	if #pool > 0 then
		return
	end
	local parent = getContainer()
	for i = 1, HighlightManager.MAX_HIGHLIGHTS do
		local hl = Instance.new("Highlight")
		hl.Name = "PoolHL_" .. tostring(i)
		hl.FillTransparency = 0.85
		hl.OutlineTransparency = 0
		hl.Enabled = false
		hl.Parent = parent
		table.insert(pool, { highlight = hl, adornee = nil, mode = nil })
	end
end

local function getInstancePosition(inst: Instance): Vector3?
	if inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		return inst:GetPivot().Position
	end
	return nil
end

local function cameraPosition(): Vector3
	local cam = workspace.CurrentCamera
	return if cam then cam.CFrame.Position else Vector3.zero
end

local function refreshPool(): ()
	ensurePool()
	local origin = cameraPosition()

	local desired: { { inst: Instance, mode: HighlightMode, priority: number, dist: number } } = {}
	for inst in selectedTargets do
		if inst.Parent then
			local pos = getInstancePosition(inst)
			local dist = if pos then (pos - origin).Magnitude else 9999
			table.insert(desired, { inst = inst, mode = "selected", priority = 2, dist = dist })
		else
			selectedTargets[inst] = nil
		end
	end

	if hoverTarget and hoverTarget.Parent and not selectedTargets[hoverTarget] then
		local pos = getInstancePosition(hoverTarget)
		local dist = if pos then (pos - origin).Magnitude else 9999
		table.insert(desired, { inst = hoverTarget, mode = "hover", priority = 1, dist = dist })
	end

	table.sort(desired, function(a, b)
		if a.priority ~= b.priority then
			return a.priority > b.priority
		end
		return a.dist < b.dist
	end)

	for i = 1, HighlightManager.MAX_HIGHLIGHTS do
		local slot = pool[i]
		local item = desired[i]
		if item then
			slot.adornee = item.inst
			slot.mode = item.mode
			slot.highlight.Adornee = item.inst
			slot.highlight.OutlineColor = HighlightManager.COLORS[item.mode]
			slot.highlight.FillColor = HighlightManager.COLORS[item.mode]
			slot.highlight.Enabled = true
		else
			slot.adornee = nil
			slot.mode = nil
			slot.highlight.Adornee = nil
			slot.highlight.Enabled = false
		end
	end
end

function HighlightManager.setHover(instance: Instance?): ()
	hoverTarget = instance
	refreshPool()
end

function HighlightManager.setSelected(instance: Instance?, isSelected: boolean?): ()
	if not instance then
		table.clear(selectedTargets)
	elseif isSelected == false then
		selectedTargets[instance] = nil
	else
		selectedTargets[instance] = true
	end
	refreshPool()
end

function HighlightManager.clearAll(): ()
	hoverTarget = nil
	table.clear(selectedTargets)
	for _, slot in pool do
		slot.adornee = nil
		slot.mode = nil
		slot.highlight.Adornee = nil
		slot.highlight.Enabled = false
	end
end

do
	assert(HighlightManager.MAX_HIGHLIGHTS == 31, "Roblox highlight limit must stay <= 31")
end

return HighlightManager
