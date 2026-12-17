extends "res://scripts/dungeon/visit.gd"
const Generator = preload("res://resources/dungeon/generator.gd")
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Wilds = preload("res://resources/dungeon/wilds_generator.gd")
const Dungeons = preload("res://resources/world/dungeons.gd")
const Heroes = preload("res://resources/progression/odd.gd")
const Upgrades = preload("res://scripts/dungeon/upgrades.gd")
var dungeon := "rotten_roots"

var progression_id := 0
var tier := "standard"
var layout: Dictionary
var unbanked := 0
var damage_taken := false
var payout := 0
var first_bonus := 0
var pending_progress := []
var checkpoint := {}
var seed_value: int
var character: int
var seconds := 0.0
var outcome := ""
var defeated := 0
var wave_index := 0
var rewards := {}
var recovery := {}
var events := {}
var health_now := 10
var loot := RandomNumberGenerator.new()
var effects: RefCounted
var star_candidate := false

func _init(data: Dictionary, run_seed: int, hero: int):
	super(data.rooms,data.links)
	layout = data
	seed_value = run_seed
	character = hero
	loot.seed = seed_value ^ 8861
	effects = Upgrades.new(seed_value ^ 57109)

static func create(hero: int, run_seed: int,tier_id := "standard",dungeon := "rotten_roots"):
	if not Difficulty.TIERS.has(tier_id) or not Dungeons.STYLE.has(dungeon):return null
	var data = Wilds.generate(run_seed,tier_id,dungeon) if Wilds.THEMES.has(dungeon) else Generator.generate(run_seed,tier_id)
	if not Generator.validate(data):
		push_error("Rejected %s seed %s" % [dungeon,run_seed])
		return null
	print(Dungeons.NAMES[dungeon]," seed ",run_seed," character ",hero)
	var run = load("res://scripts/dungeon/run.gd").new(data,run_seed,hero)
	run.tier = tier_id
	run.dungeon = dungeon
	return run

func tuning() -> Dictionary:
	return Difficulty.TIERS[tier]

func enter():
	wave_index = 0
	var room = super()
	if room.type=="boss" and outcome=="":states[current] = "active"
	return room

func remember(f):
	super(f)
	stats.guard = f.guard_time
	stats.follow = f.follow_time
	stats.slow = f.slow
	stats.charge = f.charge
	stats.summons = f.field.snapshot()
	stats.kit_rng = f.field.rng.state
	stats.rally = f.field.rally
	stats.heat = f.field.heat
	stats.souls = f.field.souls
	stats.fallen = f.field.fallen.duplicate()

func restore(f):
	effects.attach(f,current)
	super(f)
	f.health.hp = mini(f.health.hp,f.health.maximum)
	f.guard_time = stats.get("guard",0.0)
	f.follow_time = stats.get("follow",0.0)
	f.slow = stats.get("slow",0.0)
	f.charge = stats.get("charge",0.0)
	f.field.restore(stats.get("summons",[]))
	f.field.rng.state = stats.get("kit_rng",f.field.rng.state)
	f.field.rally = stats.get("rally",0.0)
	f.field.heat = stats.get("heat",0.0)
	f.field.souls = stats.get("souls",0)
	f.field.fallen = stats.get("fallen",[]).duplicate()

func record_foe():
	defeated += 1
	unbanked += 1

func stage(kind: String,id: String):
	pending_progress.append([kind,id])

func commit(progression,memory):
	var hero: String = Heroes.HEROES[character]
	for entry in pending_progress:
		match entry[0]:
			"event":progression.event(hero,entry[1])
			"achievement":progression.accomplish(entry[1])
			"discovery":
				memory.discover(entry[1])
				progression.discover(entry[1])
	pending_progress.clear()

func capture_entry(f):
	remember(f)
	checkpoint = {
		"dungeon":dungeon,"layout":layout,"seed":seed_value,"id":progression_id,
		"hero":Heroes.HEROES[character],"tier":tier,"room":current,"direction":direction,
		"states":states.duplicate(),"discovered":discovered.duplicate(),"secret":secret,
		"notes":notes.duplicate(),"stats":stats.duplicate(true),"seconds":seconds,
		"defeated":defeated,"unbanked":unbanked,"damage_taken":damage_taken,
		"rewards":rewards.duplicate(),"recovery":recovery.duplicate(),"events":events.duplicate(),
		"loot":loot.state,"effect_rng":effects.rng.state,"stacks":effects.stacks.duplicate(),
		"hits":effects.hit_count,"cup":effects.cup_time,"brace":effects.brace_time,
		"healing":effects.healing_used.duplicate()
	}

static func from_checkpoint(data: Dictionary):
	var hero := Heroes.HEROES.find(data.hero)
	if hero<0 or not Difficulty.TIERS.has(data.tier):return null
	var run = load("res://scripts/dungeon/run.gd").new(data.layout,data.seed,hero)
	run.tier = data.tier
	run.dungeon = data.dungeon
	run.progression_id = data.id
	run.current = data.room
	run.direction = data.direction
	for key in ["states","discovered","secret","notes","stats","seconds","defeated",
			"unbanked","damage_taken","rewards","recovery","events"]:
		var value = data[key]
		run.set(key,value.duplicate(true) if value is Dictionary or value is Array else value)
	run.loot.state = data.loot
	run.effects.rng.state = data.effect_rng
	for id in data.stacks:
		if run.effects.Catalog.ITEMS.has(id):
			run.effects.stacks[id] = mini(data.stacks[id],run.effects.Catalog.ITEMS[id][3])
	run.effects.hit_count = data.hits
	run.effects.cup_time = data.cup
	run.effects.brace_time = data.brace
	run.effects.healing_used = data.healing.duplicate()
	run.checkpoint = data.duplicate(true)
	return run

func locked(edge):
	return states[current]=="active" or (rooms[current].type=="boss" and edge.id!="outside")

func collect(f):
	if states[current]!="available":return ""
	var amount: int = rooms[current].reward.amount
	heal(f,amount)
	states[current] = "collected"
	return "Butter biscuits!   +%s HP" % amount

func heal(f,amount: int):
	f.health.hp = mini(f.health.maximum,f.health.hp+amount)

func finish(result: String):
	if not outcome.is_empty():return
	outcome = result
	star_candidate = result=="victory"

