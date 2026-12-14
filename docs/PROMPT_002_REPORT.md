# Order of the Odd — Prompt 002

## Playing

See [README](../README.md) for controls. From the clearing, take the eastern trail beside the ribbon sign. The 2240 × 720 grove starts at a safe west entrance. Practice on the stitched target, then move east to try the three solo encounters and a group. R resets combat. Defeat uses the same fresh scene after a brief fade and wipe. Neither route changes progression.

The viewport stays 640 × 360 with nearest sampling. Fractional fit preserves 16:9 and uses the largest available area. At non-integer sizes some pixel columns differ by a physical pixel. The revised title uses the Bramble lettering, a three-line arrangement and new leaf flourishes over the approved background.

## Implementation map

- scripts/main.gd swaps screens under the ink wipe. Grove extends woods.gd and shares the forest scene, camera, terrain helpers and overlay. Its local fighter list is discarded on exit. No autoload or external runtime dependency was added.
- scripts/movement/player.gd separates normalized stride from aim. A 140 ms buffer holds the last attack request. The aim vector locks when the move starts. Stick axes are registered on startup alongside action button defaults. Combat movement uses 79% of stride during ordinary attacks and 12% during committed dodges and the bash.
- scripts/characters/current.gd draws a deforming liquid silhouette. Leading and trailing directions follow with different delays. The first and last poses use the original reversible compression frames. Movement no longer selects the jump row. The historical study sheet remains intact.
- scripts/combat/fighter.gd owns timing and combat state. health.gd handles damage, immunity and defeat signals. Sector hit tests use a circular hurt radius, single-hit tracking and layer 2 sight checks. glob.gd checks scenery along each step. Layer 1 is the player, 2 is scenery and 4 is resident bodies. Dodge temporarily ignores layer 4. Hitstop freezes the participants locally.
- scenes/combat/enemy.tscn and scripts/combat/enemy.gd share detection, spacing, pursuit, positioning, windup, recovery, stagger and death. Enemy poses are seven 80 × 80 cells per strip. Regenerate original art with Python and Pillow using art_source/grove.py. It also draws the dummy, ribbon marker, flower cup and heart.
- gesture.gd draws limbs and warning marks and deforms poses from attack time. field.gd shows five hearts, gold ready checks, remaining whole seconds and reset guidance. Each heart represents two HP. scripts/audio/foley.gd synthesizes sixteen short cues and uses a pool of seven players. Dialogue retains its own voice generator.

## Starting balance

Tune resources/combat/*.tres for HP, push multiplier, detection, movement and loadouts. Player walking and sprint values are in scripts/characters/profile.gd and resources/characters/*.tres. Attack rows in resources/combat/moves.gd use seconds and logical pixels. Recovery limits repeat speed even without a separate cooldown.

| Character | HP | Speed | Incoming push | Behavior |
| --- | ---: | ---: | ---: | --- |
| Nobody | 10 | 96 / 174 | 75% | Three-hit chain, 390 ms continuation window |
| Puddle | 10 | 96 / 209 | 100% | Evading a hit gives 24% extra speed for 1.35 s |
| Grub | 16 | 53 | 100% | Lunges within 64 px |
| Sporeling | 14 | 43 | 100% | Shoots within 154 px and retreats inside 114 px |
| Stump | 33 | 32 | 32% | Commits to a heavy directional attack |
| Dummy | Unlimited | 0 | 0% | Shows damage without dying |

| Move | Damage | Startup / active / recovery in ms | Cooldown in s | Push |
| --- | ---: | --- | ---: | ---: |
| Punch | 4 | 55 / 95 / 125 | 0 | 73 |
| Hook | 5 | 75 / 110 / 140 | 0 | 95 |
| Finish | 8 | 115 / 130 / 240 | 0 | 255 |
| Bag Bash | 13 | 190 / 170 / 260 | 2.6 | 345 |
| Awkward Roll | 0 | 0 / 210 / 105 | 0.68 | 0 |
| Liquid Lash | 6 | 75 / 135 / 170 | 0 | 92 |
| Splash Burst | 10 | 130 / 170 / 240 | 3.2 | 235 |
| Water Glob | 7 | 120 / 50 / 190 | 1.65 | 137 |
| Liquid Surge | 0 | 0 / 180 / 115 | 0.73 | 0 |
| Grub bite | 1 | 420 / 180 / 590 | 1.5 | 157 |
| Spore shot | 1 | 540 / 70 / 640 | 2.1 | 108 |
| Stump slam | 3 | 770 / 170 / 1040 | 2.5 | 268 |

## Verification

From the project root in PowerShell run the following. Remove --headless from the play and battle commands to refresh captures and run the display checks.

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --import
& $engine --headless --fixed-fps 60 --script tests/play.gd
& $engine --headless --fixed-fps 60 --script tests/battle.gd
& $engine --headless --fixed-fps 60 --script tests/route.gd
```

The graphical and headless play and battle suites passed for both characters. Resize to 1130 × 790 produced a scale of approximately 1.765 in both directions. Settings fullscreen and F11 were exercised. The play suite checks selection, movement, grounded flow, reform, all five dialogues and menu return. Battle positions the player near targets to check independent aim, the three punches, specials, cooldown rejection, enemy damage, defeat, respawn and returning. It injects an incoming strike during each dodge for repeatable immunity checks and also moves out of a live Stump slam. Lethal damage is injected to test respawn. Route uses movement inputs from each initial spawn through the east path to the mixed group, then checks pause and reset.

[Title](../tests/title.png) · [Flow](../tests/flow.png) · [Grove](../tests/combat/grove.png) · [Mixed group](../tests/combat/mixed.png) · [Action frames](../tests/combat/)

## Limitations

Values are a first balance pass. A human playtest should judge input feel, cue mix, enemy pressure and whether brief action poses read at full speed. Synthetic sounds have not been auditioned. Steering is local and can catch on scenery. The playtests did not cover physical controllers, OS-specific embedded editor scaling, exported builds, every collision angle or sustained performance. Historical Prompt 001 screenshots and studies may show the retired hop. No dungeon generation, bosses, upgrades or permanent systems were added.
