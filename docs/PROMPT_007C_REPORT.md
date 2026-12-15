# Prompt 007C — The Strange and the Spectral

Status: implemented on `milestone/007c`, awaiting manual gameplay approval. Not merged or pushed. Audio stays muted.

## What changed
- **Four guests** (14 playable): Pigeon, Moth, Mermaid, Ghost. Art from `art_source/007c.py`, four frames per state with per-frame wings, cloak and crown; antennae and lantern; tail and hair; chains and cloth. Pigeon and Ghost have a tenth row (flight / possession).
- **Completed kits** for Nobody (Scrap Toss, Paper Whirl, Making Do) and Puddle (Riptide, Fluid Form). Nobody still has no ultimate.
- **Shared mechanics** in `scripts/combat/spectral_field.gd` (extends the 007B field): confusion, charm, weakening, immobilizing, curses, light, possession, intangibility.

## Ability decisions
| Guest | Signature, other specials | Innate, other passives | Ultimate |
| --- | --- | --- | --- |
| Pigeon | Dive Bomb, Unfortunate Delivery, Wing Gust | Lightweight, Shiny Things, Royal Presence | Birds of a Feather |
| Moth | Hypnotic Dust, Guiding Light, Silk Cocoon | Drawn to Light, Lingering Dust, Soft Glow | Lunar Bloom |
| Mermaid | Siren's Call, Bubble Prison, Undertow | Resonance, Encore, Pearl Diver | Song of the Forgotten Sea |
| Ghost | Possession, Haunting, Frightened Wail | Between Worlds, Skittish, Long Shadow | Other Side |

Balancing numbers live in `resources/characters/order.gd` (`MOVES`, `PASSIVE`).

- Lightweight: +12% speed, almost no attack slowdown. Resonance: +8% per repeat hit, cap +40%. Between Worlds: +60% on one hit. Drawn to Light: +25% damage, 1.5× cooldown recovery.
- Shiny Things: 25% chance of 1 Scrap per defeat. Pearl Diver: 1 HP every fourth defeat, twice per room.
- Light sources: lamps, Guiding Light, Lunar Bloom and the Turtle's Lantern Ward.

## Interaction rules
- Bosses ignore confusion, charm, immobilizing and possession. Heavy foes (stump class) get half duration. Weakening affects everyone, bosses included.
- Confused foes deal boosted damage to each other. Those hits cannot start echoes or build main-attack mastery, and a defeat pays out once.
- Haunting passes on at most twice from the original target.
- **Possession:** a regular, non-practice foe at 40% HP or less (heavy: 25%), in reach and sight. Lasts 7 s (heavy 4.5 s). The camera and controls stay with you; attack uses the host's own move; hits on you land on the host. Ends on time, recast, dodge, host defeat, or (outdoors) straying too far from its home. The host stays a living enemy, so rooms cannot be bypassed and rewards cannot repeat.
- Spirit Touch: enemies have no armour stat, so "bypassing defence" means it still staggers heavy foes.

## Unlocks, mastery, exploration, saves
- Unlock tree as specified. The interim Toaster route ends: it now needs Mermaid rank A. Already-invited Toasters stay.
- 40 mastery lessons per new guest; Nobody gained 2 and Puddle 1. No existing lesson removed.
- One small exploration hook per new guest in the Clearing (perch, hidden writing, sluice, spectral door).
- Older saves load with progress intact and new guests at defaults. Saved Nobody/Puddle builds keep their empty slots; equip the new abilities in the journal.

## Tests
Windows, Godot 4.8.
- Pass: kits007c, kits007b, order (includes console isolation), progression, keeps, mastery007b (pacing model), art, fit, runs, roots, curios, explore, navigation, loops, route, walk, seeds.
- `play` fails one check, leaving fullscreen back to windowed mode. A clean copy of the approved 007B commit fails it the same way on this machine, so it is not from 007C; please try leaving fullscreen by hand.
- New `tests/kits007c.gd`: all four kits, completed Nobody/Puddle kits, control effects, every possession exit, shared abilities, boss resistance, unlock routes, 007B save migration, suspended runs, victory/defeat settlement, exploration and journal.
- Updated assumptions: `tests/order.gd` (14 guests, DJ as the placeholder, legacy-save fixture), `tests/kits007b.gd` (Toaster route), `tests/mastery007b.gd` (rates for new events).

## Captures
`tests/007c/sheets/` (animation sheets), `tests/007c/kits/` (abilities, dodges, ultimates, sites), `tests/007c/journal-*.png`, and `tests/007c/animation.avi` (local only; `*.avi` is ignored).

## Known limitations
- The concept sheet shows no monocle on the Pigeon; one was added because the prompt requires it.
- Mastery pacing is a model with assumed event rates, not measured play.
- The new exploration props are simple drawn fixtures.
- Possessed hosts use their normal idle, walk and attack frames with a tint; there is no dedicated host art.

## Manual verification still needed
- Feel and balance of each kit in the dungeon, especially Possession, confusion chains and the flock.
- Readability of the new guests at real window sizes and in fullscreen.
- The Gardener fight with each new guest.
