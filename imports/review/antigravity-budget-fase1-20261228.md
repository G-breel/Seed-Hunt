# Audit Budget Part & Streaming — Fase 1 (2026-12-28)

Sumber data: inspeksi langsung Studio (`Edit` mode via `execute_luau`), `src/shared/Config.lua`, dan `imports/model/asset-ids.json`.

## 1. Kondisi Workspace Saat Ini (Aktual Studio)

- **Total `BasePart` di `Workspace`:** `1.072` part
  - `Lahan1`–`Lahan6`: **96 part / kebun** (`576` part untuk 6 lahan kosong)
  - `Map`: **383 part** (`Toko`: 5, `Lapak`: 5, `Paths`: 7, `Decor`: 366, `Ground`: 0, `SpawnLocation`: 0)
  - `Workspace.Models` (36 aset `sv-*`): **110 part** (`Kebun`: 4, `Toko`: 6, `Dekorasi`: 5, `Hutan`: 12, `Mutan`: 55, `Senjata`: 5, `Alat`: 7, `Kompetisi`: 16)
  - Lainnya (`Terrain` / root): `3` part

## 2. Estimasi Part per Kebun (`Target ≤ 3.000 part`)

Dengan `Config.MaxCapLevel = 18` (`Config.CapFor(18) = 78` tanaman maksimum per kebun) + dekorasi kebun dari `imports/model/asset-ids.json`:

| Komponen per Kebun | Jumlah Instance | Part / Instance | Subtotal Part |
|---|---:|---:|---:|
| Base `Lahan` saat ini (lantai, tanah, pagar, papan, spawn) | 1 | 96 | 96 |
| Upgrade visual `sv-*` (`petak-tanah`, `pagar`, `papan-nama`, `pohon-kebun`, `batu`, `semak`, `bunga`) | 7 (maks ~20 dekorasi) | 1 | 7–20 |
| Alat terpasang di kebun (`sv-sprinkler`) | 1–4 | 1 | 1–4 |
| Tanaman matang **opsi Quaternius (`MeshPart` tunggal)** | 78 (cap maks) | 1 | **78** |
| Tanaman matang **opsi prosedural (`PlantModel.lua`)** | 78 (cap maks) | ~5–8 | **390–624** |

- **Total 1 kebun terisi penuh (78 tanaman):**
  - Pakai model Quaternius (`1 MeshPart/tanaman`): **~182–198 part / kebun** (jauh di bawah batas `3.000` part — hanya `~6,6%` budget).
  - Pakai `PlantModel.lua` prosedural (`~6 part/tanaman`): **~572–744 part / kebun** (`~25%` dari budget `3.000`).
- **Total 6 kebun penuh bersamaan + Hub Map (`383` part):**
  - Opsi Quaternius: `6 × 198 + 383 ≈ 1.571` part seluruh server (`≤ 3.000`).
  - Opsi prosedural: `6 × 744 + 383 ≈ 4.847` part seluruh server → **butuh StreamingEnabled yang efektif** agar client HP hanya memuat ~1–2 kebun di sekitar pemain (`≤ 1.500–2.000` part di memori client).
  - *(Catatan: `Workspace.Models` tidak ikut terhitung di gameplay runtime apabila dipindah ke `ServerStorage`/`ReplicatedStorage` sebelum publish.)*

## 3. Rekomendasi `StreamingEnabled` & Anchor `Persistent`

Saat ini di Studio:
- `workspace.StreamingEnabled = true` ✅
- `workspace.StreamingMinRadius = 64` ✅
- `workspace.StreamingTargetRadius = 1024` ⚠️ **(terlalu besar — pada 1024 stud hampir seluruh map tidak pernah di-stream out di HP)**

Saran konfigurasi Studio:
1. Turunkan `workspace.StreamingTargetRadius` dari `1024` menjadi **`256`** (`StreamingMinRadius = 64` atau `128`, `ModelStreamingBehavior = Default`).
2. Set `ModelStreamingMode = Enum.ModelStreamingMode.Persistent` pada:
   - `Workspace.Lahan1` .. `Workspace.Lahan6` (minimal `Base` & `Soil`, agar `Soil.rects(lahan)` di client `Garden.client.lua` & `Onboarding.client.lua` tidak error saat pemain jauh dari lahannya).
   - `Workspace.Map.Toko` dan `Workspace.Map.Lapak` (agar target panah onboarding & counter prompt selalu tersedia di client).
3. Pertimbangkan `LevelOfDetail = Enum.ModelLevelOfDetail.SLIM` hanya untuk model dekorasi statis di `Map.Decor` (`366` part) jika tempat sudah di-publish dengan Team Create.
4. Pindahkan folder template `Workspace.Models` ke `ReplicatedStorage.Models` / `ServerStorage` sebelum soft launch supaya 110+ part katalog tidak ikut dirender di workspace pemain.
