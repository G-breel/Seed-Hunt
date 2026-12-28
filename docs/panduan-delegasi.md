# Panduan Delegasi: Seed Hunt

Bagi kerja ke beberapa AI tool supaya hemat token dan paralel.

## Siapa ngerjain apa

| Tugas | Tool terbaik | Alasan |
|---|---|---|
| Kode Luau, pasang di Studio, debug | **Claude Code** (sesi ini) | Sudah konek Roblox Studio MCP + ForgeGUI |
| Render 3D, modeling, animasi | **Blender + AI** (Anti-Gravity / ChatGPT) | Blender MCP bisa kontrol Blender dari AI |
| Concept art, texture, ikon 2D | **ChatGPT Plus** (DALL-E) | Generate gambar langsung |
| Review kode Luau, tulis skrip offline | **Anti-Gravity / ChatGPT** | Kasih konteks dari `src/`, tidak perlu MCP |
| Import aset ke Studio | **Claude Code** | Butuh Roblox Studio MCP |
| Generate UI mockup | **ForgeGUI via Claude Code** | Sudah konek di sini |

---

## Setup MCP untuk Anti-Gravity / Cursor / Windsurf / Claude Desktop

### 1. Blender MCP

Install di Blender supaya AI bisa kontrol Blender (bikin model, render, animasi).

```bash
# Install server
pip install blender-mcp
```

Tambah di MCP config (`claude_desktop_config.json` atau `mcp.json`):

```json
{
  "mcpServers": {
    "blender": {
      "command": "python",
      "args": ["-m", "blender_mcp"],
      "env": {}
    }
  }
}
```

Di Blender: Edit → Preferences → Add-ons → install `blender_mcp` addon → enable → klik "Start MCP Server" di sidebar.

**Tugas untuk Blender MCP:**
- Render low-poly tanaman (wortel, tomat, jagung, dll) kalau Quaternius kurang
- Render ikon 512×512 untuk game
- Buat thumbnail
- Modeling item custom (sprinkler, pupuk, podium)
- Export FBX/GLTF untuk import ke Roblox

### 2. Roblox Studio MCP

Kalau mau tool lain juga konek ke Studio (biasanya cukup Claude Code saja):

```json
{
  "mcpServers": {
    "roblox-studio": {
      "command": "npx",
      "args": ["@anthropic-ai/roblox-studio-mcp@latest"],
      "env": {}
    }
  }
}
```

⚠️ **Jangan jalankan 2 AI yang konek Studio bersamaan** — konflik. Satu-satu.

### 3. ForgeGUI

ForgeGUI biasanya lewat connector Claude.ai, bukan standalone MCP. Pakai dari Claude Code saja.

---

## Batas wilayah — siapa pegang apa, jangan tumpang tindih

### Claude Code (sesi ini) PEGANG:
- Semua file di `src/` — satu-satunya yang boleh edit kode Luau di repo
- Roblox Studio (MCP) — satu-satunya yang konek Studio
- ForgeGUI — satu-satunya yang panggil ForgeGUI
- Import aset ke Studio (`rbx-import-asset`)
- Git commit, push, struktur repo
- File `RENCANA-GAME.md`, `docs/desain/`, `docs/laporan/`

### ChatGPT Plus PEGANG (diperbarui — sisa setengah tugas):
- Generate gambar (DALL-E): ikon 2D, concept art, texture (Tugas 1)
- Copywriting / localization ID+EN (Tugas 4) & brainstorm ide fitur / skrip Luau DRAFT

### Anti-Gravity + Blender CLI PEGANG (ambil setengah tugas ChatGPT):
- Tulis & jalankan script Python via Blender CLI headless (`F:\apk\blender\blender.exe --background --python ...`), export FBX/GLTF (Tugas 2)
- Review kode Luau `src/` offline — bug, exploit, race condition, memory leak (Tugas 3)
- Balance angka & tabel ekonomi game (Tugas 5)
- Animasi karakter/tanaman via Blender CLI

### ATURAN ANTI-NABRAK:
1. **Tidak ada 2 tool yang edit file yang sama.** ChatGPT tulis draft → paste ke Claude Code → Claude Code yang simpan.
2. **Tidak ada 2 tool konek Studio bersamaan.** Tutup koneksi MCP satu sebelum buka yang lain.
3. **Hasil dari ChatGPT/Anti-Gravity disimpan ke folder `imports/`** — Claude Code ambil dari situ.
4. **Penamaan file tidak boleh bentrok:**
   - ChatGPT output: `chatgpt-[tugas]-[tanggal].*` (contoh: `chatgpt-ikon-wortel-20261227.png`)
   - Blender output: `blender-[nama-model].*` (contoh: `blender-wortel-tahap3.fbx`)
   - Claude Code output: nama final tanpa prefix (contoh: `wortel-tahap3.fbx` setelah diimport)
5. **ChatGPT tidak tahu state repo.** Selalu kasih konteks yang dibutuhkan via paste, jangan asumsikan dia ingat sesi sebelumnya.

---

## Konteks proyek — paste di awal sesi ChatGPT / Anti-Gravity

Paste blok ini **sekali** di awal sesi baru supaya mereka tahu apa yang sudah ada:

