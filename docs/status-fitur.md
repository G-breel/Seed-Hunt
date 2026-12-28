# Status Fitur Seed Hunt (2026-12-28)

Dasar: RENCANA-GAME.md + laporan Ronde 11. `[x]` = kode ada (belum tentu diuji multiplayer). `[ ]` = belum.

## Sudah ada kodenya
- [x] Fase 0: data ProfileStore, Remotes + rate limit, Config, Admin, LiveConfig
- [x] Fase 1: kebun, toko, lapak, onboarding, lokalisasi ID/EN (419 key), kontrol, server penuh
- [x] Fase 2: toko bibit & alat, ekonomi diamond, receipt, game pass, analytics, PolicyCheck
- [x] Fase 3: mutasi, cuaca, trade, achievement
- [x] Fase 4: skor kompetisi, penjurian mingguan, petak spesial, leaderboard
- [x] Fase 7: login streak, misi harian, kode promo, report/block, chat
- [x] Fase 8 (modul server saja): matchmaking, bibit liar, combat, PvP
- [x] Fase 9 (modul server saja): EventSystem, GiftingSystem

## Belum: tes manual (kamu)
- [ ] Backup + publish ulang place (`backups/SeedHunt-<tanggal>.rbxl`)
- [ ] Tes 6 client di staging (ServerFull antar server, trade 2 pemain)
- [ ] Tes pembelian Robux asli (ProcessReceipt, game pass)
- [ ] Isi kuesioner Maturity & Compliance
- [ ] Save Studio (Ctrl+S) + commit git

## Belum: konfigurasi
- [ ] Isi `ALLOWLIST` di `Admin.lua` dengan UserId
- [ ] Buat GamePass & DevProduct, ganti ID placeholder `100001..100004`
- [ ] Publish key `LiveConfig` di Creator Hub
- [ ] Nyalakan `PlayerScriptsUseInputActionSystem` di Workspace
- [ ] Universe staging, Max Players 6, third-party sales/teleports OFF
- [ ] Kunci Open Cloud di env, tidak masuk git

## Belum: UI
- [ ] UI trade
- [ ] UI kompetisi / papan peringkat lanjutan
- [ ] UI misi harian
- [ ] UI redeem kode
- [ ] UI hutan

## Belum: hutan (Fase 8)
- [ ] Map hutan + place terpisah (maks 12 pemain)
- [ ] Aset KayKit Forest
- [ ] Binatang mutan + bos
- [ ] Senjata & perangkap
- [ ] Musik/suara hutan
- [ ] Integrasi gameplay penuh

## Belum: aset
- [ ] Tanaman Quaternius Crops (sekarang masih Part)
- [ ] Pagar lahan, papan nama, pohon/batu/semak (Ultimate Nature)
- [ ] Hewan ternak dekorasi
- [ ] Audio SFX/BGM penuh
- [ ] Ikon game 512×512 + 3 thumbnail

## Belum: tampilan (Fase 5)
- [ ] Juice panen (pop, koin muncrat, combo)
- [ ] Kilat layar + pengumuman mutasi langka
- [ ] Pengumuman cuaca 30 dtk sebelumnya

## Belum: monetisasi, rilis, konten
- [ ] Gifting berbayar (hadiah tertunda penerima)
- [ ] Rating konten, deskripsi, jadwal update mingguan
- [ ] `ScriptContext.Error` → logging
- [ ] Soft launch + cek balance harga
- [ ] Event Minggu + bibit musiman

## Belum: progres jangka panjang
- [ ] Seed Index (hadiah 25/50/75/100%)
- [ ] Rebirth

## Belum: teknis
- [ ] Skrip hapus data (right to erasure) via Open Cloud
- [ ] Scan aset impor (`require(`, `getfenv`, `loadstring`, LocalScript)
- [ ] `BanAsync` + rollback `ListVersionsAsync` di Admin
- [ ] `--!strict` + luau-lsp, selene, StyLua dipastikan
