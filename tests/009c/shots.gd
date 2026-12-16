extends SceneTree
# Windowed captures of 009C at ordinary play scale: godot --path . -s tests/009c/shots.gd
const Town = preload("res://scripts/world/town.gd")
var game

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/009c-shots")
	root.add_child(game)
	call_deferred("run")

func wait(seconds: float):
	await create_timer(seconds).timeout

func arrive(screen: String):
	while game.get_node("Wipe").busy:await process_frame
	game.go("region/nowhere/"+screen,0)
	await wait(.2)
	while game.get_node("Wipe").busy:await process_frame
	await wait(.4)

func look(at: Vector2):
	var player = game.current.player
	player.position = at
	player.get_node("Camera").reset_smoothing()
	game.current.duration = 0
	game.progression.notices.clear()
	game.journal.notice_seconds = 0.0
	game.journal.recent = ""
	await wait(.8)

func shot(name: String):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/009c/shots/"+name+".png")

func run():
	DirAccess.make_dir_recursive_absolute("res://tests/009c/shots")
	DisplayServer.window_set_size(Vector2i(1280,720))
	await wait(.3)
	await arrive("start")
	var memory = game.prefs.memory
	var state = game.prefs.progression
	state.scraps = 140
	await look(Vector2(720,-560))
	await shot("inn_before")
	await look(Vector2(-300,70))
	await shot("posy")
	await look(Vector2(-250,260))
	await shot("pim")
	await look(Vector2(-1650,480))
	await shot("yard")
	await look(Vector2(-620,-770))
	await shot("archive_before")
	await look(Vector2(800,1040))
	await shot("garden_dry")
	await arrive("in_town_hall")
	game.current.life.open_hall()
	await wait(.6)
	await shot("hall")
	await arrive("start")
	game.current.life.open_shop("heel")
	await wait(.6)
	await shot("shop")
	for id in ["lamps","keys","overdue","water"]:Town.complete(id,state,memory)
	state.scraps = 140
	Town.restore("inn",state,memory)
	Town.restore("archive",state,memory)
	for row in [["bench","garden",-600,980],["bird_bath","garden",-500,985],["lamp_post","garden",-410,1000],["flower_barrow","square_west",-290,210],
			["topiary","square_west",-200,235],["paper_lantern","square_east",210,200],["stone_owl","square_east",290,230],
			["armchair","home_floor",-60,72],["tea_table","home_floor",-5,62],["floor_lamp","home_floor",-108,62],["music_box","home_floor",70,130],
			["potted_fern","home_floor",-140,128],["moon_picture","home_wall",-250,-108],["patch_map","home_wall",-184,-112],["training_banner","home_wall",-118,-96]]:
		memory.town.owned[row[0]] = 1
		memory.town.placed.append({"id":row[0],"zone":row[1],"x":float(row[2]),"y":float(row[3]),"flip":false})
	for id in ["south","west","north","east"]:memory.flags["doorway."+id] = true
	await arrive("start")
	await look(Vector2(720,-560))
	await shot("inn_after")
	await look(Vector2(-620,-770))
	await shot("archive_after")
	await look(Vector2(800,1040))
	await shot("garden_wet")
	await look(Vector2(-510,930))
	await shot("home_garden")
	await look(Vector2(-200,200))
	await shot("square")
	await look(Vector2(-135,580))
	await shot("doorway")
	await look(Vector2(-60,-640))
	await shot("lamps")
	game.current.life.open_doorway("south",null)
	await wait(.6)
	await shot("travel")
	await arrive("in_home")
	await shot("home")
	game.current.life.decorate(Vector2(-200,60))
	await wait(.6)
	game.current.sheet.held = "armchair"
	game.current.sheet.cursor = Vector2(60,120)
	await wait(.3)
	await shot("decorating")
	await arrive("in_inn")
	await shot("in_inn")
	await arrive("in_archive")
	await look(Vector2(30,80))
	await shot("in_archive")
	await arrive("in_town_hall")
	await look(Vector2(60,70))
	game.current.life.talk(game.current.life.things.quill)
	await wait(1.4)
	await shot("talk")
	quit()
