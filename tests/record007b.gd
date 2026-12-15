extends "res://tests/battle.gd"
# Short movie of Mole and the four guests. Run with:
#   godot --path . --write-movie tests/007b/animation.avi --fixed-fps 60 -s tests/record007b.gd
const Data = preload("res://resources/progression/odd.gd")

func guest(id: String):
	game.go("grove",Data.HEROES.find(id))
	await frames(40)
	var w = game.current
	for i in range(1,w.fighters.size()):
		w.fighters[i].stun = 30.0
		w.fighters[i].health.hp = 400
	w.fighters[2].get_parent().global_position = Vector2(516,351)
	await place(455,352)

func act(id: String, wait: int, direction := Vector2.RIGHT):
	var f = game.current.player.fighter
	f.move = {}
	f.cooldown.clear()
	f.start(id,direction)
	await frames(wait)

func run():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007b-movie")
	root.add_child(game)
	await frames(30)
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	await guest("mole")
	await act("scramble",35,Vector2.LEFT)
	await act("surprise_excavation",40)
	key(KEY_D,true)
	await frames(30)
	key(KEY_D,false)
	await act("surprise_excavation",70)
	for id in ["toaster","brick","turtle","zombie"]:
		await guest(id)
		var f = game.current.player.fighter
		await frames(20)
		for hit in f.kit.combo:await act(hit,22)
		await act(f.ability(0),70)
		await act(f.kit.evade,30,Vector2.LEFT)
	quit()
