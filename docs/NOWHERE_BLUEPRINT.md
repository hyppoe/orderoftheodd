# Nowhere blueprint

The southern starting city and permanent home. Approved in 009A, built in **009B**; functional city systems are **009C**. Creative authority: `references/World map/Nowhere Reference.png`; the world map beside it shows its place and mood.

Built layout: `art_source/nowhere_city.py` (positions), `art_source/nowhere.py` (regenerates art and layout data).

## Targets
- 15 major buildings, 20–30 residential or decorative buildings, six districts.
- 8–12 first residents, eventually 30–45.
- 60–90 seconds end to end. Functional interiors, winding streets, alleys, bridges, waterways, elevation.

## Districts (adapt exact placement to the concept in 009B)
| District | Holds |
|---|---|
| Central plaza | Town Hall, fountain, gathering spaces |
| West | Odd Shop, Workshop, Training Grounds |
| East | Inn, Wardrobe, Curiosity Shop, residences |
| South | Player's Home, Town Hall, Lost Doorway, gardens, arrival |
| North | Archive, Clocktower, Laboratory (north-east hill), route toward Discarded Woods |
| Outskirts | Observatory, Forgotten Well, Locked House |

Placement follows the concept where it differs from the 009A table: the Laboratory stands on the north-east hill and the Town Hall just south-east of the fountain.

## Buildings (IDs in `resources/world/buildings.gd`)
- **Functional at first:** `home`, `odd_shop`, `workshop`, `training_grounds`, `town_hall`, `lost_doorway`
- **Closed, abandoned or damaged:** `archive`, `inn`, `wardrobe`, `laboratory`, `curiosity_shop`
- **Restricted or mysterious:** `observatory`, `forgotten_well`, `locked_house`, `clocktower`

Implemented: IDs, starting state, forward-only restoration (`restricted` → `closed` → `open`) stored as region memory flags `building.<id>.<state>`, all fifteen exteriors, and interiors for Home, Odd Shop, Workshop and Town Hall. No restoration quest exists.

## Future city systems (009C, not built)
- Major buildings have fixed locations.
- Furniture, lighting, plants, trophies, collectibles, seasonal accessories and home decorations are bought or discovered; owned decorations can be previewed, placed, moved, rotated, stored and rearranged in designated spaces.
- Buildings are restored through rescued residents, quests, recovered objects and Scraps. Examples: Archive — rescue a librarian; Laboratory — recover Rustworks equipment; Wardrobe — find a Carnival tailor; Observatory — recover a telescope from Forgotten Frost; Inn — help a wandering resident settle.
- No mandatory farming, hunger, upkeep or repetitive chores.
- Lost Doorways are physically discovered fast-travel destinations with persistent activation and valid arrival points; they never bypass undiscovered progression requirements.

Restoration builds the player's investment in the world (see the narrative bible for why it matters).
