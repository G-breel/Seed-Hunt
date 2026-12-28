--!strict
-- imports/draft/MutationVisuals.luau
-- Draft visual mutasi tanaman sisi Client (warna, scale, dan ParticleEmitter) (AG-D16).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type MutationVisualSpec = {
	id: string,
	tint: Color3,
	sizeScale: number?,
	material: Enum.Material?,
	particleColor: Color3?,
	rate: number?,
}

local MutationVisuals = {}

MutationVisuals.Specs = {
	Gigantisme = { id = "Gigantisme", tint = Color3.fromRGB(165, 225, 130), sizeScale = 1.5 },
	Kerdil = { id = "Kerdil", tint = Color3.fromRGB(185, 220, 175), sizeScale = 0.6 },
	Bercahaya = { id = "Bercahaya", tint = Color3.fromHex("FFF59D"), material = Enum.Material.Neon, particleColor = Color3.fromHex("FFF176"), rate = 8 },
	Beracun = { id = "Beracun", tint = Color3.fromHex("76FF03"), particleColor = Color3.fromHex("64DD17"), rate = 10 },
	Kristal = { id = "Kristal", tint = Color3.fromHex("B2EBF2"), material = Enum.Material.Glass, particleColor = Color3.fromHex("80DEEA"), rate = 6 },
	Api = { id = "Api", tint = Color3.fromHex("FF7043"), particleColor = Color3.fromHex("FF5722"), rate = 14 },
	Es = { id = "Es", tint = Color3.fromHex("A8E6FF"), material = Enum.Material.Ice, particleColor = Color3.fromHex("81D4FA"), rate = 8 },
	Emas = { id = "Emas", tint = Color3.fromHex("FFD23F"), material = Enum.Material.SmoothPlastic, particleColor = Color3.fromHex("FFD700"), rate = 10 },
	Bayangan = { id = "Bayangan", tint = Color3.fromHex("263238"), particleColor = Color3.fromHex("B71C1C"), rate = 9 },
	Pelangi = { id = "Pelangi", tint = Color3.fromHex("FF66CC"), particleColor = Color3.fromHex("FFD23F"), rate = 16 },
} :: { [string]: MutationVisualSpec }

local VISUAL_TAG = "_SeedHuntMutVisual"

local function ensureEmitter(part: BasePart, spec: MutationVisualSpec): ()
	if not spec.particleColor then
		return
	end
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = VISUAL_TAG .. "_" .. spec.id
	emitter.Color = ColorSequence.new(spec.particleColor)
	emitter.Rate = spec.rate or 8
	emitter.Lifetime = NumberRange.new(0.8, 1.4)
	emitter.Speed = NumberRange.new(0.6, 1.6)
	emitter.Size = NumberSequence.new(0.25, 0)
	emitter:SetAttribute(VISUAL_TAG, true)
	emitter.Parent = part
end

function MutationVisuals.removeVisuals(model: Model): ()
	local origScale = model:GetAttribute(VISUAL_TAG .. "_OrigScale")
	if typeof(origScale) == "number" and origScale > 0 then
		model:ScaleTo(origScale)
		model:SetAttribute(VISUAL_TAG .. "_OrigScale", nil)
	end

	for _, desc in model:GetDescendants() do
		if desc:GetAttribute(VISUAL_TAG) then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			local origColor = desc:GetAttribute(VISUAL_TAG .. "_Color")
			if typeof(origColor) == "Color3" then
				desc.Color = origColor
				desc:SetAttribute(VISUAL_TAG .. "_Color", nil)
			end
			local origMat = desc:GetAttribute(VISUAL_TAG .. "_Material")
			if typeof(origMat) == "string" then
				local ok, matEnum = pcall(function()
					return (Enum.Material :: any)[origMat]
				end)
				if ok and typeof(matEnum) == "EnumItem" then
					desc.Material = matEnum :: Enum.Material
				end
				desc:SetAttribute(VISUAL_TAG .. "_Material", nil)
			end
		end
	end
end

function MutationVisuals.applyVisuals(model: Model, mutations: { string }): ()
	MutationVisuals.removeVisuals(model)
	if #mutations == 0 then
		return
	end

	local scaleMult = 1.0
	local primaryTint: Color3? = nil
	local primaryMat: Enum.Material? = nil
	local particleSpecs: { MutationVisualSpec } = {}

	for _, mutId in mutations do
		local spec = MutationVisuals.Specs[mutId]
		if spec then
			if spec.sizeScale then
				scaleMult *= spec.sizeScale
			end
			primaryTint = spec.tint
			if spec.material then
				primaryMat = spec.material
			end
			if spec.particleColor then
				table.insert(particleSpecs, spec)
			end
		end
	end

	if scaleMult ~= 1.0 then
		model:SetAttribute(VISUAL_TAG .. "_OrigScale", model:GetScale())
		model:ScaleTo(math.clamp(scaleMult, 0.4, 2.5))
	end

	local targetPart: BasePart? = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	for _, desc in model:GetDescendants() do
		if desc:IsA("BasePart") then
			if primaryTint then
				desc:SetAttribute(VISUAL_TAG .. "_Color", desc.Color)
				desc.Color = desc.Color:Lerp(primaryTint, 0.6)
			end
			if primaryMat then
				desc:SetAttribute(VISUAL_TAG .. "_Material", desc.Material.Name)
				desc.Material = primaryMat
			end
		end
	end

	if targetPart then
		for _, spec in particleSpecs do
			ensureEmitter(targetPart, spec)
		end
	end
end

do
	local count = 0
	for _ in MutationVisuals.Specs do
		count += 1
	end
	assert(count == 10, "MutationVisuals must cover all 10 mutations")
end

return MutationVisuals
