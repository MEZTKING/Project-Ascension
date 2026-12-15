# Studio checks for v0.5.4-dev

2026-12-15 · EastCapeQA and HeadlandQA. Temporary profiles, RunSmoke and phone simulation via Studio MCP. Both windows were requested minimized. No mouse or keyboard control. The original instance logged a DXGI device hang during a later edit sync. Switched to a fresh local build. No GPU configuration changes. [Headless Blender study](screens/EastCape.png) uses simplified support blocks. No in-game screenshot, frame-rate or physical mobile claims.

- Initial lane rays failed at X 104.5, Z −18 and −17. After extending the sand and server shelf, both specs, smoke and 111 lane samples passed. Sample X 102.5, 103.5 and 104.5 at integer Z from −18 to 18. All rays must hit SandShelf. The separate geometry check confirms the dry edge reaches past X 104.5.
- Start at each X and Z 0 with auto-jump disabled. Use Humanoid.MoveTo toward Z −19, 19 and 0. All nine movement events reached their targets within Humanoid tolerance. The trail centre round trip also passed without jumping.
- Confirm Headland and Reef are noncolliding and nonqueryable. Check two old side bluffs are locally hidden. Four new cherry meshes and two offshore karst meshes appeared. Preview offsets 0, 2880, 3600 and 4320 had the expected clock hours and retained both meshes.
- In a disposable copy only, replace the result of the Headland and Reef build calls with false and a diagnostic string. Both warnings appeared, the old bluffs were visible and the trail and stairs remained. All three X 104.5 walks passed again. Restore the source, stop Play and clear RunSmoke.
- A syntax error initially left the prior 24-model validation passing. The new wrapper stops before packing stale geometry. Verified by simulating Blender failure and then running a successful 26-model rebuild.

# Studio checks for v0.5.3-dev

2026-12-15 · EastCapeQA with temporary profiles and phone simulation. Studio MCP ran in the existing QA place. The Assistant plugin version warning persisted. No foreground activation or input automation was requested. The QA window was not minimized at the end of Play. It was minimized without activation and verified afterward.

1. Enable RunSmoke before Play. Verify both specs and the smoke pass. The trail test samples nine points along each of seven segments at three lateral offsets. Each of the 189 rays must find support within 0.16 studs of Y 1.
2. On the client, disable auto-jump, start at (23, 4, 24), follow Shared.CapeTrail in order with Humanoid.MoveTo and continue to (104, −5, 0). Reverse the route to (23, 1, 24). Repeat with offsets −1.6 and +1.6 along the local perpendicular at each point, using the same Z offset at the beach. Track MoveToFinished and Jumping. All three final round trips succeeded without a jump.
3. In a disposable copy, replace the CapeTrail build result in VillageArt with false and a diagnostic string. Expect Native trail retained, no client CapeTrail mesh and visible TrailPaving. The fallback centre round trip passed. Restore the source and verify the normal mesh returns with the paving hidden. Stop Play and clear RunSmoke.
4. Review the [Blender preview](screens/CapeTrail.png) and [development log](../DEVELOPMENT_LOG.md). Studio visuals, night lighting and mobile frame rates remain unverified for this pass.

# Studio checks for v0.5.2-dev

EastCapeQA was launched with a hidden-window request. The Roblox updater relaunched Studio. The QA window was minimized without activation and tests ran through MCP. The Assistant plugin reported a version change and recommended restarting Studio. Commands still completed. No foreground activation or mouse and keyboard simulation was used. The minimized phone simulator showed HUD over a blank world. Do not use this run as visual or performance evidence.

- With RunSmoke enabled and temporary profiles, both specs, safe spawn, shops, bridges, shoreline and 45 new east cape samples passed. Sample Z −3, 0 and 3 from the top landing to the sand and check each height difference is below 0.51. All thirteen step centres on each lane must hit the expected CapeStep surface.
- Initially the stairs began at X 89. Shifted the route six studs inland to widen the lower landing. In Play, set Humanoid.AutoJumpEnabled to false and position the character at (79, 4, Z). Use Humanoid.MoveTo to (104, −4.95, Z) and back to (79, 1, Z). All six MoveToFinished events returned true on the revised layout at Z −2.4, 0 and 2.4. The client mesh was noncolliding and nonqueryable.
- In the disposable QA copy only, replace the TideSteps build result with false and a diagnostic string. Native steps stayed visible, Riverbank loaded and both centre walks passed. Restored source, stopped Play and cleared the smoke attribute.
- [Isolated Blender render](screens/TideSteps.png) revealed repeating strokes and open joints in the first version. Reworked slab UVs, recessed the core, adjusted framing and rerendered. Check in-place appearance across seasons in a future visible session.

# Studio checks for v0.5.1-dev

