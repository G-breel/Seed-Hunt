--!strict
-- ReplicatedStorage.Shared.Soil: geometri tanah tanam (Base-local), dipakai server dan client. Tanpa yield.
local Config = require(script.Parent.Config)

export type Rect = { cx: number, cz: number, hx: number, hz: number }

local EPS = 1e-6 -- koordinat 0.1 stud tidak persis di floating point

local Soil = {}

-- Mengembalikan rects (urut) dan tinggi permukaan tanah, keduanya Base-local.
function Soil.rects(lahan: any): ({ Rect }, number)
	local base: BasePart = lahan.Base
	local rects: { Rect } = {}
	local top: number? = nil
	for _, part in lahan.Soil:GetChildren() do
		assert(part:IsA("BasePart"), "Soil harus Part: " .. part:GetFullName())
		assert((part.CFrame.LookVector - base.CFrame.LookVector).Magnitude < 1e-3
			and (part.CFrame.UpVector - base.CFrame.UpVector).Magnitude < 1e-3,
			"rotasi Soil beda dengan Base: " .. part:GetFullName())
		local p = base.CFrame:PointToObjectSpace(part.Position)
		local y = p.Y + part.Size.Y / 2
		assert(not top or math.abs(y - top) < 0.01, "tinggi Soil beda: " .. part:GetFullName())
		top = y
		table.insert(rects, { cx = p.X, cz = p.Z, hx = part.Size.X / 2, hz = part.Size.Z / 2 })
	end
	assert(top, "Soil kosong: " .. lahan:GetFullName())
	table.sort(rects, function(a, b)
		if math.abs(a.cx - b.cx) > 0.01 then return a.cx < b.cx end
		return a.cz < b.cz
	end)
	return rects, top :: number
end

function Soil.round(v: number): number
	return math.floor(v * 10 + 0.5) / 10
end

-- nil = boleh tanam, "spot" = tidak.
function Soil.check(rects: { Rect }, plants: { [any]: any }, x: number, z: number): string?
	local margin, spacing = Config.PlantMargin, Config.PlantSpacing
	local inside = false
	for _, r in rects do
		if math.abs(x - r.cx) <= r.hx - margin + EPS and math.abs(z - r.cz) <= r.hz - margin + EPS then
			inside = true
			break
		end
	end
	if not inside then return "spot" end
	for _, p in plants do
		if (p.x - x) ^ 2 + (p.z - z) ^ 2 < spacing ^ 2 - EPS then return "spot" end
	end
	return nil
end

function Soil.world(lahan: any, top: number, x: number, z: number): Vector3
	return lahan.Base.CFrame:PointToWorldSpace(Vector3.new(x, top, z))
end

do
	local r = { { cx = 0, cz = 0, hx = 10, hz = 10 } }
	assert(Soil.check(r, {}, 9, 0) == nil and Soil.check(r, {}, 9.1, 0) == "spot", "margin salah")
	local plants = { { x = 0, z = 0 } }
	assert(Soil.check(r, plants, 2.4, 0) == "spot" and Soil.check(r, plants, 2.5, 0) == nil, "jarak salah")
end

return Soil
