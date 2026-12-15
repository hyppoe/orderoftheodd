extends "res://tests/battle.gd"
const Data = preload("res://resources/progression/odd.gd")
const Order = preload("res://resources/characters/order.gd")
const State = preload("res://scripts/progression/state.gd")
const Codec = preload("res://scripts/save/codec.gd")
const Run = preload("res://scripts/dungeon/run.gd")
const OUT := "007a/"
var w
var f
var foe

func mastery_model():
	var model := State.new()
	check(Data.ROSTER_TREE.size()==17 and Data.HEROES.size()==10,"17 nodes, ten live guests")
	check(model.node_state("nobody")=="Unlocked" and model.node_state("puddle")=="Locked","new-profile roster")
	check(not model.unlock("clown"),"branch prerequisite enforced")
	for row in Data.CHALLENGES.nobody:
		if row[3]==0 and model.rank("nobody")<1:
			for i in row[2]:model.event("nobody",row[1])
	check(model.rank("nobody")==1 and model.node_state("rat")=="Available","opening lessons earn D")
	check(model.unlock("rat") and model.unlock("puddle"),"both D invitations can be accepted")
	var money := model.scraps
	for id in Data.HEROES:
		check(Data.CHALLENGES[id].size() in range(30,41),"challenge count "+id)
		var challenge_ids := {}
		var mp := 0
		for row in Data.CHALLENGES[id]:
			check(not challenge_ids.has(row[0]) and row[5]>=10 and row[5]<=150,"unique mastery reward "+row[0])
			challenge_ids[row[0]] = true
			mp += row[5]
		check(mp>1000,"excess MP "+id)
		for tier in 8:
			for row in Data.CHALLENGES[id]:
				if row[3]<=mini(tier,5):
					for i in row[2]+1:model.event(id,row[1])
		check(model.rank(id)==5,"S reachable through achievements "+id)
	check(model.node_state("magician")=="Available","Clown B opens magician")
	check(model.node_state("pigeon")=="Not Implemented" and not model.unlock("pigeon",true),"placeholder cannot be forced playable")
	check(model.node_state("brick")=="Available" and model.node_state("toaster")=="Available","authored and provisional routes open")
	check(model.scraps>=money and model.mp.nobody>=1000,"mastery never spends currency")
	var previous: int = model.mp.rat
	for i in 30:model.event("rat","poison")
	check(model.mp.rat==previous,"MP cannot be earned twice for one achievement")
	check(not model.equip("puddle","active",0,"filthy_trail"),"signature immutable")
	check(model.select("puddle",1) and model.equip("puddle","active",1,"filthy_trail"),"shared slot")
	check(model.equip("puddle","passive",1,"contamination"),"shared passive slot")
	model.select("puddle",2)
	check(model.loadout("puddle").active[1]=="glob","separate loadouts")
	model.select("puddle",1)
	var restored := State.new()
	Codec.apply_progress(restored,Codec.snapshot(model))
	check(restored.loadout("puddle").active[1]=="filthy_trail" and restored.loadout("puddle").passive[1]=="contamination","saved borrowed build")
	var legacy := Codec.snapshot(State.new())
	legacy.erase("mastery_version")
	legacy.erase("legacy_borrowed")
	legacy.mp = {"nobody":7,"puddle":3,"guest_future":32}
	legacy.unlocked_heroes.puddle = true
	legacy.completed["n.chain"] = true
	legacy.counters["n.chain"] = 5
	legacy.loadouts.nobody[0].active[0] = "burst"
	var migrated := State.new()
	Codec.apply_progress(migrated,legacy)
	check(migrated.rank("nobody")==3 and migrated.rank("puddle")==1,"legacy thresholds retain rank")
	check(migrated.unlocked_heroes.puddle and migrated.completed["n.chain"] and migrated.mp.guest_future==32 and migrated.loadout("nobody").active.slice(0,2)==["bash","burst"],"legacy unlocks, counters, IDs and borrowed signature survive")

