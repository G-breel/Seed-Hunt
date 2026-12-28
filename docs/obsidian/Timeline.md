---
tags: [seed-hunt, timeline, delegasi]
---
# Timeline Seed Hunt — Semua Tugas

> Supaya tidak bolak-balik. Setiap tugas punya: siapa, kapan bisa mulai, dependency.
> ✅ = selesai · 🔜 = bisa mulai sekarang · ⏳ = nunggu dependency · 🔒 = nunggu fase sebelumnya selesai

---

## Fase 0 — Fondasi

### User (manual)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| U1 | Backup place → `backups/SeedHunt-<tanggal>.rbxl` | 🔜 | — |
| U2 | Buat staging universe, "Studio Access to API Services" ON | 🔜 | — |
| U3 | Max Players 6, third-party sales & teleports OFF di 2 universe | ⏳ | U2 |
| U4 | Open Cloud keys di `.env` | ⏳ | U2 |
| U5 | Pasang plugin Rojo + Connect | ⏳ | CC sudah setup Rojo |
| U6 | Maturity & Compliance questionnaire | 🔜 | — |
| U7 | Tes 6 client di staging | ⏳ | Semua Fase 0 CC selesai |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-0a | Rate limit di `OnServerInvoke` (compliance fix) | 🔜 | — |
| CC-0b | selene + StyLua setup | 🔜 | — |

> Sisanya Fase 0 CC sudah ✅ (ProfileStore, skema, admin, ConfigService, dll).

---

## Fase 1 — Inti Kebun

### Anti-Gravity (Blender — Ronde 1 diganti Ronde 2 stud-voxel)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-D–T | Ronde 1: 9 model FBX (style lama) | ~~✅~~ diganti | — |
| AG-SV | Ronde 2: 36 model stud-voxel GLB | ✅ 36 GLB di imports/model/ | — |

### Anti-Gravity (Draft Luau — Ronde 2.5)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-D1 | SeedRarity.luau | ✅ | — |
| AG-D2 | LocalizationEntries.luau | ✅ | — |
| AG-D3 | MutationSystem.luau | ✅ | — |
| AG-D4 | WeatherSystem.luau | ✅ | — |
| AG-D5 | CompetitionScoring.luau | ✅ | — |
| AG-D6 | LoginStreak.luau | ✅ | — |
| AG-D7 | DailyQuests.luau | ✅ | — |
| AG-D8 | CodeRedeemSystem.luau | ✅ | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-3 | 4 ikon UI navigasi | ✅ | — |
| GPT-4 | Deskripsi 7 bibit + rarity strings | ✅ | — |
| GPT-IK | Ikon mutasi (10 ikon DALL-E) | 🔜 | — |
| GPT-ON | String onboarding (Pak Tani) | 🔜 | — |
| GPT-DA | Deskripsi alat + tooltip | 🔜 | — |
| GPT-AC | Achievement names & descriptions | 🔜 | — |
| GPT-BT | Data tables balance (kelangkaan, reward, harga) | 🔜 | — |
| GPT-KP | Daftar kode promo + reward | 🔜 | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-1a | Import 36 GLB stud-voxel ke Studio | 🔜 | AG-SV ✅ |
| CC-1b | Review 8 draft Luau AG → pindah ke src/ | 🔜 | AG-D1–D8 ✅ |
| CC-1c | Import ikon ke Studio | 🔜 | GPT-3, GPT-4 ✅ + ikon bibit ✅ |
| CC-1d | Download Quaternius Crops CC0 → 7 bibit × 5 tahap | 🔜 | — |
| CC-1e | Download Quaternius Nature CC0 → pohon, batu, semak | 🔜 | — |
| CC-1f | Kelangkaan bibit di Config + toko (pakai AG-D1) | 🔜 | AG-D1 ✅ |
| CC-1g | LocalizationTable ID + EN (pakai AG-D2) | 🔜 | AG-D2 ✅ |
| CC-1h | UI dasar ForgeGUI: HUD koin, inventori, toko bibit | 🔜 | — |
| CC-1i | Onboarding: masuk → lahan → kamera → panah bibit gratis | ⏳ | CC-1h |
| CC-1j | Onboarding lanjut: tanam → panen → lapak → toko | ⏳ | CC-1i |
| CC-1k | Server penuh → pesan + teleport server lain | 🔜 | — |
| CC-1l | Kontrol: ProximityPrompt, tap-to-plant, gamepad | 🔜 | — |
| CC-1m | StreamingEnabled + anchor lahan Persistent, budget ≤3k part | 🔜 | — |
| CC-1n | Ikon mutasi aman buta warna | ⏳ | GPT-IK |

