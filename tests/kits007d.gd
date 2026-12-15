extends "res://tests/kits007c.gd"
# 007D: DJ rhythm and loop, Necromancer souls and resurrection, Hyppoe runes and
# spells, the unlock routes, spellbook persistence, checkpoints and captures.
const Spells = preload("res://resources/characters/spells.gd")

func shoot(id: String):
	await shot("007d/kits/"+id)

# Long sequences outlast the stuns: keep the sparring partners still and the guest safe.
func calm():
	f.health.god = true
	for enemy in w.fighters:
		if not enemy.hero:enemy.stun = 600.0

func ultimate(id: String):
	f.move = {}
	f.stun = 0.0
	f.charge = 100.0
	await tap(KEY_X,30)
	check(f.charge<50.0,"ultimate spends the meter "+id)
	await shoot(id+"-ultimate")
	await frames(100)

func fresh(id: String):
	await super.fresh(id)
	f.field.corpses.clear()
	calm()

# Press while the beat ring is closed, or deliberately between beats.
func on_beat(id: String, aim := Vector2.RIGHT, count := 30):
	f.field.beat_clock = 0.0
	await cast(id,count,aim)

func off_beat(id: String, aim := Vector2.RIGHT, count := 30):
	f.field.beat_clock = f.field.BEAT*.5
	await cast(id,count,aim)

func dj():
	await basics("dj")
	await fresh("dj")
	await place(470,352)
	f.field.groove = 0
	var before: int = foe.health.hp
	calm()
	await off_beat("beat_a")
	var plain: int = before-foe.health.hp
	check(plain>0 and f.field.groove==0,"a missed beat still hurts")
	before = foe.health.hp
	for i in 5:await on_beat("beat_c")
	check(f.field.groove==5 and before-foe.health.hp>plain*5,"beats build groove and damage")
	await shoot("dj-groove")
	await off_beat("beat_a")
	check(f.field.groove==0,"groove breaks on a miss")
	await off_beat("beat_skip",Vector2.LEFT,4)
	var slow_cool: float = f.cooldown.beat_skip
	await frames(60)
	await place(470,352)
	await on_beat("beat_skip",Vector2.LEFT,4)
	check(f.cooldown.beat_skip<slow_cool and f.field.intangible>0,"a timed skip is longer and cheaper")
	await frames(60)
	await place(505,352)
	before = foe.health.hp
	await off_beat("bass_drop")
	var single: int = before-foe.health.hp
	await frames(400)
	foe.health.hp = 400
	before = foe.health.hp
	await on_beat("bass_drop",Vector2.RIGHT,20)
	await shoot("dj-bass")
	await frames(30)
	check(single>0 and before-foe.health.hp>single,"a timed Bass Drop strikes twice")
	await place(470,352)
	await cast("vinyl_shot",14)
	await shoot("dj-vinyl")
	await frames(40)
	await cast("loop_station",30)
	check(f.field.recording>0,"Loop Station records")
	check(not f.start("loop_station",Vector2.RIGHT),"the recorder cannot nest")
	for hit in ["beat_a","beat_b","vinyl_shot","beat_c"]:
		f.cooldown[hit] = 0.0
		await cast(hit,26)
	check(not f.field.booth.is_empty() and f.field.booth.queue.size()<=f.field.LOOP_STEPS,"four steps make a booth")
	await frames(30)
	await shoot("dj-loop")
	before = foe.health.hp
	var charge: float = f.charge
	var allies: int = f.field.allies.size()
	await frames(240)
	check(foe.health.hp<before and f.field.booth.is_empty(),"the booth replays once and leaves")
	check(f.charge<=charge and f.field.allies.size()==allies and f.field.recording<=0,"replays charge and summon nothing")
	f.stun = 0.0
	await ultimate("absolute_banger")
	await frames(240)

func necromancer():
	await basics("necromancer")
	await fresh("necromancer")
	await place(470,352)
	check(not f.start("rise_again",Vector2.RIGHT),"nothing to raise without the fallen")
	check(not f.start("necessary_sacrifice",Vector2.RIGHT),"nothing to sacrifice")
	foe.health.hp = 4
	var kind: String = foe.get_parent().kind
	await cast("soul_a",50)
	check(f.field.souls>=1,"a marked death yields a soul")
	check(f.field.corpses.size()==1 and f.field.fallen==[kind],"the fallen keep their identity")
	await shoot("necromancer-soul")
	await frames(30)
	await cast("rise_again",40)
	check(f.field.raised().size()==1 and f.field.raised()[0].foe==kind,"Rise Again returns the same resident")
	var before: int = other.health.hp
	other.get_parent().global_position = Vector2(520,352)
	await frames(150)
	check(other.health.hp<before,"the raised fight")
	await shoot("necromancer-risen")
	for i in 10:f.field.raise_dead("grub",f.global_position,{"id":"rise_again","damage":5},20.0)
	check(f.field.raised().size()==f.field.RISEN_CAP,"the raised are capped")
	check(f.field.corpses.is_empty(),"the raised leave no new body")
	var hp: int = other.health.hp
	other.get_parent().global_position = f.field.raised()[0].at
	await cast("necessary_sacrifice",22)
	await shoot("necromancer-sacrifice")
	await frames(20)
	check(f.field.raised().is_empty() and other.health.hp<hp,"Sacrifice spends the dead")
	await cast("miasma_cloud",40)
	await shoot("necromancer-miasma")
	await frames(200)
	f.field.fallen = ["grub","spore","stump"]
	await ultimate("dead_remember")
	check(f.field.raised(true).size()>=5 and f.field.raised(true).size()<=f.field.ARMY_CAP,"Dead Remember raises an army")
	await frames(60)
	await shoot("necromancer-army")
	await frames(720)
	check(f.field.allies.is_empty(),"the army is temporary")

