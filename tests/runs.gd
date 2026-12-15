extends "res://tests/battle.gd"
const Catalog = preload("res://resources/dungeon/curios.gd")
var w
var visit
var atlas
var old_seeds := []
var first := true
var max_nodes := 0
var attacks := {}
var phases := {}
var ultimate_count := 0

func enter(hero: int):
	ultimate_count = 0
	game.go("woods",hero)
	await frames(52)
	await place(322,-2002)
	seed(59019+1111*old_seeds.size())
	await tap(KEY_E)
	check(game.current.picking_tier,"choose Rotten Roots difficulty")
	await tap(KEY_ENTER,85)
	w = game.current
	visit = game.prefs.visit
	check(is_instance_valid(w) and visit!=null,"generated run entered")
	check(not old_seeds.has(visit.seed_value) and visit.character==hero and visit.effects.stacks.is_empty(),"fresh seed and inventory")
	old_seeds.append(visit.seed_value)
	check(visit.states.size()==1 and not atlas.sheet.plotted.has("lost"),"entry fog")
	check(w.player.fighter.health.hp==w.player.fighter.kit.hp,"starting health")

func doorway(dir: Vector2):
	var p: Vector2 = w.doors[dir]-dir*(24 if w.visit.edges[w.visit.current][dir].tag=="hidden" else 30)
	await place(p.x,p.y)
	await tap(KEY_E,54)
	w = game.current

func travel(id: String):
	for dir in visit.edges[visit.current]:
		if visit.edges[visit.current][dir].id==id:
			await doorway(dir)
			check(visit.current==id,"arrived "+id)
			return
	check(false,"no port to "+id)

func use(id: String):
	var p: Vector2 = w.fixtures[id].position
	await place(p.x,p.y+40)
	await tap(KEY_E,6)

func handle_draft():
	if w.modal!="draft":return
	var offered = w.choices.slice(0,-1)
	check(offered.size()==3 and offered[0]!=offered[1] and offered[1]!=offered[2] and offered[0]!=offered[2],"unique draft")
	var t = visit.seconds
	await frames(13)
	check(visit.seconds==t and w.get_node("Depth").process_mode==Node.PROCESS_MODE_DISABLED,"draft pauses")
	if first:
		await shot("005b/curios")
		var motion := InputEventMouseMotion.new()
		motion.position = Vector2(320,185)
		root.push_input(motion,true)
		await frames(2)
		check(w.selected_choice==1,"mouse hover")
		var button := InputEventMouseButton.new()
		button.position = motion.position
		button.button_index = MOUSE_BUTTON_LEFT
		button.pressed = true
		root.push_input(button,true)
		button = button.duplicate()
		button.pressed = false
		root.push_input(button,true)
		await frames(3)
		check(visit.effects.count(offered[1])==1 and w.modal=="","mouse draft select")
		await frames(13)
		await tap(KEY_I)
		await shot("005b/inventory")
		check(w.modal=="inventory","run inventory")
		await tap(KEY_I,15)
		first = false
	else:
		await tap(KEY_RIGHT)
		await tap(KEY_ENTER,14)

func fight_live():
	var start: int = visit.defeated
	var f = w.player.fighter
	for i in 125:
		if w.state()!="active" or w.modal=="summary":break
		max_nodes = maxi(max_nodes,root.get_tree().get_node_count())
		if w.fighters.size()<2:
			await frames(12)
			continue
		var foe = w.fighters[1]
		if foe.health.hp<=0:
			await frames(26)
			continue
		var p: Vector2 = foe.global_position
		var target_pos := p
		var ranged: bool = f.kit.secondary!="" and f.cooldown.get(f.kit.secondary,0)<=0 and i%3==0
		for j in 8:
			var candidate := p+Vector2.from_angle((j+i)*PI/4)*(83 if ranged else 35)
			if not w.template.bounds.grow(-14).has_point(candidate):continue
			if w.player.fighter.blocked(p,candidate):continue
			var free := true
			for prop in w.template.props:
				if preload("res://resources/dungeon/generator.gd").block(prop).grow(13).has_point(candidate):free = false
			if free:
				target_pos = candidate
				break
		if target_pos==p and ranged:continue
		await place(target_pos.x,target_pos.y)
		if not is_instance_valid(foe):continue
		if hero_test_ultimate(f):
			await tap(KEY_X,24)
			if f.charge<10:ultimate_count += 1
		aim_at(foe.global_position-Vector2(0,17))
		if ranged:await tap(KEY_Q,12)
		else:
			await click(MOUSE_BUTTON_RIGHT if i%4==0 else MOUSE_BUTTON_LEFT)
			await frames(15 if i%4==0 else 9)
		var retreat := Vector2(80,130)
		var clearance := -1.0
		for corner in [Vector2(80,130),Vector2(560,130),Vector2(80,284),Vector2(560,284)]:
			var separation := INF
			for foe_fighter in w.fighters:
				if not foe_fighter.hero and foe_fighter.health.hp>0:
					separation = minf(separation,corner.distance_to(foe_fighter.global_position))
			if separation>clearance:
				clearance = separation
				retreat = corner
		if w.state()=="active":
			await place(retreat.x,retreat.y)
			await frames(32 if i%4==0 else 25)
		if w.player.fighter.health.hp==0:
			print("KO in ",visit.current," wave ",visit.wave_index)
			break
	check(w.state()=="cleared" and visit.defeated>start,"combat clear in "+visit.current+" HP "+str(w.player.fighter.health.hp))
	print("Clear ",visit.character," ",visit.current," HP ",f.health.hp)
	await handle_draft()