```
KONTEKS PROYEK: "Seed Hunt" — game Roblox berkebun + kompetisi tanaman mingguan.

STATUS: Fase 0–1 sudah playable (place versi 6). 6 lahan × 24 petak, 7 bibit, tanam/panen berbasis waktu, toko + lapak jual, HUD, Indonesia/Inggris. Kode di src/ (server/client/shared).

REFERENSI UI YANG SUDAH ADA (14 screenshot dari pet simulator):
- 01-shop-eggs: toko dengan tab kategori, kartu item + stok + harga + kelangkaan, timer restock
- 02-hud-main: profil kiri atas (avatar, level, XP, rebirth), mata uang kanan atas, quest sidebar, bottom nav bar, tombol aksi besar kanan bawah
- 03-cash-shop: grid 2×3 paket mata uang, bonus %, badge "Popular"/"Best value"
- 04-settings: slider musik/SFX, toggle ON/OFF, 2 kolom
- 05-trade: panel kiri/kanan simetris, slot grid, Decline/Accept
- 06-leaderboard: podium top 3, daftar di bawah, tab kategori
- 07-codes: input + Redeem, daftar kode + status
- 08-daily-rewards: streak bar 7 hari, Claim, timer reset
- 09-quests: tab Daily/Weekly, progress bar, hadiah, Go/Claim/Done
- 10-menu: grid ikon 5 kolom
- 11-rebirth: Now → Next, keep/reset list, progress bar
- 12-season-pass: free + premium track, tier XP bar
- 13-index: grid koleksi per kategori, found/total, bonus
- 14-pets: grid + detail panel kanan, stats, Equip/Sell
(File gambar ada di docs/referensi-ui/ — lampirkan ke ChatGPT kalau perlu dia lihat.)

POLA UI YANG DIPAKAI:
- Modal tengah dengan judul bergaya banner + ikon + tombol X
- Warna border = warna kelangkaan (abu biasa, biru langka, ungu epik, emas legenda)
- Bottom nav bar tetap: ikon + label, item aktif naik/bercahaya
- Tombol bulat besar untuk aksi utama (Panen)
- Latar modal: biru tua semi-transparan
- Font: bold, tebal, bayangan, huruf besar untuk judul

ADAPTASI UNTUK SEED HUNT:
- Pets → Inventori (bibit + hasil panen)
- Index koleksi → Seed Index (bibit × mutasi)
- Hatch → Panen / Tanam
- Eggs shop → Toko Bibit (tab: Biasa, Langka, Epik, Legenda)
- Pet stats → Tanaman stats (mutasi, berat, harga jual)

GAYA VISUAL 3D:
- Low-poly kartun, warna cerah, TANPA tekstur foto
- Palet: tanah #6B4423, rumput #7CC35A, daun #4CAF50, kayu #B07A4A, langit #8FD3FF
- UI: krem #FFF4DC, oranye #FF9A3C
- Kelangkaan: Abu #B0B0B0, Biru #3FA9F5, Ungu #A259FF, Emas #FFB800
- Mutasi: Emas #FFD23F, Beku #A8E6FF, Listrik #7DF9FF
- Batas: ≤1.500 tri per tanaman, ≤10k per bangunan
- Font Roblox: FredokaOne (judul), BuilderSansBold (teks)

ASET YANG SUDAH ADA:
- Tanaman: Quaternius Ultimate Crops (CC0) — belum diimport, akan dipakai Fase 1
- Hewan: Quaternius Farm Animal (CC0)
- Bangunan: Quaternius Farm Buildings (CC0)
- Alam: Quaternius Ultimate Nature (CC0)
- Hutan: KayKit Forest Nature (CC0)
- Model custom: sprinkler (blender-sprinkler.fbx, 670 tri, sudah jadi)

TOOL: ForgeGUI untuk UI (bukan Subframe). Blender CLI headless untuk 3D (F:\apk\blender\blender.exe).

ATURAN: jangan edit file di src/ atau RENCANA-GAME.md — itu wilayah Claude Code. Output taruh di imports/.
```

---

## Integrasi ChatGPT — per tugas

### Tugas 1: Generate ikon / concept art (DALL-E)

**Kapan:** Fase 1 (ikon bibit), Fase 5 (UI polish), Fase 7 (ikon game + thumbnail)

**Prompt template — paste ke ChatGPT (setelah konteks proyek di atas):**
```
Lihat referensi UI yang sudah ada (deskripsi di konteks proyek).
Gaya: sama dengan referensi — low-poly 3D kartun, warna cerah, TANPA teks di gambar.
Format output: PNG, 512×512.

TUGAS: [ISI DI SINI]
Contoh: "8 ikon bibit sayuran (wortel, tomat, jagung, stroberi, labu, semangka, terong, cabai), masing-masing tampak depan, latar transparan, gaya low-poly cute. Pakai warna dari palet proyek."
```

**Setelah dapat hasil:**
1. Simpan ke `imports/ikon/chatgpt-[nama]-[tanggal].png`
2. Buka Claude Code, minta import ke Roblox: "import ikon dari `imports/ikon/`"

---

### Tugas 2: Blender script (ChatGPT tulis, kamu jalankan)

**Kapan:** Model custom yang tidak ada di Quaternius (sprinkler, podium, perangkap, item hutan)

**Prompt template — paste setelah konteks proyek:**
```
(Kamu sudah punya konteks proyek Seed Hunt di atas — pakai palet dan batas dari situ.)

Tulis script Python untuk Blender 4.x+ yang membuat model low-poly berikut.
Jalankan via CLI: F:\apk\blender\blender.exe --background --python script.py

Aturan:
- Gunakan primitive (cube, cylinder, sphere, cone) lalu edit vertex
- Assign material dengan warna solid dari palet proyek, TANPA texture/image
- Total triangle sesuai batas proyek (≤1.500 tanaman, ≤10k bangunan)
- Skala: 1 Blender unit = 1 Roblox stud = 0.28 meter
- Origin di bawah tengah objek
- Apply semua transform sebelum export
- Export ke FBX di imports/model/blender-[nama].fbx
- Contoh yang sudah jadi: sprinkler (670 tri) — lihat imports/model/blender-sprinkler.py sebagai referensi gaya

MODEL YANG DIBUAT: [ISI DI SINI]
```

**Setelah dapat script:**
1. Copy script → buka Blender → Scripting tab → paste → Run
2. Cek hasilnya, export FBX ke `imports/model/blender-[nama].fbx`
3. Buka Claude Code: "import model dari `imports/model/`"

---

### Tugas 3: Review kode / balance (ChatGPT baca, tidak edit)

