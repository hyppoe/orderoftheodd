extends SceneTree
# Representative pictures of the two new descents and the Roots' redrawn creatures.
# godot --path . -s tests/010/dungeon_shots.gd [-- name name ...]
const Run = preload("res://scripts/dungeon/run.gd")
# name: dungeon, room, tier, frames to wait, boss phase (or -1)
const SPOTS := {
	"glass_fight":["overgrown_conservatory","mill","severe",260,-1],
	"glass_sun":["overgrown_conservatory","hollow","standard",170,-1],
	"glass_puzzle":["overgrown_conservatory","chimes","standard",60,-1],
	"glass_secret":["overgrown_conservatory","lost","standard",60,-1],
	"bloom":["overgrown_conservatory","garden","standard",150,0],
	"bloom_full":["overgrown_conservatory","garden","severe",100,2],
	"cave_fight":["beneath_mushrooms","mill","severe",260,-1],
	"cave_dark":["beneath_mushrooms","hollow","nightmare",300,-1],
	"cave_puzzle":["beneath_mushrooms","chimes","standard",60,-1],
	"cave_secret":["beneath_mushrooms","lost","standard",60,-1],
	"king":["beneath_mushrooms","garden","standard",150,0],
	"king_dark":["beneath_mushrooms","garden","severe",170,2],
	"roots_fight":["rotten_roots","mill","standard",90,-1]
}
var game

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/010-dungeon-shots")
	root.add_child(game)
	call_deferred("run")

func wait(frames: int):
	for i in frames:await process_frame

func run():
	await wait(3)
	var wanted := Array(OS.get_cmdline_user_args())
	if wanted.is_empty():wanted = SPOTS.keys()
	for name in wanted:
		var spot: Array = SPOTS[name]
		var descent = Run.create(0,1234,spot[2],spot[0])
		descent.progression_id = 900
		descent.current = spot[1]
		descent.direction = Vector2.UP
		game.prefs.visit = descent
		while game.get_node("Wipe").busy:await wait(1)
		game.go("dungeon",0)
		await wait(3)
		while game.get_node("Wipe").busy:await wait(1)
		var room = game.current
		if room.get("template")==null:
			print("FAIL to load ",name)
			quit(1)
			return
		if room.modal=="intro":room.skip_intro()
		room.player.fighter.health.god = true
		if spot[4]>0:room.boss.f.health.hp = int(room.boss.f.health.maximum*.28)
		if name=="glass_sun":
			await wait(60)
			room.climate.sun()
		room.duration = 0.0
		await wait(spot[3])
		if spot[4]>=0:
			# Catch a warning on screen.
			for i in 600:
				await wait(1)
				if room.boss.state=="wind" and room.boss.left<room.boss.span*.45:break
		root.get_texture().get_image().save_png("res://tests/010/shots/"+name+".png")
		print(name," foes=",room.fighters.size()-1)
	quit()
