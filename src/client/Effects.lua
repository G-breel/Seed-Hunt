--!strict
-- Efek klien murni: reveal mutasi dan suasana cuaca. Tidak menyentuh data game.
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any

local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local Effects = {}

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local instance = Instance.new(class) :: any
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end

local function tween(instance: Instance, seconds: number, goal: { [string]: any }, reverses: boolean?): Tween
	local t = TweenService:Create(instance, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, reverses == true), goal)
	t:Play()
	return t
end

local popping: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function pop(model: Model)
	if popping[model] then
		return
	end
	popping[model] = true
	local base = model:GetScale()
	local value = make("NumberValue", { Value = 1 }, model)
	value.Changed:Connect(function(v: number)
		if model.Parent then
			model:ScaleTo(base * v)
		end
	end)
	tween(value, 0.175, { Value = 1.25 }, true).Completed:Connect(function()
		popping[model] = nil
		if model.Parent then
			model:ScaleTo(base)
		end
		value:Destroy()
	end)
end

local sounds: { [string]: Sound } = {}

local function play(name: string)
	local id = Config.Sounds[name]
	if not id or id == "" then
		return
	end
	sounds[name] = sounds[name] or make("Sound", { SoundId = id })
	SoundService:PlayLocalSound(sounds[name])
end

local shakeUntil = 0
local shaking = false

local function shake()
	shakeUntil = os.clock() + 0.3
	if shaking then
		return
	end
	shaking = true
	RunService:BindToRenderStep("SeedShake", Enum.RenderPriority.Camera.Value + 1, function()
		local camera = workspace.CurrentCamera
		if os.clock() >= shakeUntil or not camera then
			shaking = false
			RunService:UnbindFromRenderStep("SeedShake")
			return
		end
		camera.CFrame *= CFrame.new((math.random() - 0.5) * 0.3, (math.random() - 0.5) * 0.3, 0)
	end)
end

