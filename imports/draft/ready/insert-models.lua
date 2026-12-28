--!strict
-- CC-1a: Execute-once Studio script untuk insert 36 model stud-voxel ke ServerStorage.Models.
-- Sumber Asset ID: imports/model/asset-ids.json (akun g_breel / 7416576273).
-- Jalankan di Studio Command Bar / execute_luau (datamodel_type = "Edit").

local InsertService = game:GetService("InsertService")
local ServerStorage = game:GetService("ServerStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local MODELS: { { name: string, assetId: number } } = {
	{ name = "sv-akar", assetId = 74875760901849 },
	{ name = "sv-batu", assetId = 85633501712947 },
	{ name = "sv-batu-lumut", assetId = 138294883105807 },
	{ name = "sv-bos-beruang", assetId = 108632275985493 },
	{ name = "sv-bunga", assetId = 75745562005623 },
	{ name = "sv-gerbang-hutan", assetId = 114885711900164 },
	{ name = "sv-jamur", assetId = 111340357425411 },
	{ name = "sv-kaleng-siram", assetId = 78044290261274 },
	{ name = "sv-kios", assetId = 76171704794250 },
	{ name = "sv-laba-laba-mutan", assetId = 125582820962246 },
	{ name = "sv-lapak", assetId = 86447134964673 },
	{ name = "sv-lencana-berlian", assetId = 95876283118742 },
	{ name = "sv-lencana-emas", assetId = 110949504907124 },
	{ name = "sv-lencana-master", assetId = 113984563092185 },
	{ name = "sv-lencana-perak", assetId = 112690820486935 },
	{ name = "sv-lencana-perunggu", assetId = 97372973993736 },
	{ name = "sv-pagar", assetId = 111935180770343 },
	{ name = "sv-palu", assetId = 77619978559097 },
	{ name = "sv-papan-nama", assetId = 123038040761520 },
	{ name = "sv-papan-ranking", assetId = 100178810710822 },
	{ name = "sv-pedang", assetId = 97511755498602 },
	{ name = "sv-petak-spesial", assetId = 137342701562640 },
	{ name = "sv-petak-tanah", assetId = 107359775870229 },
	{ name = "sv-podium", assetId = 135794114303414 },
	{ name = "sv-pohon-hutan-1", assetId = 98413698209143 },
	{ name = "sv-pohon-hutan-2", assetId = 77680731852486 },
	{ name = "sv-pohon-hutan-3", assetId = 104704725379233 },
	{ name = "sv-pohon-kebun", assetId = 74217100650777 },
	{ name = "sv-potion", assetId = 71522758371031 },
	{ name = "sv-pupuk", assetId = 138569384776208 },
	{ name = "sv-semak", assetId = 84532577259032 },
	{ name = "sv-semak-duri", assetId = 135913794145208 },
	{ name = "sv-serigala-mutan", assetId = 118210596874139 },
	{ name = "sv-sprinkler", assetId = 122821542978030 },
	{ name = "sv-tongkat", assetId = 89115700145582 },
	{ name = "sv-ular-mutan", assetId = 133378170948966 },
}

local modelsFolder = ServerStorage:FindFirstChild("Models")
if not modelsFolder then
	local f = Instance.new("Folder")
	f.Name = "Models"
	f.Parent = ServerStorage
	modelsFolder = f
end
assert(modelsFolder, "Failed to create ServerStorage.Models")

local inserted, skipped, failed = 0, 0, 0

for idx, entry in MODELS do
	if (modelsFolder :: Folder):FindFirstChild(entry.name) then
		skipped += 1
		print(string.format("[%d/%d] SKIP (sudah ada): %s", idx, #MODELS, entry.name))
		continue
	end

	local ok, containerOrErr = pcall(function()
		return InsertService:LoadAsset(entry.assetId)
	end)
	if not ok or not containerOrErr then
		failed += 1
		warn(string.format("[%d/%d] GAGAL LoadAsset %s (%d): %s", idx, #MODELS, entry.name, entry.assetId, tostring(containerOrErr)))
		continue
	end

	local container = containerOrErr :: Model
	local target: Instance = container:GetChildren()[1] or container
	target.Name = entry.name

	for _, desc in target:GetDescendants() do
		if desc:IsA("BasePart") then
			desc.Anchored = true
		elseif desc:IsA("LuaSourceContainer") then
			-- Hapus script apa pun jika ada demi kepatuhan keamanan
			desc:Destroy()
		end
	end

	target.Parent = modelsFolder
	if target ~= container then
		container:Destroy()
	end
	inserted += 1
	print(string.format("[%d/%d] OK: %s (%d)", idx, #MODELS, entry.name, entry.assetId))
	task.wait(0.05)
end

ChangeHistoryService:SetWaypoint("Insert 36 sv-* models into ServerStorage.Models")
print(string.format("SELESAI -> inserted=%d skipped=%d failed=%d", inserted, skipped, failed))