### Anti-Gravity (review)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-R1 | Review kode Fase 1 | ⏳ | Semua CC-1 selesai |

---

## Fase 2 — Ekonomi & Toko

### Anti-Gravity (Blender + Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-K | Pupuk (fertilizer bag) | ✅ | — |
| AG-L | Potion | ✅ | — |
| AG-M | Kaleng siram | ✅ | — |
| AG-D9 | Draft Luau: toko bibit rotasi | 🔜 | — |
| AG-D10 | Draft Luau: toko alat | 🔜 | — |
| AG-D11 | Draft Luau: anti-macet | 🔜 | — |
| AG-D12 | Draft Luau: ProcessReceipt idempotent | 🔜 | — |
| AG-D13 | Draft Luau: PolicyService cek | 🔜 | — |
| AG-D14 | Draft Luau: sumber & penyerap diamond | 🔜 | — |
| AG-D24 | Draft Luau: analytics logging | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-5 | String toko alat detail | ✅ | — |
| GPT-DA | Deskripsi alat (tooltip) | 🔜 | — |
| GPT-IK | Ikon mutasi (DALL-E) | 🔜 | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-2a | Review AG-D9 + integrasikan toko bibit | 🔒 | Fase 1 + AG-D9 |
| CC-2b | Review AG-D10 + integrasikan toko alat | 🔒 | Fase 1 + AG-D10 |
| CC-2c | Pasang model alat dari AG | 🔒 | AG K–M ✅ |
| CC-2d | Review AG-D11 + integrasikan anti-macet | 🔒 | CC-2a + AG-D11 |
| CC-2e | Penyerap uang: upgrade makin mahal, alat sekali pakai | 🔒 | CC-2b |
| CC-2f | Review AG-D24 + integrasikan analytics | 🔒 | CC-2a + AG-D24 |
| CC-2g | Review AG-D12 + integrasikan ProcessReceipt | 🔒 | Fase 1 + AG-D12 |
| CC-2h | Review AG-D13 + integrasikan PolicyService | 🔒 | CC-2b + AG-D13 |
| CC-2i | Review AG-D14 + integrasikan diamond | 🔒 | Fase 1 + AG-D14 |
| CC-2j | Penyerap diamond: skip restock, paket Legenda, kosmetik | 🔒 | CC-2i |

### Anti-Gravity (review)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-N | Review balance Fase 2 (ekonomi bocor, ROI alat) | 🔒 | CC-2a–j selesai |
| AG-R2 | Review kode Fase 2 | 🔒 | CC-2a–j selesai |

---

## Fase 3 — Mutasi & Cuaca

### Anti-Gravity (Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-D15 | Draft Luau: trade system | 🔜 | — |
| AG-D16 | Draft Luau: visual mutasi (client) | 🔜 | — |
| AG-D17 | Draft Luau: highlight hover | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-6 | String mutasi & cuaca lengkap | ✅ | — |
| GPT-TR | String trade UI | ✅ | — |
| GPT-CU | String cuaca (pengumuman, efek) | ✅ | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-3a | Review AG-D3 + integrasikan mutasi | 🔒 | Fase 2 + AG-D3 ✅ |
| CC-3b | Multi-mutasi + tumpukan pengali | 🔒 | CC-3a |
| CC-3c | Berat/ukuran acak per buah | 🔒 | CC-3a |
| CC-3d | Review AG-D16 + integrasikan visual mutasi | 🔒 | CC-3a + AG-D16 |
| CC-3e | Review AG-D4 + integrasikan cuaca | 🔒 | Fase 2 + AG-D4 ✅ |
| CC-3f | Review AG-D17 + integrasikan highlight | 🔒 | CC-3d + AG-D17 |
| CC-3g | Review AG-D15 + integrasikan trade | 🔒 | Fase 2 + AG-D15 |

### Anti-Gravity (review)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-R3 | Review kode Fase 3 | 🔒 | CC-3 selesai |

---

## Fase 4 — Kompetisi

