# Seed Hunt design: Phase 0–1 (+ minimal Phase 2) — by arsitek, 2026-12-27

Keeps the Data.lua shortcut instead of ProfileStore. All gameplay state is server-side. Handlers never yield, so remote calls cannot interleave for one player.

Installer mapping (tools/install.js): src/shared/X.lua → ReplicatedStorage.Shared.X (ModuleScript); src/server/X.server.lua → ServerScriptService.SeedHunt.X (Script), src/server/X.lua → ModuleScript in ServerScriptService.SeedHunt; src/client/X.client.lua → StarterPlayerScripts.SeedHunt.X (LocalScript), src/client/X.lua → ModuleScript there. So server modules require `script.Parent.<Name>`, shared modules are `ReplicatedStorage.Shared.<Name>`, client modules `script.Parent.<Name>`.

## 1. Files and owners (one owner per file)

**Agent A (server)**
- `src/shared/Config.lua`: all numbers (changes in section 4).
- `src/server/Data.lua`: profile load/save/lock (fixes in section 4).
- `src/server/Remotes.lua`: creates `ReplicatedStorage.Remotes`. `Remotes.handle(name, fn)` creates the RemoteFunction and wraps it with rate limit + ready check. `Remotes.push(player, notice?)` runs anti-stuck, updates `leaderstats.Koin`, fires `State`. `Remotes.forget(player)` clears rate-limit counters.
- `src/server/Garden.lua`: `Garden.assign(player): number?` (synchronous), `Garden.bind(player, data)`, `Garden.unbind(player)`, `Garden.plot(player, i): BasePart?`. Registers `Plant`, `Harvest`, `Unlock`; handles sign, plot colours, spawn.
- `src/server/Shop.lua`: registers `Buy`, `Sell`, `GetState`.
- `src/server/Main.server.lua`: PlayerAdded/PlayerRemoving (+ loop over players already present), creates leaderstats.
- Delete root `KebunTomat.server.lua` (installer removes `ServerScriptService.KebunTomat`).

**Agent B (client gameplay)**
- `src/client/State.lua` (module): `State.get()` snapshot or nil; `State.changed` (BindableEvent `.Event`); `State.selected()`, `State.setSelected(id)`; `State.toast(key, ...)` fires `State.notify` (Event); `State.lahan()` returns own lahan Model.
- `src/client/PlantModel.lua`: `PlantModel.build(seedId, stage): Model` (Part placeholder). Agent C reuses it for icons.
- `src/client/Garden.client.lua`: draws plants for all 6 lahan + ProximityPrompts on own plots.
- `src/client/Onboarding.client.lua`: Beam arrow driven by `tutorial`.

**Agent C (UI)**
- `src/shared/Strings.lua`: `Strings.t(key, ...)` via `string.format`. Language `id` if `LocalizationService.RobloxLocaleId` starts with "id", else `en`. Comment `-- shortcut: Lua table, move to LocalizationTable before launch`.
- `src/client/Hud.client.lua`: coins, seed hotbar (tap → `State.setSelected`), harvest count, tutorial hint, toasts (`State.notify`). Seed icons = `PlantModel.build(id,4)` in a ViewportFrame.
- `src/client/Shop.client.lua`: opens on `ShopPrompt` (stock, restock countdown, Buy x1). `SellPrompt` calls `Sell`, toast with total. Listen via `ProximityPromptService.PromptTriggered`, check `prompt.Name`.
- All ScreenGuis built in code, `ResetOnSpawn=false`, fonts `Enum.Font.FredokaOne` (titles) + `Enum.Font.BuilderSansBold` (numbers/text), palette cream `#FFF4DC`, orange `#FF9A3C`.

**Strings keys C must provide** (B uses them too): `act_plant`(%s), `act_harvest`, `act_unlock`(%d), `obj_empty`, `obj_growing`(%d s), `obj_ready`, `obj_noseed`, `act_shop`, `act_sell`, `hud_bag`(%d), `shop_title`, `shop_restock`(%s), `shop_buy`, `shop_soldout`, `sell_done`(%d), `notice_freeSeed`, `tut_0`..`tut_3`, `err_<code>` for every code in section 2, `seed_<Id>` for every seed, `rarity_<Biasa|Langka|Epik|Legenda>`.

**Map builder**: Studio only, owns no files (section 3).

## 2. Remotes (created at server start in `ReplicatedStorage.Remotes`)

All RemoteFunctions except `State`. Return `(true, ...)` or `(false, code)`.

Wrapper (`Remotes.handle`): count calls per player per remote in a 1 s window (`os.clock`); 11th+ call returns `false,"rate"`, `warn` at most once per second. If `Data.get(player)` is nil or player has no lahan → `false,"notready"`.

Integer check for `index`/`amount`: `typeof(x)=="number" and x==x and x%1==0` and in range (rejects NaN/inf).

