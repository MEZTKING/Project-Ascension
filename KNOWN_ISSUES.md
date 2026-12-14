# Known issues and blockers
- First training build is unverified in Roblox Studio. No production release.
- Stationary enemies, no enemy attacks, actual stun/knockback, burn, animation assets, PvP, energy or mastery progression yet. Reinforcement defense not implemented.
- Test loadouts bypass ownership intentionally. Movement not exploit-hardened.
- Persistence prototype Studio-only and opt-in; default profiles reset on disconnect.
- Inventory and validator tests authored but not executed; DataStore integration, throttling, lease and shutdown tests pending.
- No schema migration beyond rejecting unsupported versions; no trade transaction recovery.
- Inventory UI read-only, refresh-on-open and not virtualized.
- Stat model and several design proposals await confirmation.
- Google Drive backup not configured.

- v0.3.0-dev additions untested: quest state is session-only, Flame II is damage-only, sword and cast effects are placeholders, knockback is positional and not obstacle-aware. Custom animations, stats allocation, fusion and production saving remain pending.