### Anti-Gravity (Blender + Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-O | Papan peringkat 3D | ✅ | — |
| AG-P | Petak spesial | ✅ | — |
| AG-Q | 5 lencana bracket | ✅ | — |
| AG-D18 | Draft Luau: leaderboard DataStore | 🔜 | — |
| AG-D19 | Draft Luau: penjurian mingguan | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-7 | String kompetisi & ranking | ✅ | — |
| GPT-KO | String kompetisi detail (bracket, hadiah) | ✅ | — |
| GPT-AC | Achievement names & descriptions | 🔜 | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-4a | 1 petak spesial per pemain | 🔒 | Fase 3 |
| CC-4b | Review AG-D5 + integrasikan scoring | 🔒 | CC-4a + AG-D5 ✅ |
| CC-4c | Review AG-D19 + integrasikan penjurian | 🔒 | CC-4b + AG-D19 |
| CC-4d | Review AG-D18 + integrasikan leaderboard | 🔒 | CC-4c + AG-D18 |
| CC-4e | 3 tingkat: Lokal, Asia, Global | 🔒 | CC-4d |
| CC-4f | Bracket 5 tier + hadiah partisipasi | 🔒 | CC-4e |
| CC-4g | Pasang model papan ranking + petak spesial + lencana | 🔒 | AG O–Q ✅ |

### Anti-Gravity (review)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-R4 | Review kode Fase 4 | 🔒 | CC-4 selesai |

---

## Fase 5 — Polish

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-EF | String efek polish (combo, panen, mutasi langka) | ✅ | — |
| GPT-SU | Deskripsi mood musik per area | ✅ | — |
| GPT-PF | Proofread semua string | 🔒 | Semua string masuk |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-5a | Map kebun final (6 lahan, toko, lapak, gerbang) | 🔒 | Fase 4 |
| CC-5b | Suara + musik dari Creator Store Audio | 🔒 | Fase 4 + GPT-SU |
| CC-5c | Efek: panen pop, koin muncrat, combo naik | 🔒 | Fase 4 |
| CC-5d | Mutasi langka: kilat layar + pengumuman server | 🔒 | Fase 4 |
| CC-5e | Cuaca diumumkan 30 dtk sebelumnya | 🔒 | CC-3e |
| CC-5f | UI lengkap ForgeGUI: HUD, toko, inventori, ranking, tutorial | 🔒 | Fase 4 |
| CC-5g | Cek segitiga per MeshPart | 🔒 | Semua model masuk |

### Anti-Gravity (review)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-R5 | Review kode Fase 5 | 🔒 | CC-5 selesai |

---

## Fase 6 — Monetisasi

### Anti-Gravity (Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-D20 | Draft Luau: GamePass + DevProduct handler | 🔜 | — |
| AG-D21 | Draft Luau: gifting system | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-GP | String Game Pass & Dev Product | ✅ | — |
| GPT-GF | String gifting | ✅ | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-6a | Review AG-D20 + integrasikan GamePass | 🔒 | Fase 5 + AG-D20 |
| CC-6b | Review AG-D20 + integrasikan DevProduct | 🔒 | Fase 5 + AG-D20 |
| CC-6c | Petak spesial abaikan pengali berbayar | 🔒 | CC-6a |
| CC-6d | Cache UserOwnsGamePassAsync + retry | 🔒 | CC-6a |
| CC-6e | Review AG-D21 + integrasikan gifting | 🔒 | CC-6b + AG-D21 |
| CC-6f | Pertimbangkan Roblox Subscription | 🔒 | CC-6a |

---

## Fase 7 — Soft Launch

### Anti-Gravity (Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-D22 | Draft Luau: TextChatService + filter | 🔜 | — |
| AG-D23 | Draft Luau: report/block | 🔜 | — |
| AG-D24 | Draft Luau: analytics logging | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-8 | Deskripsi game + marketing copy (ID + EN) | ✅ | — |
| GPT-IC | Ikon game + thumbnail (DALL-E) | ✅ | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-7a | Review AG-D22 + integrasikan chat | 🔒 | Fase 6 + AG-D22 |
| CC-7b | Review AG-D23 + integrasikan report/block | 🔒 | Fase 6 + AG-D23 |
| CC-7c | Review AG-D24 + integrasikan analytics | 🔒 | Fase 6 + AG-D24 |
| CC-7d | Review AG-D6 + integrasikan login streak | 🔒 | Fase 6 + AG-D6 ✅ |
| CC-7e | Review AG-D7 + integrasikan misi harian | 🔒 | Fase 6 + AG-D7 ✅ |
| CC-7f | Review AG-D8 + integrasikan kode redeem | 🔒 | Fase 6 + AG-D8 ✅ |
| CC-7g | Jadwal update mingguan, 1 bibit terbatas | 🔒 | Fase 6 |

