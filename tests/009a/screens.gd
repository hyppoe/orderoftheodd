extends "res://tests/kits007b.gd"
# Captures for review: every text-heavy screen, then each guest mid-action in the world.
func run():
	capture = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/009a/shots"))
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/009a-screens-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER,45)
	await shot("009a/shots/settings")
	await tap(KEY_ESCAPE,40)
	var s = game.progression
	for id in Data.HEROES:
		s.unlock(id,true)
		s.mp[id] = 450
	game.go("woods",0)
	await frames(100)
	await tap(KEY_ESCAPE,40)
	await shot("009a/shots/pause")
	await tap(KEY_ESCAPE,40)
	await tap(KEY_P,40)
	await shot("009a/shots/journal0")
	for i in 4:
		await tap(KEY_RIGHT,30)
		await shot("009a/shots/journal"+str(i+1))
	await tap(KEY_ESCAPE,40)
	await tap(KEY_TAB,30)
	await shot("009a/shots/wheel")
	await tap(KEY_ESCAPE,30)
	quit()
