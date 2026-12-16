extends SceneTree
var game
var failed := false
var capture := false

func _initialize():
	run.call_deferred()

func check(ok, label):
	if not ok:
		push_error(label)
		failed = true

func frames(n):
	for i in n: await physics_frame

func key(code, down):
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)

func tap(code, n := 3):
	key(code,true)
	await frames(1)
	key(code,false)
	await frames(n)

func shot(label):
	if not capture:
		await process_frame
		return
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	check(im.save_png("res://tests/"+label+".png")==OK,"capture")
	print(label,im.get_size(), " window ",root.size)
	if label in ["Book","title","pick0","forest0"]:
		im.resize(1280,720,Image.INTERPOLATE_NEAREST)
		im.save_png("res://tests/"+label+"-2x.png")

func run():
	capture = DisplayServer.get_name()!="headless"
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = OS.get_temp_dir()+"/odd-play-%d" % OS.get_process_id()
	root.add_child(game)
	await frames(55)
	await shot("title")
	await tap(KEY_DOWN)
	await tap(KEY_ENTER,40)
	check(game.pending=="settings","settings")
	await tap(KEY_LEFT)
	check(game.prefs.master==7,"volume")
	await shot("settings")
	await tap(KEY_DOWN)
	await tap(KEY_LEFT)
	check(game.prefs.voice==4,"voice")
	await tap(KEY_DOWN)
	await tap(KEY_RIGHT)
	check(game.prefs.speed==40,"speed")
	await tap(KEY_DOWN)
	await tap(KEY_RIGHT)
	check(not game.prefs.waves,"waves")
	await tap(KEY_LEFT)
	if capture:
		await tap(KEY_DOWN)
		await tap(KEY_ENTER,15)
		check(DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN,"fullscreen")
		await tap(KEY_ENTER,15)
		check(DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_WINDOWED,"window")
	await tap(KEY_ESCAPE,40)
	for i in 2:
		await tap(KEY_ENTER)
		await frames(43)
		check(game.pending=="slots","journey slots")
		if i:await tap(KEY_RIGHT)
		await tap(KEY_ENTER,44)
		check(game.pending=="pick","transition")
		if i:
			game.progression.mp.nobody = 100
			check(game.progression.unlock("puddle"),"Puddle unlocks at Nobody D")
			game.go("pick",0)
			await frames(43)
			await tap(KEY_RIGHT)
		await shot("pick"+str(i))
		await tap(KEY_SPACE,60)
		# Movement is measured on the preserved prototype ground.
		while game.get_node("Wipe").busy:await frames(1)
		game.go("woods",i)
		await frames(60)
		var world = game.current
		var p = world.player
		check(world.index==i,"choice")
		await shot("forest"+str(i))
		key(KEY_W,true)
		key(KEY_A,true)
		await frames(11)
		check(p.velocity.length()<=p.profile.walk+.1 and p.velocity.y<0 and p.velocity.x<0,"diagonal")
		key(KEY_W,false)
		key(KEY_A,false)
		await frames(8)
		key(KEY_S,true)
		await frames(35)
		key(KEY_S,false)
		await frames(7)
		var start = p.position
		key(KEY_D,true)
		await frames(12)
		check(p.position.x>start.x+8,"walk")
		key(KEY_SHIFT,true)
		await frames(23)
		check(p.velocity.x>160,"sprint")
		if i:
			await shot("swim")
			await frames(42)
			await shot("flow")
			check(p.get_node("Actor").current.visible and p.get_node("Actor/Body").position.y==-24,"grounded")
		await frames(2)
		check(p.get_node("Camera").get_screen_center_position().x>600,"follow")
		key(KEY_SHIFT,false)
		key(KEY_D,false)
		await frames(8)
		if i:
			await shot("reform")
			check(p.get_node("Actor").morph>0 and p.get_node("Actor").morph<1,"reform")
			key(KEY_SHIFT,true)
			key(KEY_A,true)
			await frames(11)
			check(p.get_node("Actor").morph>.95,"interrupt")
			key(KEY_SHIFT,false)
			key(KEY_A,false)
		await frames(42)
		check(p.velocity==Vector2.ZERO and p.get_node("Actor").morph==0,"stop")
		for prop in world.props:
			p.position = prop.position+Vector2(0,47)
			key(KEY_UP,true)
			await frames(30)
			key(KEY_UP,false)
			await frames(6)
			check(p.position.y>prop.position.y and world.nearest==prop,"collision and reach")
			await tap(KEY_E,12)
			var b = world.bubble
			var voice = b.get_node("Voice")
			check(voice.sounds.size()==3 and not voice.playing and AudioServer.is_bus_mute(0),"voice samples remain available while muted")
			check(b.active and b.count>0 and b.count<b.total,"reveal")
			for page in prop.story.size()-1:
				await tap(KEY_ENTER)
				check(b.count==b.total,"skip")
				if i==0 and page==0:await shot(prop.story[0])
				await tap(KEY_SPACE)
			await frames(12)
			check(not b.active,"close")
		await tap(KEY_ESCAPE)
		check(world.stopped,"pause")
		await tap(KEY_E,46)
		check(game.pending=="title","return")
	var mouse := InputEventMouseButton.new()
	mouse.position = Vector2(178,228)
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	root.push_input(mouse,true)
	await frames(42)
	check(game.pending=="slots","mouse play")
	await tap(KEY_ESCAPE,42)
	check(game.pending=="title","back")
	# Fixed-step headless simulation can finish before the audio mixer drains.
	for slot in 3:
		for suffix in [".odd",".backup",".tmp"]:
			var file: String = game.store.path(slot,suffix)
			if FileAccess.file_exists(file):DirAccess.remove_absolute(file)
	DirAccess.remove_absolute(game.store.directory)
	game.queue_free()
	await frames(4)
	for tick in 45:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "PASS")
	quit(int(failed))
