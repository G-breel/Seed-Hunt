--!strict
-- imports/draft/Controls.luau
-- Kontrol lintas perangkat Fase 1:
-- 1) Input Action System (InputContext + InputAction + InputBinding) untuk Gamepad, Keyboard/Mouse, dan Touch
-- 2) UserInputService.PreferredInput untuk penyesuaian prompt UI
-- 3) ProximityPrompt untuk lahan & toko/lapak + tap-to-plant pointer raycast
-- Catatan Studio: User perlu menyetel Workspace.PlayerScriptsUseInputActionSystem = Enum.RolloutState.Enabled.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Soil = if Shared and Shared:FindFirstChild("Soil") then require((Shared :: any).Soil) else nil

local player = Players.LocalPlayer

export type ControlsCallbacks = {
	getSelectedSeed: () -> string?,
	getLahan: () -> Model?,
	onPlantAt: (x: number, z: number, seedId: string) -> (),
	onHarvestNearest: () -> (),
	onInteractStall: () -> (),
	onPromptTriggered: ((prompt: ProximityPrompt) -> ())?,
	onPreferredInputChanged: ((mode: Enum.PreferredInput) -> ())?,
}

local Controls = {}

local activeContext: InputContext? = nil
local connections: { RBXScriptConnection } = {}
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function ensureAction(
	context: InputContext,
	name: string,
	actionType: Enum.InputActionType,
	bindings: { { name: string, keyCode: Enum.KeyCode } }
): InputAction
	local existing = context:FindFirstChild(name)
	local action = if existing and existing:IsA("InputAction") then existing else Instance.new("InputAction")
	action.Name = name
	action.Type = actionType
	action.Parent = context

	for _, b in bindings do
		if not action:FindFirstChild(b.name) then
			local binding = Instance.new("InputBinding")
			binding.Name = b.name
			binding.KeyCode = b.keyCode
			binding.Parent = action
		end
	end
	return action
end

local function raycastOwnSoil(viewportPos: Vector2, lahan: Model?): (number?, number?)
	local camera = workspace.CurrentCamera
	local soil = lahan and lahan:FindFirstChild("Soil")
	local base = lahan and lahan:FindFirstChild("Base")
	if not camera or not lahan or not soil or not base or not base:IsA("BasePart") or not Soil then
		return nil, nil
	end

	local exclude: { Instance } = {}
	if player and player.Character then
		table.insert(exclude, player.Character)
	end
	local clientPlants = workspace:FindFirstChild("ClientPlants")
	if clientPlants then
		table.insert(exclude, clientPlants)
	end
	rayParams.FilterDescendantsInstances = exclude

	local unitRay = camera:ViewportPointToRay(viewportPos.X, viewportPos.Y)
	local hit = workspace:Raycast(unitRay.Origin, unitRay.Direction * 180, rayParams)
	if not hit or not hit.Instance:IsDescendantOf(soil) then
		return nil, nil
	end
	local localPt = base.CFrame:PointToObjectSpace(hit.Position)
	return Soil.round(localPt.X), Soil.round(localPt.Z)
end

local function aimAheadOnSoil(lahan: Model?): (number?, number?)
	local char = player and player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local soil = lahan and lahan:FindFirstChild("Soil")
	local base = lahan and lahan:FindFirstChild("Base")
	if not root or not root:IsA("BasePart") or not lahan or not soil or not base or not base:IsA("BasePart") or not Soil then
		return nil, nil
	end
	rayParams.FilterDescendantsInstances = { char :: Instance }
	local origin = root.Position + root.CFrame.LookVector * 4 + Vector3.yAxis * 5
	local hit = workspace:Raycast(origin, Vector3.yAxis * -30, rayParams)
	if not hit or not hit.Instance:IsDescendantOf(soil) then
		return nil, nil
	end
	local localPt = base.CFrame:PointToObjectSpace(hit.Position)
	return Soil.round(localPt.X), Soil.round(localPt.Z)
end

