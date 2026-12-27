# Rencana Game: Seed Hunt

Prinsip: tiap fase harus menghasilkan game yang bisa dimainkan dulu, baru tambah fitur.

Status sekarang (2026-12-27): **Fase 0–1 versi pertama sudah bisa dimainkan** di place **Seed Hunt** (disimpan ke Roblox, versi 6): 6 lahan × 24 petak, 7 bibit, tanam/panen berbasis waktu, toko + lapak jual, buka petak, tutorial panah, HUD, Indonesia/Inggris. Kode di `src/`, dipasang lewat `node tools/install.js`. Laporan: `docs/laporan/fase0-1-2026-12-27.md`.

## Angka inti (awal, akan di-balance)
- Start: 50 koin + 3 Wortel gratis (harga 15, tumbuh 30 dtk, jual 22).
- Waktu tumbuh: Biasa 30 dtk–2 mnt, Langka 5–15 mnt, Epik 30–60 mnt, Legenda 2–4 jam.
- Harga jual naik dengan waktu tumbuh: Biasa 1,5–2×, Langka 2,5–3×, Epik 4–5×, Legenda 8–10× harga bibit (untung per menit tetap naik tiap tier).
- Bibit Biasa termurah selalu ada di stok.
- Upgrade pertama 6→8 petak ≈ 300 koin (±5 menit dengan Wortel).
- Target ±20 diamond gratis/hari.

---

## Aset: ambil gratis dulu, bikin sendiri kalau tidak ada

Urutan cari aset:
1. **Pack CC0 di luar Roblox** (bebas dipakai komersial, tanpa wajib kredit), import ke Studio.
2. **Creator Store Roblox** yang gratis (cari lewat `search_asset` dengan filter free). Periksa dan hapus script di dalam model sebelum dipakai.
3. **Bikin sendiri**: disusun dari Part (seperti tomat), atau `generate_mesh` / `generate_texture` di Studio.

