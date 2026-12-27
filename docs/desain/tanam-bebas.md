# Seed Hunt design: free planting (tanam bebas) — by arsitek, 2026-12-27

Replaces the plot parts of fase0-1.md (sections 2–5); everything not mentioned stays. Handlers still never yield.

## 1. Map contract (map builder, Studio only)
Each `LahanN` (Model, PrimaryPart=Base, Persistent):
- `Base` Part 49x1x34; front = `Base.CFrame.LookVector` (local -Z) faces the hub.
- `Soil` Folder with 1+ anchored Parts (any names), top surface plantable. Every soil part has **the same rotation as Base** (`Soil.CFrame.Rotation == Base.CFrame.Rotation`) and **the same top height**; CanCollide true, CanQuery true (raycast), CanTouch false, colour `#6B4423`, Material Ground. Default: one Part `Soil` 45x0.4x27 at Base-local (0, 0.7, 2.5) (z −11..16; the front strip z −17..−11 is a path).
- `Spawn` local (0, 0.5, −14); `Sign`, `Fence` outside the soil footprint. Delete `Plot1..Plot24`.
- **All 6 lahan identical Soil layout in Base space** (data is Base-local; rejoin into any lahan).
- Server creates `LahanN.Plants` (Folder); the map does not contain it.

## 2. New shared module `src/shared/Soil.lua` (Agent A)
Pure geometry, no yields, used by server and client:
- `Soil.rects(lahan) -> {{cx,cz,hx,hz}}, top` — Base-local rects from `lahan.Soil` children; asserts the rotation/top-height rules.
- `Soil.round(v)` → `math.floor(v*10+0.5)/10`.
- `Soil.check(rects, plants, x, z) -> string?` — nil if (x,z) is inside some rect shrunk by `Config.PlantMargin` (1) and every existing plant is ≥ `Config.PlantSpacing` (2.5) away; else `"spot"`. `plants` is an iterable of `{x,z}`.
- `Soil.world(lahan, top, x, z) -> Vector3` = `Base.CFrame:PointToWorldSpace(Vector3.new(x, top, z))`.
- Self-check: margin point rejected, spacing 2.4 rejected, 2.5 accepted.
Server asserts at start that every lahan's rects equal Lahan1's (±0.01).

## 3. Plant input (Agent B, Garden.client)
Active when `State.selected()` is set and the pointer is over own Soil. Raycast with `RaycastParams` Include = own `Soil` children only; hit → `Base.CFrame:PointToObjectSpace(hit)` → `Soil.round` x, z.
- PC: ghost follows mouse (RenderStepped); `InputBegan` MouseButton1 with gameProcessed false → plant.
- Mobile: `UserInputService.TouchTapInWorld` (processedByUI false) plants directly; ghost flashes at the spot.
- Gamepad: ghost at `root.Position + root.CFrame.LookVector*4` raycast down onto own soil; **ButtonR2** plants (ButtonX belongs to ProximityPrompt).
- Ghost: `PlantModel.build(seed, 4)`, parts Transparency 0.5, one `Highlight` FillColor green `#5BD45B` / red `#FF4D4D`. Green when `Soil.check` passes and planted < `snap.cap`. Hidden without a selected seed or off own soil.
- Red click → no remote, no toast. Green → `invoke(Plant, x, z, seedId)`.

## 4. Server validation (Agent A, Garden.lua) — `Plant(x, z, seedId)`, in order
1. x, z: `typeof=="number"`, `v==v`, `math.abs(v)<=100`, else `bad`; then `Soil.round`.
2. Seed exists else `bad`; `seeds[id]>=1` else `noseed`.
3. Plant count `< Config.CapFor(capLevel)` else `cap`.
4. `Soil.check(rects, data.plants, x, z)` nil else `spot`.
5. World point within `UseDistance` (45) of HumanoidRootPart else `far`.
6. Rate limit stays in `Remotes.handle`.
Success: `id = data.nextPlant; nextPlant += 1`; `data.plants[tostring(id)] = {x,z,s,t=os.time()}`; create the replica; `step(data,0)`; `push`.
`Remotes.near(player, pos: Vector3, dist)` now takes a position; update the 2 Shop callers to pass `counter.Position`.

## 5. Cap and upgrades (replace plot unlocks)
```
Config.StartCap=6; Config.CapStep=4; Config.MaxCapLevel=18     -- cap 6 -> 78
Config.CapFor(l) = StartCap + CapStep*l
Config.CapCost(l) = math.floor(300 * 1.5^(l-1))                 -- 300, 450, 675 ... ~295k at level 18
Config.PlantSpacing=2.5; Config.PlantMargin=1; Config.RenderDistance=160
```
Remove `StartPlots, MaxPlots, PlotCols, LockedColor, PlotCost`. Asserts `CapCost(1)==300`, `CapCost(2)==450`, `CapFor(18)==78`. First upgrade 6→10 = 300 coins ≈ 5 min of Wortel.
Budget: placeholders ≤6 parts → 6 players × 78 × 6 = 2,808 parts (< 3,000); 1-part meshes ≈ 470. Soil fits ~180 plants at 2.5 spacing. Plant parts are client-only; server holds 468 Folders. Client draws a lahan's plants only while the camera is within `RenderDistance` of its Base (own lahan always); out-of-range plants destroyed.
`Upgrade()`: `capLevel < MaxCapLevel` else `max`; `coins >= CapCost(capLevel+1)` else `money`; success `coins -= cost; capLevel += 1; push`; returns `true, CapFor(capLevel)`.

