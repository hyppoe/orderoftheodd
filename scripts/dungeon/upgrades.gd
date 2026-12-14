extends RefCounted
const Catalog = preload("res://resources/dungeon/curios.gd")
var stacks := {}
var rng := RandomNumberGenerator.new()
var hit_count := 0
var streak := 0
var focus := 0
var cup_time := 0.0
var brace_time := 0.0
var healing_used := {}
var room_id := ""

func _init(effect_seed: int):
	rng.seed = effect_seed

func count(id: String) -> int:
	return stacks.get(id,0)

func attach(f,id: String):
	f.curios = self
	f.health.maximum += 2*count("bandage")
	f.health.resistance = f.base_resistance()*(1.0-.18*count("pebble"))
	room_id = id
	focus = 0
	streak = 0

func add(id: String,f) -> bool:
	if not Catalog.ITEMS.has(id) or count(id)>=Catalog.ITEMS[id][3]:return false
	stacks[id] = count(id)+1
	if id=="bandage":
		f.health.maximum += 2
		f.health.hp = mini(f.health.maximum,f.health.hp+2)
	elif id=="pebble":
		f.health.resistance = f.base_resistance()*(1.0-.18*count(id))
	return true

func roll(source: RandomNumberGenerator,rarity_bonus := 0) -> Array:
	var pool := []
	for id in Catalog.ITEMS:
		if count(id)<Catalog.ITEMS[id][3]:pool.append(id)
	var result := []
	var luck := count("shoe")
	var weights := [maxi(1,11-luck*2-rarity_bonus),7,3+luck+rarity_bonus,1+luck+rarity_bonus]
	for _i in mini(3,pool.size()):
		var total := 0
		for id in pool:total += weights[Catalog.ITEMS[id][2]]
		var value := source.randi_range(1,total)
		for id in pool:
			value -= weights[Catalog.ITEMS[id][2]]
			if value<=0:
				result.append(id)
				pool.erase(id)
				break
	return result

func tick(dt: float):
	cup_time = maxf(0,cup_time-dt)
	brace_time = maxf(0,brace_time-dt)

func adjust(move: Dictionary,f) -> Dictionary:
	var tuned := move.duplicate()
	if move.id in f.kit.combo:
		tuned.reach += 8*count("spoon")
		tuned.rest *= 1.0-.14*count("spring")
	elif move.id in f.active_slots():
		tuned.cool *= 1.0-.13*count("second")
	return tuned

func speed() -> float:
	return 1.0+.075*count("boots")

func incoming(amount: int) -> int:
	if amount>=2 and brace_time<=0 and count("pebble")>0:
		brace_time = 3.2-.6*count("pebble")
		return amount-1
	return amount

func prepare(f,target,attack: Dictionary) -> Dictionary:
	var tuned := attack.duplicate()
	if attack.id in f.kit.combo:tuned.damage += count("button")
	var thread := count("thread")
	if thread>0 and focus==target.get_instance_id():
		tuned.damage += mini(1+thread,streak)
	var thunder := count("thunder")
	if thunder>0 and hit_count%(5-thunder)==4-thunder:
		tuned.damage += 2+thunder
		tuned.push += 80
		if f.kit.combo.size()>1 and attack.id==f.kit.combo[-1]:tuned.push += 45
	return tuned

func hit(f,target,attack: Dictionary):
	hit_count += 1
	var key: int = target.get_instance_id()
	streak = mini(3,streak+1) if focus==key else 1
	focus = key
	if target.health.hp==0:
		burst(f,target)
	elif count("match")>0 and rng.randf()<.20+.10*count("match"):
		target.scorch = 2.15
		target.scorch_tick = .58
		target.scorch_source = f
	if count("marble")>0 and rng.randf()<.09+.09*count("marble"):
		spawn(f,"marble",target.global_position,target.get_instance_id())
	if count("cup")>0 and attack.id in f.active_slots() and cup_time<=0 and healing_used.get(room_id,0)<2 and f.health.hp<f.health.maximum and rng.randf()<.24+.16*count("cup"):
		f.health.hp += 1
		healing_used[room_id] = healing_used.get(room_id,0)+1
		cup_time = 9.0

func burst(f,target):
	if count("acorn")==0 or rng.randf()>=.17+.15*count("acorn"):return
	for other in f.arena.fighters.duplicate():
		if other.hero or other.health.hp<=0 or other.global_position.distance_to(target.global_position)>76:continue
		if not f.blocked(target.global_position,other.global_position):
			other.health.damage(2+count("acorn"),Vector2.ZERO,.08)
	f.arena.spark(target.global_position,Vector2.UP,false)

func spawn(f,kind: String,at: Vector2,skip := 0):
	var effect := preload("res://scripts/dungeon/curio_fx.gd").new()
	effect.source = f
	effect.kind = kind
	effect.position = at
	effect.skip = skip
	effect.travel = f.aim
	f.arena.get_node("Depth").add_child(effect)

