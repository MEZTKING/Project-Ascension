# Changelog
## v0.5.4-dev — Sakura Coast beach
- Added pale terraced cliffs, blossoming headlands, two offshore stacks, a reef and a wider East Cape landing. Updated dry sand, wet sand and turquoise shallows around the island.
- Fixed unsupported beach positions and added 111 Studio lane checks. Added a rebuild command that stops when export or validation fails.
## v0.5.3-dev — Lantern trail
- Connected the east market lane to the beach stairs with sandstone paving, mossy rocks, flowers, sedges and five lanterns.
- Added a shared centreline, native path fallback, asset clearance checks and Studio floor tests. Started a [development log](docs/DEVELOPMENT_LOG.md).
## v0.5.2-dev — East Cape
- Cut a walkable descent through the east cliff with thirteen slate steps, rope rails and four amber beacons. Retained native support if the decorative mesh cannot load.
- Added mesh validation, server surface checks and a headless Blender preview. See [Studio results](docs/testing/TESTING.md).
## v0.5.1-dev — Shrine channel
- Sculpted the riverbanks, added nine lily patches, joined handrail sections and moved bamboo away from the water.
- Isolated the optional river mesh allocation from the market and kept native banks on failure.
- Fixed premature spawn sampling in Studio smoke tests. Added triangle clearance checks and a [Sakura Coast guide](docs/design/SAKURA_COAST.md).
## v0.5.0-dev — Sakura Coast
- Added a shared per-server clock, four seasonal palettes and independent Ember Isle nights. Autumn blends Moonlit Tide foliage and wisteria with warm lanterns.
- Added two flowering trees, a Blender wisteria mesh, atlas tone mapping, automated clock checks and Studio previews.
## v0.4.13-dev — Living Village
- Added three canal crossings, two market stalls, roof ornaments, sliding screens, citrus, ceramics, bamboo, sedge, fishing skiffs and breaking foam to Verdant.
- Yuzu and Sora walk the market and offer contextual advice. Local captions share the Archive styling. First-person views keep the narrow lanes and shops visible.
- Added moving blossoms, water highlights, warmer afternoon light, ambient wind and water layers. Reduced Effects holds new scenery still and doors open.
- Added bridge clearance and support tests. Fixed rock intersections and first-person aura occlusion.
## v0.4.12-dev
- Koharu offers training reward collection and a Powers shortcut. Ren opens Equipment without charging Gold.
- Equipment shows the balance, newest gear and roll shortfall. Full bags and insufficient funds disable rolls. Opening the archive releases the first-person cursor.
## v0.4.11-dev
- Opened both shop entrances and furnished the tea room and dye workshop in Blender. Added Koharu and Ren with proximity conversations, greetings, blinking and progress-aware guidance.
- Added first-person shop visits, camera and combat HUD restoration on exit, a touch dialogue button and nearby wind sway that follows Reduced effects.
- Studio smoke checks now cover shop floors, doorway clearance and prompts.

## v0.4.10-dev
- Built a continuous sand and foam shoreline, animated sea, meadow, layered coastal rocks, tea house and dyer's storefront in Blender. Added editable Tidework vector brush artwork.
- Reduced editable mesh memory pressure by sharing coordinates and freezing topology. Mobile simulation passed after the initial memory failure.
- Added Blender export and coastline seam checks to GitHub validation and walkable sand checks to StudioSmoke.

## v0.4.9-dev
- Added Blender source, GLB and a painted-style atlas for two branching trees and curved roof courses. A local client loader retains native fallback scenery.
- Introduced the original Dawnleaf crest on indigo and vermilion banners, shrine seal and gate plaque. Refined the shrine with bells, votives, petals and a brass halo.
- See docs/art/ART_PIPELINE.md for provenance, build steps and release limitations.

## v0.4.8-dev
- Replaced the neon spawn disc with an inlaid courtyard and route through a timber gate. Added galleries, shutters, awnings, lantern frames, shrine eaves, windswept pines and planted rock formations.
- Reworked surface scale and shading using native materials and modeled detail. Custom texture uploads and final environment review remain open.
- Added a Windows QA window restore tool and verified mobile rendering with the same game session before and after restoring Studio.

## v0.4.7-dev
- Added layered shoreline, sea stacks, tiled routes, lanterns and foliage. Recessed the spawn pad and limited sign visibility. Extended Studio smoke checks for safe spawn and landmarks.
- Direct compact combat controls for loadouts, attacks, cooldowns, reinforcement, form and dash. Studio phone simulation confirmed power mastery, reinforcement and dash. Locked form activation, physical touch and portrait remain unverified.

## v0.4.6-dev
- Reconstructed the inventory from Figma with a shared native Archive, live Gold, searchable stacks, power mastery, discovery history and category filters. Moved equipment, power and stat actions into separate pages.
- Fixed the progression HUD to show the equipped power and mastery after switching.
- Added compact cards, collapsible phone HUDs, input guards and bounded snapshot retries. Turned golems toward spawn.
- Added opt-in Studio checks and temporary UI fixtures. See [results and limitations](docs/testing/TESTING.md). Draft marks and mobile controls remain in development.

