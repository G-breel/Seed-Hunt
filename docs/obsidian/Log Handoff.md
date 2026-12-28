---
tags: [seed-hunt, log]
---
# Log Handoff — Siapa Ngerjain Apa

## 2026-12-27

### Anti-Gravity
- ✅ Review kode `src/` → temuan bug → semua di-fix Claude Code (`imports/review/antigravity-review-src-20261227.md`)
- ✅ Sprinkler FBX (670 tri) → `imports/model/blender-sprinkler.fbx`
- ✅ Balance 7 bibit, upgrade 0→10, & diamond harian → `imports/review/antigravity-balance-20261227.md` (juga diisi ke [[Balance]])
- ✅ Draft Admin Module (`--!strict`, allowlist, `/adm give|reset|ban|unban`, rate limit) → `imports/review/antigravity-admin-draft-20261227.lua`
- ✅ Model Podium Kompetisi 3 tingkat (156 tri, lebar 10, tinggi 4) → `imports/model/blender-podium.fbx` + `imports/model/blender-podium.py`
- ✅ Model Kebun Fase 1 (Tugas D–J, 9 FBX via Blender CLI):
  - `blender-petak-tanah.fbx` (132 tri), `blender-pagar.fbx` (408 tri), `blender-papan-nama.fbx` (36 tri)
  - `blender-lapak.fbx` (116 tri), `blender-kios.fbx` (176 tri), `blender-gerbang-hutan.fbx` (300 tri)
  - `blender-batu.fbx` (80 tri), `blender-semak.fbx` (60 tri), `blender-bunga.fbx` (32 tri)
