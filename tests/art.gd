extends "res://tests/play.gd"
var folder
func snap(id):
	await frames(8)
	await shot("005a/"+folder+"/"+id)
func run():
	var mode: String = OS.get_cmdline_user_args()[0]
	capture = mode!="check"
	folder = "after" if mode=="check" else mode
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = OS.get_temp_dir()+"/odd-art-%d" % OS.get_process_id()
	root.add_child(game)
	await frames(60)
	await snap("title")
	if folder=="after":
		var swing = game.current.get_node("Key").rotation
		await frames(14)
		check(absf(game.current.get_node("Key").rotation-swing)>.001,"key swing")
		await tap(KEY_DOWN)
		await tap(KEY_ENTER,60)
		check(game.pending=="settings","settings")
		await snap("settings")
		await tap(KEY_ESCAPE,48)
		root.size = Vector2i(1130,790)
		await frames(16)
		var fit = root.get_final_transform().get_scale()
		print("Fit ",fit)
		check(absf(fit.x-fit.y)<.004 and absf(fit.x-1.766)<.01,"fit")
		root.size = Vector2i(1280,720)
		await frames(14)
	await tap(KEY_ENTER,54)
	await tap(KEY_ENTER,54)
	await snap("pair")
	await tap(KEY_ENTER,60)
	var w = game.current
	await snap("forest")
	w.player.position = Vector2(629,137)
	w.player.get_node("Camera").reset_smoothing()
	await frames(32)
	await snap("props")
	if folder!="before":
		for width in [960,1280]:
			root.size = Vector2i(width,width*9/16)
			await frames(10)
			await snap("nearest"+str(width))
			root.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
			await snap("linear"+str(width))
			root.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		if folder=="after":
			await tap(KEY_F11,28)
			check(root.mode==Window.MODE_FULLSCREEN,"fullscreen")
			await snap("fullscreen")
			await tap(KEY_F11,24)
			root.size = Vector2i(1280,720)
		key(KEY_S,true)
		var cy = w.player.get_node("Camera").get_screen_center_position().y
		for j in 80:
			await frames(1)
			var now = w.player.get_node("Camera").get_screen_center_position().y
			check(now>=cy-.1 and now-cy<4,"camera step")
			cy = now
		key(KEY_S,false)
	if folder!="study":
		w.player.position = Vector2(677,424)
		w.player.get_node("Camera").reset_smoothing()
		await frames(12)
		await tap(KEY_E,10)
		await tap(KEY_ENTER,8)
		await snap("dialogue")
		game.go("woods",1)
		await frames(60)
		await snap("puddle")
		w = game.current
		w.player.position = Vector2(2260,-1794)
		w.player.get_node("Camera").reset_smoothing()
		await frames(74)
		await snap("village")
		if folder=="after":
			await tap(KEY_M,18)
			await snap("map")
			await tap(KEY_M,18)
		await tap(KEY_E,54)
		check(game.pending=="room/library","library")
		await snap("library")
		game.prefs.visit = preload("res://scripts/dungeon/visit.gd").new()
		game.prefs.visit.current = "nest"
		game.go("dungeon",0)
		await frames(47)
		await snap("roots")
		if folder=="after":
			game.go("title",0)
			await frames(53)
			await tap(KEY_UP)
			check(game.current.focus==2,"quit focus")
			if not failed:
				print("ART PASS, invoking Quit")
				key(KEY_ENTER,true)
				await frames(3)
				check(false,"Quit did not exit")
	game.queue_free()
	await frames(6)
	for j in 35:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "ART PASS")
	quit(int(failed))