| Name | Args | Checks | Returns |
|---|---|---|---|
| `Plant` | index, seedId | `1<=index<=unlocked`; `Config.Seeds[seedId]` exists (string); `seeds[seedId]>=1`; plot empty; HumanoidRootPart within `Config.UseDistance` (30) of plot | true |
| `Harvest` | index | plot entry exists; `os.time()-t >= grow` | true, seedId |
| `Unlock` | — | `unlocked<24`; `coins >= PlotCost(unlocked+1)` | true, newCount |
| `Buy` | seedId, amount | valid seed; amount 1..`Config.MaxBuy` (10); within `CounterDistance` (16) of `Map.Toko.Counter`; amount <= remaining stock; coins >= price*amount | true |
| `Sell` | — | within 16 studs of `Map.Lapak.Counter`; ≥1 fruit | true, total |
| `GetState` | — | rate limit only | snapshot |
| `State` (RemoteEvent server→client) | snapshot, notice? | | |

Error codes: `rate, notready, bad, far, locked, occupied, noseed, notripe, empty, max, money, stock, nothing`.

Snapshot: `{coins, diamonds, seeds, harvest, unlocked, bought, tutorial, lahan}`.

After every successful mutation call `Remotes.push(player)`. Tutorial advances one step only at the matching action: Plant 0→1, Harvest 1→2, Sell 2→3, Buy 3→4.

Stock: `w = Config.StockWindow(os.time())`; if `bought.w ~= w` then `bought = {w=w}`. Remaining = `StockFor(w)[id] - (bought[id] or 0)` (per player).

Anti-stuck (in `push`, and once after bind): if `coins < price(Cheapest)` and no seeds, no harvest, no planted plots → `seeds.Wortel=1`, notice `"freeSeed"`.

Client start-up: retry `GetState` every 1 s until it returns a table.

## 3. Workspace layout (map builder) and attributes

```
Workspace
  Lahan1..Lahan6 (Model, PrimaryPart=Base, ModelStreamingMode=Persistent)
    Base   Part 33x1x25, #7CC35A, Anchored; front = Base.CFrame.LookVector, facing the hub
    Plot1..Plot24  Part 4x0.4x4, Anchored, SmoothPlastic
         col c=1..6, row r=1..4, index=(r-1)*6+c, row 1 nearest the hub
         Base-local offset (x=(c-3.5)*5, y=0.7, z=(r-2.5)*5)  -> 4-stud plots, 1-stud gap, grid 29x19
    Sign   Part > SurfaceGui "SignGui" > TextLabel "Label"
    Spawn  Part 4x1x4, Transparency 1, CanCollide/CanQuery false, local (0,0.5,-14)
    Fence  Model (decoration)
  Map (Folder)
    Ground 200x1x200 grass, top at y=0
    SpawnLocation (Neutral) at hub (0,0,0)
    Toko  (Model, Persistent) > Counter (Part) > ShopPrompt (ProximityPrompt)
    Lapak (Model, Persistent) > Counter (Part) > SellPrompt (ProximityPrompt)
    Decor (Folder)
```
Placement: Lahan1–3 at z=-40, x=-40/0/40; Lahan4–6 at z=+40, rotated 180°. Toko at (-20,0,0), Lapak at (20,0,0). Prompts: MaxActivationDistance 10, RequiresLineOfSight false, HoldDuration 0. Also: Workspace.StreamingEnabled true; Lighting Future, ClockTime 14, light Atmosphere; delete `Workspace.Kebun` and `ServerStorage.TahapTomat`; no scripts inside the map.

Attributes (server-set only): Lahan model `owner` (UserId, 0 = free), `unlocked` (number). Plot `seedId` (string, "" = empty), `plantedAt` (unix s, 0), `growTime` (s, 0). Player `lahan` (1..6). Plus `leaderstats.Koin` (IntValue).

Server also sets Plot.Color `#6B4423` unlocked / `#9E9E9E` locked; sign text `Kebun <DisplayName>` when owned, `Kosong` when free. At start every lahan is reset to free.

Join (Main): 1) `Garden.assign` with no yield before it (sets `owner`, `lahan` attribute, connects CharacterAdded; on spawn wait HumanoidRootPart then PivotTo Spawn + 3Y). 2) No lahan free → `Kick("Server penuh / Server full")`. 3) leaderstats. 4) `Data.load`; nil → stop. 5) `Garden.bind`, then `push`.
Leave: `Garden.unbind` (sync: clear attributes, owner 0) → `Remotes.forget` → `Data.release`.

## 4. Data schema v1 and required changes

```
version=1, coins, diamonds,
seeds={[id]=n}, harvest={[id]=n}            -- stack key = id now; later "id|mut|weightBand"
plots={["1".."24"]={s=id,t=plantedAt}}      -- later optional m={...}, w=weight
unlocked=6, bought={w=window,[id]=n}, harvests, tutorial=0, lastSeen,
items={}, special=nil, pending={}, purchases={}   -- reserved
```
Counts that reach 0 become nil. Stack limit 500 (`Config.MaxStacks`).

