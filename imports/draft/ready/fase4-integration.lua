--!strict
-- imports/draft/ready/fase4-integration.lua
-- Panduan integrasi Fase 4 (Kompetisi Mingguan, Petak Spesial, Leaderboard, Papan Ranking 3D).

-- ============================================================================
-- 1) Petak Spesial (1 per pemain)
-- ============================================================================
-- REKOMENDASI: Buat modul/fungsi helper di Garden.lua (atau CompetitionPlot.lua terpisah yang require Garden & Data)
-- agar logika kebun reguler tetap bersih.
--
-- Struktur di Workspace:
--   - Letakkan 1 instance `sv-petak-spesial` di area Kompetisi (atau 1 slot khusus di tiap Lahan1..6).
--   - Simpan data petak spesial di profil pemain (`data.specialPlot = { s, t, w, m, locked }`).
--   - Saat menanam/tumbuh di petak spesial: WAJIB pakai `GamePassHandler.getCompetitionBenefits()`
--     (growthSpeedMultiplier = 1.0, tanpa bypass pengali berbayar / potion / GamePass VIP).

-- ============================================================================
-- 2) Threshold Bracket 5 Tier (selaras CompetitionScoring.lua & WeeklyJudging.lua)
-- ============================================================================
-- Bracket ditentukan oleh `data.totalCoinsEarned` (akumulasi koin seumur hidup, bukan saldo saat ini):
--   1. Perunggu : totalCoinsEarned < 1,000        | Partisipasi: 15 koin + 5 diamond  | Top 1/2/3 bonus: 120/80/50 koin + 10/7/5 diamond
--   2. Perak    : 1,000 <= totalCoinsEarned < 5,000  | Partisipasi: 20 koin + 5 diamond  | Top 1/2/3 bonus: 210/140/95 koin + 13/9/6 diamond
--   3. Emas     : 5,000 <= totalCoinsEarned < 15,000 | Partisipasi: 25 koin + 5 diamond  | Top 1/2/3 bonus: 350/240/160 koin + 17/12/8 diamond
--   4. Berlian  : 15,000 <= totalCoinsEarned < 50,000| Partisipasi: 35 koin + 5 diamond  | Top 1/2/3 bonus: 550/380/260 koin + 22/15/10 diamond
--   5. Master   : totalCoinsEarned >= 50,000      | Partisipasi: 50 koin + 5 diamond  | Top 1/2/3 bonus: 850/600/420 koin + 28/20/13 diamond
--
-- Rumus skor di dalam bracket: `CompetitionScoring.calculateScore({ sellPrice, rarityMultiplier, mutationMultiplier })` (skala log10).

-- ============================================================================
-- 3) Flow WeeklyJudging <-> Data.lua
-- ============================================================================
-- Jadwal mingguan UTC (Senin 00:00 UTC):
--   1. T - 300 dtk (lockCompetition):
--      `WeeklyJudging.lockCompetition(weekId)` -> tolak submit baru, fire `CompetitionStatus` RemoteEvent ke semua client.
--   2. T + 0..600 dtk (judgeAll + distributeRewards):
--      Kumpulkan submit dari pemain aktif + leaderboard minggu berjalan -> `local winners = WeeklyJudging.judgeAll()`
--      -> `WeeklyJudging.distributeRewards(winners, weekId)` (idempotent per `weekId`).
--   3. Klaim hadiah saat online / saat rejoin (di Main.server.lua `onJoin`):
--      `local rewards = WeeklyJudging.popPendingRewards(player.UserId)`
--      Jika ada hadiah, simpan juga ke `data.pending` jika profil belum sempat diklaim, atau tambahkan langsung
--      `data.coins += r.coins`, `data.diamonds += r.diamonds`, `data.badges[r.badgeId] = true`, lalu `Remotes.push(player)`.
--   4. `WeeklyJudging.resetPlots()` untuk membuka minggu baru.

-- ============================================================================
-- 4) Update Papan Ranking 3D (`sv-papan-ranking`) dari LeaderboardStore
-- ============================================================================
-- Periodik tiap 60 detik (atau saat skor berubah):
--   1. Panggil `LeaderboardStore.getTop("Local", 10)` (dan `"Asia"`, `"Global"` sesuai tab/papan).
--   2. Cari model `PapanRanking` di Workspace -> pastikan ada child `BoardFace` (Part transparan menempel depan model)
--      berisi `SurfaceGui` bernama `"RankingGui"`.
--   3. Isi 3 slot teratas (Rank 1 Emas `#FFD700`, Rank 2 Perak `#C0C0C0`, Rank 3 Perunggu `#CD7F32`) + baris 4–10.

-- ============================================================================
-- 5) Spec SurfaceGui untuk Papan Ranking 3D
-- ============================================================================
--[[
SurfaceGui "RankingGui" (Parent: workspace.Map.PapanRanking.BoardFace)
- Face: Enum.NormalId.Front
- SizingMode: Enum.SurfaceGuiSizingMode.PixelsPerStud
- PixelsPerStud: 40 (untuk papan lebar ~25 stud x tinggi ~20 stud -> ~1000x800 px)
- LightInfluence: 0.2, AlwaysOnTop: false
- Hierarchy:
  - Frame "Root" (Size 1,1, BackgroundColor3 #1F2A38, BackgroundTransparency 0.1)
    - UIPadding (16 px all)
    - TextLabel "Title" (Height 72 px, Font FredokaOne, TextSize 48, Color #FFD23F, Text "KOMPETISI MINGGUAN")
    - Frame "Top3" (Height 240 px, UIListLayout Horizontal, 3 cards: #1 Gold #FFD700, #2 Silver #C0C0C0, #3 Bronze #CD7F32)
      - Per card: TextLabel Rank, TextLabel PlayerName (TextTruncate AtEnd), TextLabel Score (BuilderSansBold 30)
    - ScrollingFrame / Frame "Rows4to10" (UIListLayout Vertical, Padding 6 px)
      - 7 baris (Height 52 px each): Font BuilderSansBold 28, TextColor #FFF4DC
]]

return {}