func hyppoe():
	await basics("hyppoe")
	await fresh("hyppoe")
	await place(470,352)
	check(not f.start("spellcraft",Vector2.RIGHT),"Spellcraft needs runes")
	check(Spells.PAIRS.size()==15,"fifteen combinations")
	for a in Spells.ORDER:
		for b in Spells.ORDER:
			check(Spells.PAIRS.has(Spells.key([a,b])),"pair "+a+b) if Spells.ORDER.find(a)<=Spells.ORDER.find(b) else null
	var names := {}
	var book: int = game.progression.spellbook.size()
	for key in Spells.PAIRS:
		foe.health.hp = 400
		foe.scorch = 0.0
		foe.health.immunity = 0.0
		f.field.effects.clear()
		f.field.shield = 0
		await place(470,352)
		foe.get_parent().global_position = Vector2(532,352)
		f.field.runes = [key[0],key[1]]
		f.cooldown.spellcraft = 0.0
		f.move = {}
		await cast("spellcraft",26)
		if key in ["ff","fa","ww","wl","we","ea","aa","le","ll"]:await shoot("spell-"+key)
		await frames(110)
		check(foe.health.hp<400 or key=="ea","spell lands "+Spells.PAIRS[key].name)
		names[Spells.PAIRS[key].name] = true
	check(names.size()==15 and game.progression.spellbook.size()>=15 and book<15,"the spellbook records them all")
	f.field.runes.clear()
	f.field.element = 0
	f.field.cycle()
	for i in 4:
		f.cooldown.elemental_weave = 0.0
		await cast("elemental_weave",16)
	check(f.field.runes==["w","w"],"two runes are stored")
	await shoot("hyppoe-runes")
	await ultimate("impossible_spell")
	for i in 4:
		f.cooldown.elemental_weave = 0.0
		f.move = {}
		await cast("elemental_weave",16)
	check(f.field.runes.size()==3,"Impossible Spell holds three runes")
	f.cooldown.spellcraft = 0.0
	foe.health.hp = 400
	foe.get_parent().global_position = Vector2(532,352)
	await cast("spellcraft",30)
	check(game.progression.spellbook.has("www"),"a three-rune spell is recorded")
	await shoot("hyppoe-triple")
	await frames(400)
	check(Spells.combine(["f","w","a"]).name=="Echoing Steam Burst" and Spells.combine(["f","w","a"]).echo,"riders are data")

func saves():
	var data: Dictionary = Codec.snapshot(game.progression)
	check(Codec.validate_progress(data),"spellbook saves validate")
	var copy = game.progression.get_script().new()
	Codec.apply_progress(copy,data)
	check(copy.spellbook.has("ff"),"spellbook persists")
	for key in ["spellbook"]:data.erase(key)
	for hero in ["dj","necromancer","hyppoe"]:
		data.mp.erase(hero)
		data.loadouts.erase(hero)
	var old = game.progression.get_script().new()
	check(Codec.validate_progress(data),"an older save still validates")
	Codec.apply_progress(old,data)
	check(old.mp.dj==0 and old.loadouts.dj.size()==3 and old.spellbook.is_empty(),"older saves gain the new guests")

func routes():
	var Data = game.progression.Data
	var model = game.progression.get_script().new()
	var joined := {"nobody":true}
	model.unlocked_heroes = joined
	var progress := true
	while progress:
		progress = false
		for id in Data.HEROES:
			if not model.unlocked_heroes.has(id) and model.node_state(id)=="Available":
				model.unlock(id)
				progress = true
		# Raise every joined guest, one rank at a time.
		for id in model.unlocked_heroes:
			if model.rank(id)<5:
				model.mp[id] = Data.POINTS[model.rank(id)+1]
				progress = true
	check(model.unlocked_heroes.size()==17 and Data.HEROES.size()==17,"all seventeen are reachable")
	for id in Data.HEROES:
		var total := 0
		for row in Data.CHALLENGES[id]:total += row[5]
		check(Data.CHALLENGES[id].size()>=30 and Data.CHALLENGES[id].size()<=42 and total>=1000,"mastery reaches S "+id)

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007d/kits"))
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007d-test-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	check(AudioServer.is_bus_mute(0),"audio stays muted")
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	game.progression.facts["Nowhere"] = true
	game.go("woods",0)
	await frames(50)
	await dj()
	await necromancer()
	await hyppoe()
	saves()
	routes()
	game.queue_free()
	await frames(10)
	print("KITS 007D FAIL" if failed else "KITS 007D PASS")
	quit(int(failed))
