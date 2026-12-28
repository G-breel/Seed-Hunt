# Laporan Quaternius CC0 — Seed Hunt (Ronde 9)

Tanggal: 2026-12-28
Akun Upload: `g_breel` (`7416576273`)
Lisensi: CC0 1.0 Universal (Public Domain) — dicatat di `imports/quaternius/SOURCES.md`

## Ringkasan File

- **Pack Sumber Diunduh:**
  - `imports/quaternius/crops/FBX/`: **102 file FBX** (`Ultimate Crops Pack`, Google Drive resmi dari `quaternius.com`)
  - `imports/quaternius/nature/FBX/`: **150 file FBX** (`Ultimate Nature Pack`, mirror itch.io resmi Quaternius)
- **Model Diekspor (`imports/quaternius/out/`):** **41 file FBX**
  - **35 model bibit** (`7 bibit × 5 tahap`, diproses via `imports/quaternius/blender-bibit.py`)
  - **6 model dekorasi** (`2 pohon, 2 batu, 2 semak`, diproses via `imports/quaternius/blender-dekor.py`)
- **Upload Roblox Open Cloud (`assetType: "Model"`):** **41 / 41 `Approved`**, seluruh asset ID disimpan ke `imports/quaternius/asset-ids.json`.

## Sumber Pack & Penyesuaian per Bibit

| Bibit | Pack | Model Sumber (`crops/FBX/`) | Penyesuaian Blender |
|---|---|---|---|
| `wortel` | Ultimate Crops Pack | `Carrot_1..4` (tahap 4 = muda, tahap 5 = matang) | Recolor oranye cerah + daun hijau segar; scale `0.28 m` → `1.12 m` (±1–4 stud) |
| `tomat` | Ultimate Crops Pack | `Tomato_1..4` | Tahap 4 buah hijau-muda, tahap 5 merah matang; `Tomato_4` di-decimate ke `1.439` tri (`≤ 1.500`) |
| `jagung` | Ultimate Crops Pack | `Corn_1..4` | Recolor kuning emas matang di tahap 5; scale `0.28 m` → `1.12 m` |
| `stroberi` | Ultimate Crops Pack | `BushBerries_1..4` | Berry di-recolor putih-pink (tahap 4) → merah stroberi (tahap 5) |
| `labu` | Ultimate Crops Pack | `Pumpkin_1..4` | `Pumpkin_3` & `Pumpkin_4` di-decimate ke `1.440` tri (`≤ 1.500`); buah hijau (tahap 4) → oranye (tahap 5) |
| `semangka` | Ultimate Crops Pack | `Watermelon_1..4` | `Watermelon_3` & `Watermelon_4` di-decimate ke `1.440` tri (`≤ 1.500`); hijau gelap + strip |
| `cabai` | Ultimate Crops Pack | `Tomato_1..4` (tidak ada cabai bawaan di pack) | Buah pulau material `Red` dipanjangkan vertikal (`Z × 1.70`, `XY × 0.68`) + recolor cabai merah menyala & daun gelap; tahap 4–5 di-decimate ke `1.439` tri |

## Daftar Asset ID & Tri Count (35 Bibit)

