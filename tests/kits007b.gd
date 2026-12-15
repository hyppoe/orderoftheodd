extends "res://tests/battle.gd"
# 007B: four guest kits, Mole's excavation, unlock routes, run checkpoints and captures.
const Data = preload("res://resources/progression/odd.gd")
const Order = preload("res://resources/characters/order.gd")
const State = preload("res://scripts/progression/state.gd")
const Codec = preload("res://scripts/save/codec.gd")
const Run = preload("res://scripts/dungeon/run.gd")
var w
var f
var foe

func prepare(id: String):
	game.go("grove",Data.HEROES.find(id))
	await frames(48)
	w = game.current
	f = w.player.fighter
	foe = w.fighters[2]
	foe.stun = 30.0
	for i in range(1,w.fighters.size()):w.fighters[i].stun = 30.0
	foe.get_parent().global_position = Vector2(516,351)
	foe.get_parent().home = foe.global_position
	foe.health.hp = 400
	await place(478,352)
	f.health.god = false
	f.health.hp = f.health.maximum

func cast(id: String, delay: int, direction := Vector2.RIGHT):
	f.move = {}
	f.stun = 0.0
	f.cooldown[id] = 0.0
	check(f.start(id,direction),f.hero_id+" started "+id)
	await frames(delay)

func common(id: String):
	await prepare(id)
	var kit: Dictionary = Order.KITS[id]
	check(f.hero_id==id and f.ability(0)==kit.specials[0] and f.passive(kit.passives[0]),"kit "+id)
	await shot("007b/kits/"+id+"-idle")
	var before: int = foe.health.hp
	for hit in f.kit.combo:await cast(hit,23)
	check(foe.health.hp<before,"main combo lands "+id)
	await cast(f.kit.combo[f.kit.combo.size()-1],10)
	await shot("007b/kits/"+id+"-attack")
	await frames(20)
	var start: Vector2 = w.player.position
	await cast(f.kit.evade,7,Vector2.LEFT)
	await shot("007b/kits/"+id+"-dodge")
	await frames(14)
	check(w.player.position.x<start.x-10,"dodge travels "+id)
	await place(478,352)

func ultimate(id: String):
	f.move = {}
	f.charge = 100.0
	await tap(KEY_X,30)
	check(f.charge<50.0,"ultimate spends the meter "+id)
	await shot("007b/kits/"+id+"-ultimate")
	await frames(100)

func toaster():
	await common("toaster")
	f.field.heat = 0.0
	var before: int = foe.health.hp
	await cast("pop_bomb",34)
	await shot("007b/kits/toaster-signature")
	check(foe.health.hp<before and f.field.heat>0,"Pop Bomb hits and stokes heat")
	before = foe.health.hp
	await cast("cord_arc",13)
	check(foe.health.hp<before,"Cord Arc shocks")
	await cast("crumb_spill",40)
	check(f.field.effects.any(func(e):return e.kind=="crumbs"),"crumbs burn on the ground")
	f.field.heat = 95.0
	await cast("toast_a",20)
	check(f.field.heat<60,"overheating vents")
	f.field.heat = 80.0
	check(f.field.damage_for(foe,{"damage":8})>8,"Thermostat rewards running hot")
	await ultimate("toaster")

func brick():
	await common("brick")
	var before: int = foe.health.hp
	foe.stun = 0.0
	await cast("demolition",27)
	await shot("007b/kits/brick-signature")
	check(foe.health.hp<before,"Demolition shockwave")
	foe.stun = 0.0
	f.field.stagger.clear()
	for i in 2:
		foe.health.immunity = 0.0
		f.strike(foe,{"id":"keystone","damage":4,"push":0},Vector2.RIGHT)
	check(foe.stun>.5,"heavy blows stagger")
	await cast("stone_orbit",30)
	check(f.field.effects.any(func(e):return e.kind=="orbit"),"masonry orbits")
	await cast("tremor_line",40)
	var hp: int = f.health.hp
	var soaked := 0
	for i in 3:
		f.health.immunity = 0.0
		var at: int = f.health.hp
		f.health.damage(1,Vector2.ZERO,0.0)
		if f.health.hp==at:soaked += 1
	check(soaked==1 and f.health.hp==hp-2,"Old Mortar shrugs every third blow")
	await ultimate("brick")

