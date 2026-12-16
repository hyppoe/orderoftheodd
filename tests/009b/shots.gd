extends SceneTree
# Windowed screenshots of Nowhere at ordinary play scale: godot --path . -s tests/009b/shots.gd -- name x y ...
var game

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/009b-shots")
	root.add_child(game)
	call_deferred("run")

func wait(frames: int):
	for i in frames:await process_frame

func arrive(screen: String):
	while game.get_node("Wipe").busy:await wait(1)
	game.go(screen,0)
	await wait(4)
	while game.get_node("Wipe").busy:await wait(1)
	await wait(6)

func shot(name: String):
	await wait(8)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/009b/shots/"+name+".png")

func run():
	DirAccess.make_dir_recursive_absolute("res://tests/009b/shots")
	DisplayServer.window_set_size(Vector2i(1280,720))
	var args := OS.get_cmdline_user_args()
	await wait(3)
	await arrive("region/nowhere/start")
	var i := 0
	while i<args.size():
		if args[i]=="map":
			for id in game.current.NAMES:game.prefs.memory.pins["nowhere."+id] = true
			game.current.duration = 0
			await shot("mini")
			var key := InputEventKey.new()
			key.keycode = KEY_M
			key.pressed = true
			Input.parse_input_event(key)
			await wait(60)
			await shot("map")
			i += 1
			continue
		if args[i].begins_with("in_"):
			await arrive("region/nowhere/"+args[i])
			await shot(args[i])
			i += 1
			continue
		if game.current.indoors:await arrive("region/nowhere/start")
		var player = game.current.player
		player.position = Vector2(float(args[i+1]),float(args[i+2]))
		player.get_node("Camera").reset_smoothing()
		game.current.duration = 0
		await wait(30)
		await shot(args[i])
		i += 3
	quit()
