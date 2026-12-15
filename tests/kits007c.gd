extends "res://tests/kits007b.gd"
# 007C: Pigeon, Moth, Mermaid, Ghost, the completed Nobody and Puddle kits,
# control effects, unlock routes, saves, checkpoints and captures.
var other

func ultimate(id: String):
	f.move = {}
	f.charge = 100.0
	await tap(KEY_X,30)
	check(f.charge<50.0,"ultimate spends the meter "+id)
	await shot("007c/kits/"+id+"-ultimate")
	await frames(100)

func fresh(id: String):
	await prepare(id)
	other = w.fighters[3]
	other.stun = 30.0
	other.health.hp = 400
	other.get_parent().global_position = Vector2(548,353)
	other.get_parent().home = other.global_position

func shoot(id: String):
	await shot("007c/kits/"+id)

func equip(hero: String, kind: String, slot: int, id: String):
	check(game.progression.equip(hero,kind,slot,id),hero+" equips "+id)

func hurt_hero(amount := 1):
	f.health.immunity = 0.0
	f.health.damage(amount,Vector2.ZERO,0.0)

func basics(id: String):
	await fresh(id)
	var kit: Dictionary = Order.KITS[id]
	check(f.hero_id==id and f.ability(0)==kit.specials[0] and f.passive(kit.passives[0]),"kit "+id)
	await shoot(id+"-idle")
	var before: int = foe.health.hp
	for hit in f.kit.combo:await cast(hit,26)
	await frames(30)
	check(foe.health.hp<before,"main combo lands "+id)
	await cast(f.kit.combo[2],14)
	await shoot(id+"-attack")
	await frames(30)
	await place(478,352)
	var start: Vector2 = w.player.position
	await cast(f.kit.evade,8,Vector2.LEFT)
	check(f.dodging(),"dodge is evasive "+id)
	await shoot(id+"-dodge")
	await frames(24)
	check(w.player.position.x<start.x-10,"dodge travels "+id)

func pigeon():
	await basics("pigeon")
	await place(440,352)
	var before: int = foe.health.hp
	await cast("dive_bomb",16)
	await shoot("pigeon-dive")
	await frames(30)
	check(foe.health.hp<before,"Dive Bomb strikes from the air")
	await place(440,352)
	before = foe.health.hp
	await cast("delivery",40)
	await shoot("pigeon-delivery")
	await frames(90)
	check(foe.health.hp<before and foe.slow>0,"Delivery damages and slows")
	await place(478,352)
	foe.get_parent().global_position = Vector2(516,351)
	before = foe.health.hp
	await cast("wing_gust",16)
	await shoot("pigeon-gust")
	await frames(20)
	check(foe.health.hp<before,"Wing Gust buffets")
	check(game.progression.speed_for("pigeon")>1.1,"Lightweight quickens the Pigeon")
	await ultimate("pigeon")
	await frames(200)
	check(not f.field.effects.any(func(e):return e.kind=="bird"),"flock disperses")

func moth():
	await basics("moth")
	await fresh("moth")
	foe.stun = 0.0
	other.stun = 0.0
	await place(440,352)
	var before: int = other.health.hp
	var mine: int = foe.health.hp
	await cast("hypnotic_dust",26)
	check(foe.confused>0 and other.confused>0,"Hypnotic Dust confuses")
	await shoot("moth-hypnosis")
	await place(300,352)
	foe.get_parent().global_position = Vector2(516,351)
	other.get_parent().global_position = Vector2(540,353)
	for i in 8:
		foe.health.immunity = 0.0
		other.health.immunity = 0.0
		await frames(30)
	check(other.health.hp<before or foe.health.hp<mine-3,"confused foes hurt each other")
	foe.confused = 0.0
	other.confused = 0.0
	foe.stun = 30.0
	other.stun = 30.0
	foe.get_parent().global_position = Vector2(560,351)
	await place(470,352)
	before = foe.health.hp
	await cast("guiding_light",24)
	check(f.field.tactic(foe.global_position).get("kind","")=="orb","the orb attracts")
	check(f.field.lit(),"own orb counts as light")
	await shoot("moth-orb")
	await frames(170)
	check(foe.health.hp<before,"the orb bursts")
	await cast("silk_cocoon",20)
	var hp: int = f.health.hp
	await shoot("moth-cocoon")
	hurt_hero()
	check(f.health.hp==hp and f.field.cocoon==0.0,"Silk Cocoon blocks one blow")
	foe.weak = 0.0
	foe.get_parent().global_position = w.player.position+Vector2(60,0)
	await ultimate("moth")
	check(foe.weak>0,"Lunar Bloom weakens")