2026-12-15, local BankQA and CrossingBanks builds with temporary profiles and iPhone 6 Plus simulation. Use RunSmoke on the StudioSmoke script before Play. Verify both specs and the smoke pass in Output. The validator checks the complete span of every riverbank triangle against all three crossing corridors.

- First inspection showed bamboo in the water and gaps in stepped handrails. Moved plants uphill and replaced the stepped rails with joined sloping faces. Retested [spring](screens/CanalSpring.jpg), [autumn](screens/CanalAutumn.jpg) and [night](screens/CanalNight.jpg) using staged cameras with combat hidden. A focused 60-frame nighttime sample measured 55.5 FPS, 39,037 triangles and 35 draws. This short desktop sample cannot establish phone performance.
- In a disposable copy only, insert an error at the start of the riverReady protected call in VillageArt. The expected warning was Native banks retained. The native Bank had LocalTransparencyModifier 0, no Riverbank or lilies appeared, and Citrus and Bridge remained. Restore the original source before the normal run. The native Bank modifier returned to 1 with a Riverbank and nine WaterLily meshes.
- The initial fallback run failed the spawn assertion. Moving the sample earlier exposed a zero position before placement on both paths. Wait for PostSimulation and Workspace membership with a five-second timeout. Keep the original radius of 12 studs. Two normal runs and one injected-failure run then passed. The injected error was removed and RunSmoke cleared.

# Studio checks for v0.5.0-dev

Local PaletteQA with temporary profiles and iPhone 6 Plus simulation. Both server specs, shop and bridge checks, and shoreline smoke passed. Use the client command bar during Play to set Lighting's PreviewCoastSeconds attribute. Clear it with nil to resume the live clock. The preview is Studio-only.

| Seconds | Capture |
|---|---|
| 0 | [Sakura Coast](screens/SakuraCoast.jpg) and [spring bridge](screens/SpringBridge.jpg) |
| 720 | [Ember Isle](screens/EmberBridge.jpg) and [combat gate](screens/NightGate.jpg) |
| 1440 | [Summer](screens/SummerCoast.jpg) |
| 2880 | [Moonlit Tide autumn](screens/AutumnBridge.jpg) |
| 3600 | [Autumn at night](screens/AutumnNight.jpg) |
| 4320 | [Winter](screens/FrostCoast.jpg) |

Staged scenery views hide combat controls. The gate view shows the HUD. Mesh tint alone initially left pink crowns in summer and winter. Retested with direct UV region updates and softened lanterns. The first wisteria export exceeded the triangle budget. Simplified petals passed with the same cap. Studio restored the scripted camera after inspection.

A 60-frame sample during simulated autumn dawn at the gate measured 60 FPS while focused. A background nighttime sample measured 15 FPS. Both reported 50 draws and 49,018 triangles. These short desktop measurements do not establish device performance. Used time overrides to cover the full cycle, with automatic progression checked around dawn. Physical hardware, multiplayer and a continuous 96-minute session remain untested.

# Studio checks for v0.4.13-dev

Local disposable QA builds with temporary profiles and iPhone 6 Plus simulation. Enable RunSmoke before Play. InventorySpec, ProfileValidatorSpec, shoreline, doorway and all three bridge checks passed. The first crossings intersected decorative boulders. Moved those clusters and added clearance assertions. The initial ray test also mistook the center shrine step at Z 54 for missing bridge support. It now checks that exact landing.

- Spawn, select Power and tap Reinforcement. The highlight was visible. Walk through both shop approaches at X ±23. Humanoid MoveTo reached Z 32 with movement controls temporarily disabled to isolate input. The first-person outline initially covered the counter. After correction the aura hid locally while Reinforced stayed true. Exit restores the effect outside the first-person zone.
- Place the local character four studs in front of each stationary villager, trigger E and inspect the five-second caption. Earlier speech bubbles overlapped the HUD. Both captions fit after moving them below combat controls. Rechecked transitions from the shop to the street and plaza. Combat returned in the lane and Classic camera returned at spawn.
- With ReducedEffects set on the local test player, sampled bamboo and Yuzu were still and blossoms hidden. Both moved again when cleared. Wind and water sources loaded. Mix quality unverified.
- Focused Studio samples over 60 rendered frames measured about 60 FPS. Spawn reported 73,479 triangles and 55 draws, the staged shrine view 36,629 and 32. A background sample measured 15 FPS. These are desktop simulator observations. Physical mobile frame time, multiplayer, remote loading, portrait layout and long sessions remain open.
- [Touch controls](screens/controls13.jpg) · [Yuzu](screens/YuzuCaption.jpg) · [Bridge](screens/BridgeWalk.jpg) · [Skiffs](screens/FishingFleet.jpg). Scenery captures used staged cameras with combat hidden.

# Studio checks for v0.4.12-dev

