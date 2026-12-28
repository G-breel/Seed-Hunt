# Report template

Write the report in the user's language. Keep rule IDs unchanged. Use this structure:

```markdown
# Laporan kepatuhan Roblox: <nama game>

Tanggal: <date> · Katalog: <version> (<live | bawaan skill>) · Pemindaian: <penuh | sebagian: alasan>
Cara baca: tinggi = akun bisa ditangguhkan atau game dihapus; sedang = game dibatasi atau fitur diblokir; rendah = info.

## Ringkasan
<n> bermasalah · <n> perlu dicek · <n> ditanyakan · <n> lolos · <n> tidak berlaku · <n> tidak bisa dicek (total <rule count>)

## Bermasalah (urut risiko)
### <ID> <judul aturan> (risiko <tinggi|sedang|rendah>)
- Lokasi: <script path:line | instance path | jawaban pemilik>
- Temuan: <what the code or answer shows, one or two sentences>
- Perbaikan: <smallest change that makes it compliant>
- Sumber: <official source URL>

## Perlu dicek manusia
- <ID> <judul>: <what looks suspicious, where>

## Jawaban pemilik game
- <ID>: <question> → <answer> → <status>

## Berubah sejak pemindaian terakhir
- Baru: <n> · Masih terbuka: <n> · Selesai: <n>

## Semua aturan (tampilkan bila diminta, atau pada audit pertama)
| ID | Aturan | Risiko | Status | Catatan |
|---|---|---|---|---|
| RBX-… | … | tinggi | lolos / bermasalah / perlu dicek / ditanyakan / tidak berlaku / tidak bisa dicek | <short reason> |
(one row for every rule in the catalog, in catalog order)

## Catatan
Pemeriksaan ini alat bantu dari ANOJ, bukan nasihat hukum dan bukan jaminan lolos moderasi Roblox. Teks resmi Roblox yang berlaku. Aturan dan perubahan terbaru: https://api.anoj.ing/aturan
```

Machine status codes stay in English in JSON and state. Display labels (English → Indonesian): pass = lolos, issue = bermasalah, review = perlu dicek, asked = ditanyakan, not-applicable = tidak berlaku, cannot-check = tidak bisa dicek.

## Offering fixes

After the report, list the `issue` findings as numbered fixes and ask which to apply, for example:

> Mau saya perbaiki? 1) Tampilkan peluang di CrateFrame dari tabel bobot yang sama (RBX-MON-001). 2) Filter nama pet di server sebelum ditampilkan (RBX-CHT-001). Pilih nomor, atau "semua".

Follow Fix safety in SKILL.md. Apply only the chosen fixes, re-run their detection recipes, and update the affected rows.