| Kebutuhan | Sumber | Lisensi (sudah dicek) |
|---|---|---|
| Tanaman + 5 tahap tumbuh (102 model) | [Quaternius Ultimate Crops](https://quaternius.com/packs/ultimatecrops.html) | CC0 |
| Hewan ternak beranimasi (7) | [Quaternius Farm Animal](https://quaternius.com/packs/farmanimal.html) | CC0 |
| Bangunan kebun (13) | [Quaternius Farm Buildings](https://quaternius.com/packs/farmbuildings.html) | CC0 |
| Alam: pohon, batu, semak (150) | [Quaternius Ultimate Nature](https://quaternius.com/packs/ultimatenature.html) | CC0 |
| Hutan: pohon, batu, rumput (100+) | [KayKit Forest Nature (versi gratis)](https://kaylousberg.itch.io/kaykit-forest) | CC0, ada dukungan Roblox |
| Makanan, botol, wadah (103) | [Quaternius Ultimate Food](https://quaternius.com/packs/ultimatefood.html) | CC0 (cek ulang saat download) |
| Hewan beranimasi (12) | [Quaternius Ultimate Animated Animals](https://quaternius.com/packs/ultimateanimatedanimals.html) | CC0 (cek ulang saat download) |
| Monster beranimasi (50) | [Quaternius Ultimate Monsters](https://quaternius.com/packs/ultimatemonsters.html) | CC0 (cek ulang saat download) |
| Senjata (24) | [Quaternius Modular Weapons](https://quaternius.com/packs/medievalweapons.html) | CC0 (cek ulang saat download) |
| Suara dan musik | Creator Store → Audio (Toolbox) | Gratis dipakai di Roblox |
| Binatang mutan, bos hutan | Bikin sendiri: model hewan Quaternius diberi warna/efek mutan, atau `generate_mesh` | — |
| Efek mutasi (kilau, api, es) | Bikin sendiri: ParticleEmitter (Highlight hanya saat hover/dipegang) | — |
| UI | Bikin sendiri (ForgeGUI) | — |

Belum terverifikasi: Kenney.nl (situsnya menolak dicek), Poly Pizza (lisensi beda per model, cek satu-satu).
Pack Creator Store "Low Poly Farm" ($2.99–$3.99) itu berbayar, tidak dipakai kecuali kamu mau beli.

Cara import pack: download FBX/GLTF → skill `rbx-import-asset` di Studio (upload lewat Open Cloud, cek ukuran dan warna).

---

## Gaya visual
- **Low-poly kartun, warna cerah, tanpa tekstur foto** (cocok dengan Quaternius dan KayKit, ringan di HP).
- **Palet utama:** tanah `#6B4423`, rumput `#7CC35A`, daun `#4CAF50`, langit `#8FD3FF`, kayu `#B07A4A`, UI krem `#FFF4DC` + oranye `#FF9A3C`.
- **Warna mutasi:** Emas `#FFD23F`, Pelangi (gradien bergerak), Beku `#A8E6FF` + partikel salju, Listrik `#7DF9FF` + percikan, Raksasa = skala ×1,8. Tiap mutasi juga punya ikon (aman buta warna).
- **Ukuran standar (stud):** petak 4×4, jarak 1; tiap lahan disiapkan untuk ukuran maksimal 6×4 petak (29×21) dari Fase 1, petak yang belum dibuka tampil abu-abu. Karakter ±5 tinggi, tanaman tahap akhir 3–5.
- **Warna kelangkaan:** Biasa abu `#B0B0B0`, Langka biru `#3FA9F5`, Epik ungu `#A259FF`, Legenda emas `#FFB800`.
- **Warna bracket:** Perunggu `#CD7F32`, Perak `#C0C0C0`, Emas `#FFD700`, Berlian `#7FDBFF`, Master `#FF4D6D`.
- **Cahaya:** Lighting `Future`, ClockTime 14, Atmosphere tipis; hutan lebih gelap + kabut.
- **Batas teknis:** ≤3.000 part per kebun, ≤1.500 segitiga per tahap tanaman, ≤10k per bangunan, MeshPart pakai `RenderFidelity = Automatic`.
- **UI:** tombol besar bulat, font `Enum.Font.FredokaOne` untuk judul, `Enum.Font.BuilderSansBold` untuk angka dan teks, ikon dulu baru teks, ramah HP.

## Daftar aset (status)
Status: ⬜ belum · 🟨 dicari/di-download · 🟩 sudah di Studio

| Fase | Aset | Sumber | Status |
|---|---|---|---|
| 1 | 5–8 tanaman awal × 5 tahap (wortel, tomat, jagung, stroberi, labu, semangka, terong, cabai) | Quaternius Ultimate Crops | ⬜ (tomat sementara dari Part 🟩) |
| 1 | Petak tanah, pagar lahan, papan nama lahan | Bikin dari Part | ⬜ |
| 1 | Lapak jual, kios toko bibit | Quaternius Farm Buildings / Part | ⬜ |
| 1 | Pohon, batu, semak di sekitar kebun | Quaternius Ultimate Nature | ⬜ |
| 1 | Ikon bibit (ViewportFrame, tanpa upload gambar) + ikon koin & diamond | Bikin sendiri | ⬜ |
| 1 | Ikon UI: tutup, toko, tas, pengaturan | Bikin sendiri | ⬜ |
| 1 | Panah onboarding (Beam) + papan upgrade petak | Bikin sendiri | ⬜ |
| 2 | Sprinkler, pupuk, potion, kaleng siram | Quaternius Ultimate Food / Part / `generate_mesh` | ⬜ |
| 2 | Buah hasil panen di inventori | Quaternius Ultimate Food | ⬜ |
| 3 | Efek mutasi (emas, pelangi, beku, listrik) | ParticleEmitter + warna | ⬜ |
| 3 | Cuaca: hujan, badai, meteor | ParticleEmitter + Beam + suara | ⬜ |
| 4 | Petak spesial (alas bercahaya), podium, papan peringkat 3D | Bikin dari Part | ⬜ |
| 4 | Lencana bracket (Perunggu–Master) | Bikin sendiri | ⬜ |
| 5 | Suara: tanam, panen, koin, beli, mutasi langka, musik kebun | Creator Store Audio (gratis) | ⬜ |
| 5 | UI lengkap: HUD, toko, inventori, peringkat, tutorial | ForgeGUI | ⬜ |
| 5 | Hewan ternak dekorasi | Quaternius Farm Animal | ⬜ |
| 7 | Ikon game 512×512 + 3 thumbnail | Screenshot Studio + edit | ⬜ |
| 8 | Hutan: pohon, semak, batu, rumput, terrain | KayKit Forest Nature (gratis) | ⬜ |
| 8 | Binatang mutan + bos | Quaternius Ultimate Animated Animals / Ultimate Monsters, diberi warna mutan | ⬜ |
| 8 | Senjata kartun (pedang, palu), perangkap | Quaternius Modular Weapons | ⬜ |
| 8 | Musik dan suara hutan | Creator Store Audio | ⬜ |

Catatan: daftar model per pack baru ketahuan setelah di-download (halaman pack tidak mencantumkan nama model).

## Tim agent (file di `.claude/agents/`)
| Agent | Model | Tugas |
|---|---|---|
| `arsitek` | Opus (mahal, pintar) | Rancang sistem sebelum dikoding: data, modul, server/client |
| `pemrogram` | Sonnet (sedang) | Tulis kode Luau sesuai rancangan, pasang di Studio |
| `pembangun-map` | Sonnet | Bangun map, lahan, toko, hutan di Studio |
| `pencari-aset` | Haiku (paling murah) | Cari aset gratis, cek lisensi, laporkan status (Claude utama yang update tabel) |
| `pengimpor-aset` | Sonnet | Import aset, hapus script, rapikan ukuran dan warna |
| `pembuat-ui` | Sonnet | UI, ikon, efek mutasi dan cuaca |
| `penguji` | Sonnet | Playtest dan laporkan bug dengan langkahnya (tes 6 pemain tetap manual) |
| `pemeriksa` | Opus | Review di akhir tiap fase: bug, exploit, yang terlewat |

Alur per fitur: `arsitek` → `pemrogram` + `pembangun-map` + `pencari-aset`/`pengimpor-aset` (yang hanya membaca atau mengerjakan file boleh bersamaan; agent yang mengubah Studio jalan satu per satu, dan tidak ada yang mengedit saat `penguji` sedang playtest). Hanya Claude utama yang mengubah RENCANA-GAME.md. → `penguji` → `pemeriksa` → perbaikan → lanjut.

Serah terima: rancangan arsitek, laporan penguji dan pemeriksa disimpan Claude utama di `docs/desain/` dan `docs/laporan/<fase>-<tanggal>.md`; agent berikutnya membaca file itu. Claude utama mencentang checkbox dan commit setelah pemeriksa lulus.

Gagal: agent mencoba maks 2 kali, lalu berhenti dan lapor. MCP Studio putus = semua agent Studio berhenti. Sebelum perubahan besar di Studio: Save to File ke `backups/`. Pengguna mereview lewat ringkasan + screen_capture di `docs/laporan/`, cukup sekali per fase.

## Fase 0: Fondasi teknis
- [ ] [Pengguna] Simpan & publish ulang place, lalu File > Save to File ke `backups/SeedHunt-<tanggal>.rbxl`. Selesai = versi baru muncul di Version History.

**Urutan kerja Fase 0** (pemilik → selesai kalau):
0. [Pengguna] Backup place (poin di atas).
1. [Claude utama] `git init` + `.gitignore` (`.env`, `backups/`), pindah `KebunTomat.server.lua` ke `src/server/` → commit pertama ada.
2. [Pengguna] Buat universe staging (publish salinan), nyalakan "Studio Access to API Services", Max Players 6, third-party sales/teleports OFF di dua universe, buat kunci Open Cloud di variabel lingkungan → kedua universeId dicatat di sini.
3. [pemrogram] `rokit.toml` (rojo, wally, selene, stylua, luau-lsp, versi dikunci), `default.project.json`, `wally install` ProfileStore; [Pengguna] pasang plugin Rojo + Connect → `rojo build` sukses, script muncul di Studio.
4. [arsitek] Rancangan Fase 0 → disimpan Claude utama di `docs/desain/fase0.md` → semua angka terisi (skema v1, daftar Remote + limit, batas offline, batas inventori).
5. [pemrogram] Config + Data (ProfileStore) + penjaga Remote → di staging: ubah koin, keluar, masuk lagi = tersimpan.
6. [pemrogram] Prototipe tomat pindah ke Data (`plantedAt`, tanpa `task.wait`); skrip lama dihapus.
7. [pemrogram] Modul admin + flag ConfigService.
8. [penguji] lalu [pemeriksa] → tidak ada temuan critical.
9. [Pengguna] Kuesioner Maturity + tes 6 client (dikumpulkan jadi satu sesi).

Checklist detail:
- [ ] Simpan data pemain dengan ProfileStore: session locking, `UpdateAsync`, `BindToClose`, `version` skema.
- [ ] Skema data dari awal: koin, diamond, inventori, upgrade, ID unik item, array mutasi, berat, petak spesial, item hutan, hadiah tertunda, ID pembelian, `version`.
- [ ] Isi lahan disimpan di data pemain (`seedId`, `plantedAt`, mutasi, berat), dibangun ulang di lahan kosong mana pun yang didapat saat masuk.
- [ ] Aturan: tiap Remote divalidasi di server + rate limit 10 panggilan/dtk per Remote per pemain (lebih dari itu diabaikan + dicatat).
- [x] Struktur modul: Config, Data, Remotes, Garden, Shop (server); State, PlantModel, Garden, Hud, Shop, Onboarding (client); Strings.
- [x] Semua hitungan uang, panen di server (anti-exploit, lolos tes exploit).
- [ ] Config tanaman berbentuk tabel (harga bibit, waktu tumbuh, harga jual). Nilai yang sering diubah taruh di ConfigService supaya bisa diganti tanpa restart server.
- [ ] Server 6 orang (Max Players = 6).
- [ ] Tes: server lokal dengan 6 client; tes DataStore hanya di universe staging.
- [ ] Staging = universe (experience) terpisah dengan DataStore/MemoryStore/ConfigService sendiri; jangan tes di universe produksi.
- [ ] Simpan `plantedAt` dan `lastSeen` dari server; tahap = f(now − plantedAt, batas offline 12 jam dari `lastSeen`); tanpa loop tumbuh (`task.wait`).
- [ ] Inventori ditumpuk per (`seedId`, kunciMutasi, kelompok berat); ID unik hanya untuk item trade/kompetisi.
- [ ] Batas inventori 500 tumpukan; peringatan di 1 MB (batas key 4 MB).
- [ ] Hapus data atas permintaan (right to erasure): semua key pakai `userId`, skrip penghapusan lewat Open Cloud.
- [ ] Game Settings: third-party sales & teleports OFF.
- [ ] Scan aset impor untuk `require(`, `getfenv`, `loadstring`, LocalScript.
- [ ] Isi kuesioner Maturity & Compliance sekarang (place sudah publish).
- [ ] Flag ConfigService (kill switch): trade, hutan, pembelian, finalisasi, cuaca.
- [ ] Rilis pakai "Migrate to latest update"; tidak deploy saat jendela penjurian.
- [ ] Admin module (allowlist `userId`, tercatat): beri/lihat/reset item.
- [ ] Admin: `Players:BanAsync` dengan deteksi akun alt; rollback via DataStore `ListVersionsAsync`.
- [ ] Repo Rojo `src/{server,client,shared}`; ProfileStore lewat Wally (versi dikunci).
- [ ] `--!strict` + luau-lsp, selene + StyLua.
- [ ] Kunci Open Cloud tidak masuk git.

## Fase 1: Inti kebun
- [x] Prototipe tomat 2 petak (sudah diperbaiki: 1 pemain hanya boleh memakai 1 petak, status petak, cek jarak; diganti ke modul Data di urutan Fase 0 no. 6).
- [x] Map greybox: 6 lahan, toko, lapak.
- [x] Satu pemain = satu lahan yang ditetapkan (6 lahan per map).
- [x] Lapak jual + toko bibit dasar (bibit Biasa selalu tersedia).
- [x] Mulai 6 petak per lahan, bisa upgrade sampai 24.
- [ ] 5–8 tanaman awal pakai model Quaternius Crops.
- [ ] Kelangkaan bibit: Biasa, Langka, Epik, Legenda.
- [ ] UI dasar ramah HP: koin, inventori.
- [ ] Onboarding: saat masuk dapat lahan, kamera ke lahan, panah ke bibit gratis.
- [ ] Onboarding lanjut: tanam, panen 30 dtk, panah ke lapak jual, panah ke toko.
- [ ] Target sesi pertama: buka petak ke-8 (mutasi pertama dijamin di panen ke-5 mulai Fase 3).
- [ ] Tidak ada lahan kosong: pesan "server penuh" + teleport ke server lain.
- [ ] Kontrol: ProximityPrompt, mode tap-to-plant, gamepad.
- [ ] LocalizationTable Indonesia + Inggris dari F1.
- [ ] Ikon mutasi aman buta warna (bukan cuma warna).
- [ ] Server cuma simpan tanah + atribut (`seedId`, `plantedAt`, mutasi, berat).
- [x] Visual tanaman dibuat di client (sementara dari Part; ganti model Quaternius nanti).
- [ ] Budget ≤3.000 part per kebun; StreamingEnabled dengan anchor lahan Persistent.
- [x] Pembagian lahan sinkron di `PlayerAdded` sebelum yield apa pun, dilepas di `PlayerRemoving`.
- [ ] `leaderstats` diambil dari profil; skrip prototipe dihapus saat Data masuk.

## Fase 2: Ekonomi, toko, desain monetisasi
- [ ] Toko bibit, stok berganti tiap 5–10 menit (bibit langka jarang muncul).
- [ ] Stok toko dibuat global dari seed berbasis waktu (cegah farming lompat server).
- [ ] Toko alat: sprinkler, pupuk (peluang mutasi), potion (efek sementara), atribut.
- [ ] Penyerap uang: upgrade makin mahal, alat sekali pakai, biaya event.
- [ ] Anti-macet: koin < bibit termurah dan inventori kosong → dapat 1 bibit Biasa gratis.
- [ ] `AnalyticsService:LogEconomyEvent` untuk tiap sumber/penyerap koin dan diamond (data untuk soft launch).
- [ ] Desain monetisasi (memengaruhi ekonomi).
- [ ] `ProcessReceipt` idempotent (simpan ID pembelian).
- [ ] Cek PolicyService (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`) sebelum item acak berbayar; tampilkan peluang.
- [ ] Sumber diamond: login harian 2–5, achievement, milestone index, bos hutan (mulai Fase 8).
- [ ] Penyerap diamond: skip restock, paket bibit Legenda, kosmetik.
- [ ] Tiap peluang yang dibeli Robux/diamond (pupuk, bibit acak): tampilkan peluang sebelum beli.

## Fase 3: Mutasi dan cuaca
- [ ] Peluang mutasi tiap panen: Emas, Raksasa, Pelangi, Beku, Listrik.
- [ ] Banyak mutasi sekaligus, tumpukan pengali dibatasi (atau dijumlah dalam satu grup).
- [ ] Berat/ukuran acak per buah.
- [ ] Mutasi kelihatan lewat warna, ukuran, partikel bersama.
- [ ] Cuaca acak: hujan, badai, meteor.
- [ ] Pemicu: cuaca server, pupuk (bibit hutan ditambah di Fase 8).
- [ ] Highlight hanya untuk item yang di-hover/dipegang (batas ±31 per client, cek dokumentasi).

### Trade (setelah mutasi dan session locking)
- [ ] Trade antar pemain dengan konfirmasi dua pihak.
- [ ] Pakai ID unik item.
- [ ] Tawaran berubah = kedua konfirmasi direset + hitung mundur 3 detik.
- [ ] Syarat minimal waktu main / umur akun.

### Progres jangka panjang
- [ ] Seed Index (bibit × mutasi), hadiah di 25/50/75/100%.
- [ ] 40–60 achievement.
- [ ] Rebirth: reset koin & petak, +10% pengali jual per rebirth, buka tier bibit baru.

### Sosial
- [ ] Kunjungi lahan orang, "like" kebun.
- [ ] Hadiah buah (batas per hari).
- [ ] Bonus teman: +10% jual per teman di server (maks 3).
- [ ] Tidak ada mencuri.

## Fase 4: Lahan Spesial dan peringkat
- [x] Hari/jam penjurian: Sabtu 13:00 UTC (lihat Keputusan).
- [ ] 1 petak spesial per pemain, khusus kompetisi.
- [ ] Skor = log(harga jual), atau satu gabungan saja (harga sudah termasuk mutasi dan kelangkaan, jangan dikalikan lagi). Rumus ditampilkan.
- [ ] Skor pakai harga dasar (bibit × mutasi × berat), tanpa pengali rebirth, teman, atau berbayar.
- [ ] Penjurian mingguan: deadline UTC tetap, petak spesial dikunci sebelum deadline.
- [ ] Indeks minggu = `floor((now − deadlineAwal)/604800)`, key `lb_w<idx>`.
- [ ] Jangan pakai nomor minggu ISO (2026 punya minggu ke-53).
- [ ] Kunci petak spesial di deadline − 5 menit, finalisasi di deadline + 10 menit.
- [ ] Tolak skor dengan timestamp server ≥ deadline.
- [ ] Satu server memfinalisasi dengan lock MemoryStore (kalau tidak ada server jalan, dikerjakan server berikutnya).
- [ ] Hadiah diamond + koin disimpan per `userId`, diklaim idempotent saat masuk.
- [ ] Tulis OrderedDataStore hanya saat petak spesial berubah (debounce); MemoryStore SortedMap untuk tampilan live.
- [ ] 3 tingkat: Lokal (6 orang), Asia, Global.
- [ ] Asia: `LocalizationService:GetCountryRegionForPlayerAsync` (berbasis IP), wilayah dikunci saat pertama masuk di minggu itu.
- [ ] Papan "Lokal" = snapshot saat penjurian.
- [ ] Papan peringkat 3D + UI.
- [ ] Di tiap Lokal/Asia/Global: bracket total penghasilan, 5 tier (Perunggu/Perak/Emas/Berlian/Master).
- [ ] Hadiah partisipasi (mis. 5 diamond) untuk semua peserta.
- [ ] Bonus untuk 50% teratas bracket.
- [ ] Setelah penjurian tanaman kembali ke inventori: bisa dijual, tidak bisa di-trade.
- [ ] Server privat (`PrivateServerId ~= ""`): Global/Asia tetap dihitung, papan Lokal dimatikan.
- [ ] Item kompetisi tidak bisa di-trade/hadiah; tandai pola trade satu arah.

## Fase 5: Tampilan
- [ ] Map kebun (6 lahan, toko, lapak, gerbang hutan yang masih tertutup).
- [ ] Suara, musik, efek partikel, notifikasi mutasi langka.
- [ ] Juice: panen pop + koin muncrat + suara combo naik.
- [ ] Mutasi langka: kilat layar + pengumuman server + lencana rekor berat.
- [ ] Cuaca diumumkan 30 dtk sebelumnya.
- [ ] Hanya audio berlisensi Roblox; upload aset lewat moderasi dan kuota bulanan.
- [ ] Cek jumlah segitiga per MeshPart.

## Fase 6: Monetisasi (opsional)
- [ ] Game Pass: petak ekstra (tidak menambah petak spesial), 2× kecepatan, sprinkler VIP.
- [ ] Developer Product: diamond, potion.
- [ ] Petak spesial mengabaikan semua pengali berbayar (2× kecepatan, sprinkler VIP).
- [ ] Cache `UserOwnsGamePassAsync` + retry; berikan di `PromptGamePassPurchaseFinished`.
- [ ] Gifting: pembeli bayar, item masuk hadiah tertunda penerima.
- [ ] Pertimbangkan Roblox Subscription untuk VIP.
- [ ] Tidak ada callback refund: jangan jual item yang perlu dicabut.

---

## Fase 7: Rilis (soft launch)
- [ ] Soft launch, cek keseimbangan harga.
- [ ] Chat pakai TextChatService; semua teks tulisan pemain lewat `TextService:FilterStringAsync`.
- [ ] Report/block pemain.
- [ ] Ikon, thumbnail, deskripsi, rating konten.
- [ ] Publish dan pantau data pemain (skill `rbx-instrument-analytics`).
- [ ] Login streak 7 hari (memperluas login harian Fase 2).
- [ ] 3 misi harian.
- [ ] Sistem kode (kode "RELEASE" saat rilis).
- [ ] Jadwal update mingguan, 1 bibit terbatas per update.
- [ ] `ScriptContext.Error` → logging terkumpul.

## Fase 8: Hutan (update setelah rilis, event mingguan)
- [ ] Buka Sabtu 13:10 – Senin 13:10 UTC (48 jam, diatur ConfigService), timer di semua server.
- [ ] Place terpisah, maksimal 12 pemain.
- [ ] Matchmaking: antrean MemoryStore + lock, `ReserveServer` + `TeleportAsync` dengan `TeleportOptions`, coba ulang saat `TeleportInitFailed`.
- [ ] Inventori tidak pernah dibawa di TeleportData: simpan sebelum teleport, muat dengan lock.
- [ ] Pemain yang pulang boleh masuk server kebun mana saja (lahan dibangun ulang).
- [ ] Map hutan (aset KayKit Forest).
- [ ] Ukuran: mulai ~1 km, dibuka per zona lewat upgrade sampai maksimal 1–2 km.
- [ ] StreamingEnabled, hewan yang jauh dari pemain di-despawn, profiling di HP kelas bawah.
- [ ] Bibit liar per zona, makin dalam makin langka, respawn berkala.
- [ ] Binatang mutan menyerang; bos di zona terdalam.
- [ ] Senjata/alat: pedang, perangkap, potion nyawa (rating usia).
- [ ] Aturan PvP: zona aman di pintu masuk, PvP di dalam, kalah = kehilangan hanya bibit yang dipungut di kunjungan ini.
- [ ] Hanya bisa menyerang pemain bracket sama atau ±1 (tanpa pets); cooldown serang orang yang sama.
- [ ] Chat aktif.
- [ ] Upgrade hutan: zona baru, peta, kompas bibit langka.
- [ ] Bibit hutan bisa ditanam atau dijual setelah hutan tutup.
- [ ] Zona yang sudah dibuka tetap terbuka permanen.
- [ ] Loot per pemain (bukan siapa cepat dia dapat).
- [ ] Server cek kecepatan gerak (Δposisi/Δwaktu) dan jarak saat ambil bibit.
- [ ] Server validasi serangan (jarak, cooldown, raycast).
- [ ] Bibit di-spawn server hanya dekat pemain.
- [ ] Melee kartun tanpa darah/gore (rating 9+ / Mild); kalah = pingsan, muncul lagi di zona aman.

## Fase 9: Event dan konten
- [ ] Event Minggu: diskon, mutasi khusus, bibit terbatas.
- [ ] Bibit musiman bulanan (Ramadan/Lebaran, Halloween, Natal).

## Skill yang dipakai
- Sudah ada: `roblox-game-builder`, plus skill bawaan Studio lewat MCP: `rbx-import-asset`, `rbx-configs-experimentation`, `rbx-debug`, `rbx-device-simulator-lua`, `rbx-docs-search`, `rbx-generate-animation`, `rbx-instrument-analytics`, `rbx-network-simulator`, `rbx-open-cloud-usage`, `rbx-perf-profiling`.
- Bisa ditambah dari katalog: roblox-dev, ClipClip.
- ForgeGUI (MCP connector) untuk pembuatan UI.

## Keputusan (saran Claude, silakan dikoreksi)
1. **Mata uang premium: Diamond 💎** (sesuai idemu, dimengerti semua negara). Mata uang biasa: Koin.
2. **Penjurian: Sabtu 13:00 UTC** = 20:00 WIB, 21:00 WITA/Singapura/Filipina, 22:00 Jepang, 14:00 Eropa, 08:00 AS timur (musim dingin). Jam ramai untuk Asia, masih masuk akal untuk Eropa/AS.
3. **"Pengetesan" = penjurian mingguan tanaman di petak spesial.**
4. **Kalender mingguan (UTC):**
   - Sabtu 12:55: petak spesial dikunci.
   - Sabtu 13:00: penjurian. 13:10: hasil difinalisasi, hadiah dikirim, minggu baru mulai.
   - Sabtu 13:10 – Senin 13:10: hutan buka.
   - Minggu 00:00–23:59: event diskon toko (sengaja bareng hutan supaya hasil hutan bisa langsung dibelanjakan).
   - Tidak ada deploy update Sabtu 12:00 – 14:00.
5. **Hutan buka 48 jam** (bukan 24), supaya pemain di semua zona waktu kebagian minimal satu malam. Durasi diatur lewat ConfigService, jadi bisa diganti ke 24 jam tanpa update.
6. **Tanpa pets saat rilis.** Perlindungan di hutan pakai bracket penghasilan (Perunggu–Master): pemain hanya bisa diserang pemain dari bracket yang sama atau ±1. Pets bisa jadi update besar nanti.
7. **Rating konten: target 9+ (Mild).** Hutan pakai melee kartun tanpa darah/gore, korban "pingsan" lalu muncul di zona aman, PvP hanya di zona dalam.