Local AscensionQA with temporary profiles and iPhone 6 Plus simulation. For reproduction enable RunSmoke and append five calls to Progress.kill(player) to StudioSmoke in a disposable copy. Remove after testing. No live combat or saved data in this fixture.

- Walk to Koharu, tap Talk then Claim reward. Gold rose from 50 to 100. A second ClaimQuest remote left it at 100. View powers opened Powers. Walking out restored Classic and combat and hid Talk.
- Talk to Ren then View equipment. Balance stayed at 100. Roll cloak then ring. Each cost 50. A third press at zero left gear unchanged.
- First pass hid the second result below the fold. Retested with newest gear above the buttons. The visible ring matched replicated GearList and both odds lines fit.
- Both Studio specs and smoke passed. Physics sampled at 60 Hz. No physical phone, desktop cursor, capacity boundary or multiplayer verification this pass.

[Reward](screens/reward.jpg) · [Roll result](screens/newest.jpg)

# Studio checks for v0.4.11-dev

2026-12-15, VillageLifeQA local place. Both server specs, shoreline, doorway, shop prompt and floor assertions passed. Blender and Tidework loaded with 179 MeshParts. Rojo initially rejected two non-UTF-8 scripts. Corrected both before testing.

At X = -23 and +23, start at Z = 23. Walk toward Z = 33. Tested with Humanoid MoveTo on both approaches. The initial camera remained outdoors and the default prompt was missing from the simulated phone capture. With the new indoor view, the talk button and E both produced local replies. Walking back out restored Classic, 12.5 studs of zoom and combat controls. Desktop entry to Ren's workshop also passed. NPCs provide information only. Alternate quest and inventory dialogue branches, gamepad, physical touch, respawn indoors and multiplayer remain unverified.

One sampled canopy moved 0.042 studs in 0.5 seconds and stayed still with ReducedEffects set. Background Studio averaged 15 FPS with and without effects in short simulator samples. Desktop Studio also measured 15 FPS in the background, then 60 FPS over 60 focused frames. No physical phone performance claim.

[Tea room, staged camera](screens/Interior.jpg) · [Koharu](screens/KoharuLater.jpg) · [Ren](screens/Dyer.jpg)

## Earlier v0.4.10 checks

In a separate TideworkQA local place, iPhone 6 Plus simulation initially exhausted editable mesh memory and fell back to the old scenery. Deduplicating coordinates and creating fixed-size copies resolved the observed failure. Check Output for both Blender meshes ready and Tidework ready. StudioSmoke alone validates server checks only.

Rebuilt disconnected beach sections as a continuous ring after aerial review. The opt-in server smoke now casts 4,224 rays across the shelf and checks collidable support. Both server specs and smoke passed. Client inspection counted 179 non-colliding, non-queryable decorative MeshParts and measured sea movement. Positioning the character near the golems and tapping Power, X and V earned six mastery. Desktop and physical-device performance remain unverified.

Staged phone simulator captures with the HUD hidden show the [shore](screens/Corner.jpg), [tea house](screens/Tea.jpg), [dyer](screens/Shop.jpg) and [village](screens/Village10.jpg).

## Studio checks for v0.4.9-dev

Using VerdantTest.rbxlx with temporary profiles, both specs and StudioSmoke passed. The first mesh pass double-counted mesh center offsets, leaving roots floating. Centering vertices explicitly fixed this in subsequent Studio views. Client inspection counted ten Pine, four Cherry and six Tile MeshParts, all noncolliding and nonqueryable. With VillageArt disabled, 140 native crown parts stayed visible. The disabled-loader test does not simulate memory exhaustion.

Phone simulation showed the new gate, village and shrine. Fixed upper beam clipping and overly dark grass after review. Using the phone buttons for Power, X and V near the training line earned six mastery. Desktop review covered trees and house roofs before final heraldry. Staged views with the HUD hidden appear below.

[Village](screens/MonVillage.jpg) · [Gate](screens/MonGate.jpg) · [Shrine](screens/MonShrine.jpg)

## Earlier v0.4.8 checks

## Mobile rendering and environment

On Windows open the local AscensionQA.rbxlx and run `./tools/Restore-StudioQA.ps1` before MCP captures. The minimized QA window reproduced the black world with visible HUD. Restoring it brought the scene back without restarting Play. This is a Studio capture workaround. No client graphics override is needed.

iPhone 6 Plus simulation passed both server specs and StudioSmoke. X and V from the Power controls near golems produced six mastery. A village-only ray from (0,4,25) to (0,4,54) was clear. After minor trim and path adjustments, repeated smoke and visual inspection. Village direct children increased from 645 to 1187 after trimming the first detail pass of 1352. Real device frame time, graphics tiers, portrait and multiplayer still need testing.

[Phone HUD](screens/Phone.jpg) · [Village, HUD hidden and camera staged](screens/VillageArt.jpg)

## Earlier v0.4.7 checks

