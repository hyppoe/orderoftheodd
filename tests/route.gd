extends "res://tests/play.gd"

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(50)
	for i in 2:
		game.go("woods",i)
		await frames(50)
		key(KEY_S,true)
		await frames(36)
		key(KEY_S,false)
		key(KEY_D,true)
		key(KEY_SHIFT,true)
		var woods = game.current
		for j in 180:
			if woods.player.position.x>920:break
			await frames(1)
		key(KEY_SHIFT,false)
		key(KEY_D,false)
		await frames(9)
		print("East trail ",woods.player.position)
		check(woods.player.position.distance_to(woods.gate)<72,"approach")
		await tap(KEY_E,50)
		check(game.pending=="grove","enter")
		if game.pending!="grove":break
		var w = game.current
		var p = w.player
		key(KEY_S,true)
		await frames(23)
		key(KEY_S,false)
		key(KEY_D,true)
		key(KEY_SHIFT,true)
		var f = p.fighter
		for j in 950:
			if p.position.x>1930:break
			if j%50==0:await tap(KEY_SPACE,1)
			await frames(1)
		key(KEY_D,false)
		key(KEY_SHIFT,false)
		print("Mixed area ",p.position," HP ",f.health.hp)
		check(p.position.x>1930,"cross field")
		await tap(KEY_ESCAPE)
		var at = p.position
		await frames(30)
		check(p.position==at,"paused")
		await tap(KEY_ESCAPE)
		await tap(KEY_R,50)
		check(game.current.player.fighter.health.hp==10,"reset")
		await tap(KEY_ESCAPE)
		await tap(KEY_E,42)
	game.queue_free()
	await frames(4)
	for tick in 45:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "ROUTE PASS")
	quit(int(failed))
