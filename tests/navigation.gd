extends "res://tests/play.gd"

func button(id,pressed):
	var event = InputEventMouseButton.new()
	event.button_index = id
	event.position = Vector2(185,175)
	event.pressed = pressed
	root.push_input(event,true)

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(45)
	game.go("woods",0)
	await frames(50)
	var atlas = game.get_node("Maps/Atlas")
	var p = game.current.player
	var at = p.position
	await tap(KEY_M,15)
	var initial = game.prefs.memory.fog.get_data()
	button(MOUSE_BUTTON_WHEEL_UP,true)
	button(MOUSE_BUTTON_WHEEL_UP,false)
	await frames(2)
	check(atlas.zoom>1,"wheel")
	button(MOUSE_BUTTON_LEFT,true)
	var drag = InputEventMouseMotion.new()
	drag.position = Vector2(226,175)
	drag.relative = Vector2(41,0)
	root.push_input(drag,true)
	button(MOUSE_BUTTON_LEFT,false)
	await frames(2)
	check(atlas.pan.x==-41 and p.position==at,"drag on paused map")
	check(game.prefs.memory.fog.get_data()==initial,"no survey on pan")
	await tap(KEY_ESCAPE,15)
	p.position = Vector2(322,-1940)
	await frames(4)
	key(KEY_W,true)
	await frames(41)
	key(KEY_W,false)
	await frames(4)
	await tap(KEY_E)
	check(game.current.picking_tier,"difficulty selection at the approach")
	await tap(KEY_ENTER,82)
	check(game.pending=="dungeon","approach")
	for i in 2:
		key(KEY_W,true)
		await frames(100)
		key(KEY_W,false)
		await frames(7)
	check(game.current.action=="exit" and game.current.direction==Vector2.UP,"walk to north port")
	await tap(KEY_E,54)
	check(game.prefs.visit.current=="nest" and game.current.state()=="active","walking encounter")
	game.queue_free()
	await frames(4)
	for j in 40:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "NAVIGATION PASS")
	quit(int(failed))
