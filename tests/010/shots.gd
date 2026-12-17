extends SceneTree
# Representative pictures of the Discarded Woods.
# godot --path . -s tests/010/shots.gd [-- name name ...]
const SPOTS := {
	"gate":["region/discarded_woods/start",Vector2(1896,1480)],
	"camp":["region/discarded_woods/camp",Vector2(1330,980)],
	"crossing":["region/discarded_woods/camp",Vector2(820,700)],
	"oak":["region/discarded_woods/camp",Vector2(40,230)],
	"stump":["region/discarded_woods/camp",Vector2(-640,-160)],
	"grove":["region/discarded_woods/camp",Vector2(-880,700)],
	"deep":["region/discarded_woods/camp",Vector2(-1880,1080)],
	"head":["region/discarded_woods/camp",Vector2(-2000,160)],
	"glass":["region/discarded_woods/camp",Vector2(-1560,-960)],
	"shrine":["region/discarded_woods/camp",Vector2(-300,-1000)],
	"bell":["region/discarded_woods/camp",Vector2(1000,-660)],
	"village":["region/discarded_woods/camp",Vector2(1900,520)],
	"mill":["region/discarded_woods/camp",Vector2(430,-1380)],
	"span":["region/discarded_woods/camp",Vector2(440,-200)]
}
var game

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/010-shots")
	root.add_child(game)
	call_deferred("run")

func wait(frames: int):
	for i in frames:await process_frame

func run():
	await wait(3)
	var wanted := Array(OS.get_cmdline_user_args())
	if wanted.is_empty():wanted = SPOTS.keys()
	for name in wanted:
		while game.get_node("Wipe").busy:await wait(1)
		game.go(SPOTS[name][0],0)
		await wait(3)
		while game.get_node("Wipe").busy:await wait(1)
		var host = game.current
		if not host.get("region_id"):
			print("FAIL to load region")
			quit(1)
			return
		host.player.position = SPOTS[name][1]
		host.player.fighter.health.god = true
		host.player.get_node("Camera").reset_smoothing()
		host.message = ""
		host.duration = 0.0
		await wait(int(OS.get_environment("SHOT_WAIT")) if OS.get_environment("SHOT_WAIT") else 70)
		root.get_texture().get_image().save_png("res://tests/010/shots/"+name+".png")
		print(name," foes=",host.fighters.size()-1)
	quit()
