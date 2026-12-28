--!strict
-- Input tanam, ghost, gambar tanaman semua lahan, dan prompt panen. Server yang memutuskan semua aksi.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config")) :: any
local Strings = require(Shared:WaitForChild("Strings")) :: any
local Soil = require(Shared:WaitForChild("Soil")) :: any
local State = require(script.Parent:WaitForChild("State")) :: any
local PlantModel = require(script.Parent:WaitForChild("PlantModel")) :: any
local Effects = require(script.Parent:WaitForChild("Effects")) :: any

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local plantRemote = Remotes:WaitForChild("Plant") :: RemoteFunction
local harvestRemote = Remotes:WaitForChild("Harvest") :: RemoteFunction
local mutatedRemote = Remotes:WaitForChild("Mutated") :: RemoteEvent

local player = Players.LocalPlayer

local folder = Instance.new("Folder")
folder.Name = "ClientPlants"
folder.Parent = workspace

type Record = {
	model: Model,
	stage: number,
	m: string,
	prompt: Attachment?,
	emitter: ParticleEmitter?,
	rainbow: { BasePart }?,
}
local rainbowRecords: { [Record]: boolean } = {}
local pending: { [number]: string } = {} -- id tanaman -> mutasi cuaca yang belum ditampilkan
local records: { [Instance]: Record } = {} -- kunci: Folder tanaman dari server
local watched: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local busy: { [RemoteFunction]: boolean } = {} -- per Remote: panen tidak memblokir tanam
local queued = false
local update: () -> ()

local function queue()
	if queued then
		return
	end
	queued = true
	task.defer(function()
		queued = false
		update()
	end)
end

-- Mengembalikan sukses + dua nilai balasan server.
local function invoke(remote: RemoteFunction, ...: any): (boolean, any, any)
	if busy[remote] then
		return false, nil, nil
	end
	busy[remote] = true
	local called, ok, code, extra = pcall(remote.InvokeServer, remote, ...)
	busy[remote] = nil
	if not called then
		State.toast("err_notready")
	elseif not ok then
		State.toast("err_" .. tostring(code))
	end
	queue()
	return called and ok == true, code, extra
end

local function harvest(plant: Instance)
	local id = tonumber(plant.Name)
	if not id then
		return
	end
	local record = records[plant]
	local position = if record then record.model:GetPivot().Position else nil
	local ok, key, w = invoke(harvestRemote, id)
	if not ok then
		return
	end
	pending[id] = nil
	if typeof(key) ~= "string" then
		return
	end
	local s, m, band = Config.ParseKey(key)
	local ids: { string } = {}
	local names: { string } = {}
	for _, mutId in Config.MutOrder do
		if m[mutId] then
			table.insert(ids, mutId)
			table.insert(names, Strings.t("mut_" .. mutId))
		end
	end
	if band ~= "N" then
		local kg = if typeof(w) == "number" then " " .. Strings.t("kg", Config.Seeds[s].kg * w) else ""
		table.insert(names, Strings.t("band_" .. band) .. kg)
	end
	if #names == 0 then
		if position then
			Effects.reveal(nil, position, {}, false, "N")
		end
		return
	end
	if position then
		local rare = m.emas or m.pelangi or band == "R"
		Effects.reveal(nil, position, ids, rare, band)
	end
	State.toast("mut_harvest", Strings.t("seed_" .. s), table.concat(names, ", "))
end

-- Cache per folder Soil, dibuang saat anaknya berubah atau lahan sendiri ganti.
local cache: { [Instance]: { rects: any, top: number } } = {}
local hooked: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
player:GetAttributeChangedSignal("lahan"):Connect(function()
	table.clear(cache)
end)