| Key | Asset ID | Status | Tri Count | Sumber |
|---|---|---|---:|---|
| `bibit-wortel-tahap1` | `121489824435517` | Approved | 88 | `Carrot_1.fbx` |
| `bibit-wortel-tahap2` | `93692832473140` | Approved | 262 | `Carrot_2.fbx` |
| `bibit-wortel-tahap3` | `134320618470047` | Approved | 408 | `Carrot_3.fbx` |
| `bibit-wortel-tahap4` | `93754672008468` | Approved | 514 | `Carrot_4.fbx` |
| `bibit-wortel-tahap5` | `70610758151889` | Approved | 514 | `Carrot_4.fbx` |
| `bibit-tomat-tahap1` | `107822825097659` | Approved | 60 | `Tomato_1.fbx` |
| `bibit-tomat-tahap2` | `92901905776159` | Approved | 266 | `Tomato_2.fbx` |
| `bibit-tomat-tahap3` | `90252694885114` | Approved | 1194 | `Tomato_3.fbx` |
| `bibit-tomat-tahap4` | `98874706333458` | Approved | 1439 | `Tomato_4.fbx` |
| `bibit-tomat-tahap5` | `84134637977016` | Approved | 1439 | `Tomato_4.fbx` |
| `bibit-jagung-tahap1` | `126149279549571` | Approved | 88 | `Corn_1.fbx` |
| `bibit-jagung-tahap2` | `87775044724013` | Approved | 140 | `Corn_2.fbx` |
| `bibit-jagung-tahap3` | `129324493347135` | Approved | 348 | `Corn_3.fbx` |
| `bibit-jagung-tahap4` | `102774355984498` | Approved | 958 | `Corn_4.fbx` |
| `bibit-jagung-tahap5` | `104650507905796` | Approved | 958 | `Corn_4.fbx` |
| `bibit-stroberi-tahap1` | `129908432880495` | Approved | 88 | `BushBerries_1.fbx` |
| `bibit-stroberi-tahap2` | `81844897906780` | Approved | 140 | `BushBerries_2.fbx` |
| `bibit-stroberi-tahap3` | `108019964147889` | Approved | 164 | `BushBerries_3.fbx` |
| `bibit-stroberi-tahap4` | `133163404993452` | Approved | 892 | `BushBerries_4.fbx` |
| `bibit-stroberi-tahap5` | `108361760862497` | Approved | 892 | `BushBerries_4.fbx` |
| `bibit-labu-tahap1` | `85853497798244` | Approved | 132 | `Pumpkin_1.fbx` |
| `bibit-labu-tahap2` | `77607965634718` | Approved | 862 | `Pumpkin_2.fbx` |
| `bibit-labu-tahap3` | `94325630214317` | Approved | 1440 | `Pumpkin_3.fbx` |
| `bibit-labu-tahap4` | `122947297588211` | Approved | 1440 | `Pumpkin_4.fbx` |
| `bibit-labu-tahap5` | `80988279051109` | Approved | 1440 | `Pumpkin_4.fbx` |
| `bibit-semangka-tahap1` | `94380252316865` | Approved | 132 | `Watermelon_1.fbx` |
| `bibit-semangka-tahap2` | `116098240290241` | Approved | 862 | `Watermelon_2.fbx` |
| `bibit-semangka-tahap3` | `121247942927967` | Approved | 1440 | `Watermelon_3.fbx` |
| `bibit-semangka-tahap4` | `98368644770198` | Approved | 1440 | `Watermelon_4.fbx` |
| `bibit-semangka-tahap5` | `79588067367108` | Approved | 1440 | `Watermelon_4.fbx` |
| `bibit-cabai-tahap1` | `126701523870751` | Approved | 60 | `Tomato_1.fbx` |
| `bibit-cabai-tahap2` | `115606118211512` | Approved | 266 | `Tomato_2.fbx` |
| `bibit-cabai-tahap3` | `101076808548563` | Approved | 1194 | `Tomato_3.fbx` |
| `bibit-cabai-tahap4` | `130638411778916` | Approved | 1439 | `Tomato_4.fbx` |
| `bibit-cabai-tahap5` | `93866617241622` | Approved | 1439 | `Tomato_4.fbx` |

## Daftar Asset ID & Tri Count (6 Dekorasi)

| Key | Asset ID | Status | Tri Count | Batas | Pack & Sumber |
|---|---|---|---:|---:|---|
| `dekor-pohon-1` | `92302078866615` | Approved | 2888 | ≤ 10.000 | Ultimate Nature Pack (`CommonTree_1.fbx`) |
| `dekor-pohon-2` | `127717433201184` | Approved | 1704 | ≤ 10.000 | Ultimate Nature Pack (`BirchTree_1.fbx`) |
| `dekor-batu-1` | `112075944567345` | Approved | 70 | ≤ 1.500 | Ultimate Nature Pack (`Rock_1.fbx`) |
| `dekor-batu-2` | `78308275107686` | Approved | 70 | ≤ 1.500 | Ultimate Nature Pack (`Rock_Moss_1.fbx`) |
| `dekor-semak-1` | `131376152777527` | Approved | 364 | ≤ 1.500 | Ultimate Nature Pack (`Bush_1.fbx`) |
| `dekor-semak-2` | `100360708066696` | Approved | 796 | ≤ 1.500 | Ultimate Nature Pack (`BushBerries_2.fbx`) |

## Catatan Verifikasi

- Seluruh 41 FBX terverifikasi non-kosong di `imports/quaternius/out/`, batas triangle terpenuhi (`bibit ≤ 1.440 ≤ 1.500`, `pohon ≤ 2.888 ≤ 10.000`, `batu/semak ≤ 796 ≤ 1.500`), dan seluruh 41 asset di Roblox Open Cloud berstatus `Approved`.
- **Belum dicek:** Insert ke Studio (sesuai brief Ronde 9 hanya sampai export + upload + `asset-ids.json`). Saat CC/integrator memasukkan FBX/asset ID ke Studio, cek warna/skala di Studio sesuai checklist `rbx-import-asset` (langkah 5).
