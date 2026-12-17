extends RefCounted
# The thirty planned dungeons. IDs are stored in Star reward keys: never rename one.
# Names, bosses and themes live in docs/DUNGEON_BLUEPRINT.md, which is not exported.
# Columns: region, kind (main, optional, secret), implemented.
const LIST := {
	"rotten_roots":["discarded_woods","main",true],
	"overgrown_conservatory":["discarded_woods","main",false],
	"beneath_mushrooms":["discarded_woods","optional",false],
	"buried_kingdom":["dustlands","main",false],
	"wandering_ruins":["dustlands","optional",false],
	"tomb_nameless":["dustlands","optional",false],
	"assembly_line":["rustworks","main",false],
	"ironheart_foundry":["rustworks","main",false],
	"scrapyard_symphony":["rustworks","optional",false],
	"rustworks_secret":["rustworks","secret",false],
	"painted_stage":["broken_carnival","main",false],
	"hall_mirrors":["broken_carnival","main",false],
	"carnival_odds":["broken_carnival","optional",false],
	"carnival_secret":["broken_carnival","secret",false],
	"tideclock_reef":["forgotten_sea","main",false],
	"drowned_palace":["forgotten_sea","main",false],
	"ship_never_sailed":["forgotten_sea","optional",false],
	"sea_secret":["forgotten_sea","secret",false],
	"frostfire_keep":["forgotten_frost","main",false],
	"silent_observatory":["forgotten_frost","main",false],
	"village_ice":["forgotten_frost","optional",false],
	"frost_secret":["forgotten_frost","secret",false],
	"unfinished_story":["paperwilds","main",false],
	"painted_vault":["paperwilds","main",false],
	"folded_kingdom":["paperwilds","optional",false],
	"paper_secret":["paperwilds","secret",false],
	"endless_minute":["last_hours","main",false],
	"hours_finale":["last_hours","main",false],
	"city_that_was":["last_hours","optional",false],
	"hours_secret":["last_hours","secret",false]
}

# What the journal records when a dungeon's boss falls. Never rename.
const BOSS_FACTS := {"rotten_roots":"roots.gardener","overgrown_conservatory":"conservatory.mother_bloom","beneath_mushrooms":"mushrooms.spore_king"}
const NAMES := {"rotten_roots":"Rotten Roots","overgrown_conservatory":"The Overgrown Conservatory","beneath_mushrooms":"Beneath the Mushrooms"}

static func boss_fact(id: String) -> String:
	return BOSS_FACTS.get(id,"boss."+id)

static func region_of(id: String) -> String:
	return LIST[id][0] if LIST.has(id) else ""

static func kind(id: String) -> String:
	return LIST[id][1] if LIST.has(id) else ""

static func implemented(id: String) -> bool:
	return LIST.has(id) and LIST[id][2]

static func in_region(region: String) -> Array:
	return LIST.keys().filter(func(id):return LIST[id][0]==region)

# Stars already taken from one dungeon, out of eight.
static func stars_taken(id: String,ledger: Dictionary) -> int:
	var total := 0
	var values: Dictionary = load("res://resources/progression/stars.gd").TIERS
	for tier in values:
		if ledger.has("dungeon/%s/%s" % [id,tier]):total += values[tier]
	return total