func book_capture():
	await tap(KEY_P,19)
	check(game.journal.visible and game.journal.CHART.size.x>500,"The Odd opens")
	check(game.journal.buttons.size()>=16,"whole tree is drawn")
	await shot(OUT+"tree")
	await tap(KEY_RIGHT,9)
	await shot(OUT+"mastery")
	await tap(KEY_RIGHT,9)
	await shot(OUT+"loadouts")
	await tap(KEY_ESCAPE,1)
	check(game.journal.visible and game.current.process_mode==Node.PROCESS_MODE_DISABLED,"journal holds gameplay during exit")
	await tap(KEY_P,2)
	await frames(17)
	check(not game.journal.visible and game.current.process_mode==Node.PROCESS_MODE_INHERIT,"repeated input cannot restart closing journal")

func prepare(hero: int):
	game.go("grove",hero)
	await frames(48)
	w = game.current
	f = w.player.fighter
	foe = w.fighters[2]
	foe.stun = 10.0
	foe.get_parent().global_position = Vector2(522,351)
	foe.get_parent().home = Vector2(522,351)
	foe.health.hp = 90
	await place(484,352)
	f.health.god = true

func cast(id: String, delay: int, direction := Vector2.RIGHT):
	f.move = {}
	f.cooldown[id] = 0.0
	check(f.start(id,direction),"started "+id)
	await frames(delay)

func kit(hero: int):
	await prepare(hero)
	var id: String = Data.HEROES[hero]
	check(f.hero_id==id and f.ability(0)==Order.KITS[id].specials[0],"kit "+id)
	if id=="nobody":check(f.ultimate_id()=="","Nobody has no ultimate")
	f.charge = 0.0
	await frames(35)
	check(f.charge==0.0,"idle gives no charge "+id)
	if hero>=2:await shot(OUT+id+"-idle")
	var original: int = foe.health.hp
	await cast(f.kit.combo[0],21)
	check(foe.health.hp<original,"main dealt damage "+id)
	var signature: String = f.ability(0)
	if id!="mole":await cast(signature,33)
	match id:
		"rat":
			check(f.field.statuses.has(foe.get_instance_id()),"poison applied")
			var health: int = foe.health.hp
			await frames(50)
			check(foe.health.hp<health,"poison ticks")
			await cast(f.ability(1),19)
			check(f.field.trail>0,"poison trail active")
			await cast(f.ability(2),40)
			check(f.field.effects.any(func(e):return e.kind=="cloud"),"bomb leaves cloud")
		"clown":
			check(foe.health.hp<original-4,"spring trap struck")
			await cast(f.ability(1),24)
			check(f.field.effects.any(func(e):return e.kind=="decoy"),"decoy placed")
			await cast(f.ability(2),22)
			check(f.field.effects.any(func(e):return e.kind=="balloon"),"balloon attached")
		"mole":
			await cast("surprise_excavation",40)
			check(f.is_burrowed() and w.player.get_node("Actor").buried,"visible dirt and underground state")
			var start: Vector2 = w.player.position
			key(KEY_S,true)
			await frames(13)
			key(KEY_S,false)
			check(w.player.position.y>start.y+14,"burrow steering")
			check(f.start(f.kit.evade,Vector2.LEFT) and not f.is_burrowed(),"deliberate resurfacing")
			await frames(46)
			check(f.field.ambush>0,"emergence primes an ambush")
			await cast(f.ability(1),25,Vector2.UP)
			check(f.field.effects.any(func(e):return e.kind=="sink"),"sinkhole pulls")
			await cast(f.ability(2),28,Vector2.UP)
			check(f.field.effects.any(func(e):return e.kind=="eruption"),"fault line eruptions")
		"magician":
			check(f.field.allies.size()==3,"Hat Trick summons three")
			await cast(f.ability(1),24)
			check(f.field.rally>0.0,"Rabbit Rally boost")
			await cast(f.ability(2),26)
			check(f.field.allies.any(func(a):return a.kind=="giant"),"giant bunny")
			var ally: Dictionary = f.field.allies.front()
			var health: int = ally.hp
			check(f.field.harm_allies(ally.at,12,1,foe) and ally.hp==health-1,"enemy can harm a summon")
	if id=="puddle":
		check(f.ability(1)=="glob" and not w.player.profile.illustrated,"existing liquid kit")
		await cast("glob",29)
	if id=="nobody":return
	f.move = {}
	f.charge = 100.0
	var ultimate: String = f.ultimate_id()
	await tap(KEY_X,17)
	check(f.charge<8.0 and f.move.get("id")==ultimate,"ultimate consumes meter "+id)
	if id=="puddle":
		key(KEY_D,true)
		await frames(14)
		key(KEY_D,false)
		check(w.player.get_node("Actor").morph>.85 and w.player.get_node("Actor").position.y==0,"Flash Flood remains grounded")
	else:
		await shot(OUT+id)
	if id=="magician":
		check(f.field.allies.size()<=Order.SUMMON.cap,"army obeys cap")
		check(f.field.allies.any(func(a):return not a.travel),"ultimate summons are temporary")

