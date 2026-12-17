extends "res://tests/battle.gd"
const Codec = preload("res://scripts/save/codec.gd")
const Progress = Codec.Progress
const Tier = Progress.Difficulty
const Run = Codec.Run
var directory := ""
var captured_resume := false

func boot():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = directory
	root.add_child(game)
	await frames(50)

func close_game():
	game.queue_free()
	await frames(6)

func pick_slot(slot: int):
	await tap(KEY_ENTER,47)
	check(game.pending=="slots","Play opens the three slots")
	for i in slot:await tap(KEY_RIGHT)
	await tap(KEY_ENTER,48)

func model_checks():
	var model := Progress.new()
	for i in Tier.ORDER.size():
		var id: String = Tier.ORDER[i]
		check(model.tier_open(id),"tier opens after its predecessor "+id)
		if i+1<Tier.ORDER.size():check(not model.tier_open(Tier.ORDER[i+1]),"next tier initially locked")
		var expected := Tier.payout(17,"victory",id)
		var serial := model.begin_run()
		var before := model.scraps
		check(model.finish_run(serial,"nobody","victory",17,id,false),"settle tier "+id)
		check(model.scraps>=before+expected+Tier.TIERS[id].first,"first clear payout")
		check(model.stars.has("dungeon/rotten_roots/"+id),"first clear star")
		var stars := model.stars.size()
		before = model.scraps
		check(not model.finish_run(serial,"nobody","victory",17,id,false) and model.scraps==before,"same run cannot pay twice")
		check(model.finish_run(model.begin_run(),"nobody","victory",17,id,false) and model.scraps==before+expected and model.stars.size()==stars,"replay only pays bank")
		for sample in 24:
			var layout := Run.Generator.generate(sample,id)
			check(Run.Generator.validate(layout),"tier layout validation %s %s" % [id,sample])
			if i>0:
				var base := Run.Generator.generate(sample)
				check(layout.rooms.hollow.waves.size()>=base.rooms.hollow.waves.size(),"higher tier wave depth")
	var rolls := [0,0]
	for trial in 300:
		for i in 2:
			var random := RandomNumberGenerator.new()
			random.seed = trial
			var upgrades := Run.Upgrades.new(0)
			for item in upgrades.roll(random,i*4):
				if upgrades.Catalog.ITEMS[item][2]>=2:rolls[i] += 1
	check(rolls[1]>rolls[0],"higher tiers draft more rare curios")
	for outcome in ["defeat","abandoned"]:
		var before := model.scraps
		check(model.finish_run(model.begin_run(),"puddle",outcome,17,"peculiar"),"terminal "+outcome)
		check(model.scraps==before+Tier.payout(17,outcome,"peculiar"),"configured retention "+outcome)
	var wounded := Progress.new()
	wounded.finish_run(wounded.begin_run(),"nobody","victory",3,"standard",true)
	check(not wounded.accomplishments.has("flawless"),"damage blocks flawless")
	for hero in Progress.Data.HEROES:
		for entry in Progress.Data.CHALLENGES[hero]:
			for i in entry[2]:model.event(hero,entry[1])
		check(model.rank(hero)==5,"rank S triggers for "+hero)
	for id in ["Nowhere","roots.choir","roots.pickled_pea"]:model.discover(id)
	model.accomplish("secret.roots")
	model.accomplish("box.sure")
	for id in Progress.Accomplishments.ITEMS:
		var item: Array = Progress.Accomplishments.ITEMS[id]
		check(model.accomplishments[id]==item[3] and model.claims.has("accomplishment/"+id),"achievement credited "+id)
		check(ResourceLoader.exists("res://assets/illustrated/kept_"+id+".svg"),"achievement has an icon "+id)
		var before := model.scraps
		model.accomplish(item[2])
		check(model.scraps==before,"achievement cannot pay twice "+id)
	check(model.keepsakes.has("cosmetic.sprout_seal") and model.keepsakes.has("lore.pea_label"),"cosmetic and later lore flag")
	var snapshot := Codec.snapshot(model)
	snapshot.loadouts.nobody[2].active[1] = "future_spell"
	snapshot.loadouts["future_guest"] = snapshot.loadouts.nobody.duplicate(true)
	snapshot.mp.future_guest = 9
	snapshot.unlocked_heroes.future_guest = true
	snapshot.accomplishments.future_act = 2
	var restored := Progress.new()
	check(Codec.validate_progress(snapshot),"unknown stable IDs validate")
	Codec.apply_progress(restored,snapshot)
	check(Codec.snapshot(restored)==snapshot,"unknown content survives a round trip")