-- Buat ProximityPrompt standar untuk lahan, toko bibit, atau lapak jual.
function Controls.ensurePrompt(targetPart: BasePart, actionText: string, objectText: string, distance: number?): ProximityPrompt
	local existing = targetPart:FindFirstChildWhichIsA("ProximityPrompt")
	if existing then
		existing.ActionText = actionText
		existing.ObjectText = objectText
		return existing
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.MaxActivationDistance = distance or 14
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.Parent = targetPart
	return prompt
end

function Controls.bind(callbacks: ControlsCallbacks): ()
	Controls.unbind()

	local inputsFolder = ReplicatedStorage:FindFirstChild("Inputs")
	if not inputsFolder then
		local f = Instance.new("Folder")
		f.Name = "Inputs"
		f.Parent = ReplicatedStorage
		inputsFolder = f
	end

	local existingCtx = (inputsFolder :: Instance):FindFirstChild("PlayContext")
	local context = if existingCtx and existingCtx:IsA("InputContext") then existingCtx else Instance.new("InputContext")
	context.Name = "PlayContext"
	context.Enabled = true
	context.Parent = inputsFolder
	activeContext = context

	local plantAction = ensureAction(context, "PlantAction", Enum.InputActionType.Bool, {
		{ name = "KeyboardBinding", keyCode = Enum.KeyCode.E },
		{ name = "GamepadBinding", keyCode = Enum.KeyCode.ButtonA },
	})
	local harvestAction = ensureAction(context, "HarvestAction", Enum.InputActionType.Bool, {
		{ name = "KeyboardBinding", keyCode = Enum.KeyCode.F },
		{ name = "GamepadBinding", keyCode = Enum.KeyCode.ButtonX },
	})
	local stallAction = ensureAction(context, "StallAction", Enum.InputActionType.Bool, {
		{ name = "KeyboardBinding", keyCode = Enum.KeyCode.G },
		{ name = "GamepadBinding", keyCode = Enum.KeyCode.ButtonY },
	})
	local tapPlantAction = ensureAction(context, "TapPlantAction", Enum.InputActionType.Bool, {
		{ name = "MouseBinding", keyCode = Enum.KeyCode.MouseLeftButton },
		{ name = "TouchBinding", keyCode = Enum.KeyCode.Touch },
	})
	local pointerPosAction = ensureAction(context, "PointerPos", Enum.InputActionType.ViewportPosition, {
		{ name = "MousePosBinding", keyCode = Enum.KeyCode.MousePosition },
		{ name = "TouchPosBinding", keyCode = Enum.KeyCode.Touch },
	})

	table.insert(connections, plantAction.Pressed:Connect(function()
		local seedId = callbacks.getSelectedSeed()
		if not seedId then return end
		local x, z = aimAheadOnSoil(callbacks.getLahan())
		if x and z then
			callbacks.onPlantAt(x, z, seedId)
		end
	end))

	table.insert(connections, tapPlantAction.Pressed:Connect(function()
		local seedId = callbacks.getSelectedSeed()
		if not seedId then return end
		local posState = pointerPosAction:GetState()
		if typeof(posState) == "Vector2" then
			local x, z = raycastOwnSoil(posState, callbacks.getLahan())
			if x and z then
				callbacks.onPlantAt(x, z, seedId)
			end
		end
	end))

	table.insert(connections, harvestAction.Pressed:Connect(callbacks.onHarvestNearest))
	table.insert(connections, stallAction.Pressed:Connect(callbacks.onInteractStall))

	if callbacks.onPromptTriggered then
		local onTriggered = callbacks.onPromptTriggered
		table.insert(connections, ProximityPromptService.PromptTriggered:Connect(function(prompt, triggerPlayer)
			if triggerPlayer == player then
				onTriggered(prompt)
			end
		end))
	end

	if callbacks.onPreferredInputChanged then
		local onInputChanged = callbacks.onPreferredInputChanged
		onInputChanged(UserInputService.PreferredInput)
		table.insert(connections, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			onInputChanged(UserInputService.PreferredInput)
		end))
	end
end

function Controls.unbind(): ()
	for _, conn in connections do
		conn:Disconnect()
	end
	table.clear(connections)
	if activeContext then
		activeContext.Enabled = false
	end
end

do
	assert(typeof(Controls.bind) == "function" and typeof(Controls.ensurePrompt) == "function", "Controls exports missing")
end

return Controls