func check_passive_limits():
	await prepare(2)
	var second = w.fighters[3]
	second.get_parent().global_position = foe.global_position+Vector2(29,15)
	second.get_parent().home = second.global_position
	f.field.apply_poison(foe,4)
	f.strike(foe,{"id":"rotten_bite","damage":140,"push":0},Vector2.RIGHT)
	check(f.field.statuses.get(second.get_instance_id(),{}).get("stacks",0)==2,"Contamination spreads bounded poison")
	check(f.field.damage_for(second,{"damage":8})>8,"Dirty Fighter reads negative status")
	var bounded: float = f.charge
	for i in 20:f.gain_charge("poison")
	check(f.charge==bounded,"signature charge is throttled")
	await prepare(3)
	foe.get_parent().global_position = Vector2(570,425)
	foe.get_parent().home = foe.global_position
	w.obstacle(Vector2(552,335),Vector2(8,80))
	await frames(3)
	await cast("juggling_act",29)
	check(f.field.effects.any(func(e):return e.kind=="ball" and e.wall_turns>0),"juggling ball reflects off collision")
	f.move = {}
	check(f.start("slapstick",Vector2.LEFT),"Clown dodge starts")
	await frames(3)
	foe.strike(f,{"id":"bite","damage":1,"push":0},Vector2.LEFT)
	check(f.field.critical>0,"Comedy of Errors uses successful dodge event")
	await prepare(4)
	var wall_x: float = w.player.position.x+40
	w.obstacle(Vector2(wall_x,w.player.position.y),Vector2(13,64))
	await frames(3)
	await cast("surprise_excavation",33)
	key(KEY_D,true)
	await frames(19)
	key(KEY_D,false)
	check(w.player.position.x<wall_x-15,"controllable burrow respects terrain collision")
	await prepare(5)
	var trick: Dictionary = f.Moves.get_move("hat_trick")
	f.field.cast(trick)
	check(f.field.damage_for(foe,{"damage":8})>8,"Strength in Numbers multiplies damage within a cap")
	var first: Dictionary = f.field.allies.front()
	first.hp = 0
	await frames(3)
	check(f.field.effects.any(func(e):return e.attack.get("id")=="parting_gift"),"Parting Gift after a summon is defeated")
	var remaining: int = f.field.allies.size()
	await frames(40)
	check(f.field.allies.size()<=remaining,"secondary explosions cannot breed summons")

func expedition(hero: int):
	game.go("woods",hero)
	await frames(49)
	w = game.current
	f = w.player.fighter
	var id: String = Data.HEROES[hero]
	var site: Dictionary = w.order_sites.SITES[id]
	await place(site.at.x,site.at.y+8)
	if id=="mole":
		check(not w.order_sites.nearby(),"buried find hidden at surface")
		f.start("surprise_excavation",Vector2.RIGHT)
		await frames(34)
		await place(site.at.x,site.at.y+8)
	await tap(KEY_E,10)
	check(w.memory.seen.has(site.key),"exploration interaction "+id)
	var scraps: int = game.progression.scraps
	if site.has("exit"):check(w.player.position.distance_to(site.exit)<33,"authored route exit "+id)
	await tap(KEY_E,9)
	check(scraps==game.progression.scraps,"expedition reward deduplicated "+id)