func travel(id: String):
	var room = game.current
	for dir in room.visit.edges[room.visit.current]:
		if room.visit.edges[room.visit.current][dir].id==id:
			var at: Vector2 = room.doors[dir]-dir*(24 if room.visit.edges[room.visit.current][dir].tag=="hidden" else 32)
			await place(at.x,at.y)
			await tap(KEY_E,51)
			check(game.current.visit.current==id,"walked to "+id)
			return
	check(false,"no route to "+id)

func finish_encounter():
	var room = game.current
	for i in 5:
		for enemy in room.fighters.duplicate():
			if not enemy.hero and enemy.health.hp>0:enemy.health.damage(1000,Vector2.ZERO,0)
		await frames(87)
		if room.modal=="draft":
			await tap(KEY_ENTER,14)
			break
	check(room.state()=="cleared","combat resolves and draft is taken")

func suspend_and_resume(slot: int):
	await tap(KEY_F5,53)
	check(game.pending=="title","F5 saved and returned to title")
	await close_game()
	await boot()
	await pick_slot(slot)
	check(game.pending=="suspended","slot presents suspended run after re-instantiation")
	if slot==0 and not captured_resume:
		captured_resume = true
		await shot("006b/resume")
	await tap(KEY_ENTER,47)
	check(game.pending=="dungeon" and game.prefs.visit!=null,"resume opens room")

