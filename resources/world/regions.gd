extends RefCounted
# Region definitions and how they join. IDs are stored in saves: never rename one.
# See docs/WORLD_BLUEPRINT.md. A region is playable once it has a content scene.

# Where a new journey begins.
const START := "nowhere"

const REGIONS := {
	"nowhere":{"name":"Nowhere","stars":0,"scene":"res://scenes/regions/nowhere.tscn","host":"res://scripts/world/nowhere_host.gd"},
	"discarded_woods":{"name":"Discarded Woods","stars":0,"scene":"res://scenes/regions/discarded_woods.tscn","host":"res://scripts/world/wilds_host.gd"},
	"dustlands":{"name":"The Dustlands","stars":8,"scene":""},
	"rustworks":{"name":"The Rustworks","stars":15,"scene":""},
	"broken_carnival":{"name":"Broken Carnival","stars":15,"scene":""},
	"forgotten_sea":{"name":"Forgotten Sea","stars":25,"scene":""},
	"forgotten_frost":{"name":"Forgotten Frost","stars":38,"scene":""},
	"paperwilds":{"name":"The Paperwilds","stars":50,"scene":""},
	"last_hours":{"name":"The Last Hours","stars":75,"scene":""},
	# The preserved prototype overworld. Developer access only once the new world opens.
	"forgotten_beginning":{"name":"The Forgotten Beginning","stars":0,"scene":"","legacy":true,"hidden":true}
}

const CONNECTIONS := [
	["nowhere","discarded_woods"],["nowhere","dustlands"],
	["discarded_woods","rustworks"],["discarded_woods","broken_carnival"],
	["dustlands","forgotten_sea"],["rustworks","forgotten_frost"],["rustworks","broken_carnival"],
	["broken_carnival","forgotten_sea"],["broken_carnival","paperwilds"],["forgotten_sea","paperwilds"],
	["forgotten_frost","last_hours"],["paperwilds","last_hours"]
]

# Extra conditions for one passage, keyed "a>b" with the two IDs in the order above:
# {"facts":[...]} for story, {"ability":"tag"} for an environmental capability. None are authored yet.
const GATES := {}

# Legacy overworld scene IDs as main.gd and saves know them.
const LEGACY_SCENES := ["woods","surface","grove","return","room/kettle","room/inn","room/library","room/shop","room/workshop"]

# Tests point a region at a fixture scene here; the game never writes it.
static var fixtures := {}

static func scene_path(id: String) -> String:
	if fixtures.has(id):return fixtures[id]
	return REGIONS.get(id,{}).get("scene","")

# The script that runs a region; test fixtures always use the plain host.
static func host(id: String) -> String:
	if fixtures.has(id):return "res://scripts/world/region_host.gd"
	return REGIONS.get(id,{}).get("host","res://scripts/world/region_host.gd")

static func built(id: String) -> bool:
	return not scene_path(id).is_empty()

static func neighbors(id: String) -> Array:
	var found := []
	for link in CONNECTIONS:
		if id in link:found.append(link[1-link.find(id)])
	return found

static func gate(from: String,to: String) -> Dictionary:
	return GATES.get(from+">"+to,GATES.get(to+">"+from,{}))

# Why the passage is shut, or empty when it is open. A region already reached stays open,
# and a "breach.<a>.<b>" fact lets a later secret route ignore the normal requirement.
static func refusal(from: String,to: String,progression,tags: Array = []) -> String:
	if not REGIONS.has(from) or not REGIONS.has(to) or to not in neighbors(from):return "No path leads there"
	if not built(to):return "The way is not yet made"
	if progression.facts.has("breach."+from+"."+to) or progression.facts.has("breach."+to+"."+from):return ""
	var rule := gate(from,to)
	for fact in rule.get("facts",[]):
		if not progression.facts.has(fact):return "Something is still unfinished"
	if rule.has("ability") and rule.ability not in tags:return "This shape cannot pass"
	var need: int = REGIONS[to].stars
	if progression.star_count()<need and not progression.facts.has("region."+to):return "%d Stars needed" % need
	return ""
