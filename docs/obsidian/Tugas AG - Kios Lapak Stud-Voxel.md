---
tags: [seed-hunt, delegasi, prompt-ag, model-3d]
---
# Tugas AG — Bikin Ulang Toko Bibit + Lapak Jual (Stud-Voxel)

> Paste "Skill - Codebase Reference.md" dulu kalau sesi baru, baru paste blok di bawah.
> Output taruh di `imports/model/`. CC yang upload, pasang ke Studio, dan commit. AG jangan upload atau sentuh Studio.

## Masalah
Di Studio sekarang, kios **Toko Bibit** dan **Lapak Jual** masih model halus (kayu mulus, mesh chibi), sedangkan pohon, bunga, karakter, dan tas buah di map sudah **stud-voxel** (blocky, ada studs, kayak Grow A Garden). Hasilnya style kios dan dunia tidak nyambung. Kios dan lapak harus dibikin ulang dengan style yang sama seperti pohon dan karakter.

Screenshot referensi (lihat dua-duanya):
- `C:\Users\breel\Documents\roblox\imports\ref\stall-ref-1.png`
- `C:\Users\breel\Documents\roblox\imports\ref\stall-ref-2.png`

## Yang harus tetap sama (isi dan tata letak dari screenshot)
**Toko Bibit (kios kiri):**
- Papan nama coklat di atas tiang tengah, tulisan krem "TOKO BIBIT" (huruf tebal bulat, harus terbaca).
- Rangka kayu coklat dengan 4 tiang, atap datar tipis di atas, depan terbuka.
- Rak 3 tingkat di belakang berisi kotak/bungkus bibit berwarna (teal, hijau, merah, kuning).
- Meja counter kayu muda di depan.

**Lapak Jual (lapak kanan):**
- Papan nama coklat "LAPAK JUAL" di atas tiang pendek, ada deretan titik biru kecil di tepi atap.
- Atap miring kayu muda, 2 tiang depan, badan lapak merah-bata di bawah.
- Hasil panen menumpuk di atas meja: kubis hijau, labu/buah kuning, terong ungu.

Ukuran footprint, tinggi, titik pivot (center-bottom), dan nama mesh harus **sama** dengan `blender-kios.fbx` / `blender-lapak.fbx` yang sekarang, supaya bisa menggantikan langsung. Cek lewat `imports/model/blender-kios.py` dan `blender-lapak.py`.

## Style (wajib)
- Pakai skill **LihFolk Stud-Voxel**, jalur **brick pipeline**: `C:\Users\breel\Documents\roblox\Folk Stud-Voxel Model Skill\lihfolk-stud-voxel\` (baca `SKILL.md`, pakai tekstur studs persegi `assets\roblox_square_studs.png`).
- Sudah ada versi lama `imports/model/sv-kios.py` dan `sv-lapak.py`. **Jangan salin buta.** Bandingkan dengan screenshot: versi lama atapnya hijau dan bentuknya beda dari yang ada di map. Mulai dari file itu kalau berguna, tapi cocokkan dengan screenshot: warna, proporsi, papan nama, isi rak, hasil panen.
- Palet: kayu `#B07A4A` (gelap `#7A502D`, muda `#CFA06E`), krem `#FFF4DC`, oranye `#FF9A3C`, merah-bata untuk badan lapak, hijau daun `#4CAF50`. Maksimal 16 warna per model.
- Satu outline hitam siluet, seam hanya di permukaan, tidak ada brick melayang (flood fill 26-connected), tidak ada lubang atau clipping.
- Papan nama: huruf dari brick yang tebal dan terbaca dari jauh (jarak kamera di screenshot). Kalau huruf brick susah terbaca, boleh pakai plat krem rata dengan huruf coklat tua.
- Cocokkan stud dan skala dengan pohon voxel yang sudah ada (`sv-pohon-kebun.py`): ukuran stud harus sama supaya tidak terlihat beda skala di map.
- Statis, tanpa rig. Blender headless saja, path: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe` (path `F:\apk\blender` tidak ada di komputer ini).

## Langkah
1. Tulis daftar proporsi (rasio lebar:tinggi:dalam dari screenshot) dan 5 ciri khas tiap kios.
2. Bikin `imports/model/sv2-kios.py` dan `imports/model/sv2-lapak.py` (nama baru, **jangan timpa** `sv-*.py` atau `blender-*.fbx`).
3. Render, buat `side_by_side.png` (screenshot kiri, render kanan), cari semua beda, perbaiki. Maksimal 6 ronde.
4. Audit akhir semua sisi: brick melayang, lubang, clipping, tulisan terbaca.
5. Ekspor GLB ke `imports/model/sv2-kios.glb` dan `sv2-lapak.glb` (+ `sheet.png`).

## Laporan balik (taruh di bawah ini atau di Log Handoff)
- path .py, .glb, sheet.png, side_by_side.png
- jumlah brick dan ukuran stud (X × Y × Z)
- skor jujur /10 dan beda yang tersisa
- konfirmasi ukuran dan pivot sama dengan model lama

## Hasil AG
_(diisi AG)_
