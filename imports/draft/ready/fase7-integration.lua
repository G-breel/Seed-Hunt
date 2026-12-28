--!strict
-- imports/draft/ready/fase7-integration.lua
-- Panduan integrasi Fase 7 (Soft Launch: ChatSetup, ReportBlock, LoginStreak, DailyQuests, CodeRedeemSystem, Publish Checklist).

-- ============================================================================
-- 1) ChatSetup.lua (Modern TextChatService)
-- ============================================================================
-- Di `Main.server.lua` startup (sudah ada di wiring-snippet.lua):
--   `ChatSetup.setupChat()` -> memastikan `TextChatService.ChatVersion == Enum.ChatVersion.TextChatService`,
--   membuat `TextChannel` yang dibutuhkan, dan mendaftarkan `/trade` serta `/gift`.
-- Sambungkan handler command:
--[[
ChatSetup.setCommandHandler("trade", function(player: Player, targetArg: string)
	-- Lookup pemain target di Players, lalu buka/kirim ProposeTrade
end)
ChatSetup.setCommandHandler("gift", function(player: Player, targetArg: string)
	-- Lookup pemain target di Players, lalu buka GiftGui dengan target terisi
end)
]]
-- Semua teks bebas (seperti pesan gift / nama label) wajib lewat `ChatSetup.filterMessage(text, fromUserId, toUserId)`.

-- ============================================================================
-- 2) ReportBlock.lua -> AnalyticsLogger
-- ============================================================================
-- Daftarkan RemoteFunction `ReportPlayer` dan `BlockPlayer` (dari `RemoteRegistry`):
--   - `ReportPlayer(player, data, targetUserId, reason, detail)`:
--     validasi `Remotes.isInt` + `typeof(reason) == "string"` -> panggil `ReportBlock.reportPlayer(player.UserId, targetUserId, reason, detail)`
--     -> catat juga ke `AnalyticsLogger.logError("PlayerReport", reason, ...)` atau custom funnel/event.
--   - `BlockPlayer(player, data, targetUserId)`:
--     panggil `ReportBlock.blockPlayer(player.UserId, targetUserId, data)` (menyimpan `data.blockedUsers`).
--   - Catatan: ingat `ReportBlock` memakai shortcut per-server state untuk mute; upgrade filter chat per-blocker di client jika diperlukan.

-- ============================================================================
-- 3) LoginStreak.lua di Main.server.lua `onJoin`
-- ============================================================================
-- Di `Main.server.lua` setelah `Data.load(player)` dan `Garden.bind(player, data)`:
--[[
local LoginStreak = require(script.Parent.LoginStreak)
local status = LoginStreak.checkStreak(data)
if status.canClaim then
	-- Opsi A: auto-notify client via RemoteEvent / snapshot flag agar UI LoginStreakGui muncul,
	-- lalu klaim saat pemain tekan tombol Klaim lewat RemoteFunction "ClaimLoginStreak":
	-- local okClaim, reward = LoginStreak.claimReward(data)
	-- if okClaim then Remotes.push(player) end
end
]]
-- Total 7 hari = 545 koin + 25 berlian (selaras GPT-BT).

-- ============================================================================
-- 4) DailyQuests.lua
-- ============================================================================
-- Pool 8 misi harian (3 acak deterministik per UTC date `DailyQuests.getDailyQuests()`).
-- Titik pemanggilan `DailyQuests.recordProgress(data, goalType, amount)`:
--   - `Garden.lua` Plant  -> `recordProgress(data, "plant", 1)`
--   - `Garden.lua` Harvest-> `recordProgress(data, "harvest", 1)` (plus `"rare_harvest"` jika ada mutasi langka)
--   - `Shop.lua` Sell     -> `recordProgress(data, "sell", total)`
--   - `Shop.lua` Buy/BuyTool -> `recordProgress(data, "buy", amount)`
-- RemoteFunction `ClaimDailyQuest(questId)` -> `DailyQuests.claimQuest(questId, data)` -> `Remotes.push(player)`.

-- ============================================================================
-- 5) CodeRedeemSystem.lua
-- ============================================================================
-- RemoteFunction `RedeemPromoCode(rawCode)`:
--   1. Rate limit lewat `Remotes.handle` (10/s)
--   2. Panggil `CodeRedeemSystem.redeemCode(player, rawCode, data)`
--   3. Jika `res.success`, panggil `Remotes.push(player)` agar koin/diamond/item/buff langsung update di HUD
--   4. Kembalikan `(res.success, res.error or res.reward)` ke `CodeRedeemGui`.

-- ============================================================================
-- 6) Publish Checklist (Pre-Launch QA)
-- ============================================================================
-- [ ] Studio Game Settings: "Enable Studio Access to API Services" ON; Third-Party Sales & Teleports OFF (kecuali sub-place Hutan).
-- [ ] MaxPlayers = 6 di place Kebun utama (sesuai `Config.LahanCount = 6`).
-- [ ] Upload & pasang Game Icon 512x512 (`chatgpt-ikon-game-20261227.png`) + 3 Thumbnails (`chatgpt-thumbnail-*.png`).
-- [ ] Isi Deskripsi ID/EN dari `imports/chatgpt-marketing-20261227.md` (< 1000 char).
-- [ ] Isi Maturity & Compliance Questionnaire di Creator Dashboard.
-- [ ] Ganti semua placeholder ID: `ReceiptHandler.Products`, `GamePassHandler.PassIds/DevProductIds`, `AudioAssets`, `ForestMatchmaking.FOREST_PLACE_ID`.
-- [ ] Jalankan compliance scan (`.claude/skills/roblox-compliance/scanner/scan.mjs`) + tes 6 client di staging.

return {}
