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
