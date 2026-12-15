# Project Ascension art pipeline

## East Cape beach and cliffs, v0.5.4-dev

Use Python with Pillow, zstandard and resvg-py. Preserve any manual Blender edits separately before regeneration. From the repository root, rebuild the atlas, Blender source and GLB, validate the geometry, then pack the client chunks using one command.

```powershell
python tools/art/rebuild_village.py --blender D:\Blender\blender.exe
```

The wrapper stops on export or validation failure. Render the optional composition study separately.

```powershell
& D:\Blender\blender.exe -b "$PWD/art/village/Verdant.blend" -t 3 --python-exit-code 1 -P "$PWD/tools/art/preview_headland.py"
```

The chalk patch occupies X 0–100, Y 256–300 in Tidework.svg. Sand and wet sand occupy X 0–100, Y 372–448. Both are original vector artwork. The 1,300-triangle Headland replaces two visible Bluff copies while retaining the underlying server geometry. The 617-triangle Reef includes foam collars, stones and sea stars. Both models use island coordinates and a shared atlas. Keep the 3.8-stud east shelf taper aligned between coast.py, StarterEnvironment and StudioSmoke. The validator independently checks the exported sand edge, stair opening and 192 shoreline seams.

The Blender composition uses simplified supports and static vegetation. Studio adds lights, surrounding terrain, character movement and seasonal shading. Use [the test procedure](../testing/TESTING.md) to verify changes.

## Verdant Village v0.4.11
The TeaHouse and Weaver Blender objects now include interior screens, floor mats, shelving and work areas in facade-local coordinates. Keep the four-stud entry open and run StudioSmoke after changing jambs or floor height. The server supplies walls, functional surfaces, lanterns and stylized shopkeepers. Additional furnishings depend on client mesh support. Dialogue uses Figma primary button 1:84 with the existing Archive components. Nearby Blender trees sway around their root at up to 30 updates per second. Reduced effects pauses the sway, blinks and bows.


## Verdant Village v0.4.10

Tidework.svg is original vector artwork authored as paths for broken sea reflections, grass, slate, cedar, mulberry paper and dyed curtains. It approximates painted strokes. It was not painted by hand with a stylus. The earlier tree and roof atlas remains separate. Blender now packs both atlases and ten UV meshes. The large ocean and meadow are positioned separately from the other assets in the source file. Studio uses each mesh's local origin.

Use the current rebuild command above.
Keep the coast profile in tools/art/coast.py aligned with StarterEnvironment and StudioSmoke. The sea translates gently on the client. The server supports the dry sand. Water remains decorative. The two shops are exterior models without interiors or NPCs. Release testing still needs hardware memory and frame-time measurements. Run the new build in a fresh place, since rebuilding the disk file does not update an open Studio session.


## Verdant Village v0.4.9
Dawnleaf is an original Japanese-inspired village emblem drawn in SVG. Two climbing leaf sprays frame a rising sun and the open ring echoes the shrine halo. Use the indigo cloth at entrances and vermilion for the shrine. Keep the gold crest legible at phone scale.

The foliage, blossom, bark and ceramic swatches in art/village/Atlas.png are AI-generated painted-style artwork, not human brush paintings. The Blender geometry and UVs are scripted originals. Verdant.blend embeds the source bitmap. Verdant.glb shows three separated assets for inspection. Each tree uses 2,264 triangles, each roof patch 864. The local client uses scaled copies of three shared meshes, one 512px atlas and a 256px crest. No Roblox asset uploads. Existing material manifests describe a separate draft pipeline.

Rebuild from the repo root with Blender 5.3.1 and Python 3.12 with Pillow 13.0.0, zstandard 0.26.0 and resvg-py 0.5.0. The Blender script regenerates the source scene, GLB and geometry.json. Preserve manual edits separately before regeneration.
```powershell
python tools/art/rebuild_village.py --blender D:\Blender\blender.exe
rojo build -o Ascension.rbxlx
```
The packer validates triangle references and emits compressed data under src/client/VillageData. The client centers the vertices before placing each mesh at its Blender origin. Keep collision and targeting on server geometry. Editable asset availability, memory and load cost must be tested in a separate published test experience and on physical phones before production use.


## Verdant Village v0.4.8
Use the timber gate, brass diamonds, muted teal ceramic roofs and ivory walls as the local visual vocabulary. Native Sand gives muted ground relief, Sandstone breaks up path slabs, and Limestone replaces heavy slate grain. Shutters, joints, gable boards, glowing lantern frames and stone inlay use geometry. Pine crowns use scaled sphere meshes and two color layers. The manifest still contains drafts. No external texture IDs or Blender meshes were added. Review the [Studio capture](../testing/screens/VillageArt.jpg) before further detail work.
## Direction
Stylized anime fantasy, warm timber and ivory plaster, muted teal roofs, moss greens, slate stone and restrained brass. Reserve high saturation and emission for magic and combat. No photorealistic asset mixing. Original assets only.
## Production stages
1. Concept sheet and palette approval.
2. Model in Blender with clean silhouettes, UVs and consistent stud scale.
3. Paint tileable albedo; author normal and roughness maps where useful. Avoid baked directional lighting.
4. Export mesh and PNG maps; use 512px for shared materials, 1024px for hero assets subject to device profiling.
5. Upload through Roblox Studio Asset Manager under the experience owner; record approved asset IDs, source, license and version in manifest.
6. Apply MaterialVariant for tiled surfaces or SurfaceAppearance for UV meshes. Do not invent asset IDs.
7. Review daylight, night, combat readability, mobile performance and screenshots before acceptance.
## Current implementation
ArtDirection.luau centralizes material colors and built-in Roblox materials. Starter village geometry has timber framing, roof slopes, window frames, layered foliage and shrine details. tools/art/build_textures.py generates deterministic original 512px albedo drafts into art/generated. These are procedural drafts, not hand-painted final textures, and are not yet uploaded or applied in Roblox. Custom meshes, normal/roughness maps, full asset registry and visual review remain pending.
Run python tools/art/build_textures.py from repository root. Generated maps are reproducible; review them before upload.

