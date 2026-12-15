# Project Ascension development log

Record decisions, evidence, failed attempts and remaining checks here during each pass. Keep the [changelog](../CHANGELOG.md) for version summaries and [Studio checks](testing/TESTING.md) for repeatable test procedures.

## 2026-12-15 · v0.5.3-dev · East Cape trail

### Initial inspection

Started from clean main at 6adb953. Studio MCP found the existing EastCapeQA place in Edit. Keep it minimized and avoid keyboard and pointer automation. The east lane ends at X 26, Z 24. The stair head is at X 83, Z 0. Existing bamboo, a cherry tree and rocks near the lane constrain the route.

Acceptance checks include a connected path to the top landing, room for an avatar in both directions, a visible fallback if the mesh cannot load, and a continuous walk to the beach and back without jumping. Inspect the exported art in Blender. Report any rendering limits separately from traversal results.

### Blender pass

Added eight shared route points from (26, 24) to (83, 0). The Blender tool reads CapeTrail.luau and lays staggered paving with bevels, mossy edge stones and flower clusters. Repacked the existing atlases and geometry. The first export passed the 24-model validation and 192 shoreline sections. In-game placement and traversal are still pending.

### Runtime integration

Added seven native paving segments, five lanterns and twelve sedge clumps. Moved the east cherry, bamboo, hedge placement and rock bed away from the lane. The decorative trail and the stairs have independent fallback checks. Added 189 floor samples to the Studio suite. Luau compilation passed. The trail mesh contains 2,386 triangles.

### First background playtest

The EastCapeQA smoke suite and both server specs passed. Humanoid.MoveTo completed the centreline round trip from the market to the sand and back without a jump event. Checked scenery positions separately because non-colliding art can still cross the path. The closest new sedge centre was 2.83 studs away, close enough for blades to cover paving. Move that planting back. Studio repeated its Assistant plugin version warning. No foreground activation was needed.

### Art review and correction

Both offset walks at ±1.6 studs passed with auto-jump disabled. The first Blender camera was inside the cherry canopy and returned a black image. Reframed the view and found flat paving and overly regular rows of stones. Added a sandstone patch in Tidework.svg, restricted the slate UV region to keep the new swatch off other rocks, varied the verge gaps, and moved the sedge from (64, 4) to (63, 2). Rerendered the stairs as a regression check. The revised trail uses 2,140 triangles.

### Fallback check

Injected a trail-only failure into the disposable Studio client. The expected warning appeared, native paving had a local transparency modifier of zero and the centre walk reached both endpoints without jumping. The updated sedge placement moved the nearest observed centre to 3.47 studs. Restored VillageArt from disk before the normal retest.

### Final local checks

All three revised round trips reached the sand near X 103 and returned to the market near X 24 without jumping. The mesh loaded and native paving was hidden locally. Both specs and the smoke suite passed. Both Rojo builds, Luau compilation, equipment, powers, clock and 24-model validation passed. Stopped Play and cleared the test settings. Windows reported that Studio was not minimized at the end of Play. Used a non-activating minimize request and confirmed EastCapeQA remained open and minimized. No mouse or keyboard control was used. In-game rendering and physical mobile performance remain open.

## 2026-12-15 · v0.5.4-dev · Sakura Coast beach and cliffs

### Inspection and targets

Started from clean main at e006ce2. Reused the minimized EastCapeQA Studio session and verified the window state. The original sand used the shop paper swatch, and the same round bluff repeated against rectangular cliffs. Prioritize a pale, layered headland on each side of the stairs, blossoming trees above the beach and a clearer wet-sand to turquoise-water transition around the island. Preserve the stair corridor and walking space along the east beach. Test native fallback separately. Use headless Blender for visual review while Studio stays in the background.

## 2026-12-15 · v0.5.4-dev · First art pass

Added chalk, sand and wet tideline swatches and shaped an irregular turquoise fringe. Built a two-sided headland around the existing East Cape stair opening. The first Blender export stopped on an extra parenthesis in the shoreline UV call. The old 24-model validation still passed because the shell continued with stale geometry. Reject that result and gate packing on a successful export.

### Corrected export and visual review

Corrected the syntax error and made the validator require the new model, limit its triangle count and protect the stair and sand corridors. Fresh export passed at 25 models. The first Blender view exposed uniform shelf edges, an empty tide line and wave strips riding too high over the water. Refine the geometry and ground contact before Studio testing.

### Second Blender review

Staggered the chalk shelves and added seven reef rocks with foam collars, five small sea stars and pebble clusters. The revised 26-model export passed. The headless image now shows the two ledges and tide line. It uses simplified support blocks, and the missing central landing in the preview needs a support proxy. Studio geometry and traversal checks are still pending.

### Background Studio, first integration

The new mesh pair loaded with collision and queries disabled. Both old side bluffs were covered and four cherry trees and two offshore spires were present. The new 111-ray beach test failed at X 104.5, Z −18. A follow-up scan found missing support at Z −18 and −17 on that line. The sand also starts sloping inland there. Widen the east beach with the same tapered profile in Blender and on the server. Keep the failed test coordinates.

### Shelf correction and Studio interruption

Extended the coast by up to 3.8 studs, tapering to zero away from the cape, and moved the reef seaward. Rebuilt the 26 meshes and updated the preview with the central support. During QA sync the original Studio process logged DXGI_ERROR_DEVICE_HUNG and stopped answering edit commands. The cause is unknown. Use a new local QA build with no changes to system graphics settings.

### Recovery and first retest

Built HeadlandQA from disk and verified the new Studio instance was minimized. Both server specs and the smoke suite passed, including all 111 east lane rays. Humanoid.MoveTo crossed the previously failing X 104.5 lane from the stairs to Z −18, across to +18 and back to centre with auto-jump off. The headland, reef, trail and stair meshes all loaded without collision or query participation.

### Full traversal and fallback

All nine beach segments at X 102.5, 103.5 and 104.5 and the market-to-beach return walk passed. The added independent Blender dry-edge check passed at every integer Z from −18 to 18. Spring, autumn, autumn night and winter overrides advanced to the expected hours with both meshes present. These were state checks only. Forced failure of both new meshes in the disposable QA client kept the old cliff faces visible, preserved the route and passed all three X 104.5 walks. Restored source, stopped Play and verified the new QA window was minimized. The failed original instance was left untouched.

### Build and documentation

Added tools/art/rebuild_village.py to stop the pipeline when Blender or validation fails. A simulated Blender error stopped the sequence before packing. The real wrapper regenerated and validated 26 meshes and 192 closed shoreline sections. Rojo built Ascension and AscensionQA. Luau compilation, power, equipment and seasonal checks passed. Updated the island guide, art workflow, test notes, roadmap, known issues and changelog.