**Kapan:** Setelah Claude Code selesai tulis kode, mau second opinion

**Prompt template — paste setelah konteks proyek:**
```
(Kamu sudah punya konteks proyek Seed Hunt di atas.)

Review kode Luau ini. Yang dicari: bug, exploit, race condition, memory leak.
JANGAN suggest refactor atau style — hanya bug dan keamanan.

Aturan tambahan untuk review:
- --!strict di semua file
- Semua hitungan uang dan panen HARUS di server
- Remote: validasi server + rate limit 10/dtk per Remote per pemain
- Data: ProfileStore, session locking, skema berversi
- Tumbuh: hitung dari (now - plantedAt), BUKAN task.wait loop
- Batas offline 12 jam, inventori 500 stack

Review sebelumnya (Anti-Gravity 2026-12-27) sudah menemukan:
- Race condition lock saat rejoin cepat di Data.lua
- Double save saat BindToClose
- TouchTapInWorld/Hud.top di Garden.client.lua
- Attachment awal di Onboarding.client.lua
- Key buah lama di Shop.lua
Jangan ulangi temuan ini — cari yang BARU saja.

```lua
-- [PASTE FILE DI SINI, sebut path-nya]
```
```

**Setelah dapat feedback:**
- Paste temuan ke Claude Code: "ChatGPT nemuin bug ini: [paste]. Fix."
- Claude Code yang edit file, bukan kamu manual.

---

### Tugas 4: Copywriting / localization

**Kapan:** Fase 1 (string Indonesia + Inggris), Fase 7 (deskripsi game)

**Prompt template — paste setelah konteks proyek:**
```
(Kamu sudah punya konteks proyek Seed Hunt di atas — lihat referensi UI untuk tahu layar apa saja yang ada.)

Bahasa: Indonesia dan Inggris.
Nada: ceria, singkat, ramah anak 9+.
Font di game: FredokaOne (judul, huruf besar), BuilderSansBold (teks biasa) — jadi teks harus pendek, muat di tombol.

Tulis teks untuk: [ISI DI SINI]
Contoh: "Semua string UI: tombol tanam, panen, beli, jual, upgrade, pesan error 'server penuh', 'koin tidak cukup', 'inventori penuh'. Format: tabel 3 kolom (key, ID, EN)."
```

**Setelah dapat hasil:**
- Paste tabel ke Claude Code: "tambah ke LocalizationTable"

---

### Tugas 5: Balance / game design brainstorm

**Prompt template — paste setelah konteks proyek:**
```
(Kamu sudah punya konteks proyek Seed Hunt di atas.)

Angka saat ini:
- Start: 50 koin + 3 Wortel gratis
- Wortel: harga 15, tumbuh 30 dtk, jual 22
- Waktu tumbuh: Biasa 30dtk–2mnt, Langka 5–15mnt, Epik 30–60mnt, Legenda 2–4jam
- Harga jual: Biasa 1.5–2×, Langka 2.5–3×, Epik 4–5×, Legenda 8–10×
- Upgrade 6→8 petak ≈ 300 koin (±5 menit farming Wortel)
- Target ±20 diamond gratis/hari
- Rebirth: reset koin & petak, +10% jual per rebirth

PERTANYAAN: [ISI DI SINI]
Contoh: "Berapa harga bibit yang pas untuk 7 bibit awal (Biasa) supaya pemain baru bisa upgrade petak pertama dalam 5 menit tapi tidak terlalu cepat kaya?"

Output: tabel harga bibit + harga jual + waktu tumbuh + koin/menit. Jangan ubah struktur game.
```

---

## Folder `imports/` — titik serah terima

```
imports/
├── ikon/          ← hasil DALL-E dari ChatGPT
│   └── chatgpt-ikon-wortel-20261227.png
├── model/         ← hasil Blender
│   └── blender-sprinkler.fbx
├── texture/       ← texture dari ChatGPT/Blender
│   └── chatgpt-texture-tanah-20261227.png
├── audio/         ← dari Creator Store (download manual)
│   └── panen-pop.ogg
└── review/        ← feedback dari ChatGPT (opsional, bisa paste langsung)
    └── chatgpt-review-data-20261227.md
```

Claude Code ambil dari `imports/`, proses (resize, cek triangle count, hapus script), lalu import ke Studio. File asli di `imports/` tetap sebagai arsip.

---

## Alur kerja lengkap (contoh: bikin sprinkler)

```
Langkah  Siapa          Aksi                                          Output
──────── ────────────── ─────────────────────────────────────────── ──────────────────────
1        Kamu           Paste prompt Blender script ke ChatGPT        Script Python
2        Kamu           Jalankan script di Blender, export FBX        imports/model/blender-sprinkler.fbx
3        Kamu           Bilang Claude Code: "import sprinkler"        —
4        Claude Code    rbx-import-asset, cek triangle, pasang        Model di Studio
5        Claude Code    Tulis kode interaksi sprinkler di src/        Kode siap test
6        Kamu (opsional) Paste kode ke ChatGPT untuk review           Feedback bug
7        Claude Code    Fix bug kalau ada                             Done
```

---

## Checklist sebelum minta ChatGPT

- [ ] Sudah tahu tugas mana dari daftar di atas (ikon/model/review/copy/balance)?
- [ ] Sudah copy prompt template yang benar?
- [ ] Sudah isi bagian `[ISI DI SINI]` dengan detail spesifik?
- [ ] Hasil nanti disimpan ke `imports/[subfolder]/` dengan nama `chatgpt-` atau `blender-`?
- [ ] Setelah selesai, bawa hasilnya ke Claude Code untuk dipasang?

---

## Yang Telah Dikerjakan (Log Handoff AI)

Catatan untuk AI berikutnya (Claude Code / sesi lain) agar tahu apa yang sudah dikerjakan, file baru yang ditaruh di `imports/`, dan bagian yang belum bisa dijalankan. Tidak ada file di `src/`, `RENCANA-GAME.md`, atau Roblox Studio yang diubah (mengikuti **Aturan Anti-Nabrak**).

