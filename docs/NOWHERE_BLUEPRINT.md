# Nowhere blueprint

The southern starting city and permanent home. Approved in 009A. Geometry is **009B**; functional city systems are **009C**. Creative authority: the approved Nowhere concept artwork, for 009B. The world map in `references/World map/` shows its place and mood.

**Unresolved:** no separate city concept sheet is in the repository yet. Confirm which artwork 009B should follow.

## Targets
- 15 major buildings, 20–30 residential or decorative buildings, six districts.
- 8–12 first residents, eventually 30–45.
- 60–90 seconds end to end. Functional interiors, winding streets, alleys, bridges, waterways, elevation.

## Districts (adapt exact placement to the concept in 009B)
| District | Holds |
|---|---|
| Central plaza | Town Hall, fountain, gathering spaces |
| West | Workshop, Laboratory, Training Grounds |
| East | Shops, Inn, residences |
| South | Player's Home, gardens, starting area |
| North | Archive, Clocktower, route toward Discarded Woods |
| Outskirts | Observatory, Forgotten Well, Locked House |

The Lost Doorway and Wardrobe have no assigned district yet.

## Buildings (IDs in `resources/world/buildings.gd`)
- **Functional at first:** `home`, `odd_shop`, `workshop`, `training_grounds`, `town_hall`, `lost_doorway`
- **Closed, abandoned or damaged:** `archive`, `inn`, `wardrobe`, `laboratory`, `curiosity_shop`
- **Restricted or mysterious:** `observatory`, `forgotten_well`, `locked_house`, `clocktower`

Implemented: IDs, starting state, and forward-only restoration (`restricted` → `closed` → `open`) stored as region memory flags `building.<id>.<state>`. No geometry, service or quest exists.

## Future city systems (009C, not built)
- Major buildings have fixed locations.
- Furniture, lighting, plants, trophies, collectibles, seasonal accessories and home decorations are bought or discovered; owned decorations can be previewed, placed, moved, rotated, stored and rearranged in designated spaces.
- Buildings are restored through rescued residents, quests, recovered objects and Scraps. Examples: Archive — rescue a librarian; Laboratory — recover Rustworks equipment; Wardrobe — find a Carnival tailor; Observatory — recover a telescope from Forgotten Frost; Inn — help a wandering resident settle.
- No mandatory farming, hunger, upkeep or repetitive chores.
- Lost Doorways are physically discovered fast-travel destinations with persistent activation and valid arrival points; they never bypass undiscovered progression requirements.

Restoration builds the player's investment in the world (see the narrative bible for why it matters).
