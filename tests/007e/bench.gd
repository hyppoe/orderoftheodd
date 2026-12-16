extends "res://tests/battle.gd"
# Frame cost in a crowded fight: 36 enemies, repeated attacks, vsync off.
func press(button,down: bool):
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.position = root.get_final_transform()*cursor
	e.pressed = down
	Input.parse_input_event(e)

func sample(seconds: int) -> Array:
	var times := []
	var last := Time.get_ticks_usec()
	for i in seconds*120:
		# Raw events, so no helper waits sit inside a timed frame.
		if i%25==0:press(MOUSE_BUTTON_LEFT,true)
		if i%25==3:press(MOUSE_BUTTON_LEFT,false)
		if i%140==60:press(MOUSE_BUTTON_RIGHT,true)
		if i%140==63:press(MOUSE_BUTTON_RIGHT,false)
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now-last)/1000.0)
		last = now
	times.sort()
	var total := 0.0
	for v in times:total += v
	return [total/times.size(),times[int(times.size()*.95)],times[int(times.size()*.99)],times[-1]]

func run():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	root.size = Vector2i(1920,1080)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007e-bench-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	for level in [0,2]:
		game.set_pixelation(level)
		game.go("woods",0)
		await frames(150)
		var world = game.current
		var quiet = await sample(4)
		var home: Vector2 = world.player.position
		for i in 36:
			var enemy = load("res://scenes/combat/enemy.tscn").instantiate()
			world.get_node("Depth").add_child(enemy)
			enemy.setup(world,["grub","spore","stump"][i%3],home+Vector2.from_angle(i*.52)*(60+i*4))
		world.player.fighter.health.maximum = 100000
		world.player.fighter.health.hp = 100000
		var busy = await sample(8)
		print("BENCH pixelation=%d quiet avg %.2f ms p95 %.2f p99 %.2f max %.2f | crowd avg %.2f ms p95 %.2f p99 %.2f max %.2f"%([level]+quiet+busy))
		print("BENCH draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," video mem MB ",snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0,.1))
	game.set_pixelation(0)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	await frames(30)
	print("BENCH fullscreen ",DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN," ",root.size)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007e"))
	capture = true
	await shot("007e/fullscreen-crowd")
	quit()