### 2026-12-27 — Antigravity
- **Selesai:**
  - **Review kode Luau seluruh `src/` (Tugas 3)** → disimpan ke `imports/review/antigravity-review-src-20261227.md`. Mencakup pengecekan aturan proyek (`--!strict`, validasi server, rate limit 10/dtk, `now - plantedAt`, offline cap 12 jam, stack inventori 500) serta temuan bug/race condition (race condition lock saat rejoin cepat di server yang sama pada `Data.lua`, double save saat `BindToClose`, `TouchTapInWorld` / `Hud.top` di `Garden.client.lua`, `Attachment` awal di `Onboarding.client.lua`, key buah lama di `Shop.lua`).
  - **Model Sprinkler 3D + Export FBX (Tugas 2 via Blender CLI)** → script `imports/model/blender-sprinkler.py` dijalankan memakai Blender CLI `F:\apk\blender\blender.exe` (Blender 5.3.1, `--background --python`), menghasilkan **`imports/model/blender-sprinkler.fbx`** (27.820 byte, 670 triangles, tinggi tepat `2.000` stud, origin di dasar tengah, material warna solid tanpa tekstur foto).
- **Info environment & keputusan workflow untuk AI lain:**
  - Keputusan workflow: pakai **Blender CLI** headless (`F:\apk\blender\blender.exe --background --python <script.py>`), tidak perlu setup/buka `blender-mcp` karena semua aset low-poly game ini bisa digenerate dan di-export langsung lewat script Python.
  - **Pembagian tugas diperbarui (2026-12-27):** Antigravity mengambil setengah tugas ChatGPT — yaitu **Blender 3D / script & export FBX (Tugas 2)**, **Review kode Luau (Tugas 3)**, dan **Balance angka (Tugas 5)** — sementara ChatGPT Plus fokus di **Ikon/Texture 2D DALL-E (Tugas 1)** serta **Copywriting/Localization & brainstorm fitur (Tugas 4)**.
  - Setiap selesai pekerjaan baru, log ini akan terus diperbarui agar AI lain (Claude Code / sesi baru) tahu file apa yang dipindahkan/ditaruh di `imports/`.
- **Tidak disentuh (wilayah Claude Code / ChatGPT):**
  - Seluruh file di `src/`, koneksi `Roblox Studio MCP`, `RENCANA-GAME.md`, `docs/desain/`, `docs/laporan/` tidak diubah.
  - **Langkah berikutnya untuk Claude Code:**
    1. Import `imports/model/blender-sprinkler.fbx` ke Roblox Studio (`rbx-import-asset`) dan cek tampilan/material di Studio.
    2. Review dan terapkan perbaikan dari `imports/review/antigravity-review-src-20261227.md` ke `src/` (terutama race condition lock di `Data.lua`).

### 2026-12-27 — ChatGPT | Ikon UI dan lokalisasi Fase 2

- [Lokalisasi Fase 2](../imports/chatgpt-lokalisasi-fase2-20261227.md) memuat 28 key ID/EN untuk Toko Alat, peluang pupuk dan bibit acak, hadiah harian tujuh hari, dan notifikasi.
- Ikon terpisah, dibuat dengan ImageGen bawaan. Spesifikasi prompt bersama adalah tampak depan, low-poly kartun berfaset, warna cerah, tanpa teks atau tekstur foto, dengan latar transparan. Keenam ekspor diverifikasi sebagai PNG 512 × 512 dengan kanal alfa.
  - [Koin Emas](../imports/ikon/chatgpt-ikon-koin-emas-20261227.png) — muka emas #FFD23F, tepi oranye #FF9A3C, satu kilau.
  - [Diamond](../imports/ikon/chatgpt-ikon-diamond-20261227.png) — permata biru langit #8FD3FF, ujung runcing, satu kilau.
  - [Sprinkler](../imports/ikon/chatgpt-ikon-sprinkler-20261227.png) — dua nosel oranye #FF9A3C pada dudukan hijau daun #4CAF50, tanpa semburan.
  - [Pupuk](../imports/ikon/chatgpt-ikon-pupuk-20261227.png) — kantong krem #FFF4DC dengan dasar cokelat kayu #B07A4A dan lambang tunas hijau.
  - [Potion](../imports/ikon/chatgpt-ikon-potion-20261227.png) — botol bulat bertutup gabus dengan cairan ungu #A259FF.
  - [Kaleng Siram](../imports/ikon/chatgpt-ikon-kaleng-siram-20261227.png) — badan oranye #FF9A3C, gagang besar, dan kepala siram biru langit #8FD3FF.
- Serah terima ke Claude Code mencakup impor ikon, pemasangan string ke UI, serta pemeriksaan ukuran ikon dan keterbacaan teks di Studio. Ambil nilai peluang dari konfigurasi game yang berlaku dan tampilkan sebelum pemain membeli. Status Studio belum diverifikasi.

### 2026-12-27 — Claude Code | Bug fix dari review AG
- **Selesai:** 6 bug dari review Anti-Gravity sudah diperbaiki di `src/`:
  1. `Data.lua`: race condition rejoin → tambah `loading` guard cegah load paralel per UserId
  2. `Data.lua`: double save BindToClose → skip player yang sudah `releasing`, tunggu `releasing` selesai
  3. `Garden.client.lua`: TouchTapInWorld inset ganda → parameter `viewport` di `onButton`, panggil `onButton(screen, true)`
  4. `Hud.client.lua`: klik tembus HUD → `Active = true` di `top`, `hint`, `banner`
  5. `Garden.lua`: toSpawn hang → cek `player.Parent` + timeout 10 detik
  6. `Onboarding.client.lua`: Attachment leak → mulai `nil`, cek `not start or`
  7. `Shop.lua`: key buah lama → `data.harvest[key] = nil` di luar `if value`