func dungeon_roundtrip(slot: int):
	var hero := slot
	await pick_slot(slot)
	check(game.pending=="pick","empty slot opens guest choice")
	if hero==1:
		game.progression.mp.nobody = 100
		game.progression.unlock("puddle")
		game.go("pick",0)
		await frames(44)
		await tap(KEY_RIGHT)
	await tap(KEY_ENTER,49)
	check(game.current.index==hero,"guest choice persisted")
	var model = game.progression
	model.discover("well")
	model.credit("test/purse",70+slot*20)
	check(model.purchase("heart",true),"permanent purchase before run")
	model.select(Progress.Data.HEROES[hero],2)
	game.prefs.memory.flags.cut = true
	game.prefs.memory.conversations["brass."+Progress.Data.HEROES[hero]] = 2
	# This flow exercises the preserved prototype roots; new journeys wake in Nowhere.
	while game.get_node("Wipe").busy:await frames(1)
	game.go("woods",hero)
	await frames(60)
	await place(322,-2001)
	await tap(KEY_E)
	var surface = game.current
	check(surface.picking_tier,"difficulty selector opens at the roots")
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	check(surface.picking_tier and game.prefs.visit==null,"locked tier cannot enter")
	if hero==0:await shot("006b/difficulty")
	await tap(KEY_UP)
	await tap(KEY_ENTER,86)
	var run = game.prefs.visit
	check(run.tier=="standard" and run.progression_id==1,"first slot run uses Standard and its own serial")
	var fighter = game.current.player.fighter
	fighter.health.damage(2,Vector2.ZERO,.7)
	fighter.cooldown.bash = 2.1
	fighter.boost = 1.3
	run.effects.add("shoe",fighter)
	run.effects.cup_time = 4.0
	await travel("nest")
	run = game.prefs.visit
	var entry: Dictionary = run.checkpoint.duplicate(true)
	var progress := Codec.snapshot(game.progression)
	check(entry.stats.hp==10 and entry.stats.cd.bash>1 and entry.stats.boost>0 and entry.cup>3,"room checkpoint carries HP, cooldowns and effects")
	for attempt in 2:
		var room = game.current
		fighter = room.player.fighter
		fighter.health.immunity = 0
		fighter.health.damage(4,Vector2.ZERO,0)
		fighter.progress_event("basic")
		await finish_encounter()
		check(run.unbanked>entry.unbanked and run.rewards.size()>entry.rewards.size(),"partial room has unbanked loot and a draft")
		check(Codec.snapshot(game.progression)==progress,"uncommitted room earns no permanent counters yet")
		await suspend_and_resume(slot)
		run = game.prefs.visit
		check(run.current=="nest" and run.states.nest=="active" and run.unbanked==entry.unbanked and run.rewards==entry.rewards,"resume restarts encounter and rolls back loot")
		check(run.checkpoint==entry and Codec.snapshot(game.progression)==progress,"byte-equivalent checkpoint state and no repeat progression")
		check(run.layout==entry.layout and run.character==hero,"layout and guest survive restart")
	game.current.player.fighter.progress_event("basic")
	await finish_encounter()
	var loot: int = run.unbanked
	await travel("lamp")
	var lamp: Dictionary = run.checkpoint.duplicate(true)
	check(game.progression.counters.get("nobody.first" if hero==0 else "puddle.first")==1,"only the completed attempt credits the basic challenge once")
	check(lamp.states.nest=="cleared" and lamp.unbanked==loot and not lamp.rewards.is_empty(),"following room commits finished fight and curio")
	var banker: int = game.progression.scraps
	var proof := preload("res://scripts/save/slots.gd").new()
	proof.directory = directory+"/resume-proof"
	check(proof.write(slot,game.store.read(slot).data)==OK,"store a suspended fixture for a separate process")
	var world = game.prefs.memory
	check(world.seen.has("Rotten Roots") and world.flags.cut and world.fog!=null and world.conversations.size()>0,"overworld state separate from dungeon")
	await suspend_and_resume(slot)
	run = game.prefs.visit
	check(run.current=="lamp" and run.checkpoint==lamp and game.progression.scraps==banker,"second room restore keeps committed fight once")
	if hero==0:
		await tap(KEY_ESCAPE)
		check(game.current.modal=="pause","Escape shows suspend and abandon choices")
		await tap(KEY_E)
		check(game.current.modal=="abandon","abandon requires confirmation")
		await tap(KEY_ENTER,8)
		check(run.outcome=="abandoned" and game.progression.scraps==banker+Tier.payout(loot,"abandoned",run.tier),"actual abandon retains the configured bank")
	else:
		game.current.player.fighter.health.immunity = 0
		game.current.player.fighter.health.damage(100,Vector2.ZERO,0)
		await frames(67)
		check(run.outcome=="defeat" and game.progression.scraps==banker+Tier.payout(loot,"defeat",run.tier),"actual defeat retains the configured bank")
	var saved: Dictionary = game.store.read(slot).data
	check(saved.run.is_empty() and saved.progress.claims.has("run/1") and saved.progress.run_serial==1,"settlement atomically removes run and keeps claim")
	await tap(KEY_ENTER,54)
	game.go("title",hero)
	await frames(49)