## Mobile and island iteration

In iPhone 6 Plus simulation, activate Sword, Hit, Power, Reinf., X, V and Dash outside the safe zone facing golems. Check server mastery, reinforcement and dash acceptance. In the first combat pass, simulated buttons yielded six mastery, reinforcement true and an accepted dash. Final retest confirmed the Power selector, reinforcement tint and dash cooldown. QA captures returned a black 3D layer behind the HUD. A fresh desktop Studio instance rendered the coast. Physical multitouch, portrait, camera usability, performance and full visual review remain open. No dedicated new Figma mobile frame was used.

The smoke script now checks the safe spawn, sea, path and shrine. Run without moving until PASS. An initial off-center observation was inconclusive because the character was moving. The isolated retest spawned at (0, 3.97, 25) and passed both server specs and smoke with the island enabled. Water is decorative and falling off the island still leads to respawn.

## Local workflow

Run from the root with Rojo 7.5.1 and the Luau CLI on PATH in PowerShell.

```powershell
luau-compile --null (Get-ChildItem src,tests -Recurse -Filter *.luau).FullName
luau tests/power_rules.luau tests/equipment_rules.luau
rojo build default.project.json -o Ascension.rbxlx
```

Open the freshly built local file. Verify the client and server version in Output after Play. An existing Studio tab may still contain an older build.

1. In Edit mode, leave EnableDevelopmentPersistence absent or false on SessionService. Set a boolean attribute RunSmoke to true on ServerScriptService.AscensionServer.tests.StudioSmoke. Use a disposable solo test place.
2. Start Play. Expect InventorySpec passed, ProfileValidatorSpec passed and [Smoke] PASS. This checks remotes, starter ownership and five spawn-facing golems. It runs in the server process because requiring SessionService separately through MCP returned an isolated cache with no profile.
3. Move outside the safe zone. Select 3 and use Z/X/C/V facing the golems. Verify per-kill changes of 10 Gold, 20 XP before level-up and three ore. Verify respawn after ten seconds. Press B and compare the ore quantity with the HUD.
4. Stop Play. For UI fixtures only, also set SeedArchive to true on StudioSmoke. Restart. Expect eight cards, 1,250 Gold, four Materials, one Iron Ore result for "ore" and zero for "zzz". Clear search, cycle pages, reopen quickly and check Output. Roll a cloak in Equipment and expect 1,200 Gold. Check small and large screens.
5. Stop and remove both attributes. Never commit enabled fixtures. The script exits outside Studio and rejects development persistence. No grant remote exists.

## 2026-12-14 evidence

GitHub baseline 0ed6f04 and the new sources ran in a separate local Studio place through MCP. Rojo build, Luau 0.750 compilation, power and equipment CLI suites, both server specs and seeded/unseeded smoke passed. The first attempt to seed via command bar failed on a nil profile. The in-process fixture resolved it.

Desktop screenshots revealed missing glyphs. Native marks rendered on retest. B, rapid reopen, all five pages, Materials (4), text input "ore" (1), and cloak roll (1,250 to 1,200) worked. In a separate unseeded run the test positioned the character near golems on the server and used keyboard power attacks. Three kills yielded 30 Gold, 60 XP, 9 ore, 13 mastery and five healthy golems after respawn.

iPhone 6 Plus landscape simulation exposed clipped quantities and crowded HUDs. Retest showed the compact row and collapsed controls. Requesting portrait still produced landscape. Resizing the open Archive to 736×355, 390×720 and 1440×900 produced 3, 2 and 4 columns with eight cards throughout. This checks layout only. Physical touch, portrait device, controller, multiplayer, persistence, full progression and performance budgets remain unverified. CI does not run Studio.

Follow-up in seeded Play verified the no-match message, a ring roll, equip, lock, unequip, rejection of locked salvage, unlock and confirmed salvage (+5 Gold for Common). Buying Lightning deducted 100 Gold. Equipping it exposed the Flame-only progression readout. After the fix, X near three golems showed Lightning with mastery 3. The inventory also displayed the permanent unlock and remaining seeded Lightning stack together.

## Fresh-profile vertical slice at 654dcb2

Both smoke attributes were cleared. With the character positioned near the golems by the Studio server, keyboard Flame casts earned five kills, level 2, 0/200 XP, 50 Gold, three stat points and 30 mastery. The HUD claim button raised Gold to 100 and gave one Solar Crystal. Evolving through the HUD consumed it and showed Flame II at 30 mastery in Inventory. Collection retained the crystal and starter Flame discovery. The Stats page spent one point on Vitality, leaving two and raising max health to 105. Repeating ClaimQuest and EvolveFlame through ProgressionAction left Gold at 100, crystals at zero and Flame at stage two. This covers the first quest and evolution in solo Play. It does not cover traversal, later stages or a reconnect.
