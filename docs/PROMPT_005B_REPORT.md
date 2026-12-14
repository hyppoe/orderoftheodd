# Prompt 005B · Into the Odd

From Crooked Crossroads, take the north fork past the Stump and press E at Rotten Roots. Clear each encounter, pick a curio and follow either branch to Neat Rows. M opens either character's map and I opens their curio inventory. E uses rooms and encounters. Enter skips the Gardener’s introduction. From The Landing or the pause screen, confirm abandonment to end the run. The summary returns the guest to Nowhere.

## Rotten Roots

A seeded 17-room graph draws from 12 authored templates. The two routes from Night Light rejoin at The Mill. The shorter arm has one fight and the longer arm has two fights and a small rest. Combat layouts, formations, spawns, optional room positions, the hidden entrance, biscuit recovery and curio choices vary with the seed. Later encounters spend larger budgets and add waves. The gate contains a room metadata hook for a future merchant. The original Prompt 004 layout remains an archive fixture for regression checks.

The generator in `resources/dungeon/generator.gd` validates distinct cells, reciprocal cardinal ports, bounded spawns, mandatory traversal, isolated optional branches and navigable port routes before scene entry. Port accessibility uses a 12-pixel navigation sample with clearance for the larger guest. The log prints the accepted seed and character. A second seeded stream drives drafts and a third drives combat procs. Hidden connections stay out of both maps until discovery.

Run state in `scripts/dungeon/run.gd` tracks the seed, character, HP, upgrades, visited and cleared rooms, rewards, defeats, elapsed play and outcome. A run starts full and discards its charms, cooldowns and health changes on leaving. Night Lights restore four HP once each. The rest on the longer route restores two. The biscuit tin rolls three to five HP once. The Accountant gives two HP once and laments the arithmetic. The Unhelpful Box offers two HP or a 64% curio roll with a two-HP penalty on failure. The penalty stops at one HP. The Pickled Pea gives two HP and a session discovery.

## Curios

Draft with arrows and Enter or with the mouse. Each roll draws three distinct eligible items. Individual items use rarity weights of 11, 7, 3 and 1 and each Horseshoe shifts weight toward the upper tiers. Rarity also uses distinct shapes. The inventory shows the effect and stack count.

| Curio | Rarity | Cap | Effect |
| --- | --- | ---: | --- |
| Bent Spoon | Common | 3 | +8 px to basic melee reach per copy |
| Second-Hand Spring | Common | 3 | −14% basic recovery time per copy |
| Borrowed Boots | Common | 3 | +7.5% walk and sprint speed per copy |
| Suspicious Bandage | Common | 2 | +2 max HP and heals 2 per copy |
| Pocket Thunder | Unusual | 2 | Bonus damage and push on every fourth or third successful hit |
| Cracked Marble | Rare | 2 | 18% or 27% chance to fire a bounded ricochet |
| Unreasonably Sharp Button | Common | 3 | +1 basic damage per copy |
| The Spare Second | Unusual | 3 | −13% special cooldown per copy |
| Soap Crumbs | Unusual | 2 | Dodges leave slowing suds. A Puddle dodge boost extends the slow |
| Rotten Acorn | Rare | 2 | 32% or 47% chance of a local burst on a direct or burning defeat |
| Stubborn Pebble | Unusual | 2 | −18% knockback per copy and periodic mitigation on hits of 2+ |
| Little Red Thread | Unusual | 2 | Up to +2 or +3 damage on consecutive hits to one foe |
| Forgotten Match | Rare | 2 | 30% or 40% chance to burn |
| Leaky Cup | Rare | 2 | 40% or 56% chance to heal one on a special hit. Nine-second cooldown and at most two HP per room per run |
| Bent Horseshoe | Peculiar | 2 | Increases Rare and Peculiar draft weights |

The Spoon helps maintain Thread streaks. Spring increases opportunities for on-hit effects and Match can trigger an Acorn finish. Nobody’s combo finisher gets extra Thunder push. Puddle’s existing dodge boost extends Soap’s slow and Water Glob can trigger Cup. Secondary procs have bounded lifetimes and cannot start a recursive damage chain.

## The Gardener

The Arrangement introduces a directional sweep, marked eruptions, a close slam and a scatter of seeds. Something Is Growing Wrong brings linked attacks and inward-moving roots. Everything Must Go shortens the warning and recovery windows. Safe areas remain outside the marked attacks, and there is time to counter between patterns. The arena uses the shared hitstop, accessibility-aware shake and dialogue renderer. A separate pitched voice, root and glove cues and a synthesized loop accompany eight original pose drawings. After the final plant grows crooked, the Gardener slumps. The victory awards an inspectable sprout by the inn and records a run-result hook for later progression.

## Verification

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --import
foreach ($suite in 'play','battle','route','walk','explore','loops','roots','navigation','seeds','curios','runs') {
    & $engine --headless --fixed-fps 60 --script "tests/$suite.gd"
}
& $engine --fixed-fps 60 --script tests/runs.gd
& $engine --fixed-fps 60 --script tests/art.gd -- check
```

The eight earlier headless suites passed. The seed check passed 160 distinct deterministic layouts. The curio suite passed both kits and exercised all 15 effects, stack caps, cooldowns, a burn-to-Acorn defeat, ricochet creation, dodge trails and the Cup’s per-room limit.

The headless and graphical traversals took Nobody through Spore Beds on seed `1955085900` and Puddle through the longer branch on seed `892202707`. Both defeated the Gardener using their base kits in the boss fight. The suite exercised all five attack patterns, all three phases, map secrecy, repeat entry, pause, mouse and keyboard drafting, limited recovery and the sprout in Nowhere. Headless checks verified voluntary exit, defeat after injected lethal damage and cleanup for each guest. The graphical art suite passed dialogue, window fit, fullscreen, camera follow and the archived dungeon smoke check without overwriting the 005A captures.

The headless encounter traversal peaked at around 120 scene-tree nodes. The 160-seed generation and validation test took roughly 1–2 seconds locally. Only the active room is instantiated. These are simulation observations and do not measure rendering frame time.

### Captures

- [Nursery](../tests/005b/nursery.png) and [expanded seeded map](../tests/005b/layout.png)
- [Curio draft](../tests/005b/curios.png) and [inventory](../tests/005b/inventory.png)
- [Unhelpful Box](../tests/005b/box.png) and [Root Accountant](../tests/005b/accountant.png)
- [Gardener introduction](../tests/005b/gardener-intro.png), [Root Sweep](../tests/005b/gardener-sweep.png) and [Unwanted Growth](../tests/005b/gardener-growth.png)
- [Nobody victory](../tests/005b/victory0.png), [Puddle victory](../tests/005b/victory1.png) and [defeat](../tests/005b/defeat.png)

Regenerate original art and audio with `python art_source/illustrate.py --005b` and reimport in Godot. New layers use the existing 640 × 360 logical composition.

### Approval and open checks

Manual gameplay and artistic approval are pending. The 8–15 minute target needs an unaided playtest. The scripted runs position characters at doors, attack distances and safe points, so their roughly two-minute clocks cannot establish normal pacing or difficulty. The main route order and rejoin points stay familiar across seeds. Some reused background and enemy art retains the coarser edges documented in 005A. The final mix needs a listening pass. Exports, physical controllers and low-end hardware were not verified.