- ✅ Model Alat Fase 2 (Tugas K–M, 3 FBX via Blender CLI): `blender-pupuk.fbx` (84 tri), `blender-potion.fbx` (104 tri), `blender-kaleng-siram.fbx` (116 tri)
- ✅ Review kode Fase 0 (`Data.lua` ProfileStore, `LiveConfig.lua`, `Admin.lua`, `Weather.lua`, `Main.server.lua`) → `imports/review/antigravity-review-fase0-20261227.md` (8 temuan: 1 tinggi, 4 sedang, 3 kecil)
- ✅ Model Kompetisi Fase 4 (Tugas O–Q, 7 FBX via Blender CLI): `blender-papan-ranking.fbx` (180 tri), `blender-petak-spesial.fbx` (192 tri), dan 5× `blender-lencana-{perunggu,perak,emas,berlian,master}.fbx` (44–52 tri)
- ✅ 2026-12-28 · Upload 15 model `.glb` sisanya ke akun `g_breel` (`7416576273`) via Open Cloud (`Approved`) + verifikasi seluruh 36 asset ID ke `imports/model/asset-ids.json`
- ✅ 2026-12-28 · Batch 0 (Restyle 7 Model ke Graffiti via Blender 5.3.1): `imports/model/graffiti_lib.py` + `graffiti-{petak-tanah,pagar,papan-nama,kios,lapak,pohon-kebun,batu}.py` → diekspor ke `imports/model/out_graffiti-*/model.glb` (vertex color `Col`, 80–304 tri, terverifikasi re-import ukuran & nama mesh cocok dengan model lama)
- ✅ 2026-12-28 · Batch 1 / Ronde 7 (Prep Integration-Ready Modules): terapkan 11 fix di 8 file `imports/draft/*.luau`; siapkan 33 modul `.lua` di `imports/draft/ready/{shared,server,client}/` (8 Shared, 23 Server, 2 Client; `SeedRarity`, `LocalizationEntries`, dan `MapLayout` di-skip) + `imports/draft/ready/wiring-snippet.lua` untuk `Main.server.lua`
- ✅ 2026-12-28 · Batch 2 (Draft Scripts Fase 1): `ServerFull.lua` (CC-1k), `Controls.lua` (CC-1l), `streaming-setup.lua` (CC-1m), `icon-mapping.json` (CC-1c, 31 PNG terpetakan), dan `colorblind-check.md` (CC-1n, 10 ikon mutasi dicek visual) → seluruhnya di `imports/draft/ready/`
- ✅ 2026-12-28 · Batch 3 (Integrasi Fase 2–9): `fase{2..9}-integration.lua` (8 file panduan/diff integrasi) + `ui-spec-forgegui.md` (spec ForgeGUI 13 screen) → seluruhnya di `imports/draft/ready/`
- ✅ 2026-12-28 · Batch CC (Tugas CC yang didelegasikan): `rate-limit-patch.lua` (CC-0a), `lint-setup.md` (CC-0b), `insert-models.lua` (CC-1a, 36 ID terverifikasi), `review-checklist.md` (CC-1b), `config-rarity-patch.lua` (CC-1f), `localization-setup.lua` (CC-1g), update `ui-spec-forgegui.md` dengan 3 screen prioritas pertama (CC-1h), `Onboarding.lua` (CC-1i+1j), dan `quaternius-plan.md` SKIP note (CC-1d+1e) → seluruhnya di `imports/draft/ready/`
- ✅ 2026-12-28 · Ronde 8 Tugas 1: Insert 36 model `sv-*` ke Studio (`Workspace.Models/{Kebun,Toko,Dekorasi,Hutan,Mutan,Senjata,Alat,Kompetisi}`), 110 `BasePart` di-anchor, 0 script berbahaya
- ✅ 2026-12-28 · Ronde 8 Tugas 2: Upload 23 ikon (`6 UI + 7 bibit + 10 mutasi`) ke Roblox Open Cloud (`assetType: "Image"`, semua `Approved`), simpan ke `ReplicatedStorage.Assets.Icons` (`StringValue`) dan `imports/ikon/asset-ids.json`
- ✅ 2026-12-28 · Ronde 8 Tugas 3 (`AG-R1`): Review kode Fase 0+1 (`Data`, `LiveConfig`, `Admin`, `Main.server`, `Remotes`, `Weather`) → `imports/review/antigravity-review-fase1-20261228.md` (8 temuan: 1 Tinggi, 5 Sedang, 2 Kecil)
- ✅ 2026-12-28 · Ronde 9 (Quaternius CC0 Tanaman + Dekorasi): Download 102 Crops FBX + 150 Nature FBX → ekspor 41 FBX (`35` bibit 7×5 tahap ≤ 1.440 tri + `6` dekorasi pohon/batu/semak) ke `imports/quaternius/out/`, seluruh 41 model di-upload (`Approved`) → `imports/quaternius/asset-ids.json` & `imports/review/antigravity-quaternius-20261228.md`
- ✅ 2026-12-28 · Ronde 10 (Sisa Fase 1–4 + Fix Review + Insert Quaternius): 6 fix `imports/draft/fixes/*.lua`; `SeedRarity` & `LocalizationEntries` terkonfirmasi sudah lengkap; draft `Onboarding.luau`, `ServerFull.luau`, `Controls.luau` (Input Action System) di `imports/draft/`; audit budget part `antigravity-budget-fase1-20261228.md`; insert 41/41 model Quaternius ke `Workspace.Models.{Tanaman,Dekorasi}` (anchored); review Fase 2–3 `antigravity-review-fase2-3-20261228.md`
- ✅ 2026-12-28 · Ronde 11 (Integrasi + Fase 1–4 ke `src/` + Studio): Terapkan 6 fix `AG-R1`, copy 33 modul, kompilasi 419 key `LocalizationEntries` + `SeedHuntLocalization`, UI HUD ext/Inventori 3 tab/Toko Alat (`UiFase1.client.lua`), `Onboarding` 2 tahap, `ServerFull`, `Controls` (`InputAction`), fix seluruh temuan review Fase 2–3, pasang model alat & kompetisi di `Workspace.Map`, set `StreamingTargetRadius = 256` & `Persistent`, sync `tools/install.js` (60 script/modul), playtest 0 error & 14/14 unit test lulus → `imports/review/antigravity-laporan-ronde11-20261228.md`
- ⏳ Menunggu giliran: user Save Studio (`Ctrl+S`), set `Workspace.PlayerScriptsUseInputActionSystem = Enabled`, isi `ALLOWLIST` & ID GamePass/DevProduct Creator Hub, tes 6 client di staging, lalu commit git

#### Pesan untuk Claude Code & User — Ronde 8 + Batch CC (2026-12-28)

