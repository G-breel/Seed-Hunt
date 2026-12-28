--!strict
-- imports/draft/ready/fase6-integration.lua
-- Panduan integrasi Fase 6 (Monetisasi: GamePassHandler, ReceiptHandler, Petak Spesial Bypass, GiftingSystem).

-- ============================================================================
-- 1) GamePassHandler.lua — PromptGamePassPurchaseFinished & Placeholder IDs
-- ============================================================================
-- TODO sebelum publish: isi ID Creator Dashboard asli di `GamePassHandler.PassIds` dan `DevProductIds`:
--   PetakEkstra = 0, Speed2x = 0, SprinklerVIP = 0
--   Diamond100 = 0, Diamond500 = 0, PotionPack = 0
--
-- Wire di Main.server.lua (atau Monetization.server.lua):
--[[
local MarketplaceService = game:GetService("MarketplaceService")
local GamePassHandler = require(script.Parent.GamePassHandler)
local AnalyticsLogger = require(script.Parent.AnalyticsLogger)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, purchased: boolean)
	if not purchased then
		return
	end
	for passName, id in GamePassHandler.PassIds do
		if id == passId then
			GamePassHandler.grantPassOverride(player, passName, true)
			AnalyticsLogger.logEconomy(player, Enum.AnalyticsEconomyFlowType.Source, "GamePass", 1, 1, "BuyPass:" .. passName)
			break
		end
	end
end)
]]
-- Di `onLeave(player)`: panggil `GamePassHandler.clearCache(player)`.

-- ============================================================================
-- 2) UserOwnsGamePassAsync Cache Pattern (5 menit / per session)
-- ============================================================================
-- `GamePassHandler.ownsPass(player, passName)` saat ini:
--   1. Cek `passCache[player.UserId][passName]`
--   2. Jika nil, loop max 3x `pcall(MarketplaceService.UserOwnsGamePassAsync, ...)` dengan backoff 0.5s * attempt
--   3. Simpan hasil ke `passCache` (opsional: tambah TTL 300 detik jika ingin refresh in-session,
--      atau cukup rely on `PromptGamePassPurchaseFinished` + `clearCache` di `onLeave`).

-- ============================================================================
-- 3) ReceiptHandler.lua — ProcessReceipt Idempotent
-- ============================================================================
-- Pattern idempotent yang sudah ada di `ReceiptHandler.handleReceipt`:
--   1. Lookup `ReceiptHandler.Products[receiptInfo.ProductId]` (unknown -> NotProcessedYet).
--   2. Loop 3x retry (`task.wait(1)`) memanggil `profileResolver(receiptInfo.PlayerId)` -> `Data.get(player)`.
--   3. Cek `profile.processedReceipts[receiptInfo.PurchaseId]`:
--      - Jika sudah ada -> langsung return `Enum.ProductPurchaseDecision.PurchaseGranted` (tidak grant ulang).
--   4. Tambahkan reward (`diamonds`, `items`, atau `passes`), catat `processedReceipts[PurchaseId] = os.time()`,
--      pangkas history jika > 200 entry (`trimHistory`), lalu return `PurchaseGranted`.
--   5. Catatan dari GPT-GP: selaraskan `PotionPack` (100003) agar memberi 3 ramuan sesuai copy UI,
--      dan putuskan jalur alternatif `PetakEkstra` (100004) sebelum launch.

-- ============================================================================
-- 4) Petak Spesial Bypass Rule (Fair Play Kompetisi)
-- ============================================================================
-- Pada `Garden.lua` / `WeeklyJudging.lua` ketika menghitung tumbuh/skor di petak spesial:
--   - Wajib gunakan `GamePassHandler.getCompetitionBenefits()` (extraPlots=0, growthSpeedMultiplier=1.0, sprinklerArea=3).
--   - Jika pemain memiliki GamePass VIP (`ownsPass(player, "SprinklerVIP")` atau `Speed2x`):
--     - JANGAN beri bonus tumbuh/skor berbayar di petak spesial (`CompetitionScoring` hanya dari sellPrice × rarity × mutasi alami).
--     - Jika ada event/cuaca yang memberi pengali negatif (mis. Badai 0.9x), petak spesial dapat meng-ignore pengali negatif
--       (clamp `math.max(1.0, weatherMult)`) atau tetap memakai `1.0` netral agar adil bagi semua tier.

-- ============================================================================
-- 5) GiftingSystem.lua <-> Data.pending
-- ============================================================================
-- - Di `Main.server.lua` `onJoin`: cek antrean hadiah masuk lewat `GiftingSystem.getPendingGifts(player.UserId)`
--   atau `Data.pending` saat player membuka Inbox.
-- - Hubungkan notifier agar penerima yang sedang online langsung menerima `GiftNotification`:
--[[
GiftingSystem.setNotifier(function(receiverId: number, gift)
	local receiver = Players:GetPlayerByUserId(receiverId)
	local remote = RemoteRegistry.getRemote("GiftNotification")
	if receiver and remote and remote:IsA("RemoteEvent") then
		remote:FireClient(receiver, gift)
	end
end)
]]
-- - Klaim hadiah lewat RemoteFunction `ClaimPendingGifts` -> `GiftingSystem.claimGifts(player.UserId, data)`
--   lalu `Remotes.push(player)`.

return {}
