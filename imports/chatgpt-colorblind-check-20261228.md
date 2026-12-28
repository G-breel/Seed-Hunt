# Seed Hunt — Cek Buta Warna Ikon Mutasi Ronde 8

Semua ikon di bawah dicek pada ukuran 64 × 64 dengan latar krem UI. [Pratinjau berlabel 2 × 5](chatgpt-preview-ikon-mutasi-20261228.png) dan [lembar simulasi](chatgpt-simulasi-ikon-mutasi-20261228.png) menggunakan hasil akhir dari folder ikon.

## Metode

Inspeksi visual membandingkan warna asli, grayscale berdasarkan luminans, lalu protanopia, deuteranopia, dan tritanopia. Transformasi simulasi menggunakan matriks Machado dkk. pada tingkat maksimum di RGB linear, lalu dikonversi kembali ke sRGB. Kanal alfa dipertahankan. Ini pemeriksaan desain pada latar yang diuji. [Makalah Machado, Oliveira, dan Fernandes](https://profs.ic.uff.br/~laffernandes/content/publications/journal/2009_tvcg_15%286%29/machado_oliveira_fernandes-tvcg-15%286%29-2009-corrected.pdf)

## Hasil per ikon

| Mutasi | Warna asli dominan | Protanopia dan deuteranopia | Tritanopia | Penanda yang bertahan di grayscale |
|---|---|---|---|---|
| Gigantisme | Kuning cerah | Kuning seperti Bercahaya dan Emas | Merah muda pucat | Panah besar ke atas dan bibit besar di samping |
| Kerdil | Biru muda, aksen kuning | Biru seperti Kristal dan Es | Cyan | Panah besar ke bawah dan bibit kecil terpisah |
| Bercahaya | Kuning keemasan | Kuning seperti Gigantisme dan Emas | Merah muda ke oranye | Sinar runcing mengelilingi bibit |
| Beracun | Ungu jenuh | Biru menyerupai Bayangan | Ungu kusam | Tengkorak lebar, dua mata, dan tetesan |
| Kristal | Cyan es dan putih | Fasad biru pucat seperti Es | Cyan | Bentuk belah ketupat tinggi dan faset dalam |
| Api | Oranye dan krem | Oranye beralih ke kuning zaitun | Merah terang | Siluet api asimetris dengan bibit di dasar |
| Es | Putih dengan biru es | Biru dan putih | Cyan dan putih | Enam cabang keping salju |
| Emas | Kuning emas dan oranye | Kuning seperti Bercahaya | Merah muda seperti Gigantisme | Lingkaran konsentris koin dan bibit timbul |
| Bayangan | Ungu dan hitam | Biru menyerupai Beracun | Ungu kusam | Bulan sabit dan bibit gelap di rongganya |
| Pelangi | Magenta, krem, cyan, ungu | Garis berganti nuansa, garis krem tetap terang | Merah dan cyan tetap kuat | Pita diagonal lebar pada biji oval |

**Hasil:** kesepuluh simbol dapat dibedakan pada inspeksi grayscale di ukuran target, termasuk pasangan dengan warna yang mendekat. Pola dan bentuk pembeda sudah menjadi bagian ikon. Untuk tampilan lebih kecil atau berlatar gelap, cek di UI final dan pertahankan nama mutasi pada tooltip atau label detail. Kontur hitam mengikuti arahan visual. Ketebalannya bervariasi menurut bentuk.

## Prompt yang dipakai

ImageGen bawaan dipakai untuk sepuluh PNG terpisah. Prompt bersama meminta ikon flat 2D satu subjek, isian jenuh, kontur hitam tebal dengan target tampilan 3 px, tanpa gradasi halus atau teks, dan latar transparan. Subjeknya mengikuti kolom penanda di atas. Ekspor dikecilkan ke 64 × 64 dan kanal alfa diverifikasi.
