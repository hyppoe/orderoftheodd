# Dungeon blueprint

Approved in 009A. **Contains spoilers; never ship this file or its secret names in player-facing content.** M main, O optional, S secret. Registry: `resources/world/dungeons.gd` (IDs, region, kind, implemented). Reward rules: [progression](PROGRESSION_BLUEPRINT.md).

**Implemented:** Rotten Roots only. Everything else is planned content.

## Standards
- 30 major dungeons: 15 main, 9 optional, 6 secret, plus handcrafted mini-dungeons.
- Hybrid generation: handcrafted rooms, puzzles, bosses, art and narrative encounters; procedural connections, enemy compositions, rewards, optional encounters and some hazards.
- Target length: mini 2–5 min; early 8–12; mid 10–18; late 15–25; final storyline 25–35.
- Every major dungeon has a unique signature mechanic and boss.
- Higher difficulties change behaviour and mechanics, not only statistics.

## Discarded Woods
### 01. Rotten Roots (M) · `rotten_roots`
Living roots, abandoned underground garden, changing pathways.
- Enemies: Thornlings, Rotten Sprouts, Root Crawlers, Seed Spitters.
- Boss: The Gardener, a giant obsessive gardening glove.

### 02. The Overgrown Conservatory (M) · `overgrown_conservatory`
Shattered greenhouse; manipulate sunlight, plant growth and poison.
- Enemies: Venus Biters, Pollen Wisps, Walking Flowerpots, Vine Stranglers.
- Boss: Mother Bloom, a giant flower inside a watering can that consumes vegetation to evolve.

### 03. Beneath the Mushrooms (O) · `beneath_mushrooms`
Bioluminescent fungal civilization; spores alter movement, visibility and behavior.
- Enemies: Sporelings, Mushroom Knights, Fungal Mimics, Puffballs.
- Boss: The Spore King, a crowned mushroom controlling its colony.

## The Dustlands
### 04. The Buried Kingdom (M) · `buried_kingdom`
Buried civilization; redirect sand to uncover rooms.
- Enemies: Sand Soldiers, Scarabs, Broken Sentinels, Dust Spirits.
- Boss: The Forgotten Pharaoh, an animated empty sarcophagus.

### 05. The Wandering Ruins (O) · `wandering_ruins`
Sandstorms rearrange structures and pathways.
- Enemies: Dust Devils, Sand Hoppers, Torn Banners, Burrowing Worms.
- Boss: The Drifter, a living tumbleweed gathering discarded objects.

### 06. Tomb of the Nameless (O) · `tomb_nameless`
Erased inscriptions; reconstruct symbols and forgotten names.
- Enemies: Hollow Mummies, Cursed Tablets, Tomb Beetles, Nameless Spirits.
- Boss: The Unnamed, a faceless statue imitating player abilities.

## The Rustworks
### 07. The Assembly Line (M) · `assembly_line`
Malfunctioning factory; conveyors, presses and controllable production lines.
- Enemies: Defective Robots, Mechanical Arms, Walking Bolts, Assembly Drones.
- Boss: The Foreman, a supervisor assembling enemies during combat.

### 08. The Ironheart Foundry (M) · `ironheart_foundry`
Industrial furnace; manipulate temperature and molten metal.
- Enemies: Slag Monsters, Furnace Imps, Iron Golems, Molten Crawlers.
- Boss: The Ironheart, a furnace that reforges its armor.

### 09. Scrapyard Symphony (O) · `scrapyard_symphony`
Musical junkyard; rhythmic puzzles and synchronized hazards.
- Enemies: Broken Speakers, Cymbal Crawlers, Radio Spirits, Drum Bots.
- Boss: The Conductor, a mechanical orchestra conductor.

### 10. The Null Reactor (S) · `rustworks_secret`
Experimental facility; unstable energy alters gravity, movement and abilities.
- Enemies: Glitched Machines, Energy Anomalies, Failed Experiments, Null Drones.
- Boss: Prototype Zero, an unfinished self-reconstructing machine.

## Broken Carnival
### 11. The Painted Stage (M) · `painted_stage`
Endless theatrical performance; scenery transforms between acts.
- Enemies: Marionettes, Maskers, Jesterlings, Living Props.
- Boss: The Director, a masked theatrical showman.

### 12. Hall of Mirrors (M) · `hall_mirrors`
Distorted funhouse; false pathways, reversed rooms and duplicated enemies.
- Enemies: Mirror Mimics, Glass Spiders, False Reflections, Shattered Masks.
- Boss: The Other You, a reflection adapting to character switching.

### 13. Carnival of Odds (O) · `carnival_odds`
Rigged attractions; skill games and optional risk-reward challenges.
- Enemies: Rubber Ducks, Balloon Beasts, Prize Puppets, Popcorn Swarms.
- Boss: Jackpot, a prize machine with reel-dependent attacks.

### 14. Behind the Curtain (S) · `carnival_secret`
Hidden backstage; manipulate ropes, lighting and scenery.
- Enemies: Unfinished Puppets, Shadow Performers, Tangled Strings, Abandoned Costumes.
- Boss: The Puppeteer, controlling enormous marionettes from above.