func mermaid():
	await basics("mermaid")
	foe.stun = 0.0
	await place(400,352)
	await cast("sirens_call",28)
	check(foe.charmed>0,"Siren's Call charms")
	await shoot("mermaid-siren")
	var at: float = foe.get_parent().global_position.x
	await frames(60)
	check(foe.get_parent().global_position.x<at-10,"the charmed come closer")
	foe.charmed = 0.0
	foe.stun = 0.0
	await place(440,352)
	foe.get_parent().global_position = Vector2(500,351)
	await cast("bubble_prison",30)
	check(foe.stun>1.0 and f.field.bubbled(foe),"Bubble Prison holds")
	await shoot("mermaid-bubble")
	var before: int = foe.health.hp
	await frames(130)
	check(foe.health.hp<before and not f.field.bubbled(foe),"the bubble bursts")
	await cast("undertow",40)
	await shoot("mermaid-undertow")
	await frames(120)
	f.field.resonance.clear()
	var plain: int = f.field.damage_for(foe,{"id":"note_c","damage":20})
	var built := plain
	for i in 8:built = f.field.damage_for(foe,{"id":"note_c","damage":20})
	check(built>plain and built<=plain+20*5*.08+1,"Resonance builds to its cap")
	check(f.field.damage_for(other,{"id":"note_c","damage":20})==plain,"Resonance resets on a new foe")
	await ultimate("mermaid")

func ghost():
	await basics("ghost")
	foe.stun = 30.0
	await place(470,352)
	f.field.shaded = false
	await cast("phase_shift",30,Vector2.RIGHT)
	check(f.field.shaded,"phasing through a foe empowers")
	check(f.field.damage_for(foe,{"id":"touch_a","damage":10})==16,"Between Worlds bonus")
	check(not f.field.shaded,"bonus is spent")
	# Possession: eligibility, control and every way out.
	f.cooldown.clear()
	f.move = {}
	await frames(10)
	foe.health.hp = 400
	foe.health.maximum = 20
	check(not f.field.possession_target() and not f.start("possession",Vector2.RIGHT),"healthy foes refuse")
	foe.health.practice = true
	foe.health.hp = 2
	check(not f.field.possession_target(),"practice dummies refuse")
	foe.health.practice = false
	await place(470,352)
	foe.health.hp = 6
	await cast("possession",30)
	check(f.field.host==foe and not foe.get_parent().is_physics_processing(),"wearing the host")
	await shoot("ghost-possession")
	var start: Vector2 = w.player.position
	key(KEY_A,true)
	await frames(20)
	key(KEY_A,false)
	check(w.player.position.x<start.x-10 and foe.get_parent().position.distance_to(w.player.position)<2,"host follows the hero's control")
	other.get_parent().global_position = w.player.position+Vector2(30,0)
	var before: int = other.health.hp
	await cast("touch_a",40)
	check(other.health.hp<before,"borrowed attack lands")
	await shoot("ghost-possessed-attack")
	var hp: int = f.health.hp
	var theirs: int = foe.health.hp
	hurt_hero(2)
	check(f.health.hp==hp and foe.health.hp==theirs-2,"the host takes the blow")
	f.move = {}
	f.cooldown.clear()
	check(f.start("possession",Vector2.RIGHT) and f.field.host==null and foe.get_parent().is_physics_processing(),"leaving by choice")
	foe.stun = 30.0
	f.field.possess(foe)
	f.move = {}
	check(f.start("phase_shift",Vector2.LEFT) and f.field.host==null,"dodge leaves the host")
	f.move = {}
	f.field.possess(foe)
	f.field.host_time = .1
	await frames(20)
	check(f.field.host==null and foe.get_parent().is_physics_processing(),"the hold times out")
	f.field.possess(foe)
	foe.health.hp = 1
	foe.health.immunity = 0.0
	hurt_hero(3)
	check(f.field.host==null,"host defeat returns control")
	await frames(30)
	check(w.fighters.all(func(x):return is_instance_valid(x)),"no stale fighters")
	await fresh("ghost")
	await place(440,352)
	var at: int = foe.health.hp
	await cast("haunting",40)
	check(f.field.curses.has(foe.get_instance_id()),"haunted")
	await frames(120)
	check(foe.health.hp<at-4,"the curse recurs")
	other.get_parent().global_position = foe.global_position+Vector2(30,0)
	await frames(3)
	foe.health.hp = 1
	await frames(80)
	check(f.field.curses.has(other.get_instance_id()),"the curse moves on")
	await shoot("ghost-haunting")
	await place(500,352)
	other.get_parent().global_position = Vector2(540,352)
	at = other.health.hp
	await cast("fright_wail",30)
	check(other.health.hp<at,"wail hits")
	await shoot("ghost-wail")
	f.move = {}
	f.charge = 100.0
	await tap(KEY_X,40)
	var full: int = f.health.hp
	hurt_hero(3)
	check(f.health.hp==full and f.field.intangible>0,"Other Side is briefly intangible")
	await shoot("ghost-ultimate")
	await frames(200)
	hurt_hero(1)
	check(f.health.hp==full-1,"intangibility ends")

