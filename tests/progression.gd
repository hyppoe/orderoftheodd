extends "res://tests/battle.gd"
const State = preload("res://scripts/progression/state.gd")
const Data = preload("res://resources/progression/odd.gd")
const Moves = preload("res://resources/combat/moves.gd")

func unlock(s,hero: String,through: int):
	for item in Data.CHALLENGES[hero]:
		if item[3]>through:continue
		for _i in item[2]:s.event(hero,item[1])

func run():
	var model := State.new()
	check(not model.requirements(Data.TREE["odd.two_c"]),"joint tree starts locked")
	unlock(model,"nobody",1)
	check(model.rank("nobody")>=2 and model.rank("puddle")==0,"independent MP and F-D-C")
	unlock(model,"puddle",1)
	check(not model.requirements(Data.TREE["odd.two_c"]),"quest/discovery dependency")
	model.discover("Nowhere")
	var purse := model.scraps
	var milestone_stars := model.stars.size()
	model.discover("Nowhere")
	check(model.scraps==purse and model.stars.size()==milestone_stars and model.stars.has("Nowhere") and model.stars.has("odd.two_c"),"deduplicated Stars and Scraps")
	check(model.requirements(Data.TREE["odd.two_c"]),"joint tree unlocked")
	var id := model.begin_run()
	check(model.finish_run(id,"nobody","abandoned",50),"close abandoned run")
	check(not model.finish_run(id,"nobody","victory",12) and model.scraps==purse+10,"cannot settle twice")
	id = model.begin_run()
	check(model.finish_run(id,"puddle","defeat",5) and model.scraps==purse+11,"defeat retains configured escrow")
	id = model.begin_run()
	check(model.finish_run(id,"puddle","victory",12) and model.scraps==purse+69,"victory and first milestone pay once")
	check(not model.finish_run(id,"puddle","victory",12),"victory replay idempotent")
	unlock(model,"nobody",4)
	check(model.rank("nobody")==5 and model.rank("puddle")>=2,"B-A-S and independent mastery")
	check(model.access("roots").open and model.access("roots").recommended==1,"recommended power is advisory")
	check(not model.purchase("heart",false),"workshop-only purchase")
	var star_count := model.stars.size()
	var saved_mp: int = model.mp.nobody
	for _i in 5:model.purchase("heart",true)
	check(model.scraps>=0 and model.stars.size()==star_count and model.owned("heart")<4 and model.mp.nobody==saved_mp,"purchase leaves MP and Stars alone")
	capture = DisplayServer.get_name()!="headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(55)
	var s = game.progression
	game.go("woods",0)
	await frames(50)
	await tap(KEY_P,7)
	check(game.journal.visible,"open journal with P")
	await shot("006a/odd")
	await tap(KEY_RIGHT,5)
	await shot("006a/mastery")
	await tap(KEY_ESCAPE,16)
	check(not game.journal.visible,"resume after journal")
	unlock(s,"nobody",1)
	unlock(s,"puddle",1)
	s.mp.rat = 1000
	s.mp.clown = 1000
	s.mp.nobody = 1000
	s.mp.puddle = 1000
	for hero in 2:
		var key_id: String = Data.HEROES[hero]
		var borrowed := "glob" if hero==0 else "fault_line"
		if hero==1:s.mp.mole = 1000
		check(s.select(key_id,1) and s.equip(key_id,"active",1,borrowed),"free cross-character equip")
		check(not s.equip(key_id,"active",2,borrowed),"no duplicate slot")
		check(s.equip(key_id,"passive",1,"seam"),"shared passive")
		check(s.select(key_id,0) and s.loadout(key_id).active==Data.Order.KITS[key_id].specials,"independent loadout presets")
		s.select(key_id,1)
		game.go("grove",hero)
		await frames(52)
		var world = game.current
		var target = world.fighters[1]
		var before: int = target.health.hp
		await place(target.global_position.x-37,target.global_position.y)
		aim_at(target.global_position-Vector2(0,17))
		await tap(KEY_Q,13)
		var f = world.player.fighter
		check(f.move.id==borrowed and f.cooldown[borrowed]>0 and target.health.hp==before and (f.hits.has(target) or f.Order.EFFECTS.has(borrowed) or borrowed=="glob"),"borrowed move, aim, cooldown and practice hit")
		check(is_equal_approx(f.health.resistance,f.kit.resistance*.8),"passive applies to either body")
		await place(world.player.position.x,world.player.position.y)
		await tap(KEY_P)
		check(not game.journal.visible,"mid-move loadout blocked")
		await frames(43)
		await tap(KEY_P)
		if game.journal.visible:
			await tap(KEY_RIGHT)
			await tap(KEY_RIGHT)
			await shot("006a/abilities")
			await tap(KEY_ESCAPE)
	unlock(s,"puddle",2)
	check(s.slot_count("puddle","active")==3 and s.equip("puddle","active",2,"plague_bomb"),"third slot unlocks at B")
	game.go("grove",1)
	await frames(65)
	var swimmer = game.current.player.fighter
	await tap(KEY_F,12)
	check(swimmer.move.get("id")=="plague_bomb","third slot runs through real input")
	s.credit("test/purse",150)
	game.go("room/workshop",1)
	await frames(50)
	var w = game.current
	var at: Vector2 = w.sites.brass.position
	await place(at.x,at.y+40)
	await tap(KEY_E,9)
	check(w.bubble.active,"Brass keeps the first conversation")
	await tap(KEY_ESCAPE,14)
	await tap(KEY_E,9)
	check(game.journal.visible and game.journal.vendor,"Brass opens workshop journal")
	await shot("006a/workshop")
	var balance: int = s.scraps
	await tap(KEY_ENTER)
	check(s.owned("heart")==1 and s.scraps==balance-14,"actual workshop purchase")
	await tap(KEY_ESCAPE,15)
	var run = preload("res://scripts/dungeon/run.gd").create(1,905)
	game.prefs.visit = run
	game.go("dungeon",1)
	await frames(70)
	check(game.current.player.fighter.health.maximum==12,"workshop upgrade applies in dungeon")
	var opening_balance: int = s.scraps
	run.defeated = 12
	run.unbanked = 12
	run.damage_taken = true
	game.current.complete_boss()
	check(s.scraps==opening_balance+59 and s.stars.has("dungeon/rotten_roots/standard"),"real run result settled")
	game.current.open_modal("summary")
	check(s.scraps==opening_balance+59,"repeated modal does not repay")
	await tap(KEY_ENTER,51)
	var discoveries: int = Data.MILESTONES.Nowhere[1]+Data.MILESTONES["odd.two_c"][1]+State.Accomplishments.ITEMS.nowhere[6]
	check(game.prefs.visit==null and s.scraps==opening_balance+59+discoveries and s.facts.has("odd.two_c"),"transition preserves bank and separately credits town and joint discoveries")
	game.queue_free()
	await frames(8)
	for _i in 24:
		OS.delay_msec(8)
		await process_frame
	print("PROGRESSION FAIL" if failed else "PROGRESSION PASS")
	quit(int(failed))