### User (manual)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| U8 | Ikon game 512×512 + 3 thumbnail | 🔒 | GPT-IC |
| U9 | Publish + pantau | 🔒 | Semua Fase 7 selesai |

---

## Fase 8 — Hutan

### Anti-Gravity (Blender + Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-V | Model hutan custom (stud-voxel) | 🔒 | Fase 7 rilis |
| AG-W | Binatang mutan + bos (stud-voxel) | 🔒 | Fase 7 |
| AG-X | Senjata kartun (stud-voxel) | 🔒 | Fase 7 |
| AG-D25 | Draft Luau: matchmaking hutan | 🔜 | — |
| AG-D26 | Draft Luau: bibit liar | 🔜 | — |
| AG-D27 | Draft Luau: combat system | 🔜 | — |
| AG-D28 | Draft Luau: PvP system | 🔜 | — |
| AG-D29 | Draft Luau: server validasi | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-HT | String hutan (zona, mutan, bos, PvP) | ✅ | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-8a | Place terpisah, maks 12 pemain | 🔒 | Fase 7 |
| CC-8b | Review AG-D25 + integrasikan matchmaking | 🔒 | CC-8a + AG-D25 |
| CC-8c | Map hutan + StreamingEnabled | 🔒 | AG-V |
| CC-8d | Review AG-D26 + integrasikan bibit liar | 🔒 | CC-8c + AG-D26 |
| CC-8e | Review AG-D27 + integrasikan combat | 🔒 | AG-W + AG-D27 |
| CC-8f | Review AG-D27 + integrasikan senjata | 🔒 | AG-X + AG-D27 |
| CC-8g | Review AG-D28 + integrasikan PvP | 🔒 | CC-8f + AG-D28 |
| CC-8h | Review AG-D29 + integrasikan validasi | 🔒 | CC-8g + AG-D29 |
| CC-8i | Musik + suara hutan dari Creator Store | 🔒 | CC-8c |

### Anti-Gravity (review)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-R8 | Review kode Fase 8 | 🔒 | CC-8 selesai |

---

## Fase 9 — Event

### Anti-Gravity (Draft)
| # | Tugas | Status | Dependency |
|---|---|---|---|
| AG-D30 | Draft Luau: event system | 🔜 | — |

### ChatGPT Plus
| # | Tugas | Status | Dependency |
|---|---|---|---|
| GPT-EV | String event musiman | ✅ | — |

### Claude Code
| # | Tugas | Status | Dependency |
|---|---|---|---|
| CC-9a | Review AG-D30 + integrasikan event | 🔒 | Fase 8 + AG-D30 |
| CC-9b | Bibit musiman (Ramadan, Halloween, Natal) | 🔒 | CC-9a |

---

## Yang Bisa Dikerjain Sekarang (Paralel)

Ini tugas yang **tidak ada dependency** dan bisa langsung jalan:

| Siapa | Tugas | ID |
|---|---|---|
| **Anti-Gravity** | 22 draft Luau modules (D9–D30) | AG-D9–D30 |
| **ChatGPT Plus** | Ikon mutasi, achievement, deskripsi alat, onboarding | GPT-IK/AC/DA/ON |
| **Claude Code** | Rate limit OnServerInvoke | CC-0a |
| **Claude Code** | selene + StyLua setup | CC-0b |
| **Claude Code** | Import 36 GLB ke Studio | CC-1a |
| **Claude Code** | Download Quaternius Crops + Nature | CC-1d–e |
| **Claude Code** | Review AG draft D1–D2 + integrasikan | CC-1f–g |
| **Claude Code** | UI ForgeGUI, server penuh, kontrol, streaming | CC-1h, CC-1k–m |
| **User** | Backup place | U1 |
| **User** | Staging universe | U2 |
| **User** | Maturity questionnaire | U6 |

---

## Catatan

- Prompt lengkap untuk AG dan GPT ada di [[Delegasi]]
- Status per fase ada di [[Dashboard]]
- Riwayat serah terima di [[Log Handoff]]
- Angka ekonomi di [[Balance]]
