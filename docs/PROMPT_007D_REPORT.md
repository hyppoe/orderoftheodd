# Prompt 007D — The Order Complete

Status: approved; committed on `milestone/007d`. Not merged or pushed. Audio stays muted.

## What changed
- **Three guests** (all 17 playable): DJ, Necromancer, Hyppoe. Art from `art_source/007d.py`, drawn after `references/Character Refs/7D Part A character reference sheet.png` (the prompt named `Character_Concepts_007D.png`; this is the only 007D sheet in the repo).
- **Spell system**: `resources/characters/spells.gd` (data) and `scripts/combat/odd_field.gd` (behaviour for all three).
- **The Odd** rebuilt in `scripts/progression/tree_view.gd`: a wide tree growing upward from the Nobody, round portraits, curved branches coloured by state, rank medallions, badges, a detail panel, drag panning, cursor-centred zoom, `C` centre on the selected guest, `V` whole tree. A drag never selects.
- **Movement**: new idle/walk/sprint frames for Rat, Clown, Magician (`art_source/007d_motion.py`); phased limb gaits for Toaster, Turtle, Zombie, Mole (`007b.py`); airborne Pigeon and stronger Moth wingbeats (`007c.py`). The procedural squash in `actor.gd` was reduced, since the frames now carry the motion.
- **Fix to 007C**: Nobody's Making Do passive never applied, because the damage calculation was not told which move it was. It does now.

## Ability decisions
| Guest | Main / dodge | Signature, other specials | Innate, other passives | Ultimate |
| --- | --- | --- | --- | --- |
| DJ | Sound Check / Beat Skip | Bass Drop, Vinyl Shot, Loop Station | In the Groove, Perfect Pitch, Feedback | Absolute Banger |
| Necromancer | Soul Bolt / Grave Mist | Rise Again, Necessary Sacrifice, Miasma Cloud | Soul Collector, Grave Hunger, Wisp Release | Dead Remember |
| Hyppoe | Arcane Spark / Blink | Elemental Weave, Spellcraft, Cloud Burst | Limitless Curiosity, Soft Landing, Rune Memory | Impossible Spell |

Vinyl Shot, Miasma Cloud, Cloud Burst and the non-innate passives were not specified; they were chosen to complement each kit.

**DJ.** A beat every 0.6 s, shown by a closing ring. Window ±0.12 s (±0.16 s with Perfect Pitch). On-beat DJ attacks do +25%; groove stacks to 5 at +6% each. Off the beat everything still works at normal strength. Loop Station records up to four attacks in 4 s; a booth replays them once at 45%. Replayed hits build no charge, trigger no passives or kill rewards, and summons, defences and the loop itself are never recorded.

**Necromancer.** Soul Bolt marks for 6 s; a marked death yields a soul (cap 10, +5% per soul with Soul Collector). Bodies stay 14 s (8 at most). Risen are allies, not enemies: at most 4 (8 from Dead Remember), they keep the fallen foe's look and attack (grub bite, spore spit, stump slam), leave no corpse, pay nothing and do not cross rooms. Bosses cannot be raised. Dead Remember draws on the last 12 foes defeated this run. The Magician's bunnies are conjured from nothing; the dead need a body.

**Hyppoe.** `C` or the mouse wheel chooses the element. Elemental Weave stores a rune, Spellcraft spends two. All 15 pairs have their own shape (zone, burst, seekers, phoenix, wave, chain, beam, ring, fortress, rift). During Impossible Spell (10 s) a third rune adds a rider. A new spell after a different one gains +12% per step (up to 3); repeats lose 15% per step. A borrowed Spellcraft with no runes casts a random pair. The spellbook (Abilities tab) is saved with progress.

## Unlocks and mastery
- Necromancer: Ghost A. DJ: Ghost B and Mermaid B. Hyppoe: the other sixteen at S.
- A test walks the dependency graph and confirms all 17 are reachable with no cycle.
- DJ 12, Necromancer 11 and Hyppoe 12 own challenges, plus the shared lessons; pacing is checked by `mastery007b`.
- New exploration sites: a brittle pane (DJ), a forgotten soul (Necromancer), a folded space (Hyppoe).
- Saves gain `spellbook`; suspended runs keep souls and the fallen list. Existing unlocks are untouched.

## Test results
TEST_RESULTS

Captures are in `tests/007d/`: `tree.png` (tree at several zooms and the spellbook), `movement-a.png` and `movement-b.png` (idle, walk, sprint for all 17), `roster.png` (in game), `combat.png`, `new-sheets.png`, and `animation.avi` (local only, not tracked).

## Movement audit: left as they were
Nobody, Puddle, Brick, Mermaid and Ghost already change drawn parts frame to frame (footsteps, liquid shape, moving stones, tail and hair, cloth and chains). They were reviewed on the sheets and not redrawn. Please judge these in motion.

## Known limitations
- Rank and badge art in the tree is drawn in code, not illustrated.
- Some attack and dodge frames of Mole, Toaster, Turtle, Zombie, Mermaid, Ghost and Pigeon still overlap the neighbouring sheet cell, as they did before this prompt. That belongs to the 007E sprite pass.
- The three new guests are drawn slightly smaller in their widest poses so they stay inside their cells.

## Manual verification still needed
- Feel of the beat window, groove and Loop Station with the muted audio.
- Readability of rune selection and stored runes during real fights.
- Balance of Risen, sacrifice and the 15 spells.
- Tree panning and zooming with your own mouse, windowed and fullscreen.
- Movement of all 17 guests at gameplay scale.
