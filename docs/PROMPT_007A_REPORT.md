# Prompt 007A · The Order Grows

Rat, Clown, Mole and Magician join Nobody and Puddle. The Odd shows all 17 roster nodes and their prerequisites. The six implemented guests have character-specific Mastery Points and three saved loadouts. The signature and innate slots stay fixed, with interchangeable slots available at the appropriate ranks. Nobody keeps his simpler kit. Puddle keeps grounded movement and gains Flash Flood. The eleven future guests are progression placeholders.

The game uses the existing slot envelope, overworld memory and room-entry checkpoints. Existing unlocked guests and mastery ranks migrate forward. Ultimate charge, eligible summons and their remaining time travel as run data. The debug console runs in an isolated in-memory journey. All audio playback is temporarily muted. Dialogue lettering, the 640 × 360 canvas, and the seamless outdoor routes retain their existing presentation.

[Character and ability IDs](CHARACTERS.md) · [Mastery, unlocks and save behavior](PROGRESSION.md)

## Captures

| Capture | Gameplay image |
| --- | --- |
| Rat | [Idle](../tests/007a/rat-idle.png) · [Infestation](../tests/007a/rat.png) |
| Clown | [Idle](../tests/007a/clown-idle.png) · [The Grand Finale](../tests/007a/clown.png) |
| Mole | [Idle](../tests/007a/mole-idle.png) · [Underground Uprising](../tests/007a/mole.png) |
| Magician | [Idle](../tests/007a/magician-idle.png) · [The Great Rabbitastrophe](../tests/007a/magician.png) |
| The Odd | [Roster tree](../tests/007a/tree.png) · [Mastery](../tests/007a/mastery.png) · [Loadouts](../tests/007a/loadouts.png) |
| Debug | [Developer console](../tests/007a/console.png) |
| Motion | [Journal, guest switch, ink wipe and Curio draft](../tests/007a/transitions.avi) |

## Verification

- The focused 007A suite exercises all six kits, the new exploration interactions, poison and traps, controllable burrowing, summon damage, ability sharing, legacy migration, all roster states, charge consumption, room-entry restoration, repeated journal inputs and debug save isolation. It runs headless and with the graphical renderer. The existing art and fullscreen checks also passed at the 640 × 360 logical resolution.
- Scripted full Standard dungeon routes reached victory with Nobody, Puddle, Rat and Magician. The two new-guest routes used rank A and fired four Rat ultimates and three Magician ultimates. The scripts issue gameplay inputs and position guests at repeatable points. They do not establish ease of navigation or balance for an unaided player.
- The archive and regression checks exercise discovery routes, both map surfaces, dialogue, combat, Curios, victory, defeat, abandonment, all five difficulty tiers, save recovery, reward deduplication and a fresh-process resume. Procedural layout tests cover 160 Standard seeds and 120 layout samples across all tiers.

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --fixed-fps 60 --script tests/order.gd
& $engine --headless --fixed-fps 60 --script tests/runs.gd
& $engine --headless --fixed-fps 60 --script tests/runs.gd -- --order
& $engine --fixed-fps 60 --script tests/order.gd
```

## Manual approval

1. Start an empty journey and open The Odd with P. Confirm Nobody is the starting guest. Use the training grove east of the book to earn early mastery, then invite Rat or Puddle at Nobody D. Use the journal to switch and try a borrowed ability in a separate preset.
2. For fast kit review in the editor, open backtick, enter `/abilities all` and switch with `/character rat`, `/character clown`, `/character mole` or `/character magician`. Try the main, Space dodge, right-click signature, Q, F and a full X meter. `/ultimate` fills the meter and `/boss gardener` starts a test encounter.
3. Try the four clearing interactions and the transition from an open journal or Curio draft back to gameplay. In a separate normal journey, go north to Rotten Roots to check a full run, F5 suspension, and resumption from the last room entry.

No human-operated dungeon playthrough was completed during implementation. Human review remains open for feel, ease of finding the new exploration sites, balance across tiers, physical controllers, export behavior and artistic fidelity at full speed. Scope stops at 007A.