## Forgotten Sea
### 15. The Tideclock Reef (M) · `tideclock_reef`
Underwater tidal mechanism; changing water levels.
- Enemies: Clockfish, Reeflings, Anchor Crabs, Tide Spirits.
- Boss: The Drowned Warden, a mechanical diver controlling tides.

### 16. The Drowned Palace (M) · `drowned_palace`
Submerged royal palace; currents and pressure mechanisms.
- Enemies: Coral Knights, Jellyfish Guards, Shell Archers, Eel Spirits.
- Boss: The Pearl Queen, a royal oyster commanding coral formations.

### 17. The Ship That Never Sailed (O) · `ship_never_sailed`
Impossible shipwreck; tilting compartments, moving cargo and flooding.
- Enemies: Ghost Sailors, Living Anchors, Cannon Crabs, Rope Serpents.
- Boss: Captain Driftwood, constructed from his own ship.

### 18. The Abyssal Library (S) · `sea_secret`
Submerged archive; floating memories and darkness.
- Enemies: Ink Eels, Drowned Books, Lantern Fish, Memory Leeches.
- Boss: The Archivist Below, an octopus wielding eight forgotten books.

## Forgotten Frost
### 19. Frostfire Keep (M) · `frostfire_keep`
Frozen fortress; transfer heat between rooms.
- Enemies: Frost Knights, Ember Imps, Ice Golems, Frozen Furnaces.
- Boss: The Winter Furnace, a boiler encased in ice.

### 20. The Silent Observatory (M) · `silent_observatory`
Mountain observatory; align impossible constellations and manipulate gravity.
- Enemies: Star Wisps, Frozen Telescopes, Celestial Moths, Astral Sentinels.
- Boss: The Stargazer, a living telescope controlling celestial bodies.

### 21. The Village Beneath the Ice (O) · `village_ice`
Preserved settlement; temporarily thaw inhabitants and mechanisms.
- Enemies: Snow Dolls, Frozen Toys, Ice Hounds, Frost Spirits.
- Boss: The Snowmaker, a snow globe preserving its miniature village.

### 22. The Hollow Glacier (S) · `frost_secret`
Ancient frozen cavern; sound and vibration fracture ice.
- Enemies: Crystal Crawlers, Echo Bats, Frozen Skeletons, Ancient Ice Beasts.
- Boss: The Pale Antler, a skeletal deer fracturing the glacier.

## The Paperwilds
### 23. The Unfinished Story (M) · `unfinished_story`
Incomplete storybook; rewriting words transforms rooms.
- Enemies: Paper Knights, Living Letters, Ink Hounds, Walking Books.
- Boss: The Unwritten King, whose powers depend on written descriptions.

### 24. The Painted Vault (M) · `painted_vault`
Living illustrations; enter paintings and manipulate their contents.
- Enemies: Inklings, Erasers, Paint Slimes, Doodle Beasts.
- Boss: The Storyteller, rewriting the arena and attacks.

### 25. The Folded Kingdom (O) · `folded_kingdom`
Origami civilization; fold and unfold environments.
- Enemies: Origami Cranes, Paper Dragons, Folded Soldiers, Scissor Crawlers.
- Boss: The Thousandfold, paper transforming into increasingly complex creatures.

### 26. The Blank Page (S) · `paper_secret`
Unfinished dimension; invisible boundaries, temporary drawings and erased objects.
- Enemies: Unfinished Sketches, Erased Creatures, Ink Shadows, Missing Shapes.
- Boss: The Eraser, removing arena sections and temporarily disabling abilities.

## The Last Hours
### 27. The Endless Minute (M) · `endless_minute`
Repeating clockwork city; localized environmental resets.
- Enemies: Clockwork Soldiers, Time Wisps, Pendulum Knights, Repeating Shadows.
- Boss: The Timekeeper, a grandfather clock manipulating battlefield time.

### 28. The Last Second (M, final storyline dungeon) · `hours_finale`
Collapsing realities; time manipulation and combined previous dungeon mechanics.
- Enemies: Forgotten Guardians, Temporal Beasts, Memory Fragments, Clockwork Revenants.
- Boss: The Collector, our raccoon antagonist with tangled junk and a supernatural watch.

### 29. The City That Was (O) · `city_that_was`
Historical Nowhere; switch between past and present.
- Enemies: Forgotten Residents, Temporal Guards, Living Memories, Hollow Merchants.
- Boss: The Last Resident, refusing to accept the loss of their city.

### 30. The Hour That Never Existed (S) · `hours_secret`
Dimension outside time; impossible geography, contradictions and interconnected hidden puzzles.
- Enemies: Paradoxes, Missing Seconds, Unremembered Creatures, Fractured Selves.
- Boss: The Witness, remembering events that never happened.

## Unresolved
- Rotten Roots ships today with grubs, spores and stumps. The roster above is a future target; the existing implementation is preserved as instructed.
- Signature mechanics are one-line themes; each needs its own design before building.
- Secret dungeons use neutral registry IDs so builds do not reveal their names.