func tier_gameplay():
	await pick_slot(2)
	await tap(KEY_ENTER,49)
	var model = game.progression
	for id in Tier.ORDER:
		while game.get_node("Wipe").busy:await frames(1)
		if game.pending!="woods":
			game.go("woods",0)
			await frames(49)
		await place(322,-2001)
		await tap(KEY_E)
		for i in Tier.ORDER.find(id):await tap(KEY_DOWN)
		await tap(KEY_ENTER,83)
		var run = game.prefs.visit
		check(run!=null and run.tier==id,"actual selection uses "+id)
		await travel("nest")
		var foe = game.current.fighters[1]
		foe.stun = 0
		var attack_id: String = foe.kit.combo[0]
		foe.start(attack_id,Vector2.RIGHT)
		check(is_equal_approx(foe.move.wind,foe.Moves.get_move(attack_id).wind*Tier.TIERS[id].tempo),"tier enemy attack frequency")
		if Tier.TIERS[id].pulse>0:
			game.current.root_clock = .951
			await frames(3)
			check(game.current.root_mark!=Vector2.ZERO,"environmental warning marks player position")
		# Drive the actual boss scene and death callback. Full Standard fights live in tests/runs.gd.
		run.current = "garden"
		run.direction = Vector2.UP
		run.remember(game.current.player.fighter)
		game.go("dungeon",0)
		await frames(49)
		var boss = game.current.boss
		if game.current.modal=="intro":await tap(KEY_ENTER)
		check(boss.tempo==Tier.TIERS[id].tempo and boss.beds==Tier.TIERS[id].beds,"Gardener applies tier tuning")
		boss.f.health.damage(999,Vector2.ZERO,0)
		await frames(202)
		check(run.outcome=="victory" and model.tier_clears.has(id),"actual boss outcome unlocks tier "+id)
		await tap(KEY_ENTER,55)
	# The summary now returns to the Woods, which take longer to arrive in.
	await frames(240)
	await tap(KEY_P)
	await tap(KEY_LEFT)
	check(game.journal.tab==4 and game.journal.visible,"Accomplishments tab via journal input")
	await shot("006b/accomplishments")
	await tap(KEY_ESCAPE)
	game.go("title",0)
	await frames(49)

func recover():
	var store = game.store
	var one: Dictionary = store.read(0).data
	var two: Dictionary = store.read(1).data
	var three: Dictionary = store.read(2).data
	check(one.hero=="nobody" and two.hero=="puddle" and three.progress.tier_clears.size()==5,"three slot histories independent")
	await tap(KEY_ENTER,48)
	await shot("006b/slots")
	var primary: String = store.path(0)
	var backup: Dictionary = store.read_file(store.path(0,".backup"))
	var file := FileAccess.open(primary,FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	var recovered: Dictionary = store.read(0)
	check(recovered.status=="recovered" and recovered.data==backup.data,"checksum damage falls back to previous generation")
	check(store.write(0,recovered.data)==OK and store.read(0).status=="ready","recovery can write a new primary")
	check(store.read(1).data==two and store.read(2).data==three,"recovery leaves other slots untouched")
	var payload := var_to_bytes({"version":store.VERSION+1,"data":three})
	file = FileAccess.open(store.path(2),FileAccess.WRITE)
	file.store_buffer(store.MAGIC.to_ascii_buffer())
	file.store_buffer(store.checksum(payload))
	file.store_buffer(payload)
	file.close()
	check(store.read(2).status=="newer" and store.write(2,three)==ERR_UNAVAILABLE,"newer version is recognized and protected")
	# Restore the third test slot for the separate process verification.
	check(DirAccess.remove_absolute(store.path(2))==OK and store.write(2,three)==OK,"restore test fixture")

func run():
	var args := OS.get_cmdline_user_args()
	directory = args[0] if not args.is_empty() else OS.get_temp_dir()+"/odd-keeps-%d" % OS.get_process_id()
	capture = DisplayServer.get_name()!="headless"
	await boot()
	if args.size()>1 and args[1]=="verify":
		var store = game.store
		var data: Array = []
		for slot in 3:data.append(store.read(slot).get("data",{}))
		check(data[0].get("hero")=="nobody" and data[1].get("hero")=="puddle","fresh process loads both guest slots")
		check(data[2].get("progress",{}).get("tier_clears",{}).size()==5,"fresh process loads Peculiar completion")
		for slot in 2:
			await close_game()
			await boot()
			game.store.directory = directory+"/resume-proof"
			await pick_slot(slot)
			check(game.pending=="suspended","fresh process finds suspended slot")
			await tap(KEY_ENTER,49)
			var run = game.prefs.visit
			check(run!=null and run.character==slot and run.current=="lamp" and run.states.nest=="cleared",
				"fresh process resumes real dungeon room for guest %d" % slot)
		print("KEEPS RESTART ", "FAIL" if failed else "PASS")
	else:
		model_checks()
		for i in 2:await dungeon_roundtrip(i)
		await tier_gameplay()
		await recover()
		print("KEEPS ", "FAIL" if failed else "PASS")
	await close_game()
	for i in 35:
		OS.delay_msec(8)
		await process_frame
	quit(int(failed))
