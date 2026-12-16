extends SceneTree
# Frame cost of the testing ground beside the training grove (windowed, vsync off).
var game

func _initialize():
	run.call_deferred()

func frames(n):
	for i in n: await process_frame

func run():
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	game.prefs.dev = {}
	game.active_slot = -1
	for scene in ["grove","proving"]:
		game.go(scene,0)
		await create_timer(3.0).timeout
		var total := 0.0
		var worst := 0.0
		var slow := []
		var last := Time.get_ticks_usec()
		for i in 600:
			await process_frame
			var now := Time.get_ticks_usec()
			var ms := (now-last)/1000.0
			last = now
			total += ms
			worst = maxf(worst,ms)
			if ms>12: slow.append([i,snappedf(ms,.1)])
		print("PERF %s mean %.2f ms worst %.2f ms nodes %d draws %d"%[scene,total/600.0,worst,get_node_count(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		print("PERF slow ",slow)
	quit(0)
