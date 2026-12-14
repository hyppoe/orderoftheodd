extends "res://tests/play.gd"
var w
var held := []
func steer(x,y):
	var next := []
	if absf(x)>9:next.append(KEY_D if x>0 else KEY_A)
	if absf(y)>9:next.append(KEY_S if y>0 else KEY_W)
	for code in held:
		if code not in next:key(code,false)
	for code in next:
		if code not in held:key(code,true)
	held = next

func follow(points):
	for point in points:
		var goal := Vector2(point[0],point[1])
		var last: Vector2 = w.player.position
		for j in 650:
			var delta: Vector2 = goal-w.player.position
			if delta.length()<16:break
			steer(delta.x,delta.y)
			await frames(1)
			if j%38==37:
				if last.distance_to(w.player.position)<3:
					print("Stuck ",w.player.position," toward ",goal)
					steer(0,0)
					return false
				last = w.player.position
	return true

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(48)
	for i in 2:
		game.go("woods",i)
		await frames(60)
		w = game.current
		key(KEY_SHIFT,true)
		var trip = await follow([[603,283],[617,11],[644,-178],[556,-304],[500,-354],[550,-480],[744,-651],[730,-848],[636,-1034],[988,-1101],[1299,-979],[1612,-1102],[1725,-1170],[1880,-1239],[2107,-1311]])
		check(trip,"walk from clearing to village")
		steer(0,0)
		key(KEY_SHIFT,false)
		print("Arrived ",i," ",w.player.position, " visits ",w.memory.seen)
		if trip:
			var hp = w.player.fighter.health.hp
			await frames(100)
			check(w.area=="town" and not w.wild and w.player.fighter.health.hp==hp,"safety")
			for mob in w.enemies:
				check(not mob.is_physics_processing() and mob.position.distance_to(mob.home)<2,"leash")
		await frames(10)
	game.queue_free()
	await frames(4)
	var until := Time.get_ticks_msec()+350
	while Time.get_ticks_msec()<until:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "WALK PASS")
	quit(int(failed))