## v0.3.0-dev
- Starter Flame ownership, mastery on landed power hits, Flame II evolution, level/XP progression, five-golem quest, progression HUD, visible sword, cast effects, reinforcement highlight and bounded prototype knockback. Studio retest pending.
## v0.2.1-dev
- Aggro-based golem pursuit and retaliation, stun pauses, reinforcement damage and defense, combo counter, floating damage and expanding hit effects. Studio retest pending.
- Dash hotfix: temporary horizontal LinearVelocity, priority Q binding, clickable dash button and server-confirmed cooldown. Studio retest pending.
- Change inventory shortcut to B to avoid default camera I binding; increase inventory text sizes. Keyboard retest pending.
- Inventory hotfix: explicit zero canvas size, priority input binding, display order and client diagnostics. Retest pending.
- Training loot diagnostics: persistent reward HUD line, server reward log, check inventory grant result, hide dead golems and respawn after 10 seconds. Retest pending.
- Fix unpublished Studio startup: defer DataStore acquisition until an actual persistence operation, inside pcall. Reported by first playtest; retest pending.
- Training hotfix: bake arena and spawn into Rojo place; initialize training world before session services. Studio verification pending.
## v0.2.0-dev — First training build (unverified)
- Generated arena and respawning training golems.
- Three temporary combat loadouts, basic attacks, independent ability cooldowns, server-side PvE targeting and damage, dash, reinforcement toggle, hit effects and kill rewards.
- Combat HUD and inventory integration. Studio playtest pending.
## v0.1.0 — Foundation (in progress)
- Item definitions, inventory operations, power ownership, isolated player sessions and test assertions.
- Opt-in Studio development DataStore persistence, validation, leases, fenced writes, autosave and shutdown handling.
- Read-only inventory remote and minimal keyboard/touch inventory UI.
## v0.0.1 — Initialization
- Design baseline, roadmap, architecture and Rojo scaffold.

## v0.3.1-dev
Beginner golem balance, attack telegraph, safe zone, extra regeneration, village props, HUD placement, request throttling and equipment switching fix. Runtime retest pending.

## v0.3.2-dev
Four stats: Vitality +5 max HP/point; Melee, Sword, Power +1% respective damage/point. Three points per level, server validates budget; optional Stats field backwards-compatible with schema v1 and copied/validated. Lightning costs 100 gold, separate mastery, owned power switching, blue cast effects, shared power-slot cooldowns. Build menu added. Lightning evolution, stat refunds, defense stat, production persistence and Studio testing pending. All tuning provisional.

## v0.3.5-dev
Client-side procedural attack poses, elemental palette, lightning bolts, expanding area effects, sword arcs and trails, impact sparks, dash streaks, sword guard/grip and reinforcement light. No external animation assets. Studio verification pending.

## v0.3.6-dev
Particle bursts, ultimate windup rings, local camera shake, reduced-effects toggle, triple spirit projectiles for Kitsune, Plasma arcs and enemy hit flash. Previous v0.3.4 and v0.3.5 CI runs 49294036809 and 49294411458 passed. New runtime visuals unverified; audio and authored animations pending.

## v0.3.7-dev
G toggles cosmetic final forms for Kitsune, Plasma, Solar Emperor and Thunder God. Server validates ownership/stage via equipped profile, 1.5s toggle cooldown, clears on power switch. Welded neon ornaments and activation burst; no stat bonuses or external assets. Studio verification pending.

## v0.4.0-dev
Gold-only equipment rolling, two slots, persistent gear records, stat bonuses, equipment UI, deterministic unit tests and CI integration. Costs and odds provisional. Runtime verification pending.

## v0.4.1-dev
Lock, unequip and salvage gear; salvage returns 5/10/15/20 Gold by tier, rejects locked/equipped items, adjusts equipped indices. Revision checks reject stale UI requests. Confirmation on salvage. Previous v0.4.0 CI passed (49301690233). New tests pending.

## v0.4.2-dev
Central art palette, detailed village architecture, layered foliage, shrine and golem details, lighting setup, deterministic texture draft generator and CI generation. Custom uploaded textures and visual QA pending.

## v0.4.3-dev
Eight draft materials with albedo, normal, roughness and metalness maps (32 PNGs). Normal maps derive from luminance and are provisional. CI validates dimensions, registry status and hashes, publishes generated maps as workflow artifacts. After owner uploads approved maps, fill assetIds and set status approved in manifest, run build_registry.py and commit. ArtDirection applies MaterialVariant only for registered materials; fallback otherwise. v0.4.2 CI passed run 49304744349. New build and visual QA pending.

## v0.4.4-dev
Detailed procedural sword with tapered point, fuller, grip bands and pommel; steel material draft added. Shared dark fantasy UI theme applied to equipment panel with rarity colors. v0.4.3 CI passed run 49306099440. Custom mesh uploads and visual review pending.

## v0.4.5-dev
Shared UI theme applied to combat, inventory, progression and build menus. Combat layout ordered and cooldowns visually dimmed. Eight original vector icon drafts exported to transparent PNG through CairoSVG in CI. Icon uploads and in-game image integration pending. v0.4.4 CI passed run 49313351585. Latest runtime unverified.
