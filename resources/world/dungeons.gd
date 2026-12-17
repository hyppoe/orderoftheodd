extends RefCounted
# The thirty planned dungeons. IDs are stored in Star reward keys: never rename one.
# Names, bosses and themes live in docs/DUNGEON_BLUEPRINT.md, which is not exported.
# Columns: region, kind (main, optional, secret), implemented.
const LIST := {
	"rotten_roots":["discarded_woods","main",true],
	"overgrown_conservatory":["discarded_woods","main",true],
	"beneath_mushrooms":["discarded_woods","optional",true],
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

# How each built descent speaks about itself.
const STYLE := {
	"rotten_roots":{"met":"gardener.met","story":["The Gardener","You're not supposed to grow there."],"boss":"The Gardener",
		"leave":"Leave these roots?","won":"The roots can grow","lost":"Taken by the roots","trophy":"Found a living sprout",
		"cleared":"The roots loosen","more":"More under the roots","hints":{}},
	"overgrown_conservatory":{"met":"bloom.met","story":["Mother Bloom","Little seed. You have come up in the wrong bed."],"boss":"Mother Bloom",
		"leave":"Leave the glasshouse?","won":"The glass lets light in","lost":"Taken into the beds","trophy":"Found a seed with a name on it",
		"cleared":"The leaves draw back","more":"Something else is sprouting",
		"hints":{"standard":"Daylight and poisonous growth.","challenging":"Mixed company and shorter attack gaps.",
			"severe":"Reinforcements and wider growth.","nightmare":"Harrying monsters and doubled growth.",
			"peculiar":"Extra waves, rushing monsters and a restless Bloom."}},
	"beneath_mushrooms":{"met":"king.met","story":["The Spore King","Hush. The others are still remembering you."],"boss":"The Spore King",
		"leave":"Leave the hollow?","won":"The colony falls quiet","lost":"Kept by the colony","trophy":"Found a light that stayed lit",
		"cleared":"The spores settle","more":"The colony stirs",
		"hints":{"standard":"Drifting spores and failing sight.","challenging":"Mixed company and shorter attack gaps.",
			"severe":"Reinforcements and hunting spores.","nightmare":"Spores that follow, a swifter colony.",
			"peculiar":"Extra waves, thick clouds and a restless King."}}
}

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