### 2026-12-27 — Antigravity | Tugas berikutnya (Balance, Admin Draft, Model Podium)
- **Selesai (dari `imports/tugas-berikutnya.md`):**
  - **Tugas A — Tabel Balance 7 Bibit & Upgrade Petak** → `imports/review/antigravity-balance-20261227.md`. Memverifikasi angka `Config.lua` (ROI per tier, simulasi 5 menit pertama >300 koin untuk upgrade ke-1, catatan Wortel 1,47× vs 1,50×), tabel biaya upgrade level 0→10 (`300` sampai `11.533`), serta breakdown pemasukan ±20 diamond/hari.
  - **Tugas B — Draft Admin Module (`--!strict`)** → `imports/review/antigravity-admin-draft-20261227.lua`. Allowlist `UserId`, rate limit admin, perintah `/adm give` (`coins`, `diamonds`, `seeds`), `/adm reset`, `/adm ban` (`Players:BanAsync` + fallback Studio), `/adm unban`, serta `AdminReply` RemoteEvent untuk pesan chat ke admin saja (beserta snippet client `TextChatService`).
  - **Tugas C — Model Podium Kompetisi 3 Tingkat** → `imports/model/blender-podium.py` dijalankan via Blender CLI (`F:\apk\blender\blender.exe --background --python`), menghasilkan **`imports/model/blender-podium.fbx`** (20.092 byte, `156` triangles ≤ 2.000, lebar `10.00` stud, tinggi 1st `4.00` stud, warna Emas `#FFD23F` / Perak `#C0C0C0` / Perunggu `#CD7F32` / trim Krem & Kayu, origin dasar tengah).
- **Tidak disentuh:** `src/`, `RENCANA-GAME.md`, dan Roblox Studio tetap wilayah Claude Code.
- **Langkah berikutnya untuk Claude Code:**
  1. Import `imports/model/blender-podium.fbx` ke Studio (`rbx-import-asset`).
  2. Review dan integrasikan `imports/review/antigravity-admin-draft-20261227.lua` ke `src/server/Admin.lua` (isi `ALLOWLIST`, panggil `Admin.init()` di `Main.server.lua`, dan pasang listener client `AdminReply` untuk `RBXSystem`).
  3. Cek catatan balance di `imports/review/antigravity-balance-20261227.md` (opsional: naikkan harga jual Wortel dari `22` ke `23` jika ingin ROI tepat ≥ 1,5×).

### 2026-12-27 — Antigravity | Model 3D Fase 1 (Tugas D–J, 9 FBX)
- **Selesai (via Blender CLI `F:\apk\blender\blender.exe`, low-poly solid color, origin dasar tengah):**
  - Tugas D: `imports/model/blender-petak-tanah.py` → `blender-petak-tanah.fbx` (132 tri ≤ 200)
  - Tugas E: `imports/model/blender-pagar.py` → `blender-pagar.fbx` (408 tri ≤ 600, pagar 29×21 + gap pintu 4 stud)
  - Tugas F: `imports/model/blender-papan-nama.py` → `blender-papan-nama.fbx` (36 tri ≤ 100)
  - Tugas G: `imports/model/blender-lapak.py` → `blender-lapak.fbx` (116 tri ≤ 500, tinggi 4.00)
  - Tugas H: `imports/model/blender-kios.py` → `blender-kios.fbx` (176 tri ≤ 800, tinggi 5.00, rak 3 tingkat)
  - Tugas I: `imports/model/blender-dekorasi.py` → `blender-batu.fbx` (80 tri ≤ 80), `blender-semak.fbx` (60 tri ≤ 60), `blender-bunga.fbx` (32 tri ≤ 40)
  - Tugas J: `imports/model/blender-gerbang-hutan.py` → `blender-gerbang-hutan.fbx` (300 tri ≤ 500, tinggi 6.00)
- **Belum dikerjakan (menunggu instruksi fase berikutnya):** Tugas K–M (Fase 2: pupuk, potion, kaleng siram) dan Tugas O–Q (Fase 4).
- **Langkah berikutnya untuk Claude Code:** Import ke-9 file `.fbx` Fase 1 dari `imports/model/` ke Studio (`rbx-import-asset`) dan pasang di map.

### 2026-12-27 — ChatGPT | Tujuh ikon bibit dan string UI tambahan

- [Tabel string UI tambahan](../imports/chatgpt-strings-lengkap-20261227.md) memuat 56 key ID/EN. Seluruh 48 key dari brief ada dengan kapitalisasi dan placeholder yang sesuai, ditambah 8 label untuk tanam, tutup, mutasi Bintang, empat nama cuaca, dan Lapak Jual. Paket lokalisasi Fase 2 tetap tersedia sebagai berkas terpisah.
- Tujuh ikon dibuat satu per satu dengan ImageGen bawaan. Prompt bersama meminta satu hasil panen sebagai ikon bibit, tampak depan, terpusat, low-poly kartun berfaset, dan tanpa teks, tekstur foto, atau bayangan di latar. Ketujuh file diverifikasi sebagai PNG 512 × 512 dengan latar transparan.
  - [Wortel](../imports/ikon/chatgpt-ikon-bibit-wortel-20261227.png) — oranye #FF9A3C dan daun #4CAF50.
  - [Tomat](../imports/ikon/chatgpt-ikon-bibit-tomat-20261227.png) — merah dengan tangkai hijau.
  - [Jagung](../imports/ikon/chatgpt-ikon-bibit-jagung-20261227.png) — kuning #FFD23F berkelobot hijau.
  - [Stroberi](../imports/ikon/chatgpt-ikon-bibit-stroberi-20261227.png) — merah dengan biji kuning dan daun hijau.
  - [Labu](../imports/ikon/chatgpt-ikon-bibit-labu-20261227.png) — oranye tua bertangkai cokelat #B07A4A.
  - [Semangka](../imports/ikon/chatgpt-ikon-bibit-semangka-20261227.png) — potongan merah dengan kulit hijau tua.
  - [Cabai](../imports/ikon/chatgpt-ikon-bibit-cabai-20261227.png) — merah melengkung dengan tangkai hijau.
