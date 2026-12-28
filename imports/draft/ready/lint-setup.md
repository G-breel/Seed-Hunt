# CC-0b: Konfigurasi Linter (`selene` + `StyLua` + GitHub Actions CI)

Repo sudah memiliki [.stylua.toml](file:///c:/Users/breel/Documents/roblox/.stylua.toml) (`indent_type = "Tabs"`, `indent_width = 4`, `column_width = 120`, `quote_style = "AutoPreferDouble"`) dan [selene.toml](file:///c:/Users/breel/Documents/roblox/selene.toml) di root.

---

## 1. `selene.toml` (Root Repo)

Konfigurasi yang direkomendasikan untuk Roblox `--!strict` + kode existing:

```toml
std = "roblox"

[lints]
unused_variable = "warn"
shadowing = "warn"
global_usage = "allow"
multiple_statements = "allow"
```

*(Catatan: `multiple_statements = "allow"` mencegah noise di file ringkas seperti `Config.lua` / `Data.lua` yang menulis one-liner `if x then return end`.)*

---

## 2. `.github/workflows/lint.yml`

```yaml
name: Lint & Format Check

on:
  push:
    branches: [main, master]
  pull_request:

jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Setup Rokit / Tools
        uses: JohnnyMorganz/stylua-action@v3
        with:
          token: ${{ secrets.GITHUB_TOKEN }}
          version: latest
          args: --check src

      - name: Run Selene
        uses: Kampfkarren/selene-action@v1.0.2
        with:
          token: ${{ secrets.GITHUB_TOKEN }}
          args: src
```

*(Alternatif bila ingin memakai `rokit.toml`: tambahkan `selene` dan `stylua` ke `rokit.toml`, lalu panggil `rokit install` + `stylua --check src` + `selene src`.)*

---

## 3. Daftar Warning yang Perlu Diperhatikan / Di-suppress di Kode Existing (`src/`)

Berdasarkan pembacaan kode `src/` (belum dijalankan lewat binary `selene` karena tidak terpasang di PATH lokal):

| File | Potensi Warning Selene | Penanganan |
|---|---|---|
| `src/shared/ProfileStore.lua` | Library eksternal (unused vars, shadowing, `deprecated` / `roblox_incorrect_standard_library_use`) | Exclude di selene atau taruh `# selene: allow(...)` di atas `ProfileStore.lua` saja (`exclude = ["src/shared/ProfileStore.lua"]` tidak didukung semua versi, lebih aman `--# selene: allow(unused_variable, shadowing)` per baris atau folder vendor). |
| `src/shared/Config.lua` | `if ... then ... end` dalam 1 baris (`multiple_statements`), variabel `rng` di `Garden.lua:43` (`shadowing` parameter `rng` terhadap upvalue `local rng` di baris 40) | Set `multiple_statements = "allow"` di `selene.toml`; di `Garden.lua:43` rename parameter `rollWeight(seededRng: Random)` bila ingin hilangkan warning `shadowing`. |
| `src/client/Effects.lua` / `Hud.client.lua` | Type cast `:: any` pada `Instance.new` helper `make()` | Diizinkan oleh `selene` (`std = "roblox"`), hanya cek apakah `luau-lsp` butuh return annotation eksplisit. |
| `src/shared/SeedRarity.lua` & modul `ready/` | `local _ = { Config }` untuk placeholder fase lanjut | Sudah aman untuk `unused_variable` (`_` diabaikan selene). |
| `src/server/Weather.lua` & `Garden.client.lua` | Loop `while true do task.wait(...) end` | Aman di `selene`; tidak memicu warning. |
