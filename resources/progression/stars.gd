extends RefCounted
# Stars are permanent and never spent. A save keeps the IDs of rewards already given;
# the number shown is derived from those IDs here. See docs/PROGRESSION_BLUEPRINT.md.
#
# Reward IDs: dungeon/<dungeon>/<tier>, accomplishment/<id>, and for later content
# quest/<id>, puzzle/<id>, secret/<id>, mini/<id>.

const TIERS := {"standard":3,"challenging":1,"severe":1,"nightmare":1,"peculiar":2}
const BUDGET := {"standard":90,"higher":150,"quest":40,"puzzle":30,"secret":20,"mini":20,"accomplishment":10}
const TOTAL := 360
# Planned thresholds only: none of these rewards exists yet.
const COSMETICS := {25:"Bronze trophy",50:"Silver trophy",100:"Gold trophy",150:"Exclusive cosmetics",
	200:"Platinum trophy",250:"Home decorations",300:"Legendary cosmetics",360:"Completionist accomplishment"}

const Dungeons = preload("res://resources/world/dungeons.gd")
# Discoveries already in the prototype overworld; counted within the hidden-discovery budget.
const LEGACY := ["Nowhere","patched","rain","puddle.key","roots.pickled_pea","odd.two_c"]
const ACCOMPLISHMENTS := ["nobody_s","puddle_s","flawless"]
# Quests, puzzles, secrets and mini-dungeons are listed here, with their value, when they ship.
const AUTHORED := {"quest/lamps":1,"quest/keys":1,"quest/overdue":1,"quest/drill":1,"quest/hum":1,"quest/water":1,
	"quest/something_roots":2,"quest/hunt":1,"quest/names":1,"quest/candles":1,"quest/wheel":1,
	"puzzle/shrine_lamps":1,"puzzle/grotto_drum":1,"puzzle/mill_coil":1,"puzzle/bear_eye":1,
	"secret/head":1,"secret/bell":1,"secret/hollow_oak":1,"mini/hollow_stag":1}

# Zero means no reward: unknown or unimplemented IDs are kept in the save but not counted.
static func value(id: String) -> int:
	var parts := id.split("/")
	if parts[0]=="dungeon":
		return TIERS.get(parts[2],0) if parts.size()==3 and Dungeons.implemented(parts[1]) else 0
	if parts[0]=="accomplishment":return int(parts.size()==2 and parts[1] in ACCOMPLISHMENTS)
	# Developer sandbox grants; the sandbox never writes a slot.
	if parts[0]=="dev":return 1
	if id in LEGACY:return 1
	return AUTHORED.get(id,0)

static func count(ledger: Dictionary) -> int:
	var total := 0
	for id in ledger:total += value(str(id))
	return total

# Brings a ledger from before 009A up to date. Safe to run on every load.
static func migrate(ledger: Dictionary,tier_clears: Dictionary,facts: Dictionary):
	for tier in TIERS:
		if ledger.erase("tier/"+tier) or tier_clears.has(tier):ledger["dungeon/rotten_roots/"+tier] = true
	# The Gardener's old milestone Star is the Standard first clear now, not a ninth Star.
	var victory := ledger.erase("roots.gardener") or facts.has("roots.gardener")
	if victory and not TIERS.keys().any(func(tier):return ledger.has("dungeon/rotten_roots/"+tier)):
		ledger["dungeon/rotten_roots/standard"] = true
