# Known issues

- [Studio evidence and remaining checks](docs/testing/TESTING.md). Solo prototype only. No multiplayer, sustained performance, real touch or controller certification.
- Mobile combat needs dedicated loadout and utility controls. Compact HUD panels cover the center while expanded. Portrait simulation stayed landscape.
- Cards rebuild on each query. Large catalogs need virtualization and payload profiling. Draft marks and unapproved artwork remain. Other pages need dedicated Figma designs.
- Quest state is session-only. The progression HUD still summarizes Flame even when another power is active. Golem pursuit and positional knockback lack obstacle avoidance. Movement hardening, authored animation, audio and island art remain open.
- Temporary profiles reset on disconnect. Opt-in Studio persistence needs lease, throttling, failure, migration and shutdown tests. No production saving or trade recovery.
- Stat model and other proposals remain open in DECISIONS.md. Google Drive backup is unconfigured.