Data.lua fixes:
1. Lock stolen back after release: in the `save` transform `if not (old and old.lock and old.lock.job==job) then return nil end`; skip save when `not release and profiles[player] ~= d`.
2. Studio fallback slow: when `RunService:IsStudio()` do not retry (break after first failure). Wrap `GetDataStore` in pcall; on failure `store=nil` → every load goes straight to volatile.
3. `migrate(old.data)` crashes when nil → `migrate(old.data or default())`.
4. Reset `result,locked=nil,false` at the top of the transform (UpdateAsync can run it more than once).
5. If the player left before the volatile fallback runs, return nil without storing a profile.
6. Add new fields to `default()`; header path `ServerScriptService.SeedHunt.Data`.

Offline cap (Garden.bind): `off = os.time() - lastSeen`; if `lastSeen > 0` and `off > Config.OfflineCap`, add `off - OfflineCap` to every plot's `t`. Drop plot entries whose seed no longer exists.

Config.lua changes: add `chance` (0..1) to Seed type: Biasa 1, Langka 0.5, Epik 0.25, Legenda 0.05. Add Semangka (Epik, price 2500, grow 1800, sell 11000, stock {1,1}) and Cabai (Legenda, price 20000, grow 7200, sell 180000, stock {1,1}); add to `Order`. `StockFor`: always call `rng:NextNumber()` then `NextInteger` even when the chance roll misses (same sequence on every server); Wortel always ≥ 3. Constants `OfflineCap=43200, RateLimit=10, MaxBuy=10, MaxStacks=500, UseDistance=30, CounterDistance=16, PlotCols=6, SoilColor, LockedColor`. Self-check: assert every `Order` id exists in `Seeds` and counts match. Display names move to `Strings` (`seed_<Id>`).

## 5. Client plant rendering (Agent B)

Stage: `e = workspace:GetServerTimeNow() - plantedAt`; stage 4 if `e >= growTime + 1`; else `clamp(1 + floor(3*e/growTime), 1, 3)`.
Draw into `Workspace.ClientPlants` (client folder), pivot `plot.CFrame * CFrame.new(0, plot.Size.Y/2, 0)`. 0.5 s loop + `AttributeChangedSignal("seedId")`, rebuild only when seedId or stage changes.
PlantModel parts: Anchored, CanCollide/CanQuery/CanTouch false, CastShadow false; leaf `#4CAF50`, fruit `Config.Seeds[id].color`. Stage 1 sprout 0.4x0.6x0.4; 2 two leaves ~1.2 tall; 3 1.6 bush + one fruit ball 0.5; 4 2.2 bush + three fruit balls 0.9. Max 6 parts. Quaternius swap later inside `build` only.
Prompts (own lahan, client-created): unlocked empty → plant selected seed (none → `obj_noseed` + toast); growing → disabled, ObjectText seconds left; ready → harvest; plot `unlocked+1` → unlock with cost; beyond → none. Selected seed defaults to first owned seed in `Order`. E / tap / gamepad via ProximityPrompt (no separate tap-to-plant).
Onboarding Beam (from HumanoidRootPart Attachment, `#FF9A3C`, width 0.5, FaceCamera): step 0 first empty unlocked plot (or Toko if no seeds); 1 first planted plot; 2 Lapak.Counter; 3 Toko.Counter; 4 none.

## 6. Test checklist
1. Studio Play without API: one warning, data loads within 1 s, 50 Koin + 3 Wortel, leaderstats Koin = 50.
2. Local server 6 clients: different lahan each, spawn at own Spawn, sign shows name; 7th client (MaxPlayers raised) kicked "Server penuh / Server full".
3. Plant Wortel: stages 1→2→3 over ~30 s, stage 4 at ~31 s; others see it; early harvest → `notripe`.
4. Tutorial arrows: plant → harvest → sell → shop; stays at 4 after rejoin (staging).
5. Sell at Lapak +22 per Wortel; far → `far`.
6. Shop: same stock on 2 servers in the same 5 min, countdown resets, over-buy → `stock`, Wortel ≥ 3.
7. Unlock plot 7 costs 140, plot 8 costs 203; plot 25 → `max`.
8. Anti-stuck: below 15 Koin and empty inventory → 1 free Wortel + toast.
9. Exploits: plant on locked/other index, NaN index, unowned seed → rejected; 20 calls/s → extras `rate`, one log; Buy negative or 11 → rejected.
10. Staging only: coins persist across rejoin; immediate rejoin loads without lock wait; plant survives rejoin into different lahan with correct stage.
11. English locale shows English; prompts work on mobile emulator and gamepad.

Skipped: ProfileStore/Rojo/Wally, admin module, ConfigService flags, teleport-when-full, tap-to-plant, AnalyticsService, StyLua/selene.
Risks: if the final save fails all 4 attempts the lock stays up to 600 s. Stock is per player, not server-wide.
