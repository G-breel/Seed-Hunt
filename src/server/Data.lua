--!strict
-- DIFF (AG-R1 Fix #4): Perbarui profile.Data.lastSeen = os.time() di callback profile.OnSave (mode live dan mock) agar sesi panjang / crash tetap punya lastSeen terbaru.
-- ServerScriptService.SeedHunt.Data: simpan data pemain via ProfileStore (session locking otomatis).
local RunService = game:GetService("RunService")

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local ProfileStore = require(game:GetService("ReplicatedStorage").Shared.ProfileStore)

local VERSION = 3

local function template()
	local seeds = {}
	for id, n in Config.StartSeeds do seeds[id] = n end
	return {
		version = VERSION,
		coins = Config.StartCoins,
		diamonds = 0,
		seeds = seeds,
		harvest = {},
		plants = {},
		nextPlant = 1,
		capLevel = 0,
		bought = { w = -1 },
		shopRoll = 0,
		harvests = 0,
		firstMut = false,
		lastSeen = 0,
		tutorial = 0,
		items = {},
		pending = {},
		purchases = {},
		loginStreak = 0,
		lastLogin = "",
		onboarding = 0,
		tutorialDone = false,
		toolUses = {},
		activeTools = {},
		redeemedCodes = {},
		achievementsClaimed = {},
		stats = { planted = 0, harvests = 0, soldCoins = 0, trades = 0, gifts = 0 },
		totalCoinsEarned = 0,
		passes = {},
		badges = {},
		pendingGifts = {},
		blockedUsers = {},
		specialPlot = nil,
		competitionWeek = -1, -- minggu terakhir yang hadiahnya sudah masuk
		safetyNet = { lastGrantedAt = 0, totalGranted = 0 },
	}
end

local store = ProfileStore.New("SeedHunt", template())

local Data = {}
local profiles: { [Player]: any } = {} -- Player → Profile object
local volatile: { [Player]: boolean } = {}

local function migrate(d: any)
	if d.plots or d.unlocked then
		if d.plants == nil then
			local plants, id = {}, 1
			for i = 1, 24 do
				local old = d.plots and d.plots[tostring(i)]
				if old then
					local c, r = (i - 1) % 6 + 1, (i - 1) // 6 + 1
					plants[tostring(id)] = { x = (c - 3.5) * 5, z = (r - 2.5) * 5, s = old.s, t = old.t }
					id += 1
				end
			end
			d.plants, d.nextPlant = plants, id
		end
		d.capLevel = math.max(d.capLevel or 0, math.clamp(math.ceil(((d.unlocked or 6) - 6) / Config.CapStep), 0, Config.MaxCapLevel))
		d.plots, d.unlocked = nil, nil
	end
	d.version = VERSION
	if d.tutorialDone == nil then
		d.tutorialDone = (d.tutorial or 0) >= 4
	end
	d.onboarding = if typeof(d.onboarding) == "number" then d.onboarding else (if d.tutorialDone then 6 else 0)
	d.toolUses = d.toolUses or {}
	d.activeTools = d.activeTools or {}
	d.shopRoll = d.shopRoll or 0
	d.redeemedCodes = d.redeemedCodes or {}
	d.achievementsClaimed = d.achievementsClaimed or {}
	d.stats = d.stats or { planted = 0, harvests = 0, soldCoins = 0, trades = 0, gifts = 0 }
	d.totalCoinsEarned = d.totalCoinsEarned or 0
	d.passes = d.passes or {}
	d.badges = d.badges or {}
	d.pendingGifts = d.pendingGifts or {}
	d.blockedUsers = d.blockedUsers or {}
	d.safetyNet = d.safetyNet or { lastGrantedAt = 0, totalGranted = 0 }
end

do
	local d = { unlocked = 8, plots = { ["1"] = { s = "Wortel", t = 1 }, ["2"] = { s = "Tomat", t = 2 }, ["8"] = { s = "Jagung", t = 3 } } }
	migrate(d)
	local p = d.plants["3"]
	assert(d.nextPlant == 4 and d.capLevel == 1 and d.plots == nil and d.unlocked == nil, "migrasi v1 salah")
	assert(p.x == -7.5 and p.z == -2.5 and p.s == "Jagung" and p.t == 3, "posisi migrasi salah")
	local v2: any = { plants = { ["7"] = p }, capLevel = 3, plots = {}, unlocked = 6 }
	migrate(v2)
	assert(v2.plants["7"] == p and v2.capLevel == 3 and v2.plots == nil, "migrasi menimpa data v2")
end

function Data.load(player: Player): any?
	if not player.Parent then return nil end

	if RunService:IsStudio() and ProfileStore.DataStoreState == "NoAccess" then
		warn("[Data] DataStore tidak bisa dipakai; data tes tidak disimpan. Nyalakan Game Settings > Security > Enable Studio Access to API Services.")
		volatile[player] = true
		local mock = store.Mock
		local profile = mock:StartSessionAsync("User_" .. player.UserId, {
			Cancel = function() return not player.Parent end,
		})
		if not profile or not player.Parent then
			if profile then profile:EndSession() end
			return nil
		end
		migrate(profile.Data) -- sebelum Reconcile: plants = {} dari template membuat tanaman v1 terhapus
		profile:Reconcile()
		profile:AddUserId(player.UserId)
		profile.OnSave:Connect(function()
			profile.Data.lastSeen = os.time()
		end)
		profiles[player] = profile
		return profile.Data
	end

	local profile = store:StartSessionAsync("User_" .. player.UserId, {
		Cancel = function() return not player.Parent end,
	})
	if not profile then
		if player.Parent then
			player:Kick("Data gagal dimuat. Coba masuk lagi sebentar lagi.")
		end
		return nil
	end
	if not player.Parent then
		profile:EndSession()
		return nil
	end

	profile:AddUserId(player.UserId)
	migrate(profile.Data) -- sebelum Reconcile, lihat di atas
	profile:Reconcile()

	profile.OnSave:Connect(function()
		profile.Data.lastSeen = os.time()
	end)

	profile.OnSessionEnd:Connect(function()
		if profiles[player] == profile then
			profiles[player] = nil
			volatile[player] = nil
			player:Kick("Sesi data berakhir. Silakan masuk lagi.")
		end
	end)

	profiles[player] = profile
	return profile.Data
end

function Data.get(player: Player): any?
	local profile = profiles[player]
	if not profile then return nil end
	if volatile[player] then return profile.Data end
	if not profile:IsActive() then return nil end
	return profile.Data
end

function Data.release(player: Player)
	local profile = profiles[player]
	local isVolatile = volatile[player]
	profiles[player] = nil
	volatile[player] = nil
	if not profile then return end
	if isVolatile or profile:IsActive() then
		profile.Data.lastSeen = os.time()
		profile:EndSession()
	end
end

-- Pesan persisten ke profil pemain, juga saat ia offline atau di server lain. Yield; false kalau server sedang tutup.
function Data.sendMessage(userId: number, message: any): boolean
	return store:MessageAsync("User_" .. userId, message)
end

-- fn(message, processed): pesan yang belum di-processed() dikirim lagi di sesi berikutnya.
function Data.onMessage(player: Player, fn: (any, () -> ()) -> ())
	local profile = profiles[player]
	if profile then profile:MessageHandler(fn) end
end

-- VersionQuery untuk rollback admin
function Data.versions(userId: number, sort: Enum.SortDirection?, minDate: DateTime?, maxDate: DateTime?)
	return store:VersionQuery("User_" .. userId, sort, minDate, maxDate)
end

function Data.readVersion(userId: number, version: string)
	return store:GetAsync("User_" .. userId, version)
end

return Data