func options():
	var junction: String = visit.current
	for id in ["box","accountant","lost","chimes","tin"]:
		var origin: String = visit.edges[id].values()[0].id
		if origin!=junction:continue
		if id=="lost":
			await tap(KEY_M,14)
			check(not atlas.sheet.plotted.has("lost") and not visit.secret,"hidden route before discovery")
			await tap(KEY_M,14)
		await travel(id)
		match id:
			"box":
				await use("box")
				check(w.modal=="box","box choices")
				await shot("005b/box")
				await tap(KEY_ENTER)
				await tap(KEY_ESCAPE,14)
				await use("box")
				check(w.bubble.active and w.modal.is_empty(),"box single use")
				await tap(KEY_ESCAPE,14)
			"accountant":
				await use("accountant")
				check(w.bubble.active and visit.events.has("accountant"),"accountant dialogue")
				await frames(95)
				await shot("005b/accountant")
				await tap(KEY_ESCAPE,14)
			"lost":
				await tap(KEY_M,14)
				check(atlas.sheet.plotted.has("lost") and visit.secret,"secret charted")
				await tap(KEY_M,14)
				await use("jar")
				await tap(KEY_ESCAPE,14)
			"chimes":
				for bell in w.template.order:await use(bell)
				check(w.state()=="solved","optional puzzle")
				await handle_draft()
			"tin":
				await use("box")
				await frames(42)
				check(w.state()=="collected","limited biscuits")
		await travel(junction)
		var achievements = game.progression.accomplishments
		match id:
			"box":check(achievements.has("box"),"sure thing reveals hidden achievement")
			"lost":check(achievements.has("pocket") and achievements.has("pea"),"secret and mysterious achievements")
			"chimes":check(achievements.has("choir"),"puzzle achievement")

func duel(hero: int):
	if w.modal=="intro":
		await frames(79)
		await shot("005b/gardener-intro")
		await tap(KEY_ENTER,16)
	else:check(old_seeds.size()>1,"intro repeated unexpectedly")
	var boss = w.boss
	var f = w.player.fighter
	# Test the baseline kit independently of drafts earned on the route.
	f.curios = null
	f.health.resistance = f.kit.resistance
	f.health.maximum = f.kit.hp
	f.health.hp = f.kit.hp
	f.health.immunity = 0
	var prior := -1
	var safe_checks := 0
	for i in 62:
		if boss.state=="defeat" or w.modal=="summary":break
		var wait := 0
		while boss.state!="wind" and wait<240 and w.modal.is_empty():
			await frames(2)
			wait += 2
		if boss.state!="wind":break
		var a: int = boss.attack
		attacks[a] = true
		phases[boss.phase] = true
		if a==0 and hero==0 and prior==-1:
			await shot("005b/gardener-sweep")
			prior = 0
		if a==1 and hero==0 and prior==0:
			await shot("005b/gardener-growth")
			prior = 1
		var safest := Vector2(81,130)
		var distance := -1.0
		for p in [Vector2(81,130),Vector2(554,130),Vector2(81,282),Vector2(554,282)]:
			var d: float = p.distance_to(boss.anchor)
			for mark in boss.marks:d = minf(d,p.distance_to(mark))
			for bed in boss.seedbeds:d = minf(d,p.distance_to(bed.at))
			if d>distance:
				safest = p
				distance = d
		await place(safest.x,safest.y)
		var hp: int = f.health.hp
		while boss.state in ["wind","strike"] and w.modal.is_empty():await frames(2)
		check(f.health.hp==hp,"avoidable "+str(a))
		safe_checks += 1
		if boss.state!="recover":continue
		var at: Vector2 = boss.global_position
		var offset := -40 if at.x>320 else 40
		for bed in boss.seedbeds:
			if (at+Vector2(offset,0)).distance_to(bed.at)<23:offset *= -1
		await place(at.x+offset,at.y)
		if hero_test_ultimate(f):
			await tap(KEY_X,25)
			if f.charge<10:ultimate_count += 1
		aim_at(boss.global_position-Vector2(0,17))
		await click(MOUSE_BUTTON_RIGHT if i%3==0 else MOUSE_BUTTON_LEFT)
		await frames(24)
	await frames(205)
	check(safe_checks>=8 and w.modal=="summary" and visit.outcome=="victory","baseline boss victory "+str(hero))

