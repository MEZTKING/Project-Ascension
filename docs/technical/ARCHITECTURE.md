# Architecture
Use Luau, Roblox Studio and Rojo. GitHub is the source of truth.
src/shared: replicated definitions, types and remote contracts; never store secrets here.
src/server: authoritative player data, inventory, combat, damage, mastery, powers, evolution, fusion, quests, trading and dungeon services.
src/client: input, HUD, animation, effects and inventory controllers.
Server validates ownership, equipped ability, cooldown, energy, range, target, rate limits and progression. Clients request actions, never award damage or items.
Persist versioned player profiles with migration, session concurrency protection, retries and bounded saves. Store item IDs and quantities separately from power unlock/mastery state. Do not assume unlimited DataStore capacity. Trading needs durable transaction recovery and duplication tests before release.
Use data-driven power and item definitions. Keep balance values configurable. Dungeon instances and cross-server systems deferred.
Testing: pure logic tests where possible, Studio solo and multi-client tests, malicious remote requests, reconnect/save failures and performance checks. See docs/testing/TESTING.md for solo Studio evidence.
