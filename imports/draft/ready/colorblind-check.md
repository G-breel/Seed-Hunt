# CC-1n: Analisis Colorblind 10 Ikon Mutasi (`imports/ikon/`)

Diperiksa visual langsung terhadap seluruh 10 file PNG 64×64 (`chatgpt-ikon-mutasi-*.png`) untuk **Deuteranopia** (buta hijau) dan **Protanopia** (buta merah).

## 1. Inventaris Warna & Bentuk Tiap Ikon

| File | Bentuk/Siluet Utama | Warna Dominan | Persepsi Deuteranopia | Persepsi Protanopia | Status |
|---|---|---|---|---|---|
| `chatgpt-ikon-mutasi-api.png` | Lidah api bertingkat + biji di tengah | Merah-oranye, kuning, biji oranye-krem | Kuning-cokelat + kuning terang | Kuning gelap/kecokelatan + kuning | ⚠️ Warna mirip `bercahaya`/`emas`, bentuk aman |
| `chatgpt-ikon-mutasi-bayangan.png` | Siluet roh/hantu melengkung + 2 mata bulat | Hitam pekat + ring putih + isi merah | Hitam + ring putih + isi kuning-gelap | Hitam + ring putih + isi sangat gelap | ⚠️ Isi mata meredup di protanopia (diselamatkan ring putih) |
| `chatgpt-ikon-mutasi-beracun.png` | Tengkorak + daun di kiri | Krem + rongga hitam + daun hijau neon | Krem + daun kuning-limau | Krem + daun kuning kusam | ✅ Siluet tengkorak sangat unik |
| `chatgpt-ikon-mutasi-bercahaya.png` | Bintang sinar 8-ujung + biji tengah | Kuning cerah + biji oranye | Kuning + kuning-cokelat | Kuning + kuning gelap | ⚠️ Warna mirip `api`/`emas`, bentuk bintang jelas |
| `chatgpt-ikon-mutasi-emas.png` | Nugget bulat di atas batangan trapesium + kilau | Emas kuning-oranye + kilau putih miring | Kuning-emas + kilau putih | Kuning agak gelap + kilau putih | ✅ Siluet batangan + kilau putih jelas |
| `chatgpt-ikon-mutasi-es.png` | Kepingan salju 6-cabang + daun tengah | Biru sedang + daun cyan muda | Biru + biru muda | Biru + biru muda | ✅ Warna & bentuk stabil |
| `chatgpt-ikon-mutasi-gigantisme.png` | Biji + panah **NAIK** di kanan | Hijau limau + panah hijau pastel | Kuning-hijau pucat | Kuning kusam / krem kehijauan | ⚠️ Warna mirip `beracun`/`kerdil` di label kecil |
| `chatgpt-ikon-mutasi-kerdil.png` | Biji kecil + panah **TURUN** di kanan | Biji krem + panah cyan terang | Biru muda/cyan | Biru muda/cyan | ✅ Arah panah turun + warna biru kontras |
| `chatgpt-ikon-mutasi-kristal.png` | Shard kristal asimetris + 2 garis kilau putih | Ungu-violet + kilau putih diagonal | Biru keabu-abuan | Biru tua | ⚠️ Warna bergeser ke biru (mirip `es`), bentuk shard unik |
| `chatgpt-ikon-mutasi-pelangi.png` | Telur/biji oval 6 pita lengkung horizontal | Merah, kuning, hijau, putih, biru, ungu | Pita kuning-kuning-putih-biru-biru | Pita gelap-kuning-putih-biru-biru | ✅ Pola 6 pita horizontal + pita putih tengah tetap terbaca |

## 2. Pasangan Berisiko & Rekomendasi Overlay/Perbaikan

1. **Kelompok Kuning–Oranye–Merah (`api` vs `bercahaya` vs `emas`):**
   - Di deuteranopia & protanopia, merah/oranye/kuning menyatu ke spektrum kuning-cokelat.
   - **Saran:** Pastikan badge selalu menampilkan ikon penuh (jangan diganti dot warna saja) + label teks tooltip. Pada ukuran kecil (≤24 px), pertahankan kontras puncak api putih/terang pada `api` atau tambahkan simbol kecil `✦` di tengah `bercahaya` bila diperlukan.
2. **Kelompok Biru–Ungu (`kristal` vs `es`):**
   - Ungu pada `kristal` terbaca biru oleh penderita deuteranopia dan protanopia.
   - **Saran:** Bentuk shard tajam + 2 garis kilau diagonal sudah membedakannya dari snowflake `es` — pastikan background badge tidak biru pekat agar outline hitam tetap terbaca.
3. **`bayangan` pada Protanopia:**
   - Merah murni pada dua mata tampak sangat gelap bagi penderita protanopia. Karena dikelilingi ring putih tebal, dua mata tetap terlihat di atas badan hitam; sebagai peningkatan opsional, tambahkan titik pupil putih 2×2 px atau geser warna mata ke oranye terang (`#FF6D00`).
4. **`gigantisme` vs `kerdil`:**
   - Hijau limau (`gigantisme`) dan kuning/oranye bisa berdekatan untuk deuteranopia, namun pembeda utamanya adalah arah panah (`↑` vs `↓`) dan ukuran biji. Jangan menyusutkan ikon di bawah 20×20 px di UI.

## 3. Kesimpulan

Seluruh 10 ikon **lolos uji bentuk** karena masing-masing memakai siluet yang berbeda dan outline hitam tebal (bukan sekadar lingkaran warna). Tidak ada blokir rilis untuk Fase 1; cukup pertahankan ukuran minimal ≥20 px di UI serta tampilkan nama mutasi pada tooltip/teks.