func full_run(hero: int):
	await enter(hero)
	await travel("nest")
	if hero==0:await shot("005b/nursery")
	await fight_live()
	if w.modal=="summary":return
	await options()
	await travel("lamp")
	await use("lampstand")
	await tap(KEY_ESCAPE,14)
	await options()
	var route = ["spores"] if old_seeds.size()==1 else ["ridge","under","bridge"]
	route.append_array(["mill","refuge","hollow","gate"])
	for id in route:
		await travel(id)
		if w.state()=="active":await fight_live()
		if failed or w.modal=="summary":return
		if id in ["refuge","bridge"]:
			await use("lampstand")
			var hp: int = w.player.fighter.health.hp
			await tap(KEY_ESCAPE,14)
			await use("lampstand")
			check(w.player.fighter.health.hp==hp,"rest single use")
			await tap(KEY_ESCAPE,14)
		await options()
	await tap(KEY_M,16)
	await shot("005b/layout")
	await tap(KEY_M,15)
	await travel("garden")
	await duel(hero)
	await shot("005b/victory"+str(hero))
	print("VICTORY ",hero," seed ",visit.seed_value," in-game seconds ",visit.seconds," foes ",visit.defeated," ultimates ",ultimate_count)
	await tap(KEY_ENTER,50)
	check(game.pending=="door/inn" and game.prefs.visit==null and game.current.player.fighter.curios==null,"victory exit and cleanup")
	check(game.current.sites.has("sprout"),"victory sprout in Nowhere")

func hero_test_ultimate(f) -> bool:
	return f.hero_id in ["rat","magician"] and f.charge>=100 and f.move.is_empty()

func run():
	capture = DisplayServer.get_name()!="headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(55)
	atlas = game.get_node("Maps/Atlas")
	if "--order" in OS.get_cmdline_user_args():
		for hero in [2,5]:
			var id: String = game.progression.Data.HEROES[hero]
			game.progression.unlock(id,true)
			game.progression.mp[id] = 700
			await full_run(hero)
			if found_error():return
		game.queue_free()
		await frames(10)
		print("ORDER ROUTES PASS")
		quit()
		return
	for hero in 2:
		# Mastery no longer floods in mid-run; start the bot with its second special.
		var guest: String = game.progression.Data.HEROES[hero]
		game.progression.mp[guest] = maxi(game.progression.mp[guest],100)
		await full_run(hero)
		if found_error():return
	check(attacks.size()==5 and phases.size()==3,"five attacks and three phases")
	for hero in 2:
		await enter(hero)
		await tap(KEY_ESCAPE)
		await tap(KEY_E)
		check(w.confirm_exit,"abandon warning")
		await tap(KEY_ESCAPE)
		check(not w.confirm_exit and visit.outcome=="","abandon cancel")
		await tap(KEY_ESCAPE)
		await tap(KEY_E)
		await tap(KEY_ENTER)
		check(w.modal=="summary" and visit.outcome=="abandoned","abandon summary")
		if hero==0:await shot("005b/abandon")
		await tap(KEY_ENTER,52)
		check(game.prefs.visit==null,"abandon cleanup")
		await enter(hero)
		await travel("nest")
		var f = w.player.fighter
		f.health.damage(100,Vector2.ZERO,0)
		await frames(70)
		check(w.modal=="summary" and visit.outcome=="defeat","defeat summary")
		if hero==1:await shot("005b/defeat")
		await tap(KEY_ENTER,54)
		check(game.prefs.visit==null and game.current.player.fighter.health.hp==10 and game.prefs.memory.seen.has("roots.gardener"),"safe defeat and lasting discovery")
	game.queue_free()
	await frames(6)
	for _i in 25:
		OS.delay_msec(7)
		await process_frame
	print("RUNS ", "FAIL" if failed else "PASS", " peak encounter scene nodes ",max_nodes)
	quit(int(failed))

func found_error() -> bool:
	if not failed:return false
	print("RUNS FAIL")
	quit(1)
	return true
