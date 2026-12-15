extends "res://tests/record007b.gd"
# Short movie of the four 007C guests. Run with:
#   godot --path . --write-movie tests/007c/animation.avi --fixed-fps 60 -s tests/record007c.gd

func run():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007c-movie")
	root.add_child(game)
	await frames(30)
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	for id in ["pigeon","moth","mermaid","ghost"]:
		await guest(id)
		var f = game.current.player.fighter
		await frames(20)
		for hit in f.kit.combo:await act(hit,22)
		if id=="ghost":
			game.current.fighters[2].health.hp = 6
		await act(f.ability(0),80)
		if id=="ghost":
			key(KEY_D,true)
			await frames(30)
			key(KEY_D,false)
			await act("touch_a",40)
		await act(f.kit.evade,35,Vector2.LEFT)
		await place(455,352)
		f.move = {}
		f.charge = 100.0
		await tap(KEY_X,130)
	quit()