- Claude Code dapat mengambil hasil dari tautan di atas untuk impor dan pemasangan string. Keterbacaan di UI Roblox Studio belum diuji.

### 2026-12-27 — ChatGPT | Ikon navigasi dan deskripsi bibit Fase 1

- [Deskripsi bibit ID–EN](../imports/chatgpt-deskripsi-bibit-20261227.md) berisi 7 tooltip, 4 label kelangkaan, dan 1 baris harga jual serta durasi tumbuh. Seluruh 12 key mengikuti brief Obsidian. Nilai `{time}` dan `{sell}` diisi dari konfigurasi game.
- Empat ikon terpisah dibuat dengan ImageGen bawaan. Prompt bersama meminta satu objek tampak depan, low-poly kartun berfaset, terpusat, tanpa tulisan atau latar. Semua ekspor dicek sebagai PNG 512 × 512 berkanal alfa.
  - [Tutup](../imports/ikon/chatgpt-ikon-tutup-20261227.png) — tombol merah bulat dengan simbol X putih.
  - [Toko](../imports/ikon/chatgpt-ikon-toko-20261227.png) — kios kayu dengan atap hijau dan meja krem.
  - [Tas](../imports/ikon/chatgpt-ikon-tas-20261227.png) — tas kain cokelat dengan wortel dan tomat mengintip.
  - [Pengaturan](../imports/ikon/chatgpt-ikon-gear-20261227.png) — roda gigi abu-abu metalik dengan lubang tengah transparan.
- Claude Code menangani pemasangan string, impor ikon, dan uji tampilan di Studio. Pekerjaan GPT ronde ini mencakup Tugas 3 dan 4 dari Fase 1.

### 2026-12-27 — Antigravity | Model 3D Alat Fase 2 (Tugas K–M, 3 FBX)
- **Selesai (via Blender CLI `F:\apk\blender\blender.exe`, low-poly solid color, origin dasar tengah):**
  - Tugas K: `imports/model/blender-pupuk.py` → `blender-pupuk.fbx` (84 tri ≤ 100, tinggi 1.04 stud)
  - Tugas L: `imports/model/blender-potion.py` → `blender-potion.fbx` (104 tri ≤ 120, tinggi 1.50 stud)
  - Tugas M: `imports/model/blender-kaleng-siram.py` → `blender-kaleng-siram.fbx` (116 tri ≤ 150, panjang 2.16 stud, tinggi 1.32 stud)
- **Belum dikerjakan:** Tugas N (Review Balance Fase 2) & code review tiap fase (menunggu Claude Code selesai implementasi), serta Tugas O–Q (Fase 4).
- **Langkah berikutnya untuk Claude Code:** Import ke-3 model alat (`blender-pupuk.fbx`, `blender-potion.fbx`, `blender-kaleng-siram.fbx`) ke Studio saat masuk Fase 2.

### 2026-12-27 — Antigravity | Review Kode Fase 0
- **Selesai:** Review implementasi Fase 0 (`ProfileStore.lua`, `Data.lua`, `LiveConfig.lua`, `Admin.lua`, `Weather.lua`, `Remotes.lua`, `Main.server.lua`, `default.project.json`) → disimpan ke `imports/review/antigravity-review-fase0-20261227.md`.
- **Temuan utama (8 temuan):**
  1. `[Tinggi]` `Weather.lua`: `SetAttribute("weather", ...)` dipanggil sebelum cek `LiveConfig.flag("WeatherEnabled")` (cuaca tetap tampil di client saat kill switch mati).
  2. `[Sedang]` `LiveConfig.lua`: `ConfigService:GetConfigAsync()` yield di top-level modul (menahan startup `Main.server.lua` sebelum `PlayerAdded:Connect`).
  3. `[Sedang]` `Data.lua`: `lastSeen` hanya ditulis di `Data.release`, belum di `profile.OnSave` / `OnLastSave`.
  4. `[Sedang]` `LiveConfig.lua`: nilai numerik (`RateLimit`, `OfflineCap`, `MaxBuy`, `MaxStacks`, `RestockSeconds`) belum dipakai oleh `Remotes`/`Garden`/`Shop`.
  5. `[Sedang]` `Admin.lua`: `cmdBan` memanggil `GetUserIdFromNameAsync` sebelum `findOnline` (berisiko salah target di Studio/DisplayName).
  6. `[Kecil]` `Data.lua` (`NoAccess` vs `"NotReady"`), `Admin.lua` (`cmdReset` field v3 + `AdminReply` listener client + `ALLOWLIST`), dan `default.project.json` (`ProfileStore` tereplikasi di `ReplicatedStorage.Shared`).
