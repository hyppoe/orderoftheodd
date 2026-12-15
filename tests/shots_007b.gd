extends "res://tests/play.gd"
# Captures identical locations for 007B before/after comparison.
# Usage: godot --path . -s tests/shots_007b.gd -- before|after
const Run = preload("res://scripts/dungeon/run.gd")
var folder := "after"

func snap(id: String):
	await frames(8)
	await shot("007b/"+folder+"/"+id)

func visit(at: Vector2):
	var w = game.current
	w.player.position = at
	w.player.get_node("Camera").reset_smoothing()
	await frames(24)

func run():
	if not OS.get_cmdline_user_args().is_empty():folder = OS.get_cmdline_user_args()[0]
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007b/"+folder))
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = OS.get_temp_dir()+"/odd-shots-%d" % OS.get_process_id()
	root.add_child(game)
	await frames(60)
	await snap("title")
	game.go("woods",0)
	await frames(60)
	await snap("clearing")
	await visit(Vector2(629,137))
	await snap("props")
	await visit(Vector2(2260,-1794))
	await snap("village")
	for spot in [["pond",Vector2(1500,-500)],["roots_surface",Vector2(2700,-700)]]:
		await visit(spot[1])
		await snap(spot[0])
	for room in ["shop","library","inn","kettle","workshop"]:
		game.go("room/"+room,0)
		await frames(60)
		await snap("room_"+room)
	game.go("grove",0)
	await frames(60)
	await snap("grove")
	for place in ["hall","nest","spores","mill","chimes","tin","box","accountant","garden"]:
		var visit_run = Run.create(0,74429)
		visit_run.current = place if visit_run.layout.rooms.has(place) else "hall"
		game.prefs.visit = visit_run
		game.go("dungeon",0)
		await frames(60)
		await snap("dungeon_"+place)
	game.queue_free()
	await frames(8)
	quit(int(failed))
