extends "res://tests/battle.gd"
# Captures representative scenes at a chosen window size.
#   godot --path . -s tests/render007e.gd -- 1920x1080 [pixelation 0|1|2]
func run():
	capture = true
	var args := OS.get_cmdline_user_args()
	var size := (args[0] if args.size()>0 else "1920x1080").split("x")
	root.size = Vector2i(int(size[0]),int(size[1]))
	var out := "007e/render-"+size[1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007e"))
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007e-render-"+str(OS.get_process_id()))
	root.add_child(game)
	if args.size()>1 and game.has_method("set_pixelation"):game.set_pixelation(int(args[1]))
	await frames(60)
	await shot(out+"-title")
	game.go("grove",0)
	await frames(120)
	await shot(out+"-grove")
	game.go("woods",0)
	await frames(120)
	await shot(out+"-woods")
	game.current.player.position = Vector2(1500,-1300)
	game.current.player.get_node("Camera").reset_smoothing()
	await frames(40)
	await shot(out+"-village")
	quit()