func turtle():
	await common("turtle")
	await cast("shell_guard",22)
	await shot("007b/kits/turtle-signature")
	var hp: int = f.health.hp
	f.health.immunity = 0.0
	foe.strike(f,{"id":"bite","damage":3,"push":0},Vector2.LEFT)
	check(f.health.hp==hp and f.field.resolve_stored==3,"Shell Guard absorbs")
	var glob := preload("res://scripts/combat/glob.gd").new()
	w.get_node("Depth").add_child(glob)
	foe.aim = Vector2.LEFT
	var spit: Dictionary = f.Moves.get_move("spit")
	glob.setup(foe,spit)
	glob.position = w.player.position+Vector2(16,0)
	await frames(2)
	check(is_instance_valid(glob) and glob.wet and glob.dir.x>0,"projectile turned back")
	var before: int = foe.health.hp
	await frames(55)
	check(foe.health.hp<before and f.field.resolve_stored==0 and f.field.empowered,"counter burst and Elder Patience")
	await cast("lantern_ward",24)
	check(f.field.reflecting(w.player.position),"ward turns projectiles")
	foe.get_parent().global_position = w.player.position+Vector2(46,0)
	before = foe.health.hp
	await cast("shell_cannon",30)
	check(foe.health.hp<before,"Shell Cannon hits")
	await ultimate("turtle")

func zombie():
	await common("zombie")
	f.health.hp = 3
	f.field.drink = 0.0
	await cast("grasping_hand",20)
	await shot("007b/kits/zombie-signature")
	await frames(120)
	check(f.health.hp>3,"Grasping Hand feeds Second Helping")
	await cast("limb_lob",45)
	await cast("grave_waltz",20)
	await frames(60)
	# Lifesteal must also come from a borrowed ability.
	game.progression.equip("zombie","active",1,"filthy_trail")
	f.health.hp = 2
	f.field.drink = 0.0
	foe.health.immunity = 0.0
	f.strike(foe,{"id":"filthy_trail","damage":12,"push":0},Vector2.RIGHT)
	await frames(50)
	check(f.health.hp>2,"shared ability also drains")
	game.progression.equip("zombie","active",1,"limb_lob")
	f.health.hp = 1
	f.health.immunity = 0.0
	f.field.drink = 0.0
	f.health.damage(5,Vector2.ZERO,0.0)
	check(f.health.hp==1 and f.field.stubborn_used,"Refuses to Rest survives a fatal blow once")
	await ultimate("zombie")

func mole():
	await prepare("mole")
	check(f.kit.evade=="scramble","Scramble replaces the burrow dodge")
	await cast("scramble",8)
	check(not f.is_burrowed() and f.dodging(),"Scramble stays above ground")
	await shot("007b/mole/0-scramble")
	await frames(30)
	await place(440,352)
	f.move = {}
	f.cooldown.clear()
	var before: int = foe.health.hp
	check(f.start("surprise_excavation",Vector2.RIGHT),"excavation starts")
	await frames(4)
	await shot("007b/mole/1-crouch")
	await frames(6)
	await shot("007b/mole/2-jump")
	await frames(6)
	await shot("007b/mole/3-somersault")
	await frames(10)
	await shot("007b/mole/4-dive")
	await frames(8)
	check(f.is_burrowed() and w.player.get_node("Actor").buried,"underground with a mound")
	var at: Vector2 = w.player.position
	key(KEY_D,true)
	await frames(14)
	await shot("007b/mole/5-underground")
	key(KEY_D,false)
	check(w.player.position.x>at.x+14,"mound is steerable")
	await place(490,352)
	check(f.start("surprise_excavation",Vector2.RIGHT),"choose to surface")
	await frames(8)
	await shot("007b/mole/6-bulge")
	await frames(8)
	await shot("007b/mole/7-eruption")
	await frames(9)
	await shot("007b/mole/8-landing")
	await frames(30)
	check(foe.health.hp<before and f.field.ambush>0 and f.move.is_empty(),"emergence damages and primes an ambush")
	f.cooldown.clear()
	check(f.start("surprise_excavation",Vector2.LEFT),"second dig")
	await frames(240)
	check(f.move.is_empty() and not f.is_burrowed(),"surfaces on its own at the time limit")
	f.move = {}
	f.cooldown.clear()
	await cast("sinkhole",34)
	await shot("007b/mole/9-sinkhole")
	await cast("fault_line",30)
	await shot("007b/mole/10-fault-line")

