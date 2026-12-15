extends "res://tests/record007b.gd"
# Every guest standing, walking and sprinting, then the three newcomers fighting.
#   godot --path . --write-movie tests/007d/animation.avi --fixed-fps 60 -s tests/record007d.gd
# Pass "-- shots" to save still frames instead of relying on the movie.

func move(code: Key,sprint: bool,count: int,label: String):
	key(KEY_SHIFT,sprint)
	key(code,true)
	await frames(count)
	if "shots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tests/007d/roster/"+label+".png")
	key(code,false)
	key(KEY_SHIFT,false)

func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007d/roster"))
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007d-movie-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(30)
	for id in Data.HEROES:
		game.progression.unlock(id,true)
		game.progression.mp[id] = 1000
	for id in Data.HEROES:
		await guest(id)
		game.current.player.fighter.health.god = true
		for foe in game.current.fighters:
			if not foe.hero:foe.stun = 600.0
		await place(360,352)
		await frames(18)
		await move(KEY_D,false,40,id+"-walk")
		await move(KEY_A,true,34,id+"-sprint")
		await frames(8)
	for id in ["dj","necromancer","hyppoe"]:
		await guest(id)
		var f = game.current.player.fighter
		f.health.god = true
		await frames(20)
		for hit in f.kit.combo:await act(hit,22)
		if id=="necromancer":
			f.field.corpses.append({"kind":"stump","at":f.global_position+Vector2(30,0),"time":20.0})
			f.field.fallen = ["grub","spore","stump"]
		if id=="hyppoe":
			await act("elemental_weave",20)
			await act("elemental_weave",20)
			await act("spellcraft",90)
		else:await act(f.ability(0),80)
		await act(f.kit.evade,35,Vector2.LEFT)
		f.move = {}
		f.charge = 100.0
		await tap(KEY_X,150)
	quit()