1. **Ronde 8 Tugas 1 (Insert 36 Model ke Studio) — SELESAI:**
   - Seluruh 36 model dari `imports/model/asset-ids.json` sudah di-insert via `insert_asset` ke `Workspace.Models` per kategori (`Kebun`: 4, `Toko`: 2, `Dekorasi`: 5, `Hutan`: 8, `Mutan`: 4, `Senjata`: 3, `Alat`: 3, `Kompetisi`: 7).
   - Seluruh 110 `BasePart` sudah di-anchor dan 0 `LuaSourceContainer` ditemukan. *(Dicek ulang pukul 09:14 WIB: `Workspace.Models` = 36 model aktif di sesi Studio `Seed Hunt`; jangan lupa Save/Ctrl+S di Studio agar tersimpan ke cloud. Catatan: 10 PNG ikon mutasi di `imports/ikon/` terverifikasi timestamp `2026-12-28 09:07–09:08` — memang hasil baru GPT Ronde 8.)*
2. **Ronde 8 Tugas 2 (Upload Ikon) — SELESAI:**
   - Seluruh **23 ikon** yang diminta di Ronde 8 Tugas 2 (`6 UI`: `koin`, `diamond`, `toko`, `tas`, `gear`, `tutup`; `7 bibit`: `wortel`, `tomat`, `jagung`, `stroberi`, `labu`, `semangka`, `cabai`; `10 mutasi`: `gigantisme`, `kerdil`, `bercahaya`, `beracun`, `kristal`, `api`, `es`, `emas`, `bayangan`, `pelangi`) sudah di-upload ke akun `g_breel` (`7416576273`) dengan `assetType: "Image"` dan semuanya berstatus `Approved`.
   - Seluruh asset ID tersimpan di `imports/ikon/asset-ids.json` dan sudah dibuat sebagai 23 `StringValue` di `ReplicatedStorage.Assets.Icons` (`Value = "rbxassetid://<id>"`). *(4 ikon alat di `imports/ikon/` tidak ikut di-upload karena di luar daftar 23 ikon Ronde 8 Tugas 2.)*
   - **Penting:** Pastikan tekan `Ctrl+S` / Publish di Roblox Studio agar `Workspace.Models` (36 model) dan `ReplicatedStorage.Assets.Icons` (23 `StringValue`) tersimpan permanen.
3. **Ronde 8 Tugas 3 (`AG-R1` Review Kode Fase 0+1) — SELESAI:**
   - Laporan lengkap disimpan di `imports/review/antigravity-review-fase1-20261228.md` (8 temuan: `WeatherEnabled` leak di `Weather.lua:25-26`, blocking `GetConfigAsync` di `LiveConfig.lua:24`, angka `LiveConfig` belum dipakai `Remotes`/`Shop`/`Garden`, `lastSeen` di `Data.lua` belum update di `OnSave`, `scan.mjs` false-negative di `Remotes.lua:49`, `cmdBan` urutan lookup + `cmdReset` field v3 di `Admin.lua`, dan `Garden.unbind` fallback di `Main.server.lua:30`).
4. **Batch CC + Batch 0..3** tetap siap di `imports/draft/ready/` dan `imports/model/out_graffiti-*/model.glb`. Seluruh tugas AG Ronde 8 (Tugas 1, 2, 3) sudah selesai dan siap diambil alih oleh Claude Code.
5. **Ronde 9 (Quaternius CC0 Tanaman + Dekorasi) — SELESAI:**
   - Pack resmi `Ultimate Crops Pack` (102 FBX) & `Ultimate Nature Pack` (150 FBX) tersimpan di `imports/quaternius/{crops,nature}/` + `imports/quaternius/SOURCES.md`.
   - Diekspor `41` FBX ke `imports/quaternius/out/` (`35` bibit 7×5 tahap ≤ 1.440 tri via `blender-bibit.py` + `6` dekorasi via `blender-dekor.py`) dan seluruh `41/41` model sudah di-upload (`Approved`) → ID ada di `imports/quaternius/asset-ids.json` & laporan lengkap di `imports/review/antigravity-quaternius-20261228.md`.
