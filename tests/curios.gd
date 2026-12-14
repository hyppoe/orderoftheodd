extends "res://tests/play.gd"
const Catalog = preload("res://resources/dungeon/curios.gd")
const Run = preload("res://scripts/dungeon/run.gd")
const Moves = preload("res://resources/combat/moves.gd")

func prime(rng: RandomNumberGenerator,threshold: float):
	var n := 1
	while true:
		rng.seed = n
		if rng.randf()<threshold:
			rng.seed = n
			return
		n += 1

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(55)
	for hero in 2:
		var visit = Run.create(hero,903+hero)
		visit.current = "nest"
		game.prefs.visit = visit
		game.go("dungeon",hero)
		await frames(50)
		var room = game.current
		var f = room.player.fighter
		var target = room.fighters[1]
		target.get_parent().set_physics_process(false)
		var curio = visit.effects
		var basic = Moves.get_move(f.kit.combo[0])
		var special = Moves.get_move(f.kit.primary)
		var count := 0
		for id in Catalog.ITEMS:
			for _i in Catalog.ITEMS[id][3]:
				check(curio.add(id,f),"valid stack "+id)
				count += 1
			check(not curio.add(id,f),"bounded stack "+id)
		check(count==35 and curio.roll(visit.loot).is_empty(),"all capped curios removed from pool")
		var tuned = curio.adjust(basic,f)
		check(is_equal_approx(tuned.reach,basic.reach+24) and is_equal_approx(tuned.rest,basic.rest*.58),"reach and attack speed")
		check(curio.speed()>1.2 and f.health.maximum==14 and f.health.hp==14,"speed and maximum health")
		check(is_equal_approx(curio.adjust(special,f).cool,special.cool*.61),"positive special cooldown")
		check(f.health.resistance<f.kit.resistance and curio.incoming(2)==1 and curio.incoming(2)==2,"timed defense and resistance")
		curio.focus = target.get_instance_id()
		curio.streak = 3
		curio.hit_count = 2
		tuned = curio.prepare(f,target,basic)
		check(tuned.damage==basic.damage+10 and tuned.push>basic.push,"button, capped thread, thunder")
		check(curio.prepare(f,room.fighters[2],basic).damage==basic.damage+7,"thread requires same target")
		curio.stacks = {"match":2}
		target.health.hp = 16
		target.health.immunity = 0
		prime(curio.rng,.1)
		f.strike(target,basic,Vector2.RIGHT)
		check(target.scorch>0,"match applies burn through real strike")
		var hp: int = target.health.hp
		for _i in 55:target.tick(1.0/60)
		check(target.health.hp==hp-1,"burn ticks over time")
		var other = room.fighters[2]
		other.get_parent().set_physics_process(false)
		other.get_parent().position = Vector2(332,175)
		target.get_parent().position = Vector2(340,175)
		target.health.hp = 1
		target.health.immunity = 0
		other.health.immunity = 0
		curio.stacks = {"acorn":2}
		prime(curio.rng,.1)
		for _i in 70:target.tick(1.0/60)
		check(target.health.hp==0 and other.health.hp<other.health.maximum,"burn can trigger acorn burst")
		curio.stacks = {"marble":2}
		other.health.immunity = 0
		prime(curio.rng,.1)
		f.global_position = Vector2(321,175)
		f.strike(other,basic,Vector2.RIGHT)
		var marble
		for child in room.get_node("Depth").get_children():
			if child.get("kind")=="marble":marble = child
		check(is_instance_valid(marble),"marble projectile spawns from a successful hit")
		if is_instance_valid(marble):
			marble.position = Vector2(585,207)
			marble.travel = Vector2.RIGHT
			await frames(3)
			check(is_instance_valid(marble) and marble.bounces==1 and marble.travel.x<0,"marble reflects off scenery")
		curio.stacks = {"soap":2}
		f.move = {}
		f.freeze = 0
		check(f.start(f.kit.evade,Vector2.RIGHT),"dodge for soap")
		await frames(5)
		check(other.slow>0,"soap slows nearby enemies")
		curio.stacks = {"cup":2}
		f.health.hp = 5
		for _i in 3:
			curio.cup_time = 0.0
			prime(curio.rng,.1)
			curio.hit(f,other,special)
		check(f.health.hp==7 and curio.healing_used.nest==2,"cup limit prevents extra healing")
		visit.remember(f)
		visit.restore(f)
		curio.cup_time = 0.0
		prime(curio.rng,.1)
		curio.hit(f,other,special)
		check(f.health.hp==7,"healing limit survives re-entry")
		var rare := [0,0]
		for luck in 2:
			curio.stacks = {"shoe":luck*2}
			visit.loot.seed = 7190
			for _i in 150:
				for id in curio.roll(visit.loot):
					if Catalog.ITEMS[id][2]>=2:rare[luck] += 1
		check(rare[1]>rare[0],"horseshoe weights upper rarities")
	game.queue_free()
	await frames(5)
	for _i in 25:
		OS.delay_msec(8)
		await process_frame
	print("CURIO FAIL" if failed else "CURIO PASS all 15, both kits")
	quit(int(failed))