func veterans():
	game.progression.facts["Nowhere"] = true
	await fresh("nobody")
	equip("nobody","active",1,"scrap_toss")
	equip("nobody","active",2,"paper_whirl")
	await place(420,352)
	var before: int = foe.health.hp
	await cast("scrap_toss",40)
	check(foe.health.hp<before,"Scrap Toss")
	await place(488,352)
	before = foe.health.hp
	await cast("paper_whirl",20)
	await shoot("nobody-whirl")
	check(foe.health.hp<before,"Paper Whirl")
	check(Order.KITS.nobody.ultimate=="" and f.ultimate_id()=="","Nobody has no ultimate")
	await fresh("puddle")
	equip("puddle","active",2,"riptide")
	before = foe.health.hp
	await cast("riptide",40)
	await shoot("puddle-riptide")
	await frames(100)
	check(foe.health.hp<before,"Riptide")
	f.field.flowing_edge = true
	check(f.field.damage_for(foe,{"id":"lash","damage":10})==13,"Fluid Form bonus")

func sharing():
	# Borrowed abilities work for another guest; signatures and innates never travel.
	check(not game.progression.equip("puddle","active",1,"possession") and not game.progression.equip("puddle","passive",1,"resonance"),"signature and innate stay home")
	for id in ["delivery","guiding_light","bubble_prison","haunting"]:
		await fresh("puddle")
		equip("puddle","active",1,id)
		await place(420 if id!="delivery" else 440,352)
		var before: int = foe.health.hp
		await cast(id,40)
		await frames(180)
		check(foe.health.hp<before,"borrowed "+id)
	game.progression.equip("puddle","active",1,"glob")
	# Bosses shrug off control; heavy foes only half.
	var script := GDScript.new()
	script.source_code = "extends Node\nvar state := 'chase'\n"
	script.reload()
	var shell: Node = script.new()
	var holder := GDScript.new()
	holder.source_code = "extends Node\nvar health := {'practice':false}\nvar kit := {'resistance':.32}\n"
	holder.reload()
	var stub: Node = holder.new()
	shell.add_child(stub)
	check(f.field.control_time(stub,4.0)==0.0 and not f.field.possessable(stub),"bosses resist control")
	shell.free()

func sites():
	for id in ["pigeon","moth","mermaid","ghost"]:
		game.go("woods",Data.HEROES.find(id))
		await frames(52)
		w = game.current
		f = w.player.fighter
		var site: Dictionary = w.order_sites.SITES[id]
		await place(site.at.x,site.at.y+8)
		await tap(KEY_E,30)
		check(w.memory.seen.has(site.key),"exploration hook "+id)
		await shoot(id+"-site")

