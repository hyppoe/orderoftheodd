# Playable guests

The approved [007A concept sheet](<../references/Character Refs/Order of the Odd Character Concepts 7A.png>) anchors the four new silhouettes. The [Vampy benchmark](../references/vampy/gameplay_005a.png) governs contours, fill, scale and lighting. `art_source/007a.py` generates original contour artwork, pose strips, portraits and bunny art through `python art_source/illustrate.py --007a`.

| Stable ID | Identity | Main and dodge | Signature and innate |
| --- | --- | --- | --- |
| `nobody` | Crumpled paper bag, awkward brawler | Clumsy Combo `punch`, `hook`, `finish` and Awkward Roll `roll` | Bag Bash `bash`. No ultimate. |
| `puddle` | Grounded living water with continuous collapse, surge and reform | Liquid Lash `lash` and Liquid Surge `surge` | Splash Burst `burst`. Flows through the designated shallows. |
| `rat` | Oversized ears, wary gold eye, teeth, red scarf and long tail | Gnaw `gnaw` stacks poison. Scurry `scurry` stays low. | Rotten Bite `rotten_bite` adds poison stacks. Scavenger `scavenger` can increase Scrap finds. |
| `clown` | Crooked cap, stitched eyes, mismatched buttons and outsized shoes | Juggling Act `juggling_act` ricochets. Slapstick `slapstick` slips through attacks. | Jack-in-the-Box `jack_box` is a spring trap. Last Laugh `last_laugh` can release confetti after a kill. |
| `mole` | Round brown silhouette, circular goggles, pink nose and long claws | Excavation `excavate_left`, `excavate_right`, `excavate_up`. Burrow `burrow` is directly steerable. | Surprise Excavation `surprise_excavation` erupts and launches. Ambush Predator `ambush_predator` empowers a hit after surfacing. |
| `magician` | Floating worn hat and cape, amber eyes and disconnected gloves | Pick a Card `pick_a_card` marks targets. Vanishing Act `vanishing_act` teleports within clear collision space. | Hat Trick `hat_trick` summons three bunnies. Multiplying Like Rabbits `multiplying_rabbits` can spawn an offspring on a bunny kill. |

| Guest | D and B specials | C and A passives | Ultimate from C |
| --- | --- | --- | --- |
| Nobody | Reserved for 007C | Reserved for 007C | — |
| Puddle | Water Glob `glob` throws a splash. Third special reserved. | Reserved for 007C | Flash Flood `flash_flood` is a steerable ground wave. |
| Rat | Filthy Trail `filthy_trail` lays poison pools. Plague Bomb `plague_bomb` releases a lingering cloud. | Contamination `contamination` spreads poison on a kill. Dirty Fighter `dirty_fighter` boosts damage against afflicted foes. | Infestation `infestation` sends out biting rats. |
| Clown | Punchline `punchline` lures enemies to an explosive decoy. Balloon Trouble `balloon_trouble` attaches a delayed explosion. | Practical Joke `practical_joke` may repeat a trap. Comedy of Errors `comedy_errors` boosts critical chance after a successful dodge. | The Grand Finale `grand_finale` rains confetti, props and balloons. |
| Mole | Sinkhole `sinkhole` pulls targets. Fault Line `fault_line` sends traveling eruptions. | Aftershock `aftershock` adds periodic tremors. Seismic Awareness `seismic_awareness` senses nearby unaware foes and deals extra damage to them. | Underground Uprising `underground_uprising` erupts across the ground. |
| Magician | Rabbit Rally `rabbit_rally` buffs summon movement, attack rate and damage. The Big Bunny `big_bunny` charges and slams. | Strength in Numbers `strength_numbers` scales with summon count. Parting Gift `parting_gift` explodes when an enemy defeats a bunny. | The Great Rabbitastrophe `rabbitastrophe` adds a temporary army. |

The existing `seam`, `skate`, `lining`, `eddy`, `stitch`, and `stillwater` passive IDs remain available through legacy Nobody and Puddle mastery. RPG and art additions for those kits stay in 007C.

## Exploration and combat

The four new interactions are in the arrival clearing. Rat uses the drain west of the central path. Clown sends a decoy onto a plate east of the book. Mole senses a tunnel between the sign and the rock while underground, and can emerge early with another dodge or with Surprise Excavation in combat. Magician sends a bunny through a small relay southeast of the rock. These authored points award a single discovery and keep dungeon encounter gates, physical walls and the pond crossing restriction in effect.

Character profiles bind movement, sprite and native attack kit. `resources/characters/order.gd` stores the kit, move geometry, cooldowns, status settings, hunt bounds, passive chances and charge tuning. `scripts/combat/fighter.gd` owns attack timing, hit deduplication, player input integration, immunity and charge. `scripts/combat/order_field.gd` resolves poison, marks, effects, independent minion movement, targeting and lifecycle. Shared abilities keep their mechanics and pick up the equipped guest's accent color.

Earn ultimate charge with combat hits and kills, and with poison, traps, ambushes, summons or Puddle's flowing combat movement and dodges. X spends a full meter. Taking damage leaves it intact. Secondary explosions and temporary ultimate summons do not earn general charge. Signature charging has a timed limit. Bunnies follow their owner and favor marked enemies. Enemies can hit them with melee, projectiles and Gardener attacks. Persistent Hat Trick and giant bunnies keep remaining life and HP at dungeon room transitions, while transients expire with their room. Caps, timed effects and secondary-hit restrictions prevent recursion.