function Effects.reveal(model: Model?, position: Vector3, mutIds: { string }, rare: boolean, band: string?)
	if model then
		pop(model)
	end
	local top: string? = nil
	for _, id in Config.MutOrder do
		if table.find(mutIds, id) then
			top = id
		end
	end
	local mutation = if top then Config.Mutations[top] else nil
	local color: Color3 = mutation and mutation.color or Color3.fromHex("FFD23F")

	local attachment = make("Attachment", {}, workspace.Terrain)
	attachment.WorldPosition = position + Vector3.yAxis
	local emitter = make("ParticleEmitter", {
		Enabled = false,
		Rate = 25,
		Texture = SPARKLE,
		Color = ColorSequence.new(color),
		Size = NumberSequence.new(0.6),
		Lifetime = NumberRange.new(0.6, 1),
		Speed = NumberRange.new(4, 8),
		SpreadAngle = Vector2.new(180, 180),
	}, attachment)
	emitter:Emit(if rare then 60 else 25)
	if rare then
		emitter.Enabled = true
		task.delay(1.5, function()
			emitter.Enabled = false
		end)
		shake()
	end
	Debris:AddItem(attachment, if rare then 3 else 2)

	local text: string? = nil
	if top then
		text = Strings.t("mut_label", string.upper(Strings.t("mut_" .. top)), mutation.mult)
	elseif band and band ~= "N" then
		text = string.upper(Strings.t("band_" .. band)) .. "!"
	end
	if text then
		local gui = make("BillboardGui", {
			Adornee = attachment,
			AlwaysOnTop = true,
			MaxDistance = 80,
			Size = UDim2.fromOffset(220, 40),
			StudsOffsetWorldSpace = Vector3.new(0, 2, 0),
		}, attachment)
		local label = make("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.FredokaOne,
			TextSize = 28,
			TextColor3 = color,
			Text = text,
		}, gui)
		local stroke = make("UIStroke", { Color = Color3.fromRGB(30, 25, 35), Thickness = 2 }, label)
		tween(gui, 1.5, { StudsOffsetWorldSpace = Vector3.new(0, 6, 0) })
		local fade = TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(label, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(stroke, fade, { Transparency = 1 }):Play()
	end
	play(if rare then "rare" else "mut")
end

local function effectPart(props: { [string]: any }): Part
	local part = make("Part", {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
	}) :: Part
	for key, value in props do
		(part :: any)[key] = value
	end
	part.Parent = workspace
	return part
end

-- Texture "" + Squash: garis hujan, bukan glitter.
local RAIN = { Texture = "", Rate = 300, Speed = NumberRange.new(60, 80), Lifetime = NumberRange.new(0.6, 0.9), Size = NumberSequence.new(0.08), Squash = NumberSequence.new(3), Orientation = Enum.ParticleOrientation.VelocityParallel, Transparency = NumberSequence.new(0.2), LightEmission = 0.3, Color = ColorSequence.new(Color3.fromHex("BFE6FF")) }
local SNOW = { Rate = 80, Speed = NumberRange.new(6, 10), Lifetime = NumberRange.new(4, 6), Size = NumberSequence.new(0.25), Color = ColorSequence.new(Color3.new(1, 1, 1)) }

-- bright = pengali Brightness, sisanya warna Lighting selama cuaca.
local WEATHER: { [string]: any } = {
	Hujan = { fall = RAIN, bright = 0.6, haze = 0.15, ambient = Color3.fromRGB(90, 100, 115) },
	Badai = { fall = RAIN, bright = 0.45, haze = 0.22, ambient = Color3.fromRGB(70, 75, 95), flash = true },
	Salju = { fall = SNOW, bright = 0.9, haze = 0.12, shift = Color3.fromRGB(150, 200, 255) },
	Meteor = { bright = 0.7, haze = 0.1, ambient = Color3.fromRGB(120, 80, 160), shift = Color3.fromRGB(170, 90, 255), meteor = true },
}

local function meteor()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local start = camera.CFrame.Position + Vector3.new(math.random(-60, 60), 50, math.random(-60, 60))
	local goal = start + Vector3.new(30, -45, 10)
	local streak = effectPart({
		Material = Enum.Material.Neon,
		Color = Color3.fromHex("A259FF"),
		Size = Vector3.new(0.4, 0.4, 7),
		CFrame = CFrame.lookAt(start, goal),
	})
	tween(streak, 1, { Position = goal, Transparency = 1 })
	Debris:AddItem(streak, 1.1)
end

function Effects.weatherLoop()
	local original = { Brightness = Lighting.Brightness, OutdoorAmbient = Lighting.OutdoorAmbient, ColorShift_Top = Lighting.ColorShift_Top }
	local existing = Lighting:FindFirstChildOfClass("Atmosphere")
	local density = if existing then existing.Density else 0
	local own: Atmosphere? = nil

	local current = ""
	local cloud: Part? = nil
	local nextEvent = 0

	while true do
		local attribute = ReplicatedStorage:GetAttribute("weather")
		local id = if typeof(attribute) == "string" and WEATHER[attribute] then attribute else ""
		if id ~= current then
			current = id
			local look = WEATHER[id]
			if cloud then
				local emitter = cloud:FindFirstChildOfClass("ParticleEmitter")
				if emitter then
					emitter.Enabled = false
				end
				Debris:AddItem(cloud, 6) -- biarkan partikel terakhir jatuh
				cloud = nil
			end
			if look and look.fall then
				cloud = effectPart({ Name = "Cuaca", Transparency = 1, Size = Vector3.new(80, 1, 80) })
				local emitter = make("ParticleEmitter", { Texture = SPARKLE, EmissionDirection = Enum.NormalId.Bottom })
				for key, value in look.fall do
					emitter[key] = value
				end
				emitter.Parent = cloud
			end

			tween(Lighting, 2, {
				Brightness = original.Brightness * (look and look.bright or 1),
				OutdoorAmbient = look and look.ambient or original.OutdoorAmbient,
				ColorShift_Top = look and look.shift or original.ColorShift_Top,
			})
			local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
			if look and not atmosphere then
				own = make("Atmosphere", { Density = 0 }, Lighting)
				atmosphere = own
			end
			if atmosphere then
				tween(atmosphere, 2, { Density = density + (look and look.haze or 0) })
			end
			if not look and own then
				local old = own
				task.delay(2.1, function()
					if current == "" and own == old then
						old:Destroy()
						own = nil
					end
				end)
			end
			nextEvent = os.clock() + (if look and look.meteor then 3 else 6 + math.random() * 6)
		end

		local camera = workspace.CurrentCamera
		if cloud and camera then
			cloud.Position = camera.CFrame.Position + Vector3.yAxis * 30
		end
		local look = WEATHER[current]
		if look and os.clock() >= nextEvent then
			if look.flash then
				-- Lembut dan jarang (fotosensitif): naik-turun pelan, jeda minimal 6 detik.
				tween(Lighting, 0.4, { Brightness = original.Brightness * look.bright + 1 }, true)
				nextEvent = os.clock() + 6 + math.random() * 6
			elseif look.meteor then
				meteor()
				nextEvent = os.clock() + 3
			end
		end
		task.wait(0.1)
	end
end

return Effects
