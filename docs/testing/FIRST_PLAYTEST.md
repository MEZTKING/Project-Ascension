# First playtest — v0.2.0-dev
1. Install Git, Roblox Studio and Rojo CLI. Clone private repo or git pull existing clone.
2. In repository root run: rojo build default.project.json -o Ascension.rbxlx
3. Open Ascension.rbxlx in Studio and press Play (F5). No Studio plugin or DataStore API access needed for this built-place test.
4. Expect arena, five golems, inventory toggle and combat HUD. Face a golem, move within range, press 1 then M1/Z/X/C; 2 then Z/X; 3 then Z/X/C/V. Confirm independent cooldowns and hit feedback. Q dash, J toggle.
5. Kill a golem: expect 3 iron ore, 10 gold, 20 XP and respawn after three seconds. Press B to inspect ore. Repeat with another golem. Rejoin resets data by design.
6. In server command bar run require(game.ServerScriptService.AscensionServer.tests.InventorySpec)() and require(game.ServerScriptService.AscensionServer.tests.ProfileValidatorSpec)().
7. Report Output errors and unexpected behavior. Use Test > Start with two clients for isolation checks.
Status: instructions authored; no Studio execution available in chat. Do not publish this prototype publicly.

## Observed playtest — 2026-12-14
User screenshots confirm arena, spawning, golems, server/client startup, inventory button, combat HUD, loadout switching, damage feedback and cooldown countdown. Initial unpublished DataStore startup error resolved by deferred acquisition. No red errors visible in supplied successful screenshots. Loot, respawn, inventory contents, dash, reinforcement and automated specs remain unverified. This is partial manual verification, not a full pass.

Follow-up screenshots confirm inventory opens, ore stacks from 3 to 6, gold reaches 20 and XP 40 after two kills. I shortcut reported nonfunctional; changed to B for retest.

## Follow-up verification
User reports dash working and all tested controls/features now working after inventory and dash hotfixes. Manual gameplay smoke test accepted. Exact dash distance, reinforcement damage/defense, automated specs, multiplayer and persistence remain unverified. Next milestone: combat feel and enemy AI.

## v0.2.1-dev follow-up
User reports the combat update works in Studio. General smoke test accepted; individual AI, stun, combo timeout and reinforcement numerical checks have not been independently recorded. Preserve this baseline for subsequent development.
