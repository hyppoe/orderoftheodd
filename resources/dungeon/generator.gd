extends RefCounted
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Roots = preload("res://resources/dungeon/roots.gd")

const BRANCHES = ["chimes", "tin", "box", "accountant", "lost"]
const PROPS = {
	"box":{"title":"The Unhelpful Box","type":"strange","props":[["box",320,198]]},
	"accountant":{"title":"The Root Accountant","type":"strange","props":[["accountant",320,187]]},
	"garden":{"title":"The Gardener","type":"boss"}
}
const FIGHTS = ["nest","spores","mill"]
const COST = {"grub":1,"spore":2,"stump":3}
const FORMATIONS = [
	[["grub",158,165],["grub",375,151],["grub",472,245],["grub",218,243]],
	[["spore",139,257],["spore",467,160],["grub",337,247]],
	[["stump",338,160],["grub",176,230],["spore",488,245]],
	[["spore",155,151],["grub",302,226],["grub",449,232],["spore",515,151]]
]
const COVER = {
	"nest":[["shelfroot",233,183],["shelfroot",430,216]],
	"spores":[["shelfroot",213,228],["shelfroot",415,176]],
	"mill":[["shelfroot",267,247],["shelfroot",389,150]]
}
const BUDGETS = [[3],[4],[5],[5,4],[6,4],[6,6]]

static func generate(seed_value: int,tier := "standard") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tune: Dictionary = Difficulty.TIERS[tier]
	var rooms = Roots.templates()
	for key in PROPS:
		rooms[key] = PROPS[key].duplicate(true)
		rooms[key].merge({"size":Roots.DIM,"bounds":Roots.BOUNDS,"ports":Roots.PORTS,"art":key,"wave":[],"props":[]})
	var templates = rooms
	rooms = {}
	var links: Array = []
	var side = -1 if rng.randi_range(0,1)==0 else 1
	var cells := {
		"hall":Vector2(0,0),"nest":Vector2(0,-1),"lamp":Vector2(0,-2),
		"spores":Vector2(0,-3),"ridge":Vector2(side,-2),"under":Vector2(side,-3),
		"bridge":Vector2(side,-4),"mill":Vector2(0,-4),"refuge":Vector2(0,-5),"hollow":Vector2(0,-6),
		"gate":Vector2(0,-7),"garden":Vector2(0,-8)
	}
	var forms = shuffled(FIGHTS,rng)
	var kinds := {"hall":"hall","lamp":"lamp","refuge":"lamp","bridge":"gate","gate":"gate","garden":"garden"}
	var combat_ids = ["nest","spores","ridge","under","mill","hollow"]
	for i in combat_ids.size():
		kinds[combat_ids[i]] = forms[(i if i<3 else i+1)%forms.size()]
	for key in cells:
		var sample = kinds[key]
		rooms[key] = templates[sample].duplicate(true)
		rooms[key].cell = cells[key]
		if key in combat_ids:
			var level = combat_ids.find(key)
			var room = rooms[key]
			room.type = "combat" if level<4 else "hard"
			room.props = COVER[sample].duplicate(true)
			room.waves = []
			for budget in BUDGETS[level]:
				room.waves.append(wave(rng,budget+tune.budget,room.props))
			for extra in mini(tune.waves,1+int(level>=3)):
				room.waves.append(wave(rng,4+tune.budget+extra,room.props))
			room.wave = room.waves[0]
	rooms.nest.title = "Grub Nursery"
	rooms.refuge.title = "A Little Dark"
	rooms.ridge.title = "Bent Passage"
	rooms.under.title = "Under the Bark"
	rooms.hollow.title = "The Last Tangle"
	rooms.bridge.title = "Under the Rake"
	rooms.bridge.type = "rest"
	rooms.bridge.props = [["lampstand",421,197]]
	rooms.bridge.recovery = 2
	var route = ["hall","nest","lamp","spores","mill","refuge","hollow","gate","garden"]
	for i in range(1,route.size()):
		links.append([route[i-1],route[i]])
	links.append_array([["lamp","ridge"],["ridge","under"],["under","bridge"],["bridge","mill"]])
	var sockets = shuffled([
		["nest",Vector2(-side,0)],["lamp",Vector2(-side,0)],["refuge",Vector2(side,0)],
		["refuge",Vector2(-side,0)],["gate",Vector2(-side,0)],["gate",Vector2(side,0)],
		["hollow",Vector2(-side,0)],["mill",Vector2(-side,0)]
	],rng)
	for i in BRANCHES.size():
		var id = BRANCHES[i]
		var socket = sockets[i]
		rooms[id] = templates[id].duplicate(true)
		rooms[id].cell = cells[socket[0]]+socket[1]
		links.append([socket[0],id,"hidden" if id=="lost" else ""])
	rooms.gate.props = [["rake",454,149]]
	rooms.tin.reward.amount = rng.randi_range(3,5)
	rooms.gate.merchant_hook = true
	return {"rooms":rooms,"links":links}