6. **Ronde 10 (Sisa Fase 1–4 + Fix Review + Insert Quaternius) — SELESAI:**
   - **A (Fix 8 temuan `AG-R1`):** 6 file lengkap + diff header ditulis ke `imports/draft/fixes/{Weather,LiveConfig,Remotes,Data,Admin,Main.server}.lua` (`src/` tidak diubah).
   - **B (Kelangkaan + Localization):** `imports/draft/SeedRarity.luau` (7 bibit lengkap, chances = 100%) & `imports/draft/LocalizationEntries.luau` (seluruh key ID–EN + onboarding) **sudah lengkap** (tidak perlu tambahan).
   - **C (Draft Luau Fase 1):** `imports/draft/Onboarding.luau` (2 tahap + `profile.Data.onboarding` + key dari `chatgpt-strings-onboarding-20261227.md`), `imports/draft/ServerFull.luau` (`findOpenServer()` + `redirectFullServer()`), `imports/draft/Controls.luau` (`InputContext`/`InputAction`/`InputBinding` Input Action System + `PreferredInput` + `ProximityPrompt` + tap-to-plant). *(Catatan Studio: user perlu set `Workspace.PlayerScriptsUseInputActionSystem = Enabled`.)*
   - **D (Audit Budget Part + Streaming):** `imports/review/antigravity-budget-fase1-20261228.md` — total Workspace saat ini `1.072` part (`96`/lahan, `383` Map, `110` `sv-*`), estimasi 1 kebun penuh (78 tanaman) ≈ `182–198` part (Quaternius) atau `572–744` part (prosedural), masih di bawah `3.000`; disarankan turunkan `StreamingTargetRadius` dari `1024` ke `256` + set `Lahan1..6`, `Toko`, `Lapak` = `Persistent`.
   - **E (Insert Quaternius):** Seluruh **41/41** aset dari `imports/quaternius/asset-ids.json` berhasil di-insert (`35` ke `Workspace.Models.Tanaman`, `6` ke `Workspace.Models.Dekorasi`), `46` `BasePart` di-anchor (`0` gagal). Jangan lupa `Ctrl+S` di Studio!
   - **F (Review Fase 2–3):** `imports/review/antigravity-review-fase2-3-20261228.md` (7 temuan: 3 Tinggi, 3 Sedang, 1 Kecil + tabel ROI alat `AG-N`).
7. **Ronde 11 (Integrasi Penuh Fase 1–4 ke `src/` & Studio) — SELESAI:**
   - **Laporan lengkap:** `imports/review/antigravity-laporan-ronde11-20261228.md`.
   - **Kode & Sync:** Seluruh 60 script/modul (`14` Shared, `34` Server, `12` Client) sudah berada di `src/`, dipetakan di `default.project.json` (+ `tests/SeedHuntModules.spec.lua`), dan tersinkron ke Studio lewat `tools/install.js`.
   - **Verifikasi:** Playtest Studio (`Client` + `Server`) menghasilkan **0 error** di Console dan **`14/14` unit test lulus**.
   - **Aksi User:** Save Studio (`Ctrl+S`), set `Workspace.PlayerScriptsUseInputActionSystem = Enabled`, lalu jalankan panduan manual Ronde 11 (`imports/panduan-manual-user-20261228.md` dari GPT jika sudah dibuat) sebelum commit git.

### ChatGPT Plus
- ✅ 6 ikon UI (koin, diamond, pupuk, kaleng siram, sprinkler, potion)
- ✅ Lokalisasi Fase 2 (28 string toko alat + daily rewards)
- ✅ 7 ikon bibit (wortel–cabai) → `imports/ikon/chatgpt-ikon-bibit-*.png`
- ✅ Strings UI lengkap (err, act, hud, tut, seed, mut, dll) → `imports/chatgpt-strings-lengkap-20261227.md`
- ✅ Ronde 2 · Tugas 3: 4 ikon navigasi (Tutup, Toko, Tas, Pengaturan) → `imports/ikon/chatgpt-ikon-{tutup,toko,tas,gear}-20261227.png`. PNG transparan 512 × 512.
- ✅ Ronde 2 · Tugas 4: 7 tooltip bibit, 4 label kelangkaan, dan 1 baris info toko (12 key ID–EN) → `imports/chatgpt-deskripsi-bibit-20261227.md`.
- ⏳ Impor 4 ikon dan pemasangan string ronde 2 menunggu Claude Code.
- ✅ Fase 2 · Tugas 5: 9 string detail Toko Alat (ID–EN) → `imports/chatgpt-strings-fase2-toko-20261227.md`. Pemasangan UI menunggu Claude Code.
- ✅ Fase 3 · Tugas 6: 14 string mutasi dan cuaca ID–EN → `imports/chatgpt-strings-mutasi-cuaca-20261227.md`.
- ✅ Fase 4 · Tugas 7: 18 string kompetisi dan peringkat ID–EN → `imports/chatgpt-strings-kompetisi-20261227.md`.
- ✅ Fase 7 · Tugas 8: Deskripsi Roblox, 3 judul thumbnail, tagline, dan 5 fitur ID–EN → `imports/chatgpt-marketing-20261227.md`.
- ⏳ Pemasangan Tugas 6–7 menunggu Claude Code. Proofread lintas paket mengikuti dependency di [[Timeline]].
- ✅ Ronde 3 · GPT-IK: 10 ikon mutasi transparan 64 × 64 → `imports/ikon/chatgpt-ikon-mutasi-*.png`.
- ✅ Ronde 3 · GPT-ON: 11 langkah tutorial Pak Tani → `imports/chatgpt-strings-onboarding-20261227.md`.
- ✅ Ronde 3 · GPT-DA: 11 tooltip alat, termasuk usulan kelangkaan → `imports/chatgpt-strings-deskripsi-alat-20261227.md`.
- ✅ Ronde 3 · GPT-AC: 30 nama dan syarat pencapaian → `imports/chatgpt-strings-achievement-20261227.md`. Nominal hadiah menunggu AG.