func routes():
	var model := State.new()
	for id in ["pigeon","moth","ghost","mermaid"]:check(model.node_state(id)=="Locked","locked at first "+id)
	model.mp.puddle = 250
	check(model.node_state("pigeon")=="Available" and model.unlock("pigeon"),"Puddle C opens Pigeon")
	model.mp.pigeon = 450
	check(model.node_state("moth")=="Available" and model.unlock("moth"),"Pigeon B opens Moth")
	model.mp.zombie = 450
	check(model.node_state("ghost")=="Locked","Ghost needs both teachers")
	model.mp.magician = 450
	check(model.node_state("ghost")=="Available","Zombie B and Magician B open Ghost")
	model.mp.turtle = 450
	check(model.node_state("mermaid")=="Locked" and model.node_state("toaster")=="Locked","Toaster now waits for Mermaid")
	model.mp.moth = 450
	check(model.node_state("mermaid")=="Available" and model.unlock("mermaid"),"Turtle B and Moth B open Mermaid")
	model.mp.mermaid = 1000
	check(model.node_state("toaster")=="Available","Mermaid A opens Toaster")
	# A 007B save keeps what it earned and gives new guests defaults.
	var earned := State.new()
	earned.mp.puddle = 700
	earned.completed["puddle.tide"] = true
	earned.unlocked_heroes["toaster"] = true
	var old := Codec.snapshot(earned)
	for field in ["mp","selected","loadouts"]:
		for id in ["pigeon","moth","mermaid","ghost"]:old[field].erase(id)
	var restored := State.new()
	check(Codec.validate_progress(old),"007B progress validates")
	Codec.apply_progress(restored,old)
	check(restored.mp.puddle==700 and restored.completed.has("puddle.tide") and restored.mp.ghost==0 and restored.loadout("ghost").active[0]=="possession" and restored.unlocked_heroes.has("toaster"),"nothing earned is lost")
	check(Data.HEROES.size()==17,"seventeen guests")
	for id in Data.HEROES:
		var kit: Dictionary = Order.KITS[id]
		check(kit.specials.all(func(a):return Data.ABILITIES.has(a)) and kit.passives.all(func(a):return Data.ABILITIES.has(a)),"complete kit "+id)

func checkpoints():
	for id in ["pigeon","moth","mermaid","ghost"]:
		var index := Data.HEROES.find(id)
		game.prefs.visit = Run.create(index,74429)
		game.go("dungeon",index)
		await frames(55)
		w = game.current
		f = w.player.fighter
		f.charge = 40.0
		game.prefs.visit.capture_entry(f)
		var snapshot: Dictionary = game.prefs.visit.checkpoint.duplicate(true)
		check(snapshot.hero==id and Codec.valid_run(snapshot,Codec.snapshot(game.progression)) and Codec.playable_run(snapshot),"suspended run "+id)
		game.prefs.visit = Run.from_checkpoint(snapshot)
		game.go("dungeon",index)
		await frames(55)
		check(game.current.player.fighter.hero_id==id and game.current.player.fighter.charge>=40.0,"resumed "+id)
		for result in ["victory","defeat"]:
			var serial: int = game.progression.begin_run()
			check(game.progression.finish_run(serial,id,result,9) and not game.progression.finish_run(serial,id,result,9),id+" "+result+" settles once")
	game.prefs.visit = null

func journal_shots():
	game.go("woods",0)
	await frames(50)
	game.progression.notices.clear()
	game.journal.notice_seconds = 0.0
	await tap(KEY_P,20)
	await shot("007c/journal-tree")
	await tap(KEY_RIGHT,9)
	await shot("007c/journal-mastery")
	await tap(KEY_RIGHT,9)
	await shot("007c/journal-abilities")
	await tap(KEY_P,10)

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007c/kits"))
	root.size = Vector2i(1280,720)
	routes()
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007c-test-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	check(AudioServer.is_bus_mute(0),"audio stays muted")
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	game.progression.facts["Nowhere"] = true
	game.go("woods",0)
	await frames(50)
	await pigeon()
	await moth()
	await mermaid()
	await ghost()
	await veterans()
	await sharing()
	await sites()
	await checkpoints()
	await journal_shots()
	game.queue_free()
	await frames(10)
	print("KITS 007C FAIL" if failed else "KITS 007C PASS")
	quit(int(failed))
