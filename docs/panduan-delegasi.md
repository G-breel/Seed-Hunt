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

### ChatGPT Plus PEGANG:
- Generate gambar (DALL-E): ikon, concept art, texture
- Blender scripting: tulis script Python untuk Blender, BUKAN langsung jalankan
- Review/brainstorm: balance angka, ide fitur, copywriting
- Tulis skrip Luau DRAFT — Claude Code yang pasang + edit final

### Anti-Gravity + Blender MCP PEGANG:
- Jalankan Blender langsung (kalau support MCP)
- Render model 3D, export FBX/GLTF
- Animasi karakter/tanaman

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

## Integrasi ChatGPT — per tugas

### Tugas 1: Generate ikon / concept art (DALL-E)

**Kapan:** Fase 1 (ikon bibit), Fase 5 (UI polish), Fase 7 (ikon game + thumbnail)

**Prompt template — paste ke ChatGPT:**
```
Proyek: "Seed Hunt" — game Roblox berkebun.
Gaya: low-poly 3D kartun, warna cerah, TANPA tekstur foto, TANPA teks di gambar.
Latar: transparan atau warna solid bersih.

Palet warna:
- Tanah: #6B4423
- Rumput/daun: #7CC35A / #4CAF50
- Kayu: #B07A4A
- Langit: #8FD3FF
- UI krem: #FFF4DC, oranye: #FF9A3C
- Kelangkaan: Abu #B0B0B0 (Biasa), Biru #3FA9F5 (Langka), Ungu #A259FF (Epik), Emas #FFB800 (Legenda)
- Mutasi: Emas #FFD23F, Beku #A8E6FF, Listrik #7DF9FF

Format output: PNG, 512×512.

TUGAS: [ISI DI SINI]
Contoh: "8 ikon bibit sayuran (wortel, tomat, jagung, stroberi, labu, semangka, terong, cabai), masing-masing tampak depan, latar transparan, gaya low-poly cute."
```

**Setelah dapat hasil:**
1. Simpan ke `imports/ikon/chatgpt-[nama]-[tanggal].png`
2. Buka Claude Code, minta import ke Roblox: "import ikon dari `imports/ikon/`"

---

### Tugas 2: Blender script (ChatGPT tulis, kamu jalankan)

**Kapan:** Model custom yang tidak ada di Quaternius (sprinkler, podium, perangkap, item hutan)

**Prompt template — paste ke ChatGPT:**
```
Tulis script Python untuk Blender 4.x yang membuat model low-poly berikut.

Aturan:
- Gunakan primitive (cube, cylinder, sphere, cone) lalu edit vertex
- Assign material dengan warna solid (lihat palet di bawah), TANPA texture/image
- Total triangle ≤1.500 untuk tanaman, ≤10.000 untuk bangunan
- Skala: 1 Blender unit = 1 Roblox stud = 0.28 meter
- Origin di bawah tengah objek
- Apply semua transform sebelum export
- Export ke FBX, nama file: blender-[nama].fbx

Palet:
- Tanah: (0.42, 0.26, 0.14)
- Rumput: (0.49, 0.76, 0.35)
- Daun: (0.30, 0.69, 0.31)
- Kayu: (0.69, 0.48, 0.29)

MODEL YANG DIBUAT: [ISI DI SINI]
Contoh: "Sprinkler — tabung pendek di tanah, 3 pipa melengkung ke atas, pancuran air dari ujung pipa (pakai cone kecil biru muda). Tinggi total 2 stud."
```

**Setelah dapat script:**
1. Copy script → buka Blender → Scripting tab → paste → Run
2. Cek hasilnya, export FBX ke `imports/model/blender-[nama].fbx`
3. Buka Claude Code: "import model dari `imports/model/`"

---

### Tugas 3: Review kode / balance (ChatGPT baca, tidak edit)

**Kapan:** Setelah Claude Code selesai tulis kode, mau second opinion

**Prompt template — paste ke ChatGPT:**
```
Review kode Luau ini untuk game Roblox "Seed Hunt" (game berkebun).

Aturan proyek:
- --!strict di semua file
- Semua hitungan uang dan panen HARUS di server (anti-exploit)
- Remote: validasi server + rate limit 10 panggilan/dtk per Remote per pemain
- Data: ProfileStore, session locking, skema berversi
- Tumbuh: hitung dari (now - plantedAt), BUKAN task.wait loop
- Batas offline: 12 jam dari lastSeen
- Inventori: stack per (seedId, mutasi, berat), batas 500 stack

Yang dicari: bug, exploit, race condition, memory leak, pelanggaran aturan di atas.
JANGAN suggest refactor atau style — hanya bug dan keamanan.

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

**Prompt template:**
```
Game: "Seed Hunt" — game Roblox berkebun + kompetisi tanaman.
Bahasa: Indonesia dan Inggris.
Nada: ceria, singkat, ramah anak 9+.

Tulis teks untuk: [ISI DI SINI]
Contoh: "Semua string UI: tombol tanam, panen, beli, jual, upgrade, pesan error 'server penuh', 'koin tidak cukup', 'inventori penuh'. Format: tabel 3 kolom (key, ID, EN)."
```

**Setelah dapat hasil:**
- Paste tabel ke Claude Code: "tambah ke LocalizationTable"

---

### Tugas 5: Balance / game design brainstorm

**Prompt template:**
```
Game: "Seed Hunt" — game Roblox berkebun + kompetisi tanaman mingguan.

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
- **Info environment untuk AI lain:**
  - Blender CLI tersedia di `F:\apk\blender\blender.exe` (tidak perlu `blender-mcp` maupun membuka UI Blender; jalankan headless dengan `--background --python <script.py>`).
- **Tidak disentuh (wilayah Claude Code / ChatGPT):**
  - Seluruh file di `src/`, koneksi `Roblox Studio MCP`, `RENCANA-GAME.md`, `docs/desain/`, `docs/laporan/` tidak diubah.
  - **Langkah berikutnya untuk Claude Code:**
    1. Import `imports/model/blender-sprinkler.fbx` ke Roblox Studio (`rbx-import-asset`) dan cek tampilan/material di Studio.
    2. Review dan terapkan perbaikan dari `imports/review/antigravity-review-src-20261227.md` ke `src/` (terutama race condition lock di `Data.lua`).
