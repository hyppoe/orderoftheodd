extends "res://tests/play.gd"
func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(50)
	await tap(KEY_F11,28)
	print("Viewport ",root.get_visible_rect()," root ",root.size," texture ",Vector2(root.get_texture().get_image().get_size())," transform ",root.get_final_transform()," mode ",root.mode)
	check(root.mode==Window.MODE_FULLSCREEN,"fullscreen mode")
	var scale_fit = minf(root.size.x/640.0,root.size.y/360.0)
	check(Vector2(root.get_texture().get_image().get_size()).distance_to(Vector2(640,360)*scale_fit)<2,"native image")
	await tap(KEY_F11,28)
	game.queue_free()
	await frames(5)
	for i in 36:
		OS.delay_msec(8)
		await process_frame
	quit(int(failed))
