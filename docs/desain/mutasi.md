# Seed Hunt design: mutations, weather, weight (Fase 3a) — by arsitek, 2026-12-27

Builds on tanam-bebas.md; everything not mentioned stays. Handlers still never yield. Data stays VERSION 2 (all new fields optional, filled by the default loop; no migration).

## 1. Mutations v1 (Config.Mutations, Agent A)
| id | en | source | chance | mult | group | colour | client visual |
|---|---|---|---|---|---|---|---|
| basah | Wet | weather Hujan | 0.03/tick | 2 | cuaca | `#8FD3FF` | Glass, drip particles |
| beku | Frozen | weather Salju | 0.03/tick | 3 | cuaca | `#A8E6FF` | Ice, snowflakes |
| listrik | Shocked | weather Badai | 0.03/tick | 4 | cuaca | `#7DF9FF` | Neon, sparks |
| bintang | Starlit | weather Meteor | 0.015/tick | 6 | cuaca | `#A259FF` | Neon, stars |
| emas | Golden | rolled at plant | 1/500 | 20 | warna | `#FFD23F` | Metal, glitter |
| pelangi | Rainbow | rolled at plant | 1/5000 | 50 | warna | hue cycle | rainbow glitter |

Raksasa (Huge) is not a mutation: it is the top weight band (section 2), scale ×1.8, own chip.
`Config.MutOrder = {"basah","beku","listrik","bintang","emas","pelangi"}` — display + key order; later id = higher visual priority.

Stack rule: **value = sell × colourMult × (1 + Σ(cuaca mult − 1)) × BandFactor**.
- warna exclusive (pelangi beats emas; only one rolled). cuaca additive.
- beku and basah exclude each other: Salju removes basah and adds beku; Hujan does nothing to a beku plant.
- Max pelangi+beku+listrik+bintang+R = 50 × 11 × 3 = 1650×.
Weather mutates growing and ripe plants alike; the owner must be online.
Guaranteed first mutation: on Harvest, if `not data.firstMut and data.harvests >= 4` and the entry has no mutation, add `basah`. Any harvested mutated fruit sets `data.firstMut = true`.

## 2. Weight
Rolled in `Plant` with a server `Random.new()`, same relative roll for every seed: r < 0.01 → w 2.5–3.5 (band **R**); r < 0.07 → w 1.5–2.4 (band **B**); else w 0.8–1.2 (band **N**); round to 0.01.
`Config.Band(w)`: ≥2.5 R, ≥1.5 B, else N. `BandFactor = {N=1, B=1.5, R=3}`. Display only `kg = Seeds[s].kg × w`; add `kg`: Wortel 0.2, Tomat 0.3, Jagung 0.5, Stroberi 0.05, Labu 6, Semangka 8, Cabai 0.05. Visual scale: N = w, B = 1.4, R = 1.8.
`-- shortcut: sell uses band factor, not exact w, so fruits stack; exact weight only for special-plot (Fase 4) items.`
Expected mean before weather: weight 1.05 × colour 1.048; with weather ≈ 1.12. First upgrade stays ≈ 5 min (stock-bound).

## 3. Weather (Config + new server `Weather.lua`)
```
Config.WeatherCycle=450; Config.WeatherLen=90; Config.WeatherWarn=30; Config.WeatherTick=10
Config.Weathers={ {id="Hujan",mut="basah",p=0.03,w=50}, {id="Badai",mut="listrik",p=0.03,w=25},
                  {id="Salju",mut="beku",p=0.03,w=20}, {id="Meteor",mut="bintang",p=0.015,w=5} }
Config.WeatherFor(slot) -> (index, start)  -- Random.new(slot*7919+1): weighted pick, then start = slot*Cycle + NextInteger(Warn, Cycle-Len)
Config.WeatherAt(now) -> (index?, endsAt?, nextIndex, nextStart)
```
Events never cross a slot; same schedule everywhere from server time; clients use it only for countdowns.
`Weather.lua` background loop (may yield), `task.wait(1)`: index = WeatherAt(os.time()); `ReplicatedStorage:SetAttribute("weather", id or "")` (authority for "active"); every `WeatherTick` s while active call `Garden.weatherTick(mut, p)`. Studio only: `workspace:GetAttribute("forceWeather")` overrides the id.
`Garden.weatherTick(mutId, p)`: for each player in `owned` with `Data.get`, for each plant roll `rng:NextNumber() < p` → `Config.AddMut(entry, mutId)`; if true: `entry.m` updated, `replica:SetAttribute("m", Config.MutKey(entry.m))`, `Remotes.mutated(player, id, mutId)`. No push. Offline players' plants are not mutated.

