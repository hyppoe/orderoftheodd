extends RefCounted
# The Conservatory and the fungal hollow use the Roots room skeleton and rules, re-dressed
# with their own rooms, monsters, puzzle and props. The Roots generator is never touched.

const Roots = preload("res://resources/dungeon/generator.gd")
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Bestiary = preload("res://resources/world/bestiary.gd")

const THEMES := {"overgrown_conservatory":"conservatory","beneath_mushrooms":"mushrooms"}
const KINDS := {
	"overgrown_conservatory":["grub","biter","wisp","pot","strangler"],
	"beneath_mushrooms":["sporeling","sporeling","puffball","mimic","knight"]
}
const PUZZLE := {"overgrown_conservatory":["valve0","valve1","valve2"],"beneath_mushrooms":["cap0","cap1","cap2"]}
const HINTS := {"overgrown_conservatory":"Open them as the lamps count","beneath_mushrooms":"The smallest voice sings first"}
const TITLES := {
	"overgrown_conservatory":{"hall":"The Glass Porch","nest":"Seed Nursery","lamp":"The Stove Room","spores":"Forcing Beds",
		"ridge":"Broken Gallery","under":"Under the Staging","bridge":"The Potting Bench","mill":"The Pump House","refuge":"A Warm Corner",
		"hollow":"The Palm House","gate":"Neat Rows","garden":"Mother Bloom","chimes":"Shutter Wheels","tin":"Gardener's Tin",
		"box":"The Unhelpful Box","accountant":"The Botanist's Table","lost":"The Saved Seed"},
	"beneath_mushrooms":{"hall":"The Cave Mouth","nest":"The Nursery Caps","lamp":"A Still Pool","spores":"Spore Vents",
		"ridge":"Pale Gallery","under":"Under the Gills","bridge":"The Quiet Ledge","mill":"The Fallen Cap","refuge":"Banked Embers",
		"hollow":"The Colony","gate":"The Procession","garden":"The Spore Court","chimes":"The Chorus","tin":"A Forgotten Satchel",
		"box":"The Unhelpful Box","accountant":"The Listener","lost":"The Sleeper"}
}
const COVER := {"overgrown_conservatory":"planter","beneath_mushrooms":"capstool"}
const FIGHT_ART := ["nest","spores","mill"]

static func generate(seed_value: int,tier: String,dungeon: String) -> Dictionary:
	var layout: Dictionary = Roots.generate(seed_value,tier)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value ^ 40427
	var theme: String = THEMES[dungeon]
	var tune: Dictionary = Difficulty.TIERS[tier]
	var rooms: Dictionary = layout.rooms
	for id in rooms:
		var room: Dictionary = rooms[id]
		var art: String = room.art
		# Narrow passages reuse the three fighting floors.
		if art not in ["hall","nest","lamp","spores","mill","gate","chimes","tin","box","accountant","lost","garden"]:art = "nest"
		room.art = theme+"_"+art
		room.title = TITLES[dungeon][id]
		match id:
			"chimes":
				var places := Roots.shuffled([158,320,482],rng)
				if places==[158,320,482]:places = [320,482,158]
				room.props = []
				for i in 3:room.props.append([PUZZLE[dungeon][i],places[i],222])
				room.order = PUZZLE[dungeon].duplicate()
			"lost":room.props = [["seedjar" if theme=="conservatory" else "sleeper",320,210]]
			"accountant":room.props = [["potting_table" if theme=="conservatory" else "elder_cap",320,190]]
		if room.type in ["combat","hard"]:
			var level: int = ["nest","spores","ridge","under","mill","hollow"].find(id)
			var cover := []
			for prop in room.props:cover.append([COVER[dungeon] if prop[0]=="shelfroot" else prop[0],prop[1],prop[2]])
			var fixed: Array = cover+devices(theme)
			var waves := []
			for budget in Roots.BUDGETS[level]:waves.append(wave(rng,dungeon,budget+tune.budget+1,fixed,level))
			for extra in mini(tune.waves,1+int(level>=3)):waves.append(wave(rng,dungeon,5+tune.budget+extra,fixed,level))
			room.waves = waves
			room.wave = waves[0]
			room.props = fixed
		elif id=="garden":room.props = devices(theme)
	return layout

# What a guest can work during a fight.
static func devices(theme: String) -> Array:
	if theme=="conservatory":return [["sunvalve",92,148]]
	return [["glowcap",96,146],["glowcap2",548,288]]

static func wave(rng: RandomNumberGenerator,dungeon: String,budget: int,props: Array,level: int) -> Array:
	var kinds: Array = KINDS[dungeon]
	var result := []
	var slots := []
	for formation in Roots.shuffled(Roots.FORMATIONS,rng):
		for slot in formation:slots.append(Vector2(slot[1],slot[2]))
	for slot in slots:
		if result.size()>=7 or budget<1:break
		var p: Vector2 = slot+Vector2(rng.randi_range(-12,12),rng.randi_range(-7,7))
		var clear := true
		for prop in props:
			if Roots.block(prop).grow(25).has_point(p):clear = false
		for spawn in result:
			if p.distance_to(Vector2(spawn[1],spawn[2]))<52:clear = false
		if not clear:continue
		# The first rooms keep to the lesser monsters.
		var choices: Array = kinds.filter(func(k):return Bestiary.cost(k)<=budget and (level>=2 or Bestiary.cost(k)<=2))
		if choices.is_empty():break
		var kind: String = choices[rng.randi_range(0,choices.size()-1)]
		result.append([kind,p.x,p.y])
		budget -= Bestiary.cost(kind)
	return result
