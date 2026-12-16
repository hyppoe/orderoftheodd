extends "res://tests/battle.gd"
# Captures the dungeon draft, inventory and tier screens.
func run():
	capture = DisplayServer.get_name()!="headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	game.prefs.dev = {}
	game.active_slot = -1
	game.go("surface",0)
	await frames(60)
	game.current.open_tiers()
	await frames(30)
	await shot("008/tiers")
	await tap(KEY_DOWN,20)
	check(game.current.tier_choice==1,"tier choice moves")
	await tap(KEY_ESCAPE,30)
	var Run = load("res://scripts/dungeon/run.gd")
	game.prefs.visit = Run.create(0,70007,"standard")
	game.go("dungeon",0)
	await frames(90)
	var w = game.current
	for id in ["spoon","spring","boots","bandage","thunder","marble","cup"]:w.visit.effects.stacks[id] = 1
	w.open_modal("inventory")
	await frames(30)
	await shot("008/inventory")
	check(w.modal=="inventory","inventory opens")
	print("SCREENS ","FAIL" if failed else "PASS")
	quit(1 if failed else 0)
