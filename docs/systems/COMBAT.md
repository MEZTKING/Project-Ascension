# Combat vertical slice v0.2.0-dev
Studio prototype: generated arena, five stationary 200 HP golems, respawn after three seconds, melee/sword/Flame test loadouts, independent cooldowns, server range/facing/line-of-sight checks, damage, area attacks, dash, Reinforcement toggle (+2% damage, defense not testable yet), hit feedback and ore/gold/XP on kill. No client-supplied damage or target. All players get temporary access to these test loadouts regardless of inventory ownership.
Controls: 1 melee, 2 sword, 3 power, M1 basic, Z/X/C/V abilities, Q dash, J reinforcement, I inventory. Face target. Keyboard recommended.
Stun and knockback fields are reserved tuning metadata, not implemented yet; golems are stationary and cannot attack. No PvP, true combo stun, animations, burn, flight, energy, mastery, level-up, equipped sword ownership, or full mobile support yet. Neon spheres are placeholder hit effects. Movement is not exploit-hardened. Test only, no public release.

Dash hotfix: server creates a horizontal plane LinearVelocity for 0.22 seconds at 70 studs/s, preserving vertical physics; cooldown 1.5 seconds. Q or Dash button. Server acceptance log and HUD countdown. Direction uses server-observed movement or facing. Not yet Studio verified or exploit-hardened.

## v0.2.1-dev
Golems pursue the last attacker within 45 studs of home, move 7 studs/s and attack for 8 damage every 1.5s within 6 studs. Reinforcement reduces this to 7.76 and increases outgoing damage by 2% without integer rounding. Stun pauses golem movement and attacks. Combo counts landed hits across slots with 2.5s timeout. Floating damage is client-local. Anchored golem movement has no pathfinding or obstacle avoidance; knockback, custom animations and PvP remain pending. Studio verification pending.

## v0.3.5 presentation
Server broadcasts accepted casts, impacts and dash visuals. Client renders temporary non-queryable neon geometry, distance culls at 150 studs, animates shoulder/waist Motor6D transforms during 0.32s attack poses and restores joints. Sword welded guard/grip and trail, aura light, golem facing and windup arm poses. No uploaded animation IDs, audio assets, actual projectile simulation or transformation rigs. Effects are cosmetic; damage remains immediate server range checks. Studio visual and multiplayer performance testing pending.

## v0.3.6-dev
Particle bursts, ultimate windup rings, local camera shake, reduced-effects toggle, triple spirit projectiles for Kitsune, Plasma arcs and enemy hit flash. Previous v0.3.4 and v0.3.5 CI runs 49294036809 and 49294411458 passed. New runtime visuals unverified; audio and authored animations pending.

## v0.3.7-dev
G toggles cosmetic final forms for Kitsune, Plasma, Solar Emperor and Thunder God. Server validates ownership/stage via equipped profile, 1.5s toggle cooldown, clears on power switch. Welded neon ornaments and activation burst; no stat bonuses or external assets. Studio verification pending.