## 6. Data schema v2
```
version=2, ..., plants={["<id>"]={x=,z=,s=,t=}}, nextPlant=1, capLevel=0
```
Remove `plots`, `unlocked`. Keep the 500-stack rule (Harvest) and offline cap (bind adds skipped seconds to every plant's `t`; unknown seeds dropped).
`migrate` v1 **before** filling defaults: each `plots[i]` → a plant at its old grid spot `c=(i-1)%6+1`, `r=(i-1)//6+1`, `x=(c-3.5)*5`, `z=(r-2.5)*5` (inside the new soil, 5 apart); `capLevel = clamp(ceil((unlocked-6)/4), 0, 18)` (cap ≥ old plot count); then `plots=nil, unlocked=nil`.

## 7. Replication: instances
Server keeps `LahanN.Plants`: one Folder per plant named `<id>` with attributes `s` (seedId), `t` (plantedAt), `g` (growTime), `x`, `z` — set **before** parenting. `bind` creates all; Harvest destroys one; `unbind` `ClearAllChildren`. Lahan are Persistent → late joiners get everything; deltas = ChildAdded/ChildRemoved. Drop the `unlocked` lahan attribute.
Snapshot: `{coins, diamonds, seeds, harvest, cap, capLevel, planted, bought, tutorial, lahan}` (`planted` = count).
Client: ChildAdded/ChildRemoved per Plants folder + existing 0.5 s loop for stage and LOD; rebuild only on stage change; pivot `Soil.world(...)`, no scaling.

## 8. Harvest
For each **ripe** plant in own lahan the client creates a ProximityPrompt on an Attachment in `workspace.Terrain` at the plant position: MaxActivationDistance 6, HoldDuration 0, RequiresLineOfSight false, default Exclusivity (nearest wins). E / tap / ButtonX. No prompts on growing plants. Skipped: harvest-all.
`Harvest(id)`: `isInt(id,1,2^31)` else `bad`; entry exists else `empty`; ripe else `notripe`; stack < 500 else `max`; plant world position within UseDistance else `far` (new). Success: destroy replica, `step(1)`, `push`, returns `true, seedId`.

## 9. Remotes, codes, strings, tutorial
| Remote | Args | Returns |
|---|---|---|
| `Plant` | x, z, seedId | true |
| `Harvest` | id | true, seedId |
| `Upgrade` (replaces `Unlock`) | — | true, newCap |
Buy, Sell, GetState, State unchanged.
Codes: `rate, notready, bad, far, cap, spot, noseed, notripe, empty, max, money, stock, nothing` (removed `locked`, `occupied`).
Strings (Agent C): remove `act_unlock, act_plant, obj_empty, obj_growing, err_locked, err_occupied`. Add (id / en):
- `hud_plants` (%d,%d) "Tanaman %d/%d" / "Plants %d/%d"
- `act_upgrade` (%d,%d) "+%d tempat (%d koin)" / "+%d spots (%d coins)"
- `hud_capmax` "Kebun maksimal" / "Garden maxed"
- `err_cap` "Kebun penuh, upgrade dulu" / "Garden full, upgrade first"
- `err_spot` "Tidak bisa tanam di situ" / "Can't plant there"
- `err_empty` → "Tanaman tidak ada" / "Plant not found"
- `tut_0` "Pilih bibit, lalu klik/ketuk tanah kebunmu" / "Pick a seed, then click/tap your soil"
Tutorial steps unchanged (Plant 0→1, Harvest 1→2, Sell 2→3, Buy 3→4). Onboarding `target()` returns a Vector3: step 0 top centre of the first own Soil part if a seed is selected, else Toko; step 1 position of the lowest-id plant in own `Plants`; 2, 3 unchanged.

## 10. File changes (one owner each)
- Agent A (server): `Config.lua` (section 5 + asserts), `Soil.lua` (new), `Data.lua` (VERSION 2, defaults, migrate), `Remotes.lua` (`near(pos)`, anti-stuck uses `next(data.plants)`, snapshot cap/capLevel/planted), `Garden.lua` (drop Plot waits/`setPlot`/`Garden.plot`, Plants folders, rects assert, Plant/Harvest/Upgrade, bind/unbind replicas), `Shop.lua` (2 `near` calls). Main unchanged.
- Agent B (client): `Garden.client.lua` rewrite (input, ghost, Plants listeners, LOD, ripe prompts), `Onboarding.client.lua` (Vector3 targets). State, PlantModel unchanged.
- Agent C (UI): `Strings.lua` (keys above), `Hud.client.lua` (`hud_plants` label next to bag count; upgrade button `act_upgrade` with `CapStep` and `CapCost(capLevel+1)` or `hud_capmax`; invokes `Upgrade`, toasts `err_*`). Shop.client unchanged.
- Map builder: section 1.

## 11. Tests
1. v1 profile with 3 plots and unlocked 8 → 3 plants at grid spots, cap 10, same stages.
2. Plant via click, tap (emulator), R2; ghost red at the edge (<1 stud), near a plant (<2.5), at cap; green otherwise.
3. Exploits → `bad`/`spot`/`far`: NaN/inf, outside soil, 2.4 from a plant, other player's id/lahan, 60 studs away.
4. 6 plants then 7th → `cap`; Upgrade 300 then 450, cap 6→10→14; level 18 → `max`.
5. Late joiner sees every lahan's plants; rejoin into another lahan shows the same layout.
6. 6 clients × 78 plants: client parts ≤ 2,808; plants vanish beyond 160 studs.
7. Harvest prompt only on ripe plants; spamming E harvests one at a time.
8. Tutorial beam: soil centre → first plant → Lapak → Toko.

Risks: soil parts rotated differently or differing between lahan break validation (asserted at start); mobile tap plants immediately with no confirm; all 468 plant folders replicate at join (small).
Skipped: harvest-all, plant-mode toggle/deselect, mobile confirm tap, countdowns on growing plants.
