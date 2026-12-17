extends RefCounted
# Every monster added for the Discarded Woods. `base` is the older resident a risen or
# remembered copy behaves as; `cost` is what a dungeon wave pays for one; `style` picks how it
# fights. Art: art_source/beasts.py.

const Kit = preload("res://scripts/combat/kit.gd")

# hp, resistance, speed, notice, reach to begin an attack, move, radius, base, cost, style
const LIST := {
	"grub":[16,1.0,55,190,64,"bite",14,"grub",1,"melee"],
	"spore":[14,1.0,43,225,160,"spit",15,"spore",2,"spit"],
	"stump":[36,.3,32,185,81,"slam",22,"stump",3,"melee"],
	"stalker":[24,.8,66,235,82,"claw",15,"grub",2,"lunge"],
	"thornback":[34,.35,44,230,150,"charge",19,"stump",3,"charge"],
	"husk":[40,.3,36,200,56,"cleave",17,"stump",3,"guard"],
	"mire":[26,.6,58,135,104,"pounce",18,"grub",2,"ambush"],
	"mantis":[24,.8,78,250,108,"dive",15,"grub",2,"orbit"],
	"biter":[28,.4,20,210,70,"snap",17,"stump",2,"root"],
	"wisp":[13,1.0,46,240,170,"drift",13,"spore",2,"float"],
	"pot":[32,.45,46,225,140,"charge",17,"stump",3,"charge"],
	"strangler":[26,.6,40,240,142,"vine",15,"spore",3,"lash"],
	"sporeling":[10,1.0,76,220,32,"jab",11,"grub",1,"swarm"],
	"knight":[46,.25,32,200,54,"shieldbash",19,"stump",4,"guard"],
	"mimic":[30,.5,62,92,58,"chomp",17,"grub",3,"ambush"],
	"puffball":[18,.9,48,210,44,"burst_spore",15,"spore",2,"burst"],
	"seedpod":[18,0.0,0,0,0,"",15,"grub",9,"inert"],
	"hollow":[170,.12,54,330,150,"gore",28,"stump",9,"stag"]
}

static func has(kind: String) -> bool:
	return LIST.has(kind)

static func row(kind: String) -> Array:
	return LIST[kind]

static func cost(kind: String) -> int:
	return LIST[kind][8]

# The kind a corpse is remembered as; unknown kinds are kept as they are.
static func base(kind: String) -> String:
	return LIST[kind][7] if LIST.has(kind) else kind

static func kit(kind: String) -> Resource:
	var r: Array = LIST[kind]
	var stats = Kit.new()
	stats.hp = r[0]
	stats.resistance = r[1]
	stats.speed = r[2]
	stats.notice = r[3]
	stats.approach = r[4]
	stats.combo = PackedStringArray([r[5]] if r[5]!="" else [])
	stats.primary = ""
	stats.secondary = ""
	stats.evade = ""
	return stats

# Builds one monster ready to be added under an arena's Depth node.
static func spawn(arena,kind: String,at: Vector2,elite := false) -> Node:
	var body = load("res://scenes/combat/enemy.tscn").instantiate()
	body.set_script(load("res://scripts/combat/beast.gd"))
	body.elite = elite
	arena.get_node("Depth").add_child(body)
	body.setup(arena,kind,at)
	return body
