--!strict
-- ReplicatedStorage.Shared.MutationSystem
-- Draft sistem mutasi 10 jenis & stacking maks 3 (AG-D3).
-- Rojo wired: ReplicatedStorage.Shared / ServerScriptService.SeedHunt

local Config = require(script.Parent.Config)

export type MutationId =
	"Gigantisme"
	| "Kerdil"
	| "Bercahaya"
	| "Beracun"
	| "Kristal"
	| "Api"
	| "Es"
	| "Emas"
	| "Bayangan"
	| "Pelangi"

export type VisualHint = {
	color: Color3,
	particle: string,
	sizeScale: number,
}

export type MutationDef = {
	id: MutationId,
	name: string,
	multiplier: number,
	chance: number, -- persen (0..100)
	visualHint: VisualHint,
	conflictsWith: MutationId?,
}

local MutationSystem = {}

MutationSystem.MAX_MUTATIONS = Config.MaxMut
MutationSystem.STACK_DECAY = 0.5 -- peluang berkurang 50% tiap stack

MutationSystem.Order = {
	"Gigantisme",
	"Kerdil",
	"Bercahaya",
	"Beracun",
	"Kristal",
	"Api",
	"Es",
	"Emas",
	"Bayangan",
	"Pelangi",
} :: { MutationId }

MutationSystem.Mutations = {
	Gigantisme = {
		id = "Gigantisme",
		name = "Gigantisme",
		multiplier = 3.0,
		chance = 6.0,
		conflictsWith = "Kerdil",
		visualHint = { color = Color3.fromHex("7CC35A"), particle = "GiantAura", sizeScale = 1.65 },
	},
	Kerdil = {
		id = "Kerdil",
		name = "Kerdil",
		multiplier = 1.5,
		chance = 8.0,
		conflictsWith = "Gigantisme",
		visualHint = { color = Color3.fromHex("B0B0B0"), particle = "TinyPop", sizeScale = 0.65 },
	},
	Bercahaya = {
		id = "Bercahaya",
		name = "Bercahaya",
		multiplier = 2.5,
		chance = 5.0,
		visualHint = { color = Color3.fromHex("FFEB3B"), particle = "GlowSpark", sizeScale = 1.05 },
	},
	Beracun = {
		id = "Beracun",
		name = "Beracun",
		multiplier = 3.5,
		chance = 4.0,
		visualHint = { color = Color3.fromHex("76FF03"), particle = "ToxicDrip", sizeScale = 1.0 },
	},
	Kristal = {
		id = "Kristal",
		name = "Kristal",
		multiplier = 5.0,
		chance = 2.5,
		visualHint = { color = Color3.fromHex("7FDBFF"), particle = "CrystalShard", sizeScale = 1.1 },
	},
	Api = {
		id = "Api",
		name = "Api",
		multiplier = 6.0,
		chance = 2.0,
		conflictsWith = "Es",
		visualHint = { color = Color3.fromHex("FF9A3C"), particle = "FlameBurst", sizeScale = 1.1 },
	},
	Es = {
		id = "Es",
		name = "Es",
		multiplier = 6.0,
		chance = 2.0,
		conflictsWith = "Api",
		visualHint = { color = Color3.fromHex("A8E6FF"), particle = "FrostMist", sizeScale = 1.05 },
	},
	Emas = {
		id = "Emas",
		name = "Emas",
		multiplier = 20.0,
		chance = Config.ChanceEmas * 100,
		visualHint = { color = Color3.fromHex("FFD23F"), particle = "GoldGlint", sizeScale = 1.15 },
	},
	Bayangan = {
		id = "Bayangan",
		name = "Bayangan",
		multiplier = 25.0,
		chance = 0.3,
		visualHint = { color = Color3.fromHex("212121"), particle = "ShadowWisps", sizeScale = 1.1 },
	},
	Pelangi = {
		id = "Pelangi",
		name = "Pelangi",
		multiplier = 50.0,
		chance = Config.ChancePelangi * 100,
		visualHint = { color = Color3.fromHex("FF4D6D"), particle = "RainbowPrisms", sizeScale = 1.2 },
	},
} :: { [MutationId]: MutationDef }