static func shuffled(values: Array,rng: RandomNumberGenerator) -> Array:
	var result = values.duplicate()
	for i in range(result.size()-1,0,-1):
		var j = rng.randi_range(0,i)
		var value = result[j]
		result[j] = result[i]
		result[i] = value
	return result

static func block(row: Array) -> Rect2:
	return Rect2(Vector2(row[1]-26,row[2]-20),Vector2(52,20))

static func wave(rng: RandomNumberGenerator,budget: int,props: Array) -> Array:
	var result := []
	var picks = shuffled(FORMATIONS,rng)
	for formation in picks:
		for slot in formation:
			if COST[slot[0]]>budget:continue
			var p := Vector2(slot[1]+rng.randi_range(-12,12),slot[2]+rng.randi_range(-7,7))
			var valid := true
			for prop in props:
				if block(prop).grow(25).has_point(p):valid = false
			for spawn in result:
				if p.distance_to(Vector2(spawn[1],spawn[2]))<52:valid = false
			if not valid:continue
			result.append([slot[0],p.x,p.y])
			budget -= COST[slot[0]]
			if budget==0:return result
	return result

static func validate(layout: Dictionary) -> bool:
	var rooms: Dictionary = layout.rooms
	var cells := {}
	var edges := {}
	for id in rooms:
		var room = rooms[id]
		if cells.has(room.cell) or not Rect2(Vector2.ZERO,room.size).encloses(room.bounds):return false
		cells[room.cell] = id
		edges[id] = {}
		for encounter in room.get("waves",[]):
			if encounter.is_empty():return false
			for spawn in encounter:
				if not room.bounds.grow(-24).has_point(Vector2(spawn[1],spawn[2])):return false
	for link in layout.links:
		if not rooms.has(link[0]) or not rooms.has(link[1]):return false
		var a = rooms[link[0]]
		var b = rooms[link[1]]
		var d: Vector2 = b.cell-a.cell
		if not a.ports.has(d) or not b.ports.has(-d):return false
		if edges[link[0]].has(d) or edges[link[1]].has(-d):return false
		edges[link[0]][d] = link[1]
		edges[link[1]][-d] = link[0]
	if edges.hall.has(Vector2.DOWN):return false
	edges.hall[Vector2.DOWN] = "outside"
	for id in rooms:
		if not walkable(rooms[id],edges[id].keys()):return false
		if id in BRANCHES and edges[id].size()!=1:return false
	var seen := {"hall":true}
	var queue := ["hall"]
	while not queue.is_empty():
		var id = queue.pop_back()
		for next in edges[id].values():
			if next=="outside" or next in BRANCHES or seen.has(next):continue
			seen[next] = true
			queue.append(next)
	return seen.has("garden") and seen.size()==rooms.size()-BRANCHES.size()

static func walkable(room: Dictionary,dirs: Array) -> bool:
	var targets := []
	var area: Rect2 = room.bounds.grow(-13)
	for dir in dirs:
		var p: Vector2 = room.ports[dir]-dir*49
		if not area.has_point(p):return false
		targets.append(Vector2i(((p-area.position)/12).round()))
	if targets.is_empty():return false
	var seen := {}
	var queue := [targets[0]]
	var last := Vector2i((area.size/12).floor())
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		if seen.has(cell) or cell.x<0 or cell.y<0 or cell.x>last.x or cell.y>last.y:continue
		var p = area.position+Vector2(cell)*12
		var free := true
		for prop in room.props:
			if block(prop).grow(14).has_point(p):free = false
		if not free:continue
		seen[cell] = true
		for step in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			queue.append(cell+step)
		var connected := true
		for target in targets:
			if not seen.has(target):connected = false
		if connected:return true
	return false

