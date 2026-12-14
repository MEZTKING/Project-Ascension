# Known issues and blockers
- Gameplay combat not implemented.
- Persistence prototype is Studio-only and opt-in; default profiles reset on disconnect. Production persistence not enabled.
- Inventory and validator tests authored but not executed. DataStore integration, throttling, lease and shutdown tests pending.
- No schema migration beyond rejecting unsupported versions; no trade transaction recovery.
- Local Roblox Studio and Rojo setup not verified.
- Stat model and several design proposals await confirmation.
- Endgame equality requires playtesting; example values are not balanced.
- Google Drive backup not configured.
- Inventory UI is read-only, refresh-on-open and not virtualized; large inventory performance untested.
