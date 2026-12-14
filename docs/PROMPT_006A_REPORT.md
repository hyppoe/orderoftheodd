# Prompt 006A · The Things We Keep

Press P outside combat to open The Odd. Use left and right to switch pages, up and down to select, and Tab to change the guest you are viewing. Click a row to select it. Abilities shows three loadout presets for each guest. Enter on the preset row changes the active preset. Select a slot to equip a compatible ability or leave it empty. The default right-click and Q moves are available from the start. F uses a third active when the slot unlocks at B and has an ability equipped.

Brass sells upgrades at the existing Nowhere Workshop. After Brass’s first conversation, speak again with E to compare current and next values and spend Scraps. The workshop purchases apply to both guests, and ability upgrades follow the ability when another guest equips it. The journal is available outside active encounters. Equipment changes in safe rooms preserve active cooldowns and cannot refill health.

## Progression and rewards

- Stars count unique milestones and stay in the ledger when Scraps are spent. The first Gardener victory, town arrival, quest, exploration and puzzle milestones, and Kindred Oddities contribute to the count.
- Exploration, quests, secrets and fixed overworld hostiles give one-time Scraps. Dungeon combat contributes to the victory payout. A victory gives 10 plus the number of defeated foes, capped at 30 foes, and can also pay its one-time milestone. Defeat and abandonment close that run's claim without a completion payout. Mastery and unique discoveries earned along the way stay credited.
- Each guest has ten distinct challenge records and six ranks. Successful basic and special hits, clean dodges and follow-ups, Nobody’s completed combo, borrowed moves, same-target ability links, cleared dungeon fights and Gardener victories feed individual counters. One completed challenge awards one MP. The cap is 10 MP per guest.
- Each guest retains their original basic attack, movement, dodge and inherent traits. Bag Bash and Splash Burst become shareable at their owner’s D rank. Water Glob becomes shareable at Puddle’s C rank. Shared passives complement the base kits. D opens one passive slot, B opens a third active and second passive, and A opens the third passive. S unlocks each guest’s final shareable passive.
- Kindred Oddities requires C on both guests and a visit to Nowhere. The mastery branch checks both S ranks and the Gardener discovery. Both guests remain playable from the title and at the inn.
- HP, basic damage and speed have three purchase levels. Defense has two. Each of the three native special abilities has three levels that increase damage, range and active duration and lower cooldown. Rotten Roots exposes advisory power through the accessibility rule data. Enemy stats stay fixed.

The progression catalog, durable fields, ledger keys and save boundaries are documented in [AGENTS.md](../AGENTS.md). Part A keeps progression across scenes, guests and runs for the current game process. Disk persistence is deferred to 006B.

## Verification

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
& $engine --headless --import
& $engine --headless --fixed-fps 60 --script tests/progression.gd
& $engine --fixed-fps 60 --script tests/progression.gd
```

The progression suite passed headless and with the Godot window. It executes a borrowed attack and its cooldown on both guests, equips a shared passive, switches presets, uses the third active key, and buys HP through Brass’s actual interface before entering the dungeon. It drives all rank tiers and joint prerequisites with scripted events and verifies settlement through an injected victory. The headless play, battle, route, walk, explore, loops, roots, navigation, seeds, curios and runs suites passed, including both complete Gardener routes and 160 generated layouts.

[The Odd](../tests/006a/odd.png) · [Mastery](../tests/006a/mastery.png) · [Abilities](../tests/006a/abilities.png) · [Brass’s workbench](../tests/006a/workshop.png)

## Approval checkpoint

Challenge cadence and upgrade prices are a first balance pass. The verification uses scripted events and positioning, so it does not establish the time an unaided player needs to reach S. Physical controllers and exported builds were not tested. Stop for approval before starting 006B.
