# World blueprint

Approved in Prompt 009A. Companion documents: [Nowhere](NOWHERE_BLUEPRINT.md) · [dungeons](DUNGEON_BLUEPRINT.md) · [progression](PROGRESSION_BLUEPRINT.md) · [narrative](NARRATIVE_BIBLE.md) (spoilers) · [lore](LORE_BIBLE.md) (spoilers) · [art](ART_DIRECTION.md) · [roadmap](DEVELOPMENT_ROADMAP.md).

## Canon: the shape of the world
The permanent world is one continuous, interconnected overworld: handcrafted geography, physical dungeon entrances, organic boundaries, branching paths, natural obstacles, character-specific shortcuts and persistent discoveries.

The creative authority for geography and atmosphere is `references/World map/Order of the Odd_ World Map.png`. It is a concept, **not** a literal playable scale. Nowhere sits south; The Last Hours north; Discarded Woods and The Rustworks west; The Dustlands and Forgotten Sea east; Broken Carnival centre; Forgotten Frost north-west; The Paperwilds north-east.

## Design targets
- Modular region scenes, stable data-driven IDs, coherent transitions, only the current region loaded.
- No disconnected rectangular levels, no level-select menus, no automatic enemy scaling.
- Branching progression through Stars, natural obstacles, story prerequisites and environmental abilities, with intentional sequence breaking later.

## Regions

| Region | ID | Stars to enter |
|---|---|---:|
| Nowhere | `nowhere` | 0 |
| Discarded Woods | `discarded_woods` | 0 |
| The Dustlands | `dustlands` | 8 |
| The Rustworks | `rustworks` | 15 |
| Broken Carnival | `broken_carnival` | 15 |
| Forgotten Sea | `forgotten_sea` | 25 |
| Forgotten Frost | `forgotten_frost` | 38 |
| The Paperwilds | `paperwilds` | 50 |
| The Last Hours | `last_hours` | 75 |

Passages: Nowhere–Discarded Woods, Nowhere–Dustlands, Discarded Woods–Rustworks, Discarded Woods–Broken Carnival, Dustlands–Forgotten Sea, Rustworks–Forgotten Frost, Rustworks–Broken Carnival, Broken Carnival–Forgotten Sea, Broken Carnival–Paperwilds, Forgotten Sea–Paperwilds, Forgotten Frost–Last Hours, Paperwilds–Last Hours.

## The Forgotten Beginning (legacy prototype overworld)
The prototype overworld (the Discarded Woods, its village, pond, grove and interiors) is preserved with its geography and artwork. Narratively it is an extremely hidden historical place: an erased version of The Odd, provisionally **The Forgotten Beginning**. Its secret entrance is **not** designed or implemented.

- Registered as `forgotten_beginning`; its saved scene IDs are `Regions.LEGACY_SCENES`.
- Code and art: `scripts/region/`, `resources/region/`, `assets/region/`, `art_source/{woods,region,world,sites,rooms,ground}.py`. Treat its geography as frozen; build new regions beside it, not on it.
- Developer access: console `/teleport forgotten` (also `clearing`, `grove`, `inn`, `workshop`, `roots`).
- Recovery: Git tag `legacy/prototype-overworld`.

## Implemented (009A)
- `resources/world/regions.gd`: region definitions, passages, Star requirements, optional story or ability gates (none authored), and `breach.<a>.<b>` facts for later sequence breaking. A region once reached stays open (`region.<id>` fact).
- Content contract `scripts/world/region_content.gd`: `bounds`, `Depth`, `Arrivals/<id>` markers, `Exits` with `region_exit.gd`.
- Host `scripts/world/region_host.gd`: screen and save IDs are `region/<id>/<arrival>`.
- Nowhere is the first permanent region (009B); `Regions.START` is `nowhere`. A region may name its own `host` script (`scripts/world/nowhere_host.gd`), which holds doors, keepers, puzzles and the map data.

## To add a region (009B onward)
1. Author `scenes/regions/<id>.tscn` with the content contract; keep positions within ±5000 (save validation).
2. Set its `scene` path in `regions.gd`.
3. Give it a host script only if it needs field interactions; fixtures and plain regions use `region_host.gd`.

## Future content and unresolved
- Fast travel (Lost Doorways), mini-dungeons, side quests, overworld puzzles: not built.
- A world-scale map: the atlas draws the city, the prototype and dungeons, not the joined regions.