- **Langkah berikutnya untuk Claude Code:** Terapkan perbaikan dari `imports/review/antigravity-review-fase0-20261227.md` ke `src/` (terutama temuan #1–#5).

### 2026-12-27 — ChatGPT | String detail Toko Alat Fase 2

- [String detail Toko Alat](../imports/chatgpt-strings-fase2-toko-20261227.md) memuat 9 key ID–EN untuk Tugas 5. Key dan placeholder sudah diperiksa terhadap brief Obsidian dan paket sebelumnya.
- Claude Code memasang string di UI dan mencocokkan harga isi ulang stok serta batas inventori dengan konfigurasi yang berlaku.

### 2026-12-27 — Antigravity | Model 3D Kompetisi Fase 4 (Tugas O–Q, 7 FBX)
- **Selesai (via Blender CLI `F:\apk\blender\blender.exe`, low-poly solid color, origin dasar tengah):**
  - Tugas O: `imports/model/blender-papan-ranking.py` → `blender-papan-ranking.fbx` (180 tri ≤ 800, lebar 10.50 stud, tinggi 8.05 stud)
  - Tugas P: `imports/model/blender-petak-spesial.py` → `blender-petak-spesial.fbx` (192 tri ≤ 250, tinggi 0.50 stud, ring emas)
  - Tugas Q: `imports/model/blender-lencana.py` → 5 file FBX: `blender-lencana-perunggu.fbx` (44 tri), `blender-lencana-perak.fbx` (48 tri), `blender-lencana-emas.fbx` (52 tri), `blender-lencana-berlian.fbx` (44 tri), `blender-lencana-master.fbx` (52 tri) — seluruhnya ≤ 60 tri, tinggi 0.99 stud.
- **Status Antigravity sekarang:** Seluruh tugas mandiri Blender 3D (Fase 1, 2, 4) sudah selesai. Sisa tugas menunggu Claude Code menyelesaikan implementasi Fase 1–5 (review kode & balance Fase 2) dan Fase 7 (model Fase 8 hutan).

### 2026-12-27 — ChatGPT | Mutasi, kompetisi, dan marketing

- **Tugas 6:** [Mutasi dan cuaca](../imports/chatgpt-strings-mutasi-cuaca-20261227.md) memuat 14 key ID–EN. Pengumuman meteor memakai `wx_meteor_banner` agar nama pendek `wx_meteor` tetap bisa dipakai. Deskripsi mengikuti mekanik yang terdokumentasi.
- **Tugas 7:** [Kompetisi dan peringkat](../imports/chatgpt-strings-kompetisi-20261227.md) memuat 18 key ID–EN. Hadiah partisipasi di brief adalah 5 berlian. Cocokkan dengan konfigurasi kompetisi saat memasang UI.
- **Tugas 8:** [Teks peluncuran](../imports/chatgpt-marketing-20261227.md) memuat deskripsi halaman Roblox di bawah 1.000 karakter per bahasa, tiga judul thumbnail, satu tagline, dan lima fitur dalam ID–EN.
- Key dan placeholder kedua paket UI sudah dicek. Claude Code menangani pemasangan dan uji di Studio. Proofread lintas paket menunggu semua string terpasang sesuai Timeline.

### 2026-12-27 — ChatGPT | Ronde 3

- **GPT-IK:** 10 ikon mutasi PNG 64 × 64 transparan di `imports/ikon/chatgpt-ikon-mutasi-*.png`. ImageGen bawaan memakai prompt bersama bergaya flat dengan kontur hitam tebal, palet jenuh, dan tanpa teks. Simbolnya berupa panah naik, panah turun, sinar, tengkorak, faset kristal, api, keping salju, batangan emas, dua mata, dan garis pelangi. Siluet dan pola tiap ikon dicek pada ukuran akhir dalam warna dan skala abu-abu.
- **GPT-ON:** [Tutorial Pak Tani](../imports/chatgpt-strings-onboarding-20261227.md) memuat 11 langkah, target sorot, posisi panah, dan opsi lewati. Tampilkan langkah fitur terkait saat bisa diakses dan cek kode SEEDHUNT1 sebelum dipakai.
- **GPT-DA:** [Tooltip alat](../imports/chatgpt-strings-deskripsi-alat-20261227.md) memuat 11 alat. Efek mengikuti brief; kelangkaan adalah usulan untuk ditinjau AG.
- **GPT-AC:** [Pencapaian](../imports/chatgpt-strings-achievement-20261227.md) memuat 30 nama dan syarat dalam 5 kategori. Nominal hadiah per pencapaian menunggu keputusan balance AG.
- Claude Code menangani UI ForgeGUI, pemasangan string, impor ikon dan uji Studio. Proofread lintas paket menunggu semua string terpasang.

### 2026-12-27 — ChatGPT | Draft balance dan kode promo

- **GPT-BT:** [Tabel data balance](../imports/chatgpt-data-balance-20261227.md) berisi 7 bibit × 4 kelangkaan, 7 hari hadiah login, 8 misi, 5 bracket, dan harga 8 alat. Peluang per bibit berjumlah 100%. Cek anggaran contoh mencakup koin dan berlian.
- **GPT-KP:** [Kode promo](../imports/chatgpt-kode-promo-20261227.md) berisi 10 kode usulan beserta hadiah, durasi, dan batas global. SEEDHUNT1 diselaraskan dengan tutorial. Semua kode dibatasi sekali per pemain.
- AG perlu menyelaraskan katalog Cabai/Naga, definisi ambang bracket, dan hadiah AG-D6 sebelum konversi konfigurasi. Claude Code menangani integrasi dan aktivasi kode.

### 2026-12-27 — ChatGPT | Ronde 4

- [Paket string lanjutan](../imports/chatgpt-strings-lanjutan-20261227.md) mencakup 82 key ID–EN untuk trade, cuaca, kompetisi, efek panen, pembelian, gifting, hutan, dan event. Delapan key lama digunakan ulang. Paket juga memuat 4 prompt ilustrasi dan arahan suasana audio untuk 6 area.
- Aset dibuat dengan ImageGen bawaan bergaya stud-voxel. [Ikon game](../imports/ikon/chatgpt-ikon-game-20261227.png) berukuran 512 × 512 dengan judul SEED HUNT. Tiga thumbnail PNG berukuran 1920 × 1080 adalah [Kebun](../imports/ikon/chatgpt-thumbnail-kebun-20261227.png), [Mutasi](../imports/ikon/chatgpt-thumbnail-mutasi-20261227.png), dan [Hutan](../imports/ikon/chatgpt-thumbnail-hutan-20261227.png). Thumbnail Hutan disiapkan untuk teaser update Hutan.
- Key, placeholder dan dimensi gambar sudah dicek. Claude Code menangani pemasangan string dan fitur serta publikasi aset. Arahan audio disiapkan untuk seleksi track. Proofread atas string yang sudah dipasang masih mengikuti Timeline.

### ChatGPT | Ronde 6 — CSV dan dokumen QA

- **GPT-LT:** [CSV lokalisasi](../imports/chatgpt-localization-table.csv) berisi 312 key unik dengan header Key, Source, Context, Example, id, en. Semua contoh placeholder terisi dan hasil baca balik cocok. Paket mencakup delapan file brief serta lokalisasi Fase 2 dan deskripsi bibit. Inggris ditambahkan untuk onboarding, tooltip, dan pencapaian yang semula hanya punya Indonesia. Nama dan deskripsi pencapaian punya key terpisah; Onboarding menggunakan ID langkah yang sudah ada.
- CSV mengikuti format serah terima proyek. Untuk unggah ke Cloud Localization Table, isi `Source` dengan teks bahasa sumber, karena CSV serah terima memakai nilai `chatgpt-strings` sebagai penanda paket. Gunakan `Context` berupa path UI bila perlu untuk pencocokan otomatis. Lihat [dokumentasi LocalizationTable Roblox](https://create.roblox.com/docs/reference/engine/classes/LocalizationTable).
- **GPT-TC:** [Checklist QA](../imports/chatgpt-test-cases-20261227.md) mencakup 76 skenario dari 19 sistem, masing-masing happy path, edge, error, dan concurrency.
- **GPT-EB:** [Daftar edge case](../imports/chatgpt-edge-cases-20261227.md) mencakup 57 risiko beserta penyebab dan pencegahan. Skenario dan temuan potensial untuk staging; eksekusi tes dan impor cloud masih menunggu Claude Code.

### 2026-12-28 — ChatGPT | Ronde 7

- **GPT-AM:** [Pemetaan aset](../imports/chatgpt-asset-mapping-20261228.md) merangkum 36 model dan 36 ID unik dari manifest, dengan kategori dan penggunaan. Lokasi MapLayout mengikuti draft. Hak akses dan tampilan menunggu verifikasi Studio.
- **GPT-GP:** [Daftar produk](../imports/chatgpt-gamepass-devproduct-20261228.md) mencakup tiga Game Pass, tiga Developer Product di katalog, satu jalur receipt alternatif, dan dua paket berlian dari rencana UI. Harga Robux berupa usulan dan ID draft masih placeholder. Paket Ramuan dan jalur alternatif Petak Ekstra perlu diselaraskan dengan manfaat yang benar-benar diberikan.
- **GPT-PF:** [Proofread draf](../imports/chatgpt-proofread-20261228.md) mencakup 208 key, 28 entri ber-placeholder yang cocok, 104 key yang belum masuk, 71 sumber EN yang masih berisi Indonesia, dan 16 koreksi teks. Claude Code menangani sinkronisasi dan pengecekan di UI.

### 2026-12-28 — ChatGPT | Ronde 8 dan Batch CC-GPT

- **Redo ikon mutasi:** Sepuluh PNG lama di `imports/ikon/chatgpt-ikon-mutasi-*.png` diganti versi ImageGen flat berwarna jenuh, dengan outline hitam serta simbol unik. Dimensi 64 × 64 dan transparansi diperiksa. [Pratinjau 2 × 5](../imports/chatgpt-preview-ikon-mutasi-20261228.png)
- **CC-1n:** [Laporan buta warna](../imports/chatgpt-colorblind-check-20261228.md) dan [lembar simulasi](../imports/chatgpt-simulasi-ikon-mutasi-20261228.png) memuat grayscale, protanopia, deuteranopia, dan tritanopia pada ukuran 64 px. Bentuk masih berbeda pada latar krem uji.
- **CC-1c:** [Rencana upload 31 gambar](../imports/chatgpt-icon-upload-plan-20261228.md) mencakup 27 gambar in-game dan 4 aset publikasi.
- **CC-5b:** [Arahan audio](../imports/chatgpt-audio-ids-20261228.md) memberi 9 kandidat pencarian dengan target durasi. ID menunggu pilihan dan pengecekan izin di pengalaman.
- Upload gambar dan uji tampilan Studio menunggu tim integrasi. Lembar preview dan simulasi digunakan untuk QA dan berada di luar 31 gambar rencana upload.

### 2026-12-28 — ChatGPT | Ronde 9 — Harga Robux

- [Harga final dan tabel ID](../imports/chatgpt-gamepass-final-20261228.md) memuat sembilan keputusan harga, delapan baris ID kosong, serta nama dan deskripsi produk ID–EN. Rasio harga unit berlian tertinggi terhadap terendah 1,63×, di bawah batas 2×.
- Produk awal untuk staging adalah tiga pass dan paket 100/500 berlian. Paket Ramuan menunggu pilihan isi, Petak Ekstra memakai satu jalur penjualan, dan paket 1.000/5.000 menunggu jadwal rilis serta dukungan katalog dan receipt. Pembuatan produk dan pengisian ID aktual masih menunggu Creator Hub.

### 2026-12-28 — ChatGPT | Ronde 10 — Audit key UI dan onboarding

- [Audit kebutuhan key](../imports/chatgpt-key-hilang-20261228.md) memetakan 17 layar ForgeGUI dan label umum. Ada 107 key baru dengan teks ID–EN.
- [CSV lokalisasi v2](../imports/chatgpt-localization-table-v2-20261228.csv) berisi 419 key unik. Semua 312 baris versi pertama dipertahankan, dan CSV lulus pengecekan header, duplikat, placeholder, serta baca ulang keenam kolom.
- [Tutorial Pak Tani](../imports/chatgpt-strings-onboarding-20261227.md) memuat alur awal dua tahap dan 5 langkah bertanda BARU. Timer membaca durasi dari game. Contoh Wortel awal adalah 30 detik.
- Claude Code menghubungkan key ke UI dan menguji ukuran teks, timer, serta target panah di staging.
