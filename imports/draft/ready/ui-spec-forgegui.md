# UI Spec Lengkap untuk ForgeGUI (`imports/draft/ready/ui-spec-forgegui.md`)

Diselaraskan dengan [chatgpt-ui-spec-20261227.md](file:///c:/Users/breel/Documents/roblox/imports/chatgpt-ui-spec-20261227.md), [Hud.client.lua](file:///c:/Users/breel/Documents/roblox/src/client/Hud.client.lua), dan [Shop.client.lua](file:///c:/Users/breel/Documents/roblox/src/client/Shop.client.lua).

## Palet & Konvensi Standar (Wajib Konsisten dengan Existing UI)

- **Palet utama:**
  - `CREAM`: `#FFF4DC` (teks isi / modal terang)
  - `ORANGE`: `#FF9A3C` (tombol primer, border modal utama, accent timer)
  - `BROWN`: `#6B4423` (teks utama di atas CREAM, bingkai kayu)
  - `GOLD`: `#FFD23F` (koin, skor, juara #1, aksen langka)
  - `GREEN`: `#4CAF50` (tombol Beli/Klaim/Setuju, indikator sukses)
  - `PANEL_DARK`: `#222E3C` → `#31414C` (gradien modal modern ForgeGUI)
  - `DANGER`: `#9D3442` (tombol Tutup/Tolak/Batal)
- **Font:** `Enum.Font.FredokaOne` (judul banner & tombol aksi besar) + `Enum.Font.BuilderSansBold` (angka, label, deskripsi).
- **Safe Area & Skalabilitas:** `ScreenGui.ResetOnSpawn = false`, `ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`, `ZIndexBehavior = Enum.ZIndexBehavior.Sibling`. Selalu sertakan `UIScale` di root modal dan tombol minimum **44×44 px** untuk sentuhan HP.
- **Tombol Close standar:** `TextButton "Close"`, `AnchorPoint (1,0)`, `Position (1,-8,0,8)`, `Size 48×48` (atau `62×62` pada panel besar), `UICorner 14`.

---

## Prioritas Pertama — 3 Screen Inti Fase 1 (CC-1h)

*(Sudah ada implementasi awal di `Hud.client.lua` & `Shop.client.lua`; gunakan spec ini jika dibangun ulang / diperluas lewat ForgeGUI.)*

### 0A. HUD Koin, Panen & Hotbar (`SeedHud`, DisplayOrder 1)
- **Top Bar (`Frame "Top"`):** `AnchorPoint (0.5,0)`, `Position UDim2.new(0.5,0,0,6)`, `Size 340×54`, `CREAM`, `UICorner 27`, `UIStroke ORANGE 3`
  - `CoinBadge` (`34×34`, `GOLD`, `UICorner 17`) + `CoinLabel` (`FredokaOne/BuilderSansBold 28`, `BROWN`, `TextXAlignment Left`)
  - `DiamondChip` (tambahan Fase 2): `Size 96×40`, `PANEL_DARK`, `GOLD`, ikon diamond `24×24`
  - `BagButton` (`156×46`, `#FFFFFF`, `UIStroke ORANGE 2`): menampilkan `hud_bag` & `hud_plants`
- **Hint Banner (`Hint`):** tepat di bawah Top (`Position 0.5,0,0,64`), `Size 340×30`, `ORANGE`, teks putih `15 px`
- **Weather Strip (`Weather`):** di bawah Hint (`y = 98` atau `64`), `Size 340×24`, warna border sesuai mutasi cuaca
- **Bottom Hotbar (`Hotbar`):** `AnchorPoint (0.5,1)`, `Position UDim2.new(0.5,0,1,-10)`, slot bibit `68×68` (`UICorner 14`, aktif `UIStroke GOLD 3`, badge stok di kanan bawah) + `UpgradeButton` (`160×44`, `ORANGE`)
- **Toast Stack (`SeedToast`, DisplayOrder 30):** atas-tengah di bawah Weather, card `340×40`, `PANEL_DARK`, teks `CREAM 16`

### 0B. Inventori / Tas Panen (`BagPanel`, DisplayOrder 8)
- **Panel:** `AnchorPoint (0.5,0.5)`, `Position (0.5,0,0.5,0)`, `Size UDim2.new(0.84,0,0.74,0)` max `680×500`, `CREAM` (atau `PANEL_DARK`), `UICorner 20`, `UIStroke ORANGE 4`, `UIPadding 16`
  - `Header` (`Height 48`): `Title` (`FredokaOne 26`, `"TAS PANEN"`), `TotalValue` (`GOLD 18`, `bag_value`), `Close` (`48×48`)
  - `Tabs` (`Height 44`, `UIListLayout Horizontal`, gap `8`): `TabBibit`, `TabPanen`, `TabAlat`
  - `ScrollingFrame "Grid"` (`UIGridLayout`: `CellSize 86×94` desktop / `74×84` mobile, `CellPadding 8×8`): tiap slot menampilkan `ViewportFrame` / ikon `52×52`, jumlah `xN`, badge mutasi, dan border warna rarity
  - `DetailFooter` (`Height 68`): nama item, berat (`kg`), estimasi jual, tombol `Pilih`/`Pakai` (`128×44`, `GREEN`)

### 0C. Toko Bibit (`SeedShop`, DisplayOrder 10)
- **Panel:** `AnchorPoint (0.5,0.5)`, `Position (0.5,0,0.5,0)`, `Size UDim2.fromOffset(460, 560)` (responsif mobile `view - 16`), `CREAM`, `UICorner 22`, `UIStroke ORANGE 5`
  - `Title` (`FredokaOne 30`, `ORANGE`, `shop_title`) + `RestockLabel` (`BuilderSansBold 18`, `BROWN`, `shop_restock`) + `Close` (`62×62`, `ORANGE`)
  - `ScrollingFrame "List"` (`Position 10,78`, `Size 1,-20,1,-88`, `UIListLayout Vertical`, `Padding 8`):
    - 7× `Frame "SeedRow"` (`Height 94`, `#FFFFFF`, `UICorner 16`, `UIStroke RarityColor 3`):
      - `ViewportFrame` ikon (`76×76`), `Name` (`FredokaOne 22`), `RarityBadge` (`92×22`, `RarityColor`), `StockLabel` (`BuilderSansBold 16`), `PriceLabel` (`112×22`), `BuyButton` (`112×60`, `GREEN` / `GREY` jika koin kurang)

---

## Screen Tambahan (Belum Ada di Existing UI)

## 1. Toko Alat Screen (`ToolShopGui`, DisplayOrder 11)
**Trigger:** `ProximityPromptService.PromptTriggered` pada `TokoAlatPrompt` (atau tab kedua di Toko).
- **Hierarchy:**
  - `Frame "Panel"` (`AnchorPoint 0.5,0.5`, `Position 0.5,0,0.5,0`, `Size UDim2.new(0.78,0,0.75,0)` max `640×520`, `CREAM`, `UICorner 20`, `UIStroke ORANGE 4`, `UIPadding 16`)
    - `Frame "Header"` (`Size 1,0,0,56`, `BackgroundTransparency 1`)
      - `TextLabel "Title"` (`FredokaOne 28`, `BROWN`, `"TOKO ALAT"`)
      - `TextButton "Close"` (`48×48`, `DANGER`, `"X"`)
    - `ScrollingFrame "Grid"` (`Position 0,64`, `Size 1,0,1,-64`, `AutomaticCanvasSize Y`, `UIGridLayout`: `CellSize 184×200` desktop / `152×188` mobile, `CellPadding 12×12`)
      - `Frame "ToolCard_<id>"` (`#FFFFFF`, `UICorner 14`, `UIStroke BROWN 2`, `UIPadding 10`)
        - `ImageLabel "Icon"` (`56×56`, `AnchorPoint 0.5,0`, `Position 0.5,0,0,4`)
        - `TextLabel "Name"` (`Position 0,64`, `Size 1,0,0,22`, `FredokaOne 18`, `BROWN`)
        - `TextLabel "Effect"` (`Position 0,88`, `Size 1,0,0,34`, `BuilderSansBold 13`, `TextWrapped true`)
        - `TextLabel "Duration"` (`Position 0,124`, `Size 1,0,0,18`, `BuilderSansBold 12`, `ORANGE`)
        - `TextButton "BuyBtn"` (`AnchorPoint 0.5,1`, `Position 0.5,0,1,-2`, `Size 1,0,0,44`, `GREEN`, `FredokaOne 18`, harga + koin/diamond)

## 2. Trade UI (`TradeGui`, DisplayOrder 15)
**Trigger:** `TradeUpdate` RemoteEvent dari server.
- **Hierarchy:**
  - `Frame "Panel"` (`AnchorPoint 0.5,0.5`, `Position 0.5,0,0.5,0`, `Size UDim2.new(0.86,0,0.75,0)` max `820×540`, `PANEL_DARK`, `UICorner 16`, `UIStroke ORANGE 3`, `UIPadding 16`)
    - `Frame "Header"` (`Height 48`): `Title` (`FredokaOne 24`, `CREAM`), `StatusLabel` (`BuilderSansBold 16`, `GOLD`, `"Menunggu..."` / `"Dikonfirmasi"`), `Close` (`44×44`)
    - `Frame "Columns"` (`Position 0,56`, `Size 1,0,1,-120`, `UIListLayout Horizontal`, `Padding 12`)
      - `Frame "MyOffer"` (`Size 0.48,0,1,0`, `#293A44`, `UICorner 12`, `UIPadding 10`)
        - `TextLabel "MyName"` (`Height 26`, `CREAM`), `ScrollingFrame "Slots"` (`UIGridLayout 64×64`, pad `8`), `TextButton "AddItemBtn"` (`Height 44`, `ORANGE`, `BROWN`)
      - `Frame "PartnerOffer"` (`Size 0.48,0,1,0`, `#293A44`, `UICorner 12`, `UIPadding 10`)
        - `TextLabel "PartnerName"` (`Height 26`, `CREAM`), `ScrollingFrame "Slots"` (`UIGridLayout 64×64`, pad `8`), `TextLabel "PartnerReadyBadge"` (`Height 32`, `GREEN`)
    - `Frame "Footer"` (`AnchorPoint 0,1`, `Position 0,0,1,0`, `Size 1,0,0,52`, `UIListLayout Horizontal Right`, `Padding 12`)
      - `TextButton "CancelBtn"` (`120×44`, `DANGER`, `CREAM`, `"Batal"`)
      - `TextButton "ConfirmBtn"` (`148×44`, `GREEN`, `CREAM`, `"Konfirmasi"`)

## 3. Leaderboard / Ranking UI (`LeaderboardGui`, DisplayOrder 12)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.new(0.80,0,0.78,0)` max `720×560`, `PANEL_DARK`, `UICorner 16`, `UIStroke GOLD 3`, `UIPadding 16`)
    - `Header` (`Height 48`): `Title` (`FredokaOne 24`, `GOLD`), `ResetTimer` (`BuilderSansBold 15`, `CREAM`), `Close` (`44×44`)
    - `Frame "Tabs"` (`Position 0,56`, `Size 1,0,0,44`, `UIListLayout Horizontal`, `Padding 8`): `TabLokal`, `TabAsia`, `TabGlobal` (masing-masing `Size 110×44`, aktif `ORANGE`, non-aktif `#374856`)
    - `ScrollingFrame "List"` (`Position 0,108`, `Size 1,0,1,-164`, `UIListLayout Vertical`, `Padding 6`)
      - `Frame "Row_<n>"` (`Height 48`, `#31414C` — Top 3 `#5C4A29`, sendiri `#2E5238`, `UICorner 10`): `Rank` (`48 px`), `PlayerName` (`Fill`), `Score` (`120 px`, `GOLD`)
    - `Frame "SelfFooter"` (`Position 0,1,0,-48`, `Size 1,0,0,48`, `#2E5238`, `UICorner 10`): menampilkan peringkat & skor pemain sendiri

## 4. Achievement Popup (`AchievementToast`, DisplayOrder 32)
- **Hierarchy:**
  - `Frame "Card"` (`AnchorPoint 0.5,0`, `Position 0.5,0,0,70`, `Size UDim2.fromOffset(360, 82)`, `PANEL_DARK`, `UICorner 16`, `UIStroke GOLD 3`, `UIPadding 10`)
    - `ImageLabel "BadgeIcon"` (`56×56`, kiri)
    - `TextLabel "Header"` (`Position 68,4`, `Size 1,-76,0,20`, `FredokaOne 16`, `GOLD`, `"PENCAPAIAN TERBUKA!"`)
    - `TextLabel "Title"` (`Position 68,26`, `Size 1,-76,0,22`, `BuilderSansBold 17`, `CREAM`)
    - `TextLabel "Desc"` (`Position 68,48`, `Size 1,-76,0,20`, `BuilderSansBold 13`, `#D2DFE5`)
  - Animasi: `TweenService` slide Y `-90 -> 70` (0.3s) → tahan 3s → fade out (0.4s).

## 5. Login Streak Popup (`LoginStreakGui`, DisplayOrder 14)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.new(0.82,0,0.65,0)` max `760×420`, `PANEL_DARK`, `UICorner 16`, `UIStroke GREEN 3`, `UIPadding 16`)
    - `Header` (`Height 48`): `Title` (`FredokaOne 24`, `CREAM`), `Close` (`44×44`)
    - `Frame "DaysGrid"` (`Position 0,58`, `Size 1,0,1,-120`, `UIGridLayout`: `96×112` desktop / `4+3` mobile, pad `8`):
      - `Frame "Day_<1..7>"` (`#31414C`, aktif `UIStroke GOLD 3`, diklaim `GREEN`): `DayLabel` (`18 px`), `RewardIcon` (`40×40`), `RewardAmount` (`GOLD 15`), `CheckBadge`
    - `TextButton "ClaimBtn"` (`AnchorPoint 0.5,1`, `Position 0.5,0,1,0`, `Size 180×48`, `GREEN`, `FredokaOne 20`, `CREAM`)

## 6. Daily Quest Panel (`DailyQuestGui`, DisplayOrder 12)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.new(0.74,0,0.72,0)` max `620×480`, `PANEL_DARK`, `UICorner 16`, `UIStroke GREEN 3`, `UIPadding 16`)
    - `Header` (`Height 48`): `Title` (`FredokaOne 24`, `CREAM`), `ResetTimer` (`BuilderSansBold 14`, `GOLD`), `Close` (`44×44`)
    - `Frame "QuestsList"` (`Position 0,58`, `Size 1,0,1,-66`, `UIListLayout Vertical`, `Padding 10`)
      - 3× `Frame "QuestCard_<1..3>"` (`Height 104`, `#30473F`, `UICorner 12`, `UIPadding 12`):
        - `Desc` (`BuilderSansBold 17`, `CREAM`), `Reward` (`GOLD 15`), `BarBg` (`Height 12`, `#1F2A38`, `UICorner 6`) > `BarFill` (`GREEN`), `ClaimBtn` (`AnchorPoint 1,0.5`, `Size 104×44`, `ORANGE`)

## 7. GamePass & DevProduct UI (`PremiumShopGui`, DisplayOrder 13)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.new(0.84,0,0.74,0)` max `760×520`, `PANEL_DARK`, `UICorner 16`, `UIStroke GOLD 3`, `UIPadding 16`)
    - `Header` (`Height 48`): `Title` (`FredokaOne 24`, `GOLD`), `Close` (`44×44`)
    - `ScrollingFrame "Content"` (`Position 0,56`, `Size 1,0,1,-60`, `UIListLayout Vertical`, `Padding 14`)
      - `Frame "PassSection"` (`UIGridLayout 210×180`): PassCard (`#4A3A63`, `Icon 52×52`, `Name`, `Desc`, `BuyBtn 44 px` / label `"Dimiliki"`)
      - `Frame "DiamondSection"` (`UIGridLayout 160×150`): PackCard (`#31414C`, `DiamondIcon 48×48`, `Amount`, `RobuxPriceBtn 44 px`)

## 8. Gift / Send UI (`GiftGui`, DisplayOrder 14)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.new(0.76,0,0.72,0)` max `680×500`, `PANEL_DARK`, `UICorner 16`, `UIStroke ORANGE 3`, `UIPadding 16`)
    - `Header` (`Height 48`): `Title`, `Tabs` (`Kirim` / `Kotak Masuk`), `Close` (`44×44`)
    - Mode Kirim: `ScrollingFrame "PlayerList"` (`Height 120`, baris `48 px`) + `ScrollingFrame "ItemGrid"` (`Size 1,0,1,-236`, cell `68×68`) + `Footer` (`SendBtn 140×44`, `GREEN`)
    - Mode Inbox: `ScrollingFrame "PendingList"` (item + pengirim + `ClaimBtn 100×44`, `GREEN`)

## 9. Redeem Code UI (`CodeRedeemGui`, DisplayOrder 14)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.new(0.60,0,0,260)` min width `320`, `PANEL_DARK`, `UICorner 16`, `UIStroke ORANGE 3`, `UIPadding 16`)
    - `Header` (`Height 44`): `Title` (`FredokaOne 22`, `CREAM`), `Close` (`44×44`)
    - `TextBox "CodeInput"` (`Position 0,58`, `Size 1,0,0,48`, `#1C262B`, `UICorner 10`, `BuilderSansBold 20`, `CREAM`, `PlaceholderText "MASUKKAN KODE..."`)
    - `TextButton "RedeemBtn"` (`AnchorPoint 0.5,0`, `Position 0.5,0,0,120`, `Size 180×44`, `GREEN`, `FredokaOne 18`, `CREAM`)
    - `TextLabel "Feedback"` (`Position 0,176`, `Size 1,0,0,36`, `BuilderSansBold 15`, `GOLD` / `DANGER`)

## 10. Report / Block UI (`PlayerActionModal`, DisplayOrder 18)
- **Hierarchy:**
  - `Frame "Panel"` (`Size UDim2.fromOffset(360, 320)`, `PANEL_DARK`, `UICorner 16`, `UIStroke DANGER 3`, `UIPadding 16`)
    - `Title` (`PlayerName`, `FredokaOne 20`, `CREAM`), `Close` (`44×44`)
    - `ReasonList` (`5 chips`: spam, scam, harassment, exploit, other — masing-masing `Height 36`, `UICorner 8`)
    - `TextBox "DetailBox"` (`Height 48`, max 200 char)
    - `Footer` (`UIListLayout Horizontal`, `Padding 10`): `BlockBtn` (`140×44`, `ORANGE`, `BROWN`), `ReportBtn` (`140×44`, `DANGER`, `CREAM`)

## 11. Hutan UI (Fase 8, `ForestHudGui`, DisplayOrder 5)
- **Hierarchy:**
  - `Frame "PlayerHp"` (`Position 16,16`, `Size 220×34`, `#1F2A38`, `UICorner 10`): `Fill` (`GREEN`) + `HpText` (`CREAM 16`)
  - `Frame "BossHp"` (`AnchorPoint 0.5,0`, `Position 0.5,0,0,14`, `Size 360×40`, `Visible false`): `BossName` (`GOLD`), `Fill` (`DANGER`)
  - `Frame "WeaponSlot"` (`AnchorPoint 0.5,1`, `Position 0.5,0,1,-16`, `Size 220×56`, `PANEL_DARK`, `UICorner 14`): `WeaponIcon` + `Name` + `CooldownOverlay`
  - `Frame "LootToast"` (`AnchorPoint 1,1`, `Position 1,-16,1,-84`, `Size 240×64`, `PANEL_DARK`, `UIStroke GOLD 2`)

## 12. PvP UI (Fase 8, `PvpGui`, DisplayOrder 16)
- **Hierarchy:**
  - `Frame "ChallengePopup"` (`AnchorPoint 0.5,0.5`, `Size 340×170`, `PANEL_DARK`, `UIStroke ORANGE 3`): `ChallengerText`, `AcceptBtn` (`130×44`, `GREEN`), `DeclineBtn` (`130×44`, `DANGER`)
  - `Frame "DuelBanner"` (`AnchorPoint 0.5,0`, `Position 0.5,0,0,64`, `Size 260×54`): `Countdown` (`FredokaOne 28`, `GOLD`)
  - `Frame "ResultModal"` (`Size 360×210`, `PANEL_DARK`, `UIStroke GOLD 3`): `WinnerText`, `CoinDeltaText`, `CloseBtn` (`140×44`)

## 13. Event Banner (Fase 9, `EventBanner`, DisplayOrder 4)
- **Hierarchy:**
  - `Frame "Banner"` (`AnchorPoint 0.5,0`, `Position 0.5,0,0,66` — tepat di bawah bar koin `Top` di `Hud.client.lua`, `Size UDim2.new(0.55,0,0,46)` max `480×46`, `#362A4E` → `#5D437A`, `UICorner 12`, `UIStroke GOLD 2`, `Active false` agar tidak menghalangi klik)
    - `TextLabel "EventName"` (`Position 12,0`, `Size 0.55,0,1,0`, `FredokaOne 16`, `GOLD`)
    - `TextLabel "BonusTimer"` (`AnchorPoint 1,0`, `Position 1,-12,0,0`, `Size 0.42,0,1,0`, `BuilderSansBold 14`, `CREAM`, `TextXAlignment Right`)