## v0.4.3-dev
Eight draft materials with albedo, normal, roughness and metalness maps (32 PNGs). Normal maps derive from luminance and are provisional. CI validates dimensions, registry status and hashes, publishes generated maps as workflow artifacts. After owner uploads approved maps, fill assetIds and set status approved in manifest, run build_registry.py and commit. ArtDirection applies MaterialVariant only for registered materials; fallback otherwise. v0.4.2 CI passed run 49304744349. New build and visual QA pending.

## v0.4.4-dev
Detailed procedural sword with tapered point, fuller, grip bands and pommel; steel material draft added. Shared dark fantasy UI theme applied to equipment panel with rarity colors. v0.4.3 CI passed run 49306099440. Custom mesh uploads and visual review pending.

## v0.4.5-dev
Shared UI theme applied to combat, inventory, progression and build menus. Combat layout ordered and cooldowns visually dimmed. Eight original vector icon drafts exported to transparent PNG through CairoSVG in CI. Icon uploads and in-game image integration pending. v0.4.4 CI passed run 49313351585. Latest runtime unverified.

## Living Village, v0.4.13-dev

Edit the vector brush shapes in art/village/Tidework.svg. These are authored vector fills and curves. The atlas shares the wave-and-sun motif across indigo and vermilion textiles. The lower slate area reserves separate patches for glazed ridge tiles, cedar, citrus and peach. Keep UV margins when adjusting regions in tools/art/coast.py.

From the repository root with Pillow, zstandard and resvg-py available, regenerate the atlas and Blender exports, then repack for Studio.

```powershell
python tools/art/rebuild_village.py --blender D:\Blender\blender.exe

```

Blender 5.3.1 exported the street kit in tools/art/street.py. The project-local Python modules were needed on the development machine after the default interpreter failed to import resvg_py and zstandard. Blender warns that material.use_nodes is deprecated for 6.0. Check the packed GLB images after upgrades. No asset uploads required for local QA.

## Sakura Coast seasons
The server stamps CoastEpoch when the world opens. Clients derive their phase from that stamp and synchronized server time. New servers begin at 10 AM in spring. One real minute advances the clock an hour. Each dawn starts the next season with a two-minute blend. This is a per-server art cycle, independent of progression and calendar dates. Adjust timing in CoastCycle and its CLI tests together.

SeasonPaint reads the four 256-square regions once, preserving trunk and architecture UVs. It rebuilds changed palettes in strips from immutable luminance, so successive seasons cannot accumulate colour drift. Keep the two foliage quadrants and tile quadrant of Atlas and the upper right Meadow quadrant of Tidework aligned with those regions. The purple flower swatch lies within the slate region, like the existing cedar and ceramic patches. Wisteria hangs from the eaves only in autumn. Winter is a frost palette without physical snow.

## Shrine channel, v0.5.1-dev
Run the Living Village build commands above. tools/art/coast.py imports tools/art/riverbank.py during the Blender build. The Riverbank origin is (0, 1, 48) in Studio. Its 4,129 triangles cover both sides of the canal. Each of the nine WaterLily instances shares one 72-triangle mesh. Both sample Tidework. The seasonal grass region colours the moss and lily pads.

Keep bank geometry at least 4.39 studs from the crossing centrelines at X −22, 0 and 22. The validator checks triangle spans, height, depth and mesh budgets. Check art at rail height and from the path. Review the [fallback test](../testing/TESTING.md) after changing the load order.

## East Cape, v0.5.2-dev
Use the existing village export and packing commands. The cape module builds TideSteps with 2,084 triangles, sharing the Tidework atlas. Its local origin maps to (83, 1, 0). Each tread advances 1.2 studs east and drops 0.45 studs. The bevel crown sits 0.025 studs above server support. Keep the two staggered slab centres aligned with each step. Validation checks both sides and the triangle cap. The mesh loads after the market and riverbank.

Render the isolated mesh without opening a Blender window. This writes docs/testing/screens/TideSteps.png and leaves Verdant.blend unchanged.

```powershell
& D:\Blender\blender.exe -b "$PWD/art/village/Verdant.blend" -t 3 --python-exit-code 1 -P "$PWD/tools/art/preview_cape.py"
```

## Market to East Cape, v0.5.3-dev

Edit the eight Vector3 coordinates in src/shared/CapeTrail.luau. Keep integer X and Z and a Y value of 1. The Blender route reader and native paving share those coordinates. Run the existing village export and packing commands after route edits. The sandstone swatch occupies (0, 300) to (100, 372) in the 512-unit Tidework SVG. The slate UVs exclude that swatch. Check both the stair preview and the trail when adjusting it.

The trail uses a single 2,140-triangle mesh. The validator checks the mesh budget, waypoint proximity and clearance of tall verge vertices. Preview the paving and selected vegetation in a headless Blender process.

```powershell
& D:\Blender\blender.exe -b "$PWD/art/village/Verdant.blend" -t 3 --python-exit-code 1 -P "$PWD/tools/art/preview_trail.py"
```

This saves docs/testing/screens/CapeTrail.png. The preview places selected plants manually and excludes the native lights. A rendered Studio inspection remains necessary.
