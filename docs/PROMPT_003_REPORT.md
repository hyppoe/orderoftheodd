# Order of the Odd — A world worth exploring

Open project.godot in Godot 4.8 stable and press F5. From the original clearing, go north between the two trees. Follow the ochre trail to the crooked sign. Walk east to the arch with hanging pennants. E talks, inspects, enters and exits. The bed in the inn switches between Nobody and Puddle. The original training entrance is still east of the book.

## Walking connections

This diagram shows routes, not distances. The original clearing, forest loops and village share one continuous outdoor scene. The east ribbon sign and the five doorways use ink wipes.

```
                         Rotten Roots (sealed)
                              |
            northern ridge ---+ 
              /               |
 Mushroom Grove ------ Crooked Crossroads -------- east road ------ Nowhere
       |                 /    |                        |              |
       |        bramble cut   |                      west bank        |
       |              /       |                        |              |
 Teapot Hollow ---- fork --- Overgrown Trail ------ Forgotten Pond ---+
                              |                      shallows
                        original clearing              |
                              |                      island
                        training grove
```

The ridge is an optional combat loop. The pond's southern bank curves north into the village. The bramble cut links the teapot road to the western approach to the sign. A dry nook lies west of the mushroom path and an unmarked lookout branches north from the east road.

## The people and their rooms

| Resident | Where to look | Activity |
| --- | --- | --- |
| Wick | Bell square | Candle and road lighter who worries about paper and water |
| Nettle | Bell square | Moth keeping watch on the bell |
| Pip | Mushroom Grove | Acorn counting trees and listening for rain |
| Cham | Teapot | Cracked cup listening to the leak |
| Tack | Teapot | Thimble trying to mend the roof |
| Lefty | Odd Shop | Sock looking after unmatched goods |
| Index | Library | Keeper of a sleeping atlas |
| Ratchet | Workshop | Mechanic testing an extremely patient clock |

Residents have different strides, rest intervals, pitch and character-specific lines. Wick and Nettle periodically approach each other. Their brief exchange is local. Residents pause for the player. There is no schedule simulation.

| Door | Exterior | Inside | Try |
| --- | --- | --- | --- |
| Teapot Hollow | [Cracked pot](../tests/region/kettle.png) | [Tea room](../tests/region/kettle-inside.png) | Talk to Tack and inspect the quilt |
| Library | [Book roof](../tests/region/library.png) | [Stacks](../tests/region/library-inside.png) | Read all three books |
| Odd Shop | [Awning](../tests/region/shop.png) | [Bottles](../tests/region/shop-inside.png) | Inspect a jar or bottle |
| Workshop | [Gear roof](../tests/region/workshop.png) | [Workbench](../tests/region/workshop-inside.png) | Read the blueprint and inspect the gears |
| Inn | [Moon window](../tests/region/inn.png) | [Guest room](../tests/region/inn-inside.png) | Switch at the bed and read the ledger |

## Exploration checks

- [Mushroom Grove](../tests/region/caps.png). Read the rain song, then touch the one-, two- and three-spot caps in order. A wrong note resets the sequence. The hedge opens to a diary.
- [Forgotten Pond](../tests/region/pond.png). Approach the western bank. Nobody stops at the water. Puddle flows across the [pale strip](../tests/region/shallows.png) to the [island](../tests/region/island.png). Inspect the key to record a discovery.
- Bring the cork beside the eastern spoon to [Tack](../tests/region/thimble-talk.png). The drip stops. Part the brambles on the hidden northbound path to keep the cut open.
- [Rotten Roots](../tests/region/roots.png) and the stone seam are explicitly inaccessible. No ability opens them. The [well](../tests/region/well.png) and the photograph are optional mysteries. Private continuity notes live in LORE_BIBLE.md.

## Implementation and assets

- scripts/region/region.gd coordinates field interactions and room transitions. places.gd owns authored coordinates, doors, furnishing, shallows and encounter placements. The fixed outdoor ground extends 4100 × 2400 logical pixels north of the old clearing. Buildings and canopies fade in front of the player. The camera eases upward at tall landmarks.
- scripts/world/combat_field.gd shares damage feedback and defeat logic. Existing enemies wake within 520 pixels of home. Leaving the encounter returns surviving enemies to their starting positions and restores health at distance. Defeat returns to the clearing. Building transitions rebuild outdoor encounters on return. Practice resets remain separate.
- scripts/region/memory.gd stores stable discovery keys, shortcut and puzzle flags, partial rain sequence and per-character conversation counts. The main scene holds one instance across screens, including the title. No disk save. Character switching changes the profile used on exit. The region is recreated when crossing a door. Interiors return to a fixed safe point 42 pixels south of their door.
- art_source/region.py generates 49 original PNGs plus terrain coordinates from paths, authored drawings and a deterministic seed. art_source/ambience.py generates five WAV loops. Run from the project root with Python 3.12 and Pillow 13, then reimport in Godot. Python is unnecessary during play. Reference screenshots remain excluded.
- atmosphere.gd draws ripples, fish, spores, butterflies, lantern variations, smoke and local lettering. The Motion FX setting reduces animation. landscape.gd blends forest, town, pond, interior and root sounds. NPC speech uses the original dialogue component with a resident pitch profile.

## Tests and performance

From the project directory run the six checks. For graphical checks remove --headless from play, battle and explore. Only the graphical versions refresh captures.

```powershell
$engine = 'C:\Tools\Godot_v4.8-stable_win64_console.exe'
foreach ($suite in 'play','battle','route','walk','explore','loops') {
    & $engine --headless --fixed-fps 60 --script "tests/$suite.gd"
}
& $engine --max-fps 120 --script tests/loops.gd
```

All six headless runs passed. Graphical play, battle, explore and live loops passed. The earlier suites exercise menus, fullscreen, resizing, the original five objects, both combat kits, training and reset. Walk drives both characters from the clearing to the square with directional input and checks that distant enemies are home and inactive. Loops drives Puddle around the west and north routes and back via the pond road. Explore positions the character at individual test points, uses input to interact and walks across the pond. It checks all five exits, the inn switch, the different line for Wick, the cork return, wrong and correct cap sequences, the bramble flag and the blocked shore.

A live 120 FPS capped traversal on the NVIDIA RTX 5070 Laptop GPU running Godot 4.8 GL Compatibility measured 5,268 process-frame intervals. Median 8.365 ms, 95th percentile 9.616 ms, maximum 11.922 ms. This sample covered outdoor travel, before the final room furnishing pass. It excludes startup and room rebuilds. The final exploration check counted 5,072 nodes outdoors. No streaming or hardware-independent performance guarantee.

## Review limits

The dense routes favor short walks between recognizable landmarks. The scripted sprint loop is about 44 seconds. A 10–15 minute casual exploration time has not been established and the compact region may play faster. Interiors share a floor plan. The ambient mix and character voices need listening tests. Physical controllers, exported builds, long sessions, every collision edge and independent playtester navigation were not assessed. No dungeon interior, purchasing, restoration, progression, journal, travel menu or new playable characters were added.

[All 32 regional captures](../tests/region/) · [Arrival](../tests/region/arrival.png) · [Trail](../tests/region/trail.png) · [Crossroads](../tests/region/fork.png) · [Village gate](../tests/region/entrance.png) · [Square](../tests/region/square.png) · [Encounter](../tests/region/combat.png)
