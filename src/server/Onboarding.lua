--!strict
-- imports/draft/Onboarding.luau
-- State machine onboarding 2 tahap (server/shared logic + camera/beam target helper; UI tetap diurus CC).
-- Kunci teks berasal dari imports/chatgpt-strings-onboarding-20261227.md (tanpa teks dialog hardcoded).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Soil = if Shared and Shared:FindFirstChild("Soil") then require((Shared :: any).Soil) else nil

export type OnboardingProfile = {
	onboarding: number?,
}

export type StepDef = {
	step: number,
	stage: number, -- 1 = masuk & dapat lahan & bibit gratis, 2 = tanam & panen 30 dtk & lapak & toko
	promptKey: string,
	targetKind: "lahan" | "wortel" | "soil" | "plant" | "lapak" | "toko",
}

local Onboarding = {}

Onboarding.DONE_STEP = 6
Onboarding.GROW_WAIT_SECONDS = 30

Onboarding.Steps = {
	[0] = { step = 0, stage = 1, promptKey = "on_welcome", targetKind = "lahan" },
	[1] = { step = 1, stage = 1, promptKey = "on_plot", targetKind = "wortel" },
	[2] = { step = 2, stage = 2, promptKey = "on_plant", targetKind = "soil" },
	[3] = { step = 3, stage = 2, promptKey = "on_grow", targetKind = "plant" },
	[4] = { step = 4, stage = 2, promptKey = "on_harvest", targetKind = "plant" },
	[5] = { step = 5, stage = 2, promptKey = "on_sell", targetKind = "lapak" },
} :: { [number]: StepDef }

-- Key lanjutan setelah jual hasil panen (on_buy_again -> DONE_STEP)
Onboarding.Stage2ShopKey = "on_buy_again"

local function readData(profile: any): OnboardingProfile?
	if typeof(profile) ~= "table" then
		return nil
	end
	return if typeof(profile.Data) == "table" then profile.Data else profile
end

function Onboarding.getStep(profile: any): number
	local data = readData(profile)
	if not data then
		return 0
	end
	local step = data.onboarding
	if typeof(step) ~= "number" or step ~= step then
		return 0
	end
	return math.clamp(math.floor(step), 0, Onboarding.DONE_STEP)
end

function Onboarding.isDone(profile: any): boolean
	return Onboarding.getStep(profile) >= Onboarding.DONE_STEP
end

function Onboarding.getStepDef(step: number): StepDef?
	return Onboarding.Steps[step]
end

function Onboarding.getPromptKey(step: number): string?
	local def = Onboarding.Steps[step]
	if def then
		return def.promptKey
	end
	if step == Onboarding.DONE_STEP then
		return nil
	end
	return Onboarding.Stage2ShopKey
end

-- Majukan progres di server & simpan ke profile.Data.onboarding.
function Onboarding.advance(player: Player?, step: number, profileOverride: any?): (boolean, number)
	local targetStep = math.clamp(math.floor(step), 0, Onboarding.DONE_STEP)
	local profile = profileOverride
	if not profile and player and RunService:IsServer() then
		local serverFolder = game:GetService("ServerScriptService"):FindFirstChild("SeedHunt")
		local dataMod = serverFolder and serverFolder:FindFirstChild("Data")
		if dataMod then
			local Data = require(dataMod :: ModuleScript) :: any
			profile = Data.get(player)
		end
	end

	local data = readData(profile)
	if not data then
		return false, 0
	end

	local current = Onboarding.getStep(data)
	if current >= Onboarding.DONE_STEP then
		return false, current
	end
	if targetStep <= current then
		return false, current
	end

	data.onboarding = targetStep
	if player and player.Parent then
		player:SetAttribute("onboardingStep", targetStep)
	end
	return true, targetStep
end

-- Tahap 1 client helper: zoom kamera ke lahan/Pak Tani saat baru masuk, skip jika sudah selesai.
function Onboarding.playStage1CameraZoom(lahan: Model?): boolean
	if not RunService:IsClient() then
		return false
	end
	local player = Players.LocalPlayer
	if not player then
		return false
	end
	local step = player:GetAttribute("onboardingStep")
	if typeof(step) == "number" and step >= Onboarding.DONE_STEP then
		return false
	end

	local camera = workspace.CurrentCamera
	local map = workspace:FindFirstChild("Map")
	local pakTani = (map and map:FindFirstChild("PakTani")) or workspace:FindFirstChild("PakTani")
	local focus = if pakTani and pakTani:IsA("Model")
		then pakTani:GetPivot().Position
		elseif lahan then lahan:GetPivot().Position
		else nil
	if not camera or not focus then
		return false
	end

	local prevType = camera.CameraType
	camera.CameraType = Enum.CameraType.Scriptable
	local cf = CFrame.lookAt(focus + Vector3.new(0, 8, -14), focus + Vector3.new(0, 2, 0))
	local tween = TweenService:Create(camera, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = cf })
	tween:Play()
	tween.Completed:Wait()
	task.wait(1.2)
	camera.CameraType = if prevType == Enum.CameraType.Scriptable then Enum.CameraType.Custom else prevType
	return true
end

-- Helper posisi panah Beam di client untuk Tahap 1 & Tahap 2.
function Onboarding.getTargetPosition(step: number, lahan: Model?): Vector3?
	local def = Onboarding.Steps[step]
	if not def then
		return nil
	end
	local map = workspace:FindFirstChild("Map")
	if def.targetKind == "lahan" and lahan then
		return lahan:GetPivot().Position
	elseif def.targetKind == "soil" and lahan then
		local soil = lahan:FindFirstChild("Soil")
		local part = soil and soil:FindFirstChildWhichIsA("BasePart")
		return if part then part.Position + Vector3.yAxis * (part.Size.Y * 0.5) else nil
	elseif def.targetKind == "plant" and lahan and Soil then
		local plants = lahan:FindFirstChild("Plants")
		local first = plants and plants:GetChildren()[1]
		if first then
			local x, z = first:GetAttribute("x"), first:GetAttribute("z")
			local ok, _, top = pcall(Soil.rects, lahan)
			if ok and typeof(x) == "number" and typeof(z) == "number" then
				return Soil.world(lahan, top, x, z)
			end
		end
	elseif def.targetKind == "lapak" and map then
		local counter = map:FindFirstChild("Lapak") and map.Lapak:FindFirstChild("Counter")
		return if counter and counter:IsA("BasePart") then counter.Position else nil
	elseif (def.targetKind == "toko" or def.targetKind == "wortel") and map then
		local counter = map:FindFirstChild("Toko") and map.Toko:FindFirstChild("Counter")
		return if counter and counter:IsA("BasePart") then counter.Position else nil
	end
	return nil
end

do
	local mock = { Data = { onboarding = 0 } }
	assert(Onboarding.getStep(mock) == 0 and not Onboarding.isDone(mock), "Initial onboarding state failed")
	local ok1, s1 = Onboarding.advance(nil, 2, mock)
	assert(ok1 and s1 == 2 and mock.Data.onboarding == 2, "Onboarding advance failed")
	local okBack, sBack = Onboarding.advance(nil, 1, mock)
	assert(not okBack and sBack == 2, "Onboarding must not move backwards")
	local okDone, sDone = Onboarding.advance(nil, Onboarding.DONE_STEP, mock)
	assert(okDone and sDone == Onboarding.DONE_STEP and Onboarding.isDone(mock), "Onboarding done state failed")
	assert(Onboarding.getPromptKey(0) == "on_welcome", "Prompt key lookup failed")
end

return Onboarding
