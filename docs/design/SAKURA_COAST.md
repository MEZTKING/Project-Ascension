# Sakura Coast field guide

Verdant Village is the playable settlement on Sakura Coast. The reference concepts guide asset production. The images here are Studio captures. See [test history](../testing/TESTING.md) for the camera and device conditions.

## Visual direction

The spring palette sets the default for the island. Carry the sun over two waves from the indigo and vermilion curtains onto future signs. Keep landmarks readable across the plaza. From the training gate, the northbound combat route follows decreasing Z. The shrine lies in the opposite direction beyond the centre bridge. Keep signs, trees and stalls outside the combat sightline.

| State | Art direction | Studio preview in seconds |
|---|---|---|
| [Spring](../testing/screens/SakuraCoast.jpg) | Pink crowns, turquoise roofs, pale plaster and sunlit water | 0 |
| [Summer](../testing/screens/SummerCoast.jpg) | Fresh green crowns and warmer meadows | 1440 |
| [Autumn](../testing/screens/AutumnBridge.jpg) | Moonlit Tide blues, violet trees and hanging wisteria | 2880 |
| [Winter](../testing/screens/FrostCoast.jpg) | Frost-blue ground and pale canopies | 4320 |
| [Night](../testing/screens/EmberBridge.jpg) | Ember Isle foliage with amber paths and lanterns | 720 |
| [Autumn night](../testing/screens/AutumnNight.jpg) | Violet foliage remains visible under warm lighting | 3600 |

In Studio Play, select the client command bar. Preview autumn night with the first line and resume synchronized time with the second. Run them separately.

```lua
game.Lighting:SetAttribute("PreviewCoastSeconds", 3600)
game.Lighting:SetAttribute("PreviewCoastSeconds", nil)
```

## Time and ownership

The server sets CoastEpoch at startup. Each client reads the same timestamp and computes its own lighting, including late joiners. Each new server begins at 10 AM in spring. There is no cross-server calendar. The preview override is Studio-only.

The development defaults are 24 real minutes per day, one day per season and 96 minutes for the full loop. Seasons blend from 05:00 to 07:00. The night effect fades out from 04:30 to 07:00 and returns from 16:30 to 19:00. Autumn retains most of its violet canopy after sunset. This clock drives visuals only. Adjust timing in [CoastCycle](../../src/shared/CoastCycle.luau) and update [clock checks](../../tests/coast_cycle.luau) and preview times together.

## Village walk

Start at the compass plaza around (0, 25) in X and Z. Walk toward the red curtains at X −23 to meet Koharu and claim the five-golem training reward. Ren's indigo workshop at X 23 opens Equipment. Entering either market lane switches to first person. Combat controls hide inside the shops. Yuzu and Sora offer advice near the stalls. Returning to the plaza restores the previous camera mode.

At Z 48, three crossings span the garden channel. The centre crossing leads to the spirit shrine. The side crossings frame the shops. The new mossy banks, flowers and skiffs are decorative. Server geometry supports travel. The canal has no swimming or depth simulation.

![Spring water lilies beside the shrine crossing](../testing/screens/CanalSpring.jpg)

## East Cape

Follow the sandstone paving past the pottery stall and Ren’s indigo workshop. The path leaves the market at (26, 24), curves past the pine at (49, 9) and turns toward the sea. Five lanterns mark the bends. The route reaches the head of the east stairs at (83, 0). Coordinates here are X and Z in studs.

![Blender material study of the sandstone paving, moss and flowers](../testing/screens/CapeTrail.png)

The preview shows the exported paving and selected plants. Studio adds lanterns and seasonal lighting.

At the landing, face east toward increasing X at Z 0. Four beacons mark the upper and lower landings. Follow the rope rails from X 83 to 98.6 and continue to the sand at X 104. You can climb back without jumping. The shore beyond the sand has no swimming system.

The East Cape overlook has cherry trees above two limestone shelves. A band of wet sand leads into turquoise shallows. Small sea stars mark the tide line. Stay on the sand between X 102.5 and 104.5 to follow the checked stretch from Z −18 to 18. The reef and distant stacks are decorative.

![East Cape Blender composition with simplified terrain supports](../testing/screens/EastCape.png)

[Blender mesh preview](../testing/screens/TideSteps.png) · [Background traversal checks](../testing/TESTING.md)

## Development boundaries

Next inspect the trail junctions under seasonal lighting and address the remaining abrupt coastal edges. Preserve combat ranges, safe spawn, walkable shop thresholds and server shoreline support. Before expanding, inspect the route on physical mobile hardware, check texture allocation and multiplayer synchronization, and run a continuous cycle. Winter currently changes colours only. Original ambient recordings and higher-detail buildings remain open.

[Art build instructions](../art/ART_PIPELINE.md) · [Studio evidence](../testing/TESTING.md) · [Known issues](../../KNOWN_ISSUES.md)
