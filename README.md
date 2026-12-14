# Order of the Odd

[005A art review](docs/PROMPT_005A_REPORT.md) · [Open the before-and-after viewer locally](docs/005A_REVIEW.html)

Open Godot 4.8 stable, import `C:\Game Dev\Order of the Od\project.godot`, open the project and press F5. Or launch directly from PowerShell in this directory.

```powershell
& 'C:\Tools\Godot_v4.8-stable_win64.exe' --path .
```

Choose Play and one of three journey slots. A new journey starts with Nobody. Reach D, then invite Rat or Puddle through The Odd. Head north between the trees and follow the dirt trail to Crooked Crossroads. Take the east road under the pennants to Nowhere. Press E near doors, residents and objects. Use The Odd or the bed at the inn south of the square to change guests. Use E at the bottom of each room to leave. Each slot keeps its discoveries, map, progression and overworld state across sessions.

For Rotten Roots, follow the north fork from Crooked Crossroads past the Stump. Press E at the tangled entrance to select a difficulty and start a fresh seeded run. A first clear unlocks the next difficulty and awards bonus Scraps and a Star. Use E at room exits and inspect anything strange. Fights offer a choice of three temporary curios. Use arrows and Enter or click to take one. Press I to check your pockets. Follow the branches to Neat Rows and face The Gardener.

Leave through The Landing or press Escape then E to abandon a run. Press F5 to suspend to the title and resume later from the entrance of the current room. The run summary returns you to Nowhere after victory, defeat or abandonment. Victory keeps the full run purse, defeat keeps 30%, and abandonment keeps 20%. Curios last for the duration of the run.

[005B implementation and test report](docs/PROMPT_005B_REPORT.md) · [Dungeon screenshots](tests/005b/)

Press P outside combat to open The Odd, review milestones, mastery and Accomplishments, and switch ability loadouts. Visit Brass in the Nowhere Workshop to spend Scraps. Stars count toward progression requirements. Each guest earns their own Mastery Points from challenges. [Current progression guide](docs/PROGRESSION.md) · [Playable guests](docs/CHARACTERS.md) · [007A completion report](docs/PROMPT_007A_REPORT.md)

For combat practice, head east below the book and press E near the arrow with the red ribbon. The first target in the grove is a practice dummy. Continue east for the Grub, Sporeling, Stump and mixed encounter. Return at the west arrow. R restores the entire training area and returns you to its entrance.

| Input | Action |
| --- | --- |
| WASD or arrows, Shift | Move, sprint |
| Mouse, left click | Aim, basic attack. Tap repeatedly to chain Nobody's punches |
| Right click | Permanent signature special |
| Q | First interchangeable special after rank D |
| Space | Dodge in dangerous areas, confirm in menus or advance dialogue |
| E | Inspect, use a path or open the exit confirmation while paused |
| Enter | Confirm, reveal, advance or resume |
| Escape | Close dialogue, pause, resume or go back |
| M | Toggle the local map and pause play |
| I | Open or close the run's curio inventory |
| P | Open or close the progression journal |
| F | Second interchangeable special after rank B |

| X | Activate a full ultimate meter after rank C for guests with an ultimate |

| Backtick | Open the isolated developer sandbox in debug builds |
| WASD or arrows, mouse drag | Pan the open map |
| Wheel or minus and equals | Zoom |
| C | Recenter the open map |
| F5 | Suspend an active Rotten Roots run to the title |
| F11 | Toggle fullscreen |

Audio playback is temporarily muted for Prompt 007A. Settings last for this session. Change minimap visibility, size, opacity and map motion from Settings. Motion FX controls moving text, camera shake and impact particle density. The original clearing stays peaceful. Combat controls activate in the training grove and dangerous stretches of forest, as well as Rotten Roots. Nowhere is safe.

Read AGENTS.md first. [Region diagram and exploration notes](docs/PROMPT_003_REPORT.md) · [Regional screenshots](tests/region/) · [Combat notes, balance and tests](docs/PROMPT_002_REPORT.md) · [Foundation archive](docs/PROMPT_001_REPORT.md) · [Character studies](assets/characters/studies/) · [Gameplay captures](tests/combat/)

## Reference kit

SETUP_REFERENCES.bat and the download scripts relate only to reference collection. Running the game is offline and requires no reference downloads. Keep references, private docs, art sources, studies and tests outside exports.