## 4. Data and stacks
- Plant entry `{x,z,s,t, m={[mutId]=true}?, w=number?}` (m nil when empty; old plants = m nil, w 1). `data.firstMut=false` in `default()`.
- `Config.MutKey(m)` → present ids in MutOrder joined by `+`, or `""`.
- `Config.HarvestKey(s, mkey, band)` → plain `s` when `mkey==""` and band N, else `s.."|"..mkey.."|"..band` (e.g. `Wortel|emas+listrik|R`). Existing `harvest.Wortel` stays valid.
- `Config.ParseKey(key) -> s, m(set), band`. `Config.Value(key) -> number?` = `floor(sell × Multiplier(m, band))`, nil for unknown seed.
- 500 rule: `harvest[key] >= MaxStacks` → `max`; a new key when `count(harvest) >= MaxStacks` → `max`.
- Sell: per key with `Config.Value`, total += v×n, `mutated += n` when key ≠ seed, `harvest[key]=nil`; returns `true, total, mutated`; unknown keys kept.

## 5. Replication and plant visuals (Agent B)
- `addReplica` also sets `m` (MutKey string) and `w` before parenting.
- `PlantModel.build` names fruit parts `Buah` (imported assets follow the same contract; no `Buah` parts → particles only).
- New `PlantModel.decorate(model, mkey, w, stage)`: `model:ScaleTo(scale)`; top mutation recolours/re-materials `Buah` parts (warna only at stage 4, cuaca any stage); adds one disabled ParticleEmitter (Rate 4, `rbxasset://textures/particles/sparkles_main.dds`); returns emitter and rainbow flag.
- Garden.client: record stores `m`; 0.5 s loop rebuilds on stage or m change; each loop enable only the nearest `Config.MaxEmitters` (20) emitters within 80 studs of the camera; RenderStepped sets hue `(os.clock()*0.3)%1` on rainbow `Buah` parts. No Highlights for mutations.

## 6. Reveal effect (client ModuleScript `src/client/Effects.lua`)
Garden.client requires it and runs `task.spawn(Effects.weatherLoop)`.
`Effects.reveal(model?, position, mutIds, rare)`:
- Pop: tween a NumberValue 1 → 1.25 → 1 over 0.35 s, applied via `model:ScaleTo(base*v)`.
- Burst: Attachment in `workspace.Terrain` + emitter in the mutation colour, `Emit(25)`, destroyed after 2 s.
- Label: BillboardGui "BEKU! ×3" (FredokaOne, mutation colour, dark stroke, AlwaysOnTop, MaxDistance 80), rises 4 studs and fades over 1.5 s.
- Sound: `SoundService:PlayLocalSound` with `Config.Sounds.mut` or `.rare`; skipped when empty.
- Rare (emas, pelangi, band R): `Emit(60)` + 1.5 s sparkle trail + light camera shake (0.3 s, ±0.15 studs).
Triggers:
- (a) Weather: `Mutated.OnClientEvent(id, mutId)` → `pending[id]=mutId; queue()`; end of `update()` plays reveals for pending entries that have a record, then clears them (handles either arrival order). Toasts batched over 1 s as `mut_weather`.
- (b) Ripen: own plant turns stage 4 with emas or pelangi in `m` → rare reveal.
- (c) Harvest: save the position before invoking; on `ok, key, w` with a mutation or band ≠ N → reveal at the position + toast `mut_harvest`.
`Effects.weatherLoop` watches the `weather` attribute:
- Hujan: client-only anchored 80×1×80 part 30 studs above the camera with a rain emitter (Rate 200); darker Lighting, denser Atmosphere.
- Badai: rain + darker, one soft brightness flash every 6–12 s (never strobe).
- Salju: flakes + cool ColorShift. Meteor: purple tint + a falling neon streak every 3 s.
- Capture original Lighting once and tween back after the event.
No Blender needed; later Blender/generate_mesh could add an ice shell, gold/rainbow fruit variants, particle textures, a meteor rock (keep `Buah` names).