-- Bonus peluang per bibit langka (opsional, default 1.0)
MutationSystem.SeedBonus = {
	Wortel = 1.0,
	Tomat = 1.0,
	Jagung = 1.05,
	Stroberi = 1.10,
	Semangka = 1.15,
	Labu = 1.15,
	Naga = 1.25,
	Cabai = 1.25,
} :: { [string]: number }

local defaultRng = Random.new()

local COLOR_GROUP: { [string]: boolean } = {
	Emas = true,
	Bayangan = true,
	Pelangi = true,
}

local function hasConflict(selected: { MutationId }, candidate: MutationDef): boolean
	local candIsColor = COLOR_GROUP[candidate.id] == true
	for _, existingId in selected do
		if existingId == candidate.id or candidate.conflictsWith == existingId then
			return true
		end
		if candIsColor and COLOR_GROUP[existingId] then
			return true
		end
	end
	return false
end

function MutationSystem.rollMutation(seedName: string, luckMultiplier: number?, rng: Random?, only: { [string]: any }?): { MutationId }
	local luck = math.max(0, luckMultiplier or 1.0)
	local seedBonus = MutationSystem.SeedBonus[seedName] or 1.0
	local generator = rng or defaultRng

	local rolled: { MutationId } = {}
	for _, mutId in MutationSystem.Order do
		if #rolled >= MutationSystem.MAX_MUTATIONS then
			break
		end
		local def = MutationSystem.Mutations[mutId]
		if (not only or only[mutId]) and not hasConflict(rolled, def) then
			local stackFactor = MutationSystem.STACK_DECAY ^ (#rolled)
			local effectiveChance = math.clamp(def.chance * luck * seedBonus * stackFactor, 0, 100)
			if generator:NextNumber(0, 100) < effectiveChance then
				table.insert(rolled, mutId)
			end
		end
	end

	return rolled
end

-- Id tersimpan (Config.Mutations) untuk mutasi saat tanam. Beku/Listrik datang dari cuaca, Raksasa = band berat R (docs/desain/mutasi.md).
MutationSystem.PlantIds = { Emas = "emas", Pelangi = "pelangi" } :: { [string]: string }

function MutationSystem.rollPlant(seedName: string, luckMultiplier: number?, rng: Random?): { string }
	local ids: { string } = {}
	for _, mutId in MutationSystem.rollMutation(seedName, luckMultiplier, rng, MutationSystem.PlantIds) do
		table.insert(ids, MutationSystem.PlantIds[mutId])
	end
	return ids
end

-- Batasi warna langka saling eksklusif (ambil maks) dan mutasi lain bersifat aditif, target maks 50x total.
function MutationSystem.getTotalMultiplier(mutations: { string }): number
	if #mutations == 0 then
		return 1.0
	end
	local colorMult = 1.0
	local minorMult = 1.0
	local seen: { [string]: boolean } = {}
	for _, mutId in mutations do
		local def = MutationSystem.Mutations[mutId :: MutationId]
		if def and not seen[mutId] then
			seen[mutId] = true
			if COLOR_GROUP[mutId] then
				colorMult = math.max(colorMult, def.multiplier)
			else
				minorMult += math.max(0, def.multiplier - 1.0)
			end
		end
	end
	return math.min(50.0, colorMult * minorMult)
end

function MutationSystem.getVisualHints(mutations: { string }): { VisualHint }
	local hints: { VisualHint } = {}
	for _, mutId in mutations do
		local def = MutationSystem.Mutations[mutId :: MutationId]
		if def then
			table.insert(hints, def.visualHint)
		end
	end
	return hints
end

do
	assert(MutationSystem.getTotalMultiplier({}) == 1.0, "Empty mutation multiplier must be 1")
	assert(MutationSystem.getTotalMultiplier({ "Emas", "Pelangi" }) == 50.0, "Color group must take max and cap at 50x")
	assert(MutationSystem.getTotalMultiplier({ "Bercahaya", "Api" }) == 7.5, "Additive minor mutation mismatch")
	local sample = MutationSystem.rollMutation("Wortel", 1000.0, Random.new(7))
	assert(#sample <= MutationSystem.MAX_MUTATIONS, "Exceeded max mutation stacks")
end

return MutationSystem