-- nil selama Base/Soil belum ada di klien.
local function geometry(lahan: Instance): (any, number?)
	local soil = lahan:FindFirstChild("Soil")
	if not lahan:FindFirstChild("Base") or not soil or not soil:FindFirstChildWhichIsA("BasePart") then
		return nil, nil
	end
	local entry = cache[soil]
	if not entry then
		if not hooked[soil] then
			hooked[soil] = true
			local function drop()
				cache[soil] = nil
			end
			soil.ChildAdded:Connect(drop)
			soil.ChildRemoved:Connect(drop)
		end
		local ok, rects, top = pcall(Soil.rects, lahan)
		if not ok then
			return nil, nil
		end
		entry = { rects = rects, top = top }
		cache[soil] = entry
	end
	local found = entry :: { rects: any, top: number }
	return found.rects, found.top
end

local function remove(plant: Instance)
	local record = records[plant]
	record.model:Destroy()
	rainbowRecords[record] = nil
	if record.prompt then
		record.prompt:Destroy()
	end
	records[plant] = nil
end

local function addPrompt(plant: Instance, position: Vector3): Attachment
	local attachment = Instance.new("Attachment")
	attachment.Name = "Panen"
	attachment.Parent = workspace.Terrain
	attachment.WorldPosition = position
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = Strings.t("act_harvest")
	prompt.ObjectText = Strings.t("obj_ready")
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function()
		harvest(plant)
	end)
	prompt.Parent = attachment
	return attachment
end

local ownPoints: { [Instance]: { x: number, z: number } } = {} -- tanaman lahan sendiri, untuk cek jarak tiap frame