func guests():
	var model := State.new()
	for id in ["brick","turtle","toaster","zombie"]:check(model.node_state(id)=="Locked","locked at first "+id)
	model.mp.puddle = 250
	check(model.node_state("brick")=="Available","Puddle C opens Brick")
	check(model.unlock("brick"),"invite Brick")
	model.mp.brick = 450
	check(model.node_state("turtle")=="Available","Brick B opens Turtle")
	model.mp.turtle = 450
	model.mp.mermaid = 1000
	check(model.node_state("toaster")=="Available","Mermaid A opens Toaster")
	model.mp.mole = 450
	check(model.node_state("zombie")=="Available","Mole B opens Zombie")
	# Saves written before these guests existed still load.
	var old := Codec.snapshot(State.new())
	for field in ["mp","selected","loadouts"]:
		for id in ["toaster","brick","turtle","zombie"]:old[field].erase(id)
	old.mp.rat = 460
	old.completed["rat.dirty"] = true
	var restored := State.new()
	check(Codec.validate_progress(old),"pre-007B progress validates")
	Codec.apply_progress(restored,old)
	check(restored.rank("rat")==3 and restored.completed.has("rat.dirty") and restored.mp.zombie==0 and restored.loadout("brick").active[0]=="demolition","earned mastery kept and new guests default")

func checkpoint():
	var index := Data.HEROES.find("toaster")
	game.prefs.visit = Run.create(index,74429)
	game.go("dungeon",index)
	await frames(55)
	w = game.current
	f = w.player.fighter
	var run = game.prefs.visit
	f.field.heat = 64.0
	run.capture_entry(f)
	var snapshot: Dictionary = run.checkpoint.duplicate(true)
	check(snapshot.hero=="toaster" and Codec.valid_run(snapshot,Codec.snapshot(game.progression)) and Codec.playable_run(snapshot),"suspended run validates")
	game.prefs.visit = Run.from_checkpoint(snapshot)
	game.go("dungeon",index)
	await frames(55)
	check(is_equal_approx(game.current.player.fighter.field.heat,64.0) or game.current.player.fighter.field.heat>40,"heat restores at room entry")
	for id in ["brick","turtle","zombie"]:
		var i := Data.HEROES.find(id)
		for result in ["victory","defeat"]:
			var serial: int = game.progression.begin_run()
			check(game.progression.finish_run(serial,id,result,9),id+" "+result+" settles")
			check(not game.progression.finish_run(serial,id,result,9),id+" "+result+" settles once")

func run():
	capture = DisplayServer.get_name()!="headless"
	for folder in ["007b/kits","007b/mole"]:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/"+folder))
	root.size = Vector2i(1280,720)
	guests()
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007b-test-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	check(AudioServer.is_bus_mute(0),"audio stays muted")
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	game.progression.facts["Nowhere"] = true
	game.go("woods",0)
	await frames(50)
	await toaster()
	await brick()
	await turtle()
	await zombie()
	await mole()
	for id in ["toaster","brick","turtle","zombie"]:
		game.go("woods",Data.HEROES.find(id))
		await frames(52)
		w = game.current
		f = w.player.fighter
		var site: Dictionary = w.order_sites.SITES[id]
		await place(site.at.x,site.at.y+8)
		await tap(KEY_E,10)
		check(w.memory.seen.has(site.key),"exploration hook "+id)
		await shot("007b/kits/"+id+"-site")
	await checkpoint()
	game.go("woods",0)
	await frames(50)
	game.progression.notices.clear()
	game.journal.notice_seconds = 0.0
	await tap(KEY_P,20)
	await shot("007b/journal-tree")
	await tap(KEY_RIGHT,9)
	await shot("007b/journal-mastery")
	await tap(KEY_TAB,4)
	for i in 5:await tap(KEY_TAB,2)
	await shot("007b/journal-mastery-toaster")
	await tap(KEY_RIGHT,9)
	await shot("007b/journal-abilities")
	game.queue_free()
	await frames(10)
	print("KITS 007B FAIL" if failed else "KITS 007B PASS")
	quit(int(failed))