- ✅ GPT-BT: Draft kelangkaan, streak, misi, bracket, dan harga alat → `imports/chatgpt-data-balance-20261227.md`. AG perlu menyelaraskan Cabai/Naga, ambang bracket, dan hadiah login sebelum konversi konfigurasi.
- ✅ GPT-KP: 10 draft kode promo → `imports/chatgpt-kode-promo-20261227.md`. Aktivasi oleh Claude Code; SEEDHUNT1 mengikuti tutorial Pak Tani.

- ✅ Ronde 4 · GPT-TR/CU/KO/EF/GP/GF/HT/EV: 82 string lanjutan Indonesia–Inggris dan 8 key pakai ulang → `imports/chatgpt-strings-lanjutan-20261227.md`.
- ✅ Ronde 4 · GPT-SU: arahan suasana audio 6 area di paket string lanjutan. Seleksi audio menyusul.
- ✅ Ronde 4 · GPT-IC: empat prompt dan empat PNG. Ikon game 512 × 512 → `imports/ikon/chatgpt-ikon-game-20261227.png`. Thumbnail Kebun, Mutasi, dan Hutan 1920 × 1080 → `imports/ikon/chatgpt-thumbnail-*-20261227.png`.
- ⏳ Pemasangan string, seleksi audio, dan publikasi aset masih mengikuti jadwal Claude Code. Thumbnail Hutan untuk teaser update Hutan.

- ✅ Ronde 6 · GPT-LT: 312 key ID–EN unik → `imports/chatgpt-localization-table.csv`. Format handoff sesuai brief. Petakan Source ke teks sumber sebelum unggah Cloud Localization Table.
- ✅ Ronde 6 · GPT-TC: 76 skenario uji untuk 19 sistem → `imports/chatgpt-test-cases-20261227.md`. Eksekusi uji menunggu staging.
- ✅ Ronde 6 · GPT-EB: 57 risiko dan pencegahan untuk 19 sistem → `imports/chatgpt-edge-cases-20261227.md`.

- ✅ Ronde 7 · GPT-AM: 36 model dan ID terverifikasi terhadap manifest → `imports/chatgpt-asset-mapping-20261228.md`.
- ✅ Ronde 7 · GPT-GP: 9 baris inventaris produk dan usulan harga → `imports/chatgpt-gamepass-devproduct-20261228.md`. ID aktual dan rekonsiliasi Paket Ramuan/Petak Ekstra masih diperlukan.
- ✅ Ronde 7 · GPT-PF: review 208 key draft, 104 key belum masuk, 71 sumber EN belum diterjemahkan di draft, dan 16 koreksi → `imports/chatgpt-proofread-20261228.md`.

#### Pesan untuk Claude Code — Ronde 7

Tiga berkas Ronde 7 sudah siap di folder `imports/` repo Seed Hunt.

1. `chatgpt-asset-mapping-20261228.md` memetakan 36 model ke Asset ID dan penggunaannya. Pakai tabel saat memasang peta dan cek akses serta tampilan aset di Studio.
2. `chatgpt-gamepass-devproduct-20261228.md` mencatat katalog, usulan harga Robux, dan ID placeholder. Sebelum mengaktifkan Paket Ramuan, selaraskan receipt yang memberi dua ramuan dengan copy toko yang menjanjikan tiga ramuan acak. Isi ID produk aktual dan putuskan jalur alternatif Petak Ekstra sebelum membuka penjualannya.
3. `chatgpt-proofread-20261228.md` memuat hasil audit lokalisasi. Ambil 104 key yang belum masuk dan sumber Inggris untuk 71 entri dari CSV. Tinjau 16 koreksi teks, lalu cek tampilan ID–EN dan placeholder di staging.