function update()
	table.clear(ownPoints)
	local own = State.lahan()
	local now = workspace:GetServerTimeNow()
	local camera = workspace.CurrentCamera
	local seen: { [Instance]: boolean } = {}
	local ownById: { [number]: Record } = {}

	for i = 1, Config.LahanCount do
		local lahan = workspace:FindFirstChild("Lahan" .. i)
		local plants = lahan and lahan:FindFirstChild("Plants")
		if not lahan or not plants then
			continue
		end
		if not watched[plants] then
			watched[plants] = true
			plants.ChildAdded:Connect(queue)
			plants.ChildRemoved:Connect(queue)
		end
		local _, top = geometry(lahan)
		local base = lahan:FindFirstChild("Base")
		if not top or not base or not base:IsA("BasePart") or not camera then
			continue
		end
		-- LOD: lahan jauh tidak digambar, kecuali milik sendiri
		if lahan ~= own and (camera.CFrame.Position - base.Position).Magnitude > Config.RenderDistance then
			continue
		end

		for _, plant in plants:GetChildren() do
			local s, t, g = plant:GetAttribute("s"), plant:GetAttribute("t"), plant:GetAttribute("g")
			local x, z = plant:GetAttribute("x"), plant:GetAttribute("z")
			if typeof(s) ~= "string" or not Config.Seeds[s] or typeof(t) ~= "number" or typeof(g) ~= "number" or g <= 0 then
				continue
			end
			if typeof(x) ~= "number" or typeof(z) ~= "number" then
				continue
			end
			seen[plant] = true
			if lahan == own then
				ownPoints[plant] = { x = x, z = z }
			end
			local position: Vector3 = Soil.world(lahan, top, x, z)
			local stage = PlantModel.stage(now - t, g)
			local record = records[plant]
			local m, w = plant:GetAttribute("m"), plant:GetAttribute("w")
			local mkey = if typeof(m) == "string" then m else ""
			local ripened = false
			if not record or record.stage ~= stage or record.m ~= mkey then
				ripened = record ~= nil and record.stage < 4 and stage == 4 and lahan == own
				local model = PlantModel.build(s, stage)
				local emitter, rainbow, tinted = PlantModel.decorate(model, mkey, if typeof(w) == "number" then w else 1, stage)
				model:PivotTo(CFrame.new(position) * base.CFrame.Rotation)
				model.Parent = folder
				if record then
					record.model:Destroy()
					record.model, record.stage, record.m = model, stage, mkey
				else
					record = { model = model, stage = stage, m = mkey }
					records[plant] = record
				end
				local created = record :: Record
				created.emitter = emitter
				created.rainbow = if rainbow then tinted else nil
				rainbowRecords[created] = if rainbow then true else nil
			end
			local r = record :: Record
			local id = tonumber(plant.Name)
			if lahan == own and id then
				ownById[id] = r
			end
			if ripened then
				for _, mutId in { "pelangi", "emas" } do
					if string.find(mkey, mutId, 1, true) then
						Effects.reveal(r.model, position, { mutId }, true)
						break
					end
				end
			end
			local ripe = lahan == own and stage == 4
			if ripe and not r.prompt then
				r.prompt = addPrompt(plant, position)
			elseif not ripe and r.prompt then
				r.prompt:Destroy()
				r.prompt = nil
			end
		end
	end

	for plant in records do
		if not seen[plant] then
			remove(plant)
		end
	end

	-- Atribut m dan event Mutated bisa tiba dalam urutan apa pun.
	for id, mutId in pending do
		local r = ownById[id]
		if r and string.find(r.m, mutId, 1, true) then
			pending[id] = nil
			Effects.reveal(r.model, r.model:GetPivot().Position, { mutId }, false)
		end
	end

	-- Anggaran partikel: hanya emitter terdekat ke kamera yang hidup.
	if camera then
		local near: { { emitter: ParticleEmitter, distance: number } } = {}
		for _, r in records do
			if r.emitter then
				local distance = (r.model:GetPivot().Position - camera.CFrame.Position).Magnitude
				r.emitter.Enabled = false
				if distance <= 80 then
					table.insert(near, { emitter = r.emitter, distance = distance })
				end
			end
		end
		table.sort(near, function(a, b)
			return a.distance < b.distance
		end)
		for i = 1, math.min(#near, Config.MaxEmitters) do
			near[i].emitter.Enabled = true
		end
	end
end

local weatherCounts: { [string]: number } = {} -- toast digabung per 1 detik
mutatedRemote.OnClientEvent:Connect(function(id: number, mutId: string)
	pending[id] = mutId
	if not weatherCounts[mutId] then
		task.delay(1, function()
			local count = weatherCounts[mutId]
			weatherCounts[mutId] = nil
			State.toast("mut_weather", count, Strings.t("mut_" .. mutId))
		end)
	end
	weatherCounts[mutId] = (weatherCounts[mutId] or 0) + 1
	queue()
end)

local ghost: Model? = nil
local ghostSeed = ""
local highlight = Instance.new("Highlight")
local flashAt: Vector3? = nil
local flashUntil = 0

local function buildGhost(seedId: string): Model
	if ghost and ghostSeed == seedId then
		return ghost
	end
	if ghost then
		ghost:Destroy()
	end
	local model = PlantModel.build(seedId, 4) :: Model
	-- Part tetap opak: Highlight tidak tampil pada part transparan.
	highlight = Instance.new("Highlight")
	highlight.FillTransparency = 0.5
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = model
	ghost, ghostSeed = model, seedId
	return model
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

-- Titik Base-local (dibulatkan) di tanah sendiri yang kena sinar, kalau ada.
local function aim(origin: Vector3, direction: Vector3): (number?, number?)
	local lahan = State.lahan()
	local soil = lahan and lahan:FindFirstChild("Soil")
	local base = lahan and lahan:FindFirstChild("Base")
	if not soil or not base or not base:IsA("BasePart") then
		return nil, nil
	end
	rayParams.FilterDescendantsInstances = { folder, player.Character } -- folder memuat ghost
	local hit = workspace:Raycast(origin, direction, rayParams)
	-- Bangunan di depan tanah menghalangi: tidak menanam di belakangnya.
	if not hit or not hit.Instance:IsDescendantOf(soil) then
		return nil, nil
	end
	local point = base.CFrame:PointToObjectSpace(hit.Position)
	return Soil.round(point.X), Soil.round(point.Z)
end

local function aimScreen(screen: Vector2): (number?, number?)
	local camera = workspace.CurrentCamera
	if not camera then
		return nil, nil
	end
	local ray = camera:ViewportPointToRay(screen.X, screen.Y)
	return aim(ray.Origin, ray.Direction * 500)
end

local function aimAhead(): (number?, number?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil, nil
	end
	return aim(root.Position + root.CFrame.LookVector * 4 + Vector3.yAxis * 5, Vector3.yAxis * -30)
end

local function canPlant(x: number, z: number): boolean
	local lahan = State.lahan()
	local snap = State.get()
	local rects = lahan and geometry(lahan)
	if not snap or not rects or snap.planted >= snap.cap then
		return false
	end
	return Soil.check(rects, ownPoints, x, z) == nil
end

local function plantAt(x: number?, z: number?)
	if not x or not z then
		return
	end
	local seedId = State.selected()
	if not seedId then
		if State.get() then
			State.toast("obj_noseed")
		end
	elseif canPlant(x, z) then
		invoke(plantRemote, x, z, seedId)
	end
end

-- Klik tombol HUD tidak boleh tembus jadi menanam.
-- viewport=true: koordinat sudah viewport (TouchTapInWorld); false: screen coords (GetMouseLocation).
local function onButton(point: Vector2, viewport: boolean?): boolean
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return false
	end
	local p = if viewport then point else point - GuiService:GetGuiInset()
	for _, object in gui:GetGuiObjectsAtPosition(p.X, p.Y) do
		if object.Visible and (object.Active or object:IsA("GuiButton")) then
			return true
		end
	end
	return false
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local mouse = UserInputService:GetMouseLocation()
		if not onButton(mouse) then
			plantAt(aimScreen(mouse))
		end
	elseif input.KeyCode == Enum.KeyCode.ButtonR2 and not GuiService.SelectedObject then
		plantAt(aimAhead())
	end
end)

UserInputService.TouchTapInWorld:Connect(function(screen, processedByUI)
	if processedByUI or onButton(screen, true) then
		return
	end
	local x, z = aimScreen(screen)
	local lahan = State.lahan()
	local top = if lahan then select(2, geometry(lahan)) else nil
	if x and z and lahan and top then
		flashAt = Soil.world(lahan, top, x, z)
		flashUntil = os.clock() + 0.5
	end
	plantAt(x, z)
end)

RunService.RenderStepped:Connect(function()
	local hue = Color3.fromHSV((os.clock() * 0.3) % 1, 0.7, 1)
	for record in rainbowRecords do
		for _, p in record.rainbow :: { BasePart } do
			p.Color = hue
		end
	end

	local seedId = State.selected()
	local lahan = State.lahan()
	local base = lahan and lahan:FindFirstChild("Base")
	local top = if lahan then select(2, geometry(lahan)) else nil
	local position: Vector3? = nil
	local valid = false

	if seedId and lahan and top and base and base:IsA("BasePart") then
		local input = UserInputService:GetLastInputType()
		local x: number?, z: number?
		if input == Enum.UserInputType.Touch then
			if flashAt and os.clock() < flashUntil then
				local point = base.CFrame:PointToObjectSpace(flashAt)
				x, z = Soil.round(point.X), Soil.round(point.Z)
			end
		elseif input.Name:match("^Gamepad") then
			x, z = aimAhead()
		else
			x, z = aimScreen(UserInputService:GetMouseLocation())
		end
		if x and z then
			position = Soil.world(lahan, top, x, z)
			valid = canPlant(x, z)
		end
	end

	if position and seedId and base and base:IsA("BasePart") then
		local model = buildGhost(seedId)
		model:PivotTo(CFrame.new(position) * base.CFrame.Rotation)
		highlight.FillColor = Color3.fromHex(if valid then "5BD45B" else "FF4D4D")
		model.Parent = folder
	elseif ghost then
		ghost.Parent = nil
	end
end)

task.spawn(Effects.weatherLoop)
State.changed.Event:Connect(queue)
player:GetAttributeChangedSignal("lahan"):Connect(queue)

while true do
	update()
	task.wait(0.5)
end
