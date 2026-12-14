# Prompt 006B · The Things We Keep

Play opens three journey slots. Each shows time played, Stars, Scraps, unlocked guests, tier clears and accomplished entries. In Rotten Roots, Escape opens the run pause menu. F5 suspends the run to the title. Open the same slot and choose Resume to restart at the entrance to the room where you left off. To settle early, choose Abandon from the pause menu or leave through The Landing.

[Difficulty selector](../tests/006b/difficulty.png) · [Accomplishments](../tests/006b/accomplishments.png) · [Save slots](../tests/006b/slots.png) · [Suspended run](../tests/006b/resume.png)

## Rotten Roots balance

| Tier | Scrap multiplier | First-clear Scraps | Enemy budget added per wave | Extra waves in early / late rooms | Attack timing factor | Rare weight added | Rising-root interval |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Standard | 1.00 | 6 | 0 | 0 / 0 | 1.00 | 0 | — |
| Challenging | 1.30 | 12 | 1 | 0 / 0 | 0.90 | 1 | — |
| Severe | 1.65 | 20 | 2 | 1 / 1 | 0.82 | 2 | — |
| Nightmare | 2.10 | 30 | 3 | 1 / 1 | 0.74 | 3 | 6.5 s |
| Peculiar | 2.70 | 45 | 4 | 1 / 2 | 0.68 | 4 | 5 s |

One defeated foe earns one unbanked Scrap. Victory adds ten base Scraps, then applies the tier multiplier and 100% retention. Defeat and abandonment apply the multiplier to earned Scraps, retain 30% and 20% respectively, and round down. Every terminal result closes its run ID. Each first tier clear adds the listed fixed bonus and one Star. Standard remains available from the start, and clears unlock the next tier. Achievement and milestone awards are separate from the run payout.

Balance lives in [difficulty.gd](../resources/dungeon/difficulty.gd). Higher tiers use larger spawn budgets, extra waves, shorter windups and recovery, and better Rare and top-rarity draw weights. Severe introduces denser, longer-lived Gardener seedbeds. Nightmare starts Gardener chains earlier and adds telegraphed rising roots to combat rooms. Peculiar adds more waves and varies the Gardener’s attack order further. HP uses the original values.

## Accomplishments

P opens The Odd. The Accomplishments page shows the completed count, rarity, progress bars, and the selected challenge’s progress and reward. Visible entries show their goal. Mysterious entries show a clue when selected and reveal their goal on completion. Hidden entries share a placeholder until discovered.

The [catalog](../resources/progression/accomplishments.gd) defines 15 entries worth 4–36 Scraps apiece. Completing either S rank or an unscuffed run awards an additional Star. The Gardener unlocks a sprout seal for the journal and save-slot card, and one secret records a future lore flag. Accomplishments grant their rewards automatically. Normal story progression has no Accomplishment requirement.

## Save format and checkpoint boundary

- Each slot lives in Godot’s `user://keeps` directory. The current format is schema 1. A typed Variant payload retains 64-bit seeds and RNG state. The file header stores a SHA-256 checksum. The writer flushes and validates a temporary file, rotates the previous valid primary to a backup, then promotes the temporary file. The slot reader uses a valid backup if the primary is missing or damaged.
- The progression bank, claim ledger, run serial, achievements, unlocks, presets and upgrades share a transaction with overworld memory and the optional run checkpoint. Milestones and purchases trigger autosave. Room entries, safe scene transitions, outcomes and normal exit write immediately. Periodic saves capture outdoor fog, map pins, playtime and the latest safe return position.
- The [codec](../scripts/save/codec.gd) validates model fields, checks the run ID against its claim ledger, and checks supported layout geometry before constructing a dungeon. [Slots](../scripts/save/slots.gd) own schema dispatch. The first disk schema has no earlier disk format to migrate. Unknown IDs in progression are retained. If a suspended room’s content is unavailable, the slot offers an overworld return. A slot from a newer schema is protected from writes by this version.
- Room-entry snapshots retain the guest, tier, seed, generated layout, room and entry direction, HP, cooldowns, timed buffs, curio stacks and their RNG state, loot RNG, cleared and discovered rooms, choices, pickups and the run purse. The run discards partial-room state on reload. It commits queued mastery, discoveries and accomplishments on the next room entry or victory. Defeat and abandonment award the configured Scrap retention and discard the current room’s staged mastery and discovery rewards. Projectiles, animations and live enemies are reconstructed from room entry.

## Verification

The headless milestone suite and a separate Godot process verified two suspended guests, three slot histories, all five tier unlocks, first-clear and replay payouts, both retention rules, checksum recovery, newer-version protection, unknown progression IDs and all 15 achievement triggers. The checkpoint loop cleared a room, suspended before leaving, and restored it twice for each guest before committing one clear. The separate process resumed both guests from the next room with the committed clear in place. The higher-tier checks selected each tier through the entrance, checked live enemy and Gardener tuning, and drove the boss death callback. They did not play full higher-tier fights from start to finish.

`tests/runs.gd` played both full Standard routes, including all five Gardener attacks and three phases, secret maps, drafts, puzzle and encounter interactions, and both loss outcomes. The other headless regression suites passed, including play, battle, route, walk, explore, loops, roots, navigation, seeds, curios and progression. They covered dialogue, movement, map navigation, the authored archive, mastery, borrowed abilities, presets and Brass’s purchase interface. The seed suite validated 160 Standard layouts, and the milestone suite validated 120 layouts across all five tiers. The graphical milestone and art suites passed at 1280 × 720. The art check exercised resize, fullscreen, the reference-aligned book dialogue and the title’s Quit action.

For repeatable cross-process verification, pass a fresh fixture path to both commands.

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
$fixture = Join-Path $PWD ('.godot/keeps-test-' + [guid]::NewGuid())
& $engine --headless --fixed-fps 60 --script tests/keeps.gd -- $fixture
& $engine --headless --fixed-fps 60 --script tests/keeps.gd -- $fixture verify
```

Balance remains a first pass. Higher-tier difficulty curves, long play sessions, physical controllers, exports, concurrent game processes and forced power loss were not play-tested. A slot whose primary and backup are both unreadable is shown as damaged and is preserved. Manual gameplay and artistic approval is the checkpoint before Prompt 007.
