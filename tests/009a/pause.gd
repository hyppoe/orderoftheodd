extends "res://tests/kits007b.gd"
# Pause panel: keyboard and mouse, settings saved from play, no action leaking on close.
func click(at: Vector2):
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		Input.parse_input_event(e.xformed_by(root.get_final_transform()) if false else e)
		await frames(2)

func send(at: Vector2):
	var world = game.current
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = at
	world._input(e)
	await frames(8)

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/009a/shots"))
	root.size = Vector2i(1280,720)
	var folder := ProjectSettings.globalize_path("res://.godot/009a-pause-"+str(OS.get_process_id()))
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = folder
	root.add_child(game)
	await frames(55)
	check(game.settings_path.begins_with(folder),"tests never write the player's settings")
	game.go("grove",0)
	await frames(100)
	var w = game.current
	await tap(KEY_ESCAPE,30)
	check(w.stopped and w.pause.visible and w.pause.page=="root","Esc pauses")
	check(w.pause.items()==["resume","settings","controls","title"],"four choices outdoors")
	await shot("009a/shots/pause")
	await send(w.pause.root_rect(1).get_center())
	check(w.pause.page=="settings","mouse opens settings")
	await frames(20)
	await shot("009a/shots/pause-settings")
	var speed: int = game.prefs.speed
	await tap(KEY_DOWN,4)
	await tap(KEY_DOWN,4)
	await tap(KEY_RIGHT,4)
	check(game.prefs.speed==speed+8,"setting changes in play")
	var config := ConfigFile.new()
	check(config.load(game.settings_path)==OK and config.get_value("play","speed")==speed+8,"setting is written at once")
	await tap(KEY_ESCAPE,10)
	check(w.stopped and w.pause.page=="root","Esc leaves settings, not the pause")
	await send(w.pause.root_rect(2).get_center())
	check(w.pause.page=="controls","mouse opens controls")
	await frames(20)
	await shot("009a/shots/pause-controls")
	await tap(KEY_ESCAPE,10)
	Input.action_press("basic")
	await send(w.pause.root_rect(0).get_center())
	await frames(30)
	check(not w.stopped and w.get_node("Depth").process_mode!=Node.PROCESS_MODE_DISABLED,"click resumes")
	check(w.player.held and w.player.fighter.move.is_empty(),"the closing click does not attack")
	Input.action_release("basic")
	await frames(5)
	check(not w.player.held,"actions return once released")
	await tap(KEY_ESCAPE,30)
	await send(w.pause.root_rect(3).get_center())
	await frames(90)
	check(game.pending=="title","Return to Title")
	# A fresh game reads the saved value back.
	game.queue_free()
	await frames(5)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = folder
	root.add_child(game)
	await frames(10)
	check(game.prefs.speed==speed+8,"settings survive a restart")
	print("PAUSE FAIL" if failed else "PAUSE PASS")
	quit(int(failed))
