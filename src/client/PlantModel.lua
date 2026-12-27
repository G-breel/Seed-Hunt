--!strict
-- Model tanaman: aset impor bila ada, selain itu placeholder dari Part. Pivot di dasar tanaman.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local LEAF = Color3.fromHex("4CAF50")

local PlantModel = {}

-- Tahap 1..3 selama tumbuh; tahap 4 satu detik setelah matang.
function PlantModel.stage(elapsed: number, growTime: number): number
	if elapsed >= growTime + 1 then
		return 4
	end
	return math.clamp(1 + math.floor(3 * elapsed / growTime), 1, 3)
end
assert(PlantModel.stage(-1, 30) == 1 and PlantModel.stage(10, 30) == 2 and PlantModel.stage(20, 30) == 3)
assert(PlantModel.stage(30.5, 30) == 3 and PlantModel.stage(31, 30) == 4)

local function part(model: Model, size: Vector3, cf: CFrame, color: Color3, ball: boolean?, name: string?)
	local p = Instance.new("Part")
	if ball then
		p.Shape = Enum.PartType.Ball
	end
	p.Name = name or "Part"
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = model
end

function PlantModel.build(seedId: string, stage: number): Model
	-- Aset impor di ReplicatedStorage/Aset/Tanaman/<seedId>/<stage>; tanpa yield, fallback ke Part.
	local template: Instance? = ReplicatedStorage:FindFirstChild("Aset")
	for _, name in { "Tanaman", seedId, tostring(stage) } do
		template = template and template:FindFirstChild(name)
	end
	if template and template:IsA("Model") then
		local clone = template:Clone()
		clone.Name = seedId
		for _, d in clone:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				d.CastShadow = false
			end
		end
		return clone
	end

	local fruit: Color3 = Config.Seeds[seedId].color
	local model = Instance.new("Model")
	model.Name = seedId
	model.WorldPivot = CFrame.identity

	if stage <= 1 then
		part(model, Vector3.new(0.4, 0.6, 0.4), CFrame.new(0, 0.3, 0), LEAF)
	elseif stage == 2 then
		for _, side in { -1, 1 } do
			part(model, Vector3.new(0.35, 1.3, 0.6), CFrame.new(side * 0.3, 0.6, 0) * CFrame.Angles(0, 0, -side * math.rad(28)), LEAF)
		end
	elseif stage == 3 then
		part(model, Vector3.one * 1.6, CFrame.new(0, 0.8, 0), LEAF, true)
		part(model, Vector3.one * 0.5, CFrame.new(0.4, 1.4, 0.5), fruit, true, "Buah")
	else
		part(model, Vector3.one * 2.2, CFrame.new(0, 1.1, 0), LEAF, true)
		for i = 0, 2 do
			local angle = i * math.pi * 2 / 3
			part(model, Vector3.one * 0.9, CFrame.new(math.sin(angle) * 0.85, 1.7, math.cos(angle) * 0.85), fruit, true, "Buah")
		end
	end
	return model
end

local MATERIAL: { [string]: Enum.Material } = {
	basah = Enum.Material.Glass,
	beku = Enum.Material.Ice,
	listrik = Enum.Material.Neon,
	bintang = Enum.Material.Neon,
	emas = Enum.Material.Metal,
	pelangi = Enum.Material.SmoothPlastic,
}
-- Cangkang untuk aset impor (tanpa Buah).
local SHELL_MATERIAL: { [string]: Enum.Material } = {
	basah = Enum.Material.Glass,
	beku = Enum.Material.Ice,
	listrik = Enum.Material.ForceField,
	bintang = Enum.Material.ForceField,
	emas = Enum.Material.Foil,
	pelangi = Enum.Material.ForceField,
}

-- Salinan tiap Part sedikit lebih besar; model asli tidak diubah.
local function shell(model: Model, parts: { BasePart }, material: Enum.Material, color: Color3): { BasePart }
	local folder = Instance.new("Folder")
	folder.Name = "Shell"
	local made: { BasePart } = {}
	for _, source in parts do
		if source.Transparency >= 1 then
			continue
		end
		local p = source:Clone()
		for _, child in p:GetChildren() do
			if child:IsA("SpecialMesh") then -- bentuknya dari mesh, Size tidak berpengaruh
				child.TextureId = ""
				child.Scale *= 1.06
			else
				child:Destroy()
			end
		end
		p.Size *= 1.06
		p.CFrame = source.CFrame
		if p:IsA("MeshPart") then
			p.TextureID = ""
		end
		p.Material = material
		p.Color = color
		p.Transparency = if material == Enum.Material.ForceField then 0 else 0.55
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Parent = folder
		table.insert(made, p)
	end
	folder.Parent = model
	return made
end

local rainbowColors = {}
for i = 0, 6 do
	table.insert(rainbowColors, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 7, 0.7, 1)))
end

-- Skala berat + tampilan mutasi teratas. Mengembalikan emitter (mati), flag pelangi, dan Part yang diwarnai (Buah atau cangkang).
function PlantModel.decorate(model: Model, mkey: string, w: number, stage: number): (ParticleEmitter?, boolean, { BasePart })
	local band = Config.Band(w)
	local scale = if band == "R" then 1.8 elseif band == "B" then 1.4 else w
	if scale ~= 1 then
		model:ScaleTo(model:GetScale() * scale) -- template impor bisa sudah punya skala sendiri
	end

	local has: { [string]: boolean } = {}
	for _, id in string.split(mkey, "+") do
		has[id] = true
	end
	local top: string? = nil -- warna baru terlihat saat matang (tahap 4)
	for _, id in Config.MutOrder do
		if has[id] and (stage == 4 or Config.Mutations[id].group ~= "warna") then
			top = id
		end
	end
	local tinted: { BasePart } = {}
	if not top then
		return nil, false, tinted
	end

	local color: Color3 = Config.Mutations[top].color or Color3.new(1, 1, 1)
	local parts: { BasePart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
			if d.Name == "Buah" then
				table.insert(tinted, d)
			end
		end
	end
	if #tinted == 0 then
		tinted = shell(model, parts, SHELL_MATERIAL[top], color)
	else
		for _, p in tinted do
			p.Material = MATERIAL[top]
			p.Color = color
		end
	end

	local emitter: ParticleEmitter? = nil
	local host = tinted[1] or parts[1]
	if host then
		local e = Instance.new("ParticleEmitter")
		e.Enabled = false
		e.Rate = 6
		e.LightEmission = 1
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = if top == "pelangi" then ColorSequence.new(rainbowColors) else ColorSequence.new(color)
		e.Size = NumberSequence.new(0.35, 0)
		e.Lifetime = NumberRange.new(1)
		e.Speed = NumberRange.new(1)
		e.SpreadAngle = Vector2.new(180, 180)
		if top == "basah" or top == "beku" then
			e.Acceleration = Vector3.new(0, -5, 0)
		end
		e.Parent = host
		emitter = e
	end
	return emitter, top == "pelangi", tinted
end

return PlantModel