## 7. Remotes, Config, Strings
- `Remotes.lua`: RemoteEvent `Mutated` (server→client only, no OnServerEvent); `Remotes.mutated(player, id: number, mutId)`.
- `Harvest` returns `true, key, w`. `Sell` returns `true, total, mutated`. Snapshot unchanged (`harvest` holds composite keys).
- Config adds: Mutations, MutOrder, Band, BandFactor, MutKey, AddMut, Multiplier, HarvestKey, ParseKey, Value, `kg`, weather constants/functions, `MaxEmitters=20`, `Sounds={mut="",rare=""}`, `ChanceEmas=1/500`, `ChancePelangi=1/5000`.
- Config self-checks: WeatherFor deterministic and inside its slot for slots 0..999; `Multiplier({},"N")==1`, `{basah,listrik}`→5, max combo→1650; HarvestKey/ParseKey round-trip; plain `"Wortel"` → no mutation, band N; AddMut basah on beku → false; beku on basah removes basah.
Strings (Agent C), id / en:
- `mut_basah` Basah/Wet, `mut_beku` Beku/Frozen, `mut_listrik` Listrik/Shocked, `mut_bintang` Bintang/Starlit, `mut_emas` Emas/Golden, `mut_pelangi` Pelangi/Rainbow
- `band_B` Besar/Big, `band_R` Raksasa/Huge
- `wx_Hujan` Hujan/Rain, `wx_Badai` Badai/Storm, `wx_Salju` Salju/Snow, `wx_Meteor` Hujan Meteor/Meteor Shower
- `wx_now` "%s! Tanaman bisa jadi %s ×%d (%s)" / "%s! Plants may turn %s ×%d (%s)"; `wx_soon` "%s dalam %s" / "%s in %s"
- `mut_label` "%s! ×%d"; `mut_weather` "%d tanaman jadi %s!" / "%d plants turned %s!"; `mut_harvest` "Panen langka: %s (%s)!" / "Rare harvest: %s (%s)!"
- `kg` "%.1f kg"; `bag_title` Tas/Bag; `bag_value` "≈ %d koin"/"≈ %d coins"; `bag_empty` "Tas kosong"/"Bag empty"
- `sell_mut` "Panen terjual: +%d koin (%d bermutasi)" / "Harvest sold: +%d coins (%d mutated)"
Chips always show the word next to the colour (colour-blind safe).

## 8. File owners
- Agent A (server): `Config.lua` (section 7), `Data.lua` (`firstMut` default, plant-shape comment), `Remotes.lua` (Mutated, `mutated()`), `Garden.lua` (roll w + warna at Plant, replica m/w, Harvest key/limits/first mutation/returns, `weatherTick`), `Shop.lua` (Sell), `Weather.lua` (new), `Main.server.lua` (`require(script.Parent.Weather)`).
- Agent B (client): `PlantModel.lua` (`Buah` names, `decorate`), `Garden.client.lua` (m rebuild, emitter budget, rainbow, Mutated, reveals), `Effects.lua` (new).
- Agent C (UI): `Strings.lua`; `Hud.client.lua` (bag label → button toggling a bag panel: one row per seed via ParseKey, name ×total, chips per mutation/band with counts, `bag_value` from `Config.Value`; weather banner under the hint from the `weather` attribute + `Config.WeatherAt(GetServerTimeNow())`: `wx_now` while active, `wx_soon` when next start − now ≤ 30); `Shop.client.lua` (on Sell toast `sell_mut` when mutated > 0 else `sell_done`).

## 9. Tests
1. Config self-checks; 100k rolls mean ≈ 1.10 ±0.02.
2. `forceWeather`=Hujan, wait 30 s → ~8% plants Basah with reveal; Salju turns basah → beku; Hujan on beku nothing.
3. Rejoin: m and w persist; old plants render; old `harvest.Wortel` sells 22.
4. Sell mixed keys → exact total and mutated count; 501st key and 500 count → `max`.
5. 5th harvest with no prior mutation is Basah.
6. Exploits: `Mutated:FireServer` does nothing; args can't carry mutations; two servers same weather; client clock irrelevant.
7. 6 clients × 78 mutated plants: ≤ 20 emitters enabled, mobile emulator FPS holds.
Risks: late-game inflation (< 2^53), attribute vs event order (pending buffer), `ScaleTo` on imported meshes, storm flash kept soft.
Skipped: Seed Index, fertiliser, server-wide rare announce/screen flash (Fase 5), weather kill switch, exact-weight selling, mutation info on harvest prompt.