func summon_checkpoint():
	game.prefs.visit = Run.create(5,74429)
	game.go("dungeon",5)
	await frames(53)
	w = game.current
	f = w.player.fighter
	var run = game.prefs.visit
	f.charge = 67.0
	# The Landing permits voluntary room entry, while the live summon state stays in the run.
	check(f.field.cast(f.Moves.get_move("hat_trick")),"summon before transition")
	f.field.cast(f.Moves.get_move("rabbit_rally"))
	run.remember(f)
	run.current = "nest"
	run.direction = Vector2.UP
	game.go("dungeon",5)
	await frames(52)
	w = game.current
	f = w.player.fighter
	check(is_equal_approx(f.charge,67.0) and f.field.allies.size()==3,"charge and persistent summons cross real room transition")
	var snapshot: Dictionary = run.checkpoint.duplicate(true)
	check(Codec.valid_run(snapshot,Codec.snapshot(game.progression)),"new checkpoint validation")
	var restored = Run.from_checkpoint(snapshot)
	game.prefs.visit = restored
	game.go("dungeon",5)
	await frames(52)
	f = game.current.player.fighter
	check(is_equal_approx(f.charge,67.0) and f.field.allies.size()==3 and f.field.rally>0,"charge, timed buff and summons restore at room entry")

func developer_checks():
	game.go("woods",0)
	await frames(52)
	game.active_slot = 0
	game.slot_started = true
	game.save_game()
	var path: String = game.store.path(0)
	var before := FileAccess.get_file_as_bytes(path)
	check(not before.is_empty(),"normal slot fixture written")
	await tap(KEY_QUOTELEFT,53)
	var c = game.console
	check(c.visible and game.prefs.has("dev") and game.active_slot==-1,"backtick switches to isolated development sandbox")
	var entered := FileAccess.get_file_as_bytes(path)
	check(game.store.read(0).data.progress.scraps!=78,"sandbox starts with its own purse")
	for command in ["/help","/god","/unlock all","/rank magician C","/scraps 78","/stars 3","/abilities all",
		"/nocooldown","/heal","/spawn grub","/killall","/difficulty severe","/speed 2.4","/hitboxes"]:
		check(not c.execute(command).is_empty(),"developer feedback "+command)
	check(game.progression.scraps==78 and game.progression.stars.size()==3 and game.current.player.fighter.health.god,"temporary grants and god mode")
	check(c.execute("/unlock pigeon").begins_with("Choose") and c.execute("/spawn frog").begins_with("Supported"),"invalid dev requests safe")
	await shot(OUT+"console")
	c.submit("/character magician")
	await frames(23)
	check(game.index==5 and game.current.player.fighter.hero_id=="magician","sandbox character switch")
	check(c.execute("/ultimate")=="Ultimate ready.","developer ultimate")
	check(c.execute("/reset")=="Temporary modifiers reset." and not game.current.player.fighter.health.god,"developer reset")
	c.execute("/boss gardener")
	await frames(52)
	check(game.current.dungeon and game.current.boss and game.current.boss.f.health.hp>0,"Gardener test encounter")
	c.execute("/teleport grove")
	await frames(51)
	check(game.current.training and game.prefs.has("dev"),"teleport within sandbox")
	game.save_game()
	check(FileAccess.get_file_as_bytes(path)==entered,"legitimate slot bytes untouched by all dev actions")

func transition_recording():
	for id in ["rat","clown"]:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 250
	game.progression.notices.clear()
	game.go("woods",2)
	await frames(39)
	await tap(KEY_P,30)
	await tap(KEY_ESCAPE,16)
	game.switch_guest("clown",true)
	await frames(23)
	game.prefs.visit = Run.create(3,74429)
	game.go("dungeon",3)
	await frames(37)
	game.current.draft("battle")
	await frames(28)
	await tap(KEY_RIGHT,9)
	await tap(KEY_ENTER,22)

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/"+OUT))
	mastery_model()
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007a-test-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	if "--transition" in OS.get_cmdline_user_args():
		await transition_recording()
		game.queue_free()
		await frames(9)
		quit()
		return
	check(AudioServer.is_bus_mute(0),"project audio muted")
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	game.go("woods",2)
	await frames(48)
	await book_capture()
	game.progression.notices.clear()
	game.journal.notice_seconds = 0.0
	for hero in 6:await kit(hero)
	await check_passive_limits()
	for hero in range(2,6):await expedition(hero)
	await summon_checkpoint()
	await developer_checks()
	game.queue_free()
	await frames(10)
	print("ORDER 007A FAIL" if failed else "ORDER 007A PASS")
	quit(int(failed))