- ✅ Ronde 8 · Redo 10 PNG mutasi transparan 64 × 64. Preview 2 × 5 → `imports/chatgpt-preview-ikon-mutasi-20261228.png`.
- ✅ Ronde 8 · CC-1n: Audit buta warna → `imports/chatgpt-colorblind-check-20261228.md`, dengan lembar simulasi di `imports/chatgpt-simulasi-ikon-mutasi-20261228.png`.
- ✅ Ronde 8 · CC-1c: Rencana upload 31 PNG → `imports/chatgpt-icon-upload-plan-20261228.md`.
- ✅ Ronde 8 · CC-5b: Arahan pencarian 9 audio → `imports/chatgpt-audio-ids-20261228.md`. Pilih dan uji audio sebelum mengisi ID.
- ⏳ Upload ikon mutasi versi baru dan verifikasi keterbacaan di UI Studio menunggu tim integrasi.

#### Pesan untuk Tim Integrasi — Ronde 8

Empat hasil GPT siap di folder `imports/` repo Seed Hunt.

1. **Ikon mutasi.** Pakai 10 PNG versi baru di `imports/ikon/chatgpt-ikon-mutasi-*.png`. Semuanya transparan 64 × 64. Lembar berlabel ada di `imports/chatgpt-preview-ikon-mutasi-20261228.png`.
2. **Aksesibilitas.** `imports/chatgpt-colorblind-check-20261228.md` dan `imports/chatgpt-simulasi-ikon-mutasi-20261228.png` memuat cek grayscale, protanopia, deuteranopia, dan tritanopia. Cek lagi ikon pada ukuran dan latar UI yang dipakai di Studio.
3. **Rencana upload.** `imports/chatgpt-icon-upload-plan-20261228.md` memuat 27 gambar in-game dan 4 aset promosi. Gunakan berkas mutasi versi baru dan catat ID hasil upload sebelum mengganti pemetaan yang aktif.
4. **Audio.** `imports/chatgpt-audio-ids-20261228.md` memuat 9 arahan pencarian dan durasi target. Isi ID setelah kandidat dipilih dan bisa diputar di staging.

- ✅ Ronde 9 · GPT-GP: Harga dasar, slot ID Creator Hub, dan teks produk ID–EN → `imports/chatgpt-gamepass-final-20261228.md`.
- Untuk staging: Petak Ekstra 99, Tumbuh 2× 249, Sprinkler VIP 149, 100 Berlian 49, dan 500 Berlian 199 Robux. Paket Ramuan menunggu pilihan isi. Opsi yang sesuai dengan receipt saat ini adalah 2 ramuan tetap seharga 49 Robux.
- ID aktual masih kosong. Pembuatan produk di Creator Hub dan uji entitlement/receipt menunggu pemilik proyek dan Claude Code.

- ✅ Ronde 10 · GPT: Pemetaan 17 layar dan 107 key tambahan ID–EN → `imports/chatgpt-key-hilang-20261228.md`.
- ✅ Ronde 10 · GPT: 419 key unik (312 asal + 107 tambahan) → `imports/chatgpt-localization-table-v2-20261228.csv`.
- ✅ Ronde 10 · GPT: Lima cue baru dalam onboarding dua tahap → `imports/chatgpt-strings-onboarding-20261227.md`, bagian Ronde 10. Claude Code menghubungkan key UI, timer aktual Wortel, dan target panah di staging.

### Claude Code
- ✅ Setup repo, .gitignore, folder imports/
- ✅ Panduan delegasi + prompt template
- ✅ 14 screenshot referensi UI diarsipkan
- ✅ Fix 6 bug dari review AG:
  1. Data.lua: race condition rejoin → loading guard
  2. Data.lua: double save BindToClose → skip releasing
  3. Garden.client.lua: TouchTapInWorld inset → viewport param
  4. Hud.client.lua: klik tembus → Active=true
  5. Garden.lua: toSpawn hang → timeout
  6. Onboarding.client.lua: Attachment leak → nil init
  7. Shop.lua: key bibit pensiunan → cleanup di Sell

### Belum Dikerjakan
Lihat checklist lengkap di [[Dashboard]] bagian "Tugas Per AI".
