# Prompt 007B — A World Drawn by Hand

Branch `milestone/007b` from `v0.7a`. Nothing committed, merged or pushed. Audio stays muted.

## Changes
- **Four guests.** Toaster (heat, venting, chained electricity), Brick (stagger, durability, shockwaves, individually animated masonry), Turtle (absorb, reflect, counter) and Zombie (lifesteal, including from shared abilities, and one refusal of death per room). Each has a main combo, dodge, three specials, three passives, ultimate, mastery lessons and one exploration spot.
- **Mole.** Scramble replaces the burrow dodge. Surprise Excavation now carries the steerable underground travel: crouch, jump, somersault, dive, travel, bulge, eruption, landing. Soil, trail and clods are drawn pieces tinted to the terrain.
- **Art.** Room windows and rugs, bed, gear crates, wall map, lamp, button seat, dungeon bells, training dummy, and code-drawn circles, rings, shadows and eruptions were replaced with uneven drawn shapes. Collision is unchanged. Floorboards, vegetation and dungeon backgrounds already met the standard and were left alone.
- **Mastery.** 38–40 lessons per guest, 1635–1700 MP available (S needs 1000). Chains use prerequisites; repeatable events from one foe are capped.

## Balancing decisions
- Rank thresholds are unchanged. Targets are scaled per guest and rank by `PACE` in `mastery.gd`, because kits produce events at different speeds.
- Earned mastery, completed lessons and unlocks carry over. Some older challenge IDs now describe a different lesson or are retired; completed ones stay completed.
- **Approved interim:** Toaster unlocks at Turtle rank B until the Mermaid is added, since its intended route would otherwise leave it unobtainable.
- Slower mastery means second specials arrive later, so early dungeon runs are harder than before. The `runs` test bot (Puddle) used to gain Water Glob mid-run and now starts at rank D.

## Pacing: modelled, not measured
`tests/mastery007b.gd` assumes fixed event rates per active minute. These are estimates; no human play was timed.

| Rank | Target | Model range across ten guests |
|---|---|---|
| D | 3–5 min | 4.0–4.3 |
| C | 8–12 | 10.0–11.0 |
| B | 15–25 | 19.3–21.3 |
| A | 35–50 | 35.0–40.3 |
| S | 60–90 | 57.5–74.5 (Clown and Rat slightly under 60) |

## Test results
Passing: `order`, `progression`, `keeps`, `kits007b`, `mastery007b`, `art -- check`, `fit` (fullscreen), `runs`, `roots`, `curios`, `explore`, `navigation`, `loops`, `route`, `walk`, `seeds`, `play`.
`order` and `keeps` assertions were updated for the new roster and challenge IDs. `art`, `roots`, `curios`, `navigation`, `route`, `walk`, `seeds` and `play` ran before the last change (room prop textures).

## Captures (`tests/007b/`)
- Guests and journal: `kits/`, `journal-*.png`
- Mole stages: `mole/`
- Comparisons: `compare/` (full sets in `before/`, `after/`)
- Recording: `animation.avi` (20 s, ignored by Git)

## Limitations and manual verification
- Feel, difficulty and balance of the four kits and Mole need hands-on play.
- Real rank timing needs a timed session.
- Art approval, including the gear crates, which read quieter than the sprites they replace.
- Some manufactured sprites elsewhere (for example the notice board) remain fairly rectangular.
