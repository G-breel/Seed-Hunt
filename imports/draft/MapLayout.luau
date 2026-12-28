--!strict
-- imports/draft/MapLayout.luau
-- Draft tata letak model kebun stud-voxel dari 36 aset sv-*.glb di imports/model/ (AG-T4).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

-- [AG-T8] Rojo Module Wiring
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SharedFolder = ReplicatedStorage:FindFirstChild("Shared")
local Config = if SharedFolder and SharedFolder:FindFirstChild("Config") then require((ReplicatedStorage :: any).Shared.Config) else nil
local _ = { Config }
-- [/AG-T8]

export type Placement = {
	id: string,
	modelName: string,
	assetFile: string,
	zone: "Kebun" | "Toko" | "Kompetisi" | "Gerbang" | "Dekorasi",
	position: Vector3,
	rotation: CFrame,
}

local MapLayout = {}

local function facingYaw(deg: number): CFrame
	return CFrame.Angles(0, math.rad(deg), 0)
end

function MapLayout.buildLayout(): { Placement }
	local placements: { Placement } = {}

	-- 1) 6 Petak Tanah kebun pemain (2 baris x 3 kolom, jarak 20 stud) + pagar & papan nama
	local plotCols = { -20, 0, 20 }
	local plotRows = { -10, 10 }
	local plotIdx = 0
	for _, z in plotRows do
		for _, x in plotCols do
			plotIdx += 1
			local pos = Vector3.new(x, 0, z)
			table.insert(placements, {
				id = "Petak_" .. tostring(plotIdx),
				modelName = "sv-petak-tanah",
				assetFile = "sv-petak-tanah_rig.glb",
				zone = "Kebun",
				position = pos,
				rotation = facingYaw(0),
			})
			table.insert(placements, {
				id = "Pagar_" .. tostring(plotIdx),
				modelName = "sv-pagar",
				assetFile = "sv-pagar_rig.glb",
				zone = "Kebun",
				position = pos,
				rotation = facingYaw(0),
			})
			table.insert(placements, {
				id = "PapanNama_" .. tostring(plotIdx),
				modelName = "sv-papan-nama",
				assetFile = "sv-papan-nama_rig.glb",
				zone = "Kebun",
				position = pos + Vector3.new(0, 0, -12),
				rotation = facingYaw(0),
			})
		end
	end

	-- 2) Toko Bibit (depan kiri) & Toko Alat / Lapak Jual (depan kanan)
	table.insert(placements, {
		id = "TokoBibit",
		modelName = "sv-kios",
		assetFile = "sv-kios_rig.glb",
		zone = "Toko",
		position = Vector3.new(-28, 0, -34),
		rotation = facingYaw(25),
	})
	table.insert(placements, {
		id = "LapakJual",
		modelName = "sv-lapak",
		assetFile = "sv-lapak_rig.glb",
		zone = "Toko",
		position = Vector3.new(28, 0, -34),
		rotation = facingYaw(-25),
	})

	-- 3) Area Kompetisi (tengah belakang)
	table.insert(placements, {
		id = "PapanRanking",
		modelName = "sv-papan-ranking",
		assetFile = "sv-papan-ranking_rig.glb",
		zone = "Kompetisi",
		position = Vector3.new(0, 0, 36),
		rotation = facingYaw(180),
	})
	table.insert(placements, {
		id = "PodiumJuara",
		modelName = "sv-podium",
		assetFile = "sv-podium_rig.glb",
		zone = "Kompetisi",
		position = Vector3.new(-14, 0, 34),
		rotation = facingYaw(165),
	})
	table.insert(placements, {
		id = "PetakSpesial",
		modelName = "sv-petak-spesial",
		assetFile = "sv-petak-spesial_rig.glb",
		zone = "Kompetisi",
		position = Vector3.new(14, 0, 34),
		rotation = facingYaw(180),
	})

	-- 4) Gerbang Hutan (paling belakang)
	table.insert(placements, {
		id = "GerbangHutan",
		modelName = "sv-gerbang-hutan",
		assetFile = "sv-gerbang-hutan_rig.glb",
		zone = "Gerbang",
		position = Vector3.new(0, 0, 56),
		rotation = facingYaw(180),
	})

	-- 5) Dekorasi keliling kebun (pohon, semak, batu, bunga)
	local decoPoints = {
		{ name = "sv-pohon-kebun", pos = Vector3.new(-42, 0, -20), yaw = 15 },
		{ name = "sv-pohon-kebun", pos = Vector3.new(42, 0, -18), yaw = 110 },
		{ name = "sv-pohon-kebun", pos = Vector3.new(-44, 0, 22), yaw = 200 },
		{ name = "sv-pohon-kebun", pos = Vector3.new(44, 0, 24), yaw = 290 },
		{ name = "sv-semak", pos = Vector3.new(-38, 0, -30), yaw = 40 },
		{ name = "sv-semak", pos = Vector3.new(38, 0, -30), yaw = 140 },
		{ name = "sv-batu", pos = Vector3.new(-36, 0, 44), yaw = 60 },
		{ name = "sv-batu", pos = Vector3.new(36, 0, 44), yaw = 240 },
		{ name = "sv-bunga", pos = Vector3.new(-10, 0, -28), yaw = 0 },
		{ name = "sv-bunga", pos = Vector3.new(10, 0, -28), yaw = 90 },
	}
	for i, d in decoPoints do
		table.insert(placements, {
			id = "Dekor_" .. tostring(i),
			modelName = d.name,
			assetFile = d.name .. "_rig.glb",
			zone = "Dekorasi",
			position = d.pos,
			rotation = facingYaw(d.yaw),
		})
	end

	return placements
end

function MapLayout.getPlacementsByZone(zone: string): { Placement }
	local out: { Placement } = {}
	for _, p in MapLayout.buildLayout() do
		if p.zone == zone then
			table.insert(out, p)
		end
	end
	return out
end

do
	local all = MapLayout.buildLayout()
	local plots = MapLayout.getPlacementsByZone("Kebun")
	assert(#plots == 18, "6 plots x 3 prefabs (petak, pagar, papan) must equal 18")
	assert(#all >= 30, "Full kebun layout missing items")
end

return MapLayout
