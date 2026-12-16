extends RefCounted
# The one list of player settings, used by the title screen and the pause panel.
const COUNT := 10
const KEPT := {"audio":["master","voice"],"play":["speed","waves"],"map":["mini","small","paper","still"]}
const GOLD := Color("ffbf62")

static func labels(prefs: Dictionary) -> Array:
	return ["Master  %d"%prefs.master,"Voice  %d"%prefs.voice,"Text speed  %d"%prefs.speed,"Motion FX  "+("On" if prefs.waves else "Off"),"Fullscreen  "+("On" if is_full() else "Off"),
		"Minimap  "+("On" if prefs.mini else "Off"),"Map size  "+["Small","Medium","Large"][prefs.small],
		"Map opacity  %d"%[prefs.paper*10],"Map motion  "+("Reduced" if prefs.still else "Full"),"Pixelation  "+["Off","Subtle","Classic"][prefs.pixelation]]

static func is_full() -> bool:
	return DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN

static func full_screen(on: bool):
	if on!=is_full():DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)

static func adjust(game: Node,index: int,step: int):
	var prefs: Dictionary = game.prefs
	match index:
		0,1:
			var key := "master" if index==0 else "voice"
			prefs[key] = clampi(prefs[key]+step,0,10)
			AudioServer.set_bus_volume_linear(0,prefs.master*.1)
		2:prefs.speed = clampi(prefs.speed+step*8,8,80)
		3:prefs.waves = not prefs.waves
		4:full_screen(not is_full())
		5:prefs.mini = not prefs.mini
		6:prefs.small = posmod(prefs.small+step,3)
		7:prefs.paper = clampi(prefs.paper+step,7,10)
		8:prefs.still = not prefs.still
		9:game.apply_pixelation(posmod(prefs.pixelation+step,3))
	save(game)

static func save(game: Node):
	if game.settings_path.is_empty():return
	var config := ConfigFile.new()
	config.load(game.settings_path)
	for section in KEPT:
		for key in KEPT[section]:config.set_value(section,key,game.prefs[key])
	config.set_value("graphics","pixelation",game.prefs.pixelation)
	config.set_value("graphics","fullscreen",is_full())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(game.settings_path.get_base_dir()))
	config.save(game.settings_path)

# Missing or mistyped entries keep their defaults.
static func restore(game: Node):
	var config := ConfigFile.new()
	var prefs: Dictionary = game.prefs
	if not game.settings_path.is_empty() and config.load(game.settings_path)==OK:
		for section in KEPT:
			for key in KEPT[section]:
				var value: Variant = config.get_value(section,key,prefs[key])
				if typeof(value)==typeof(prefs[key]):prefs[key] = value
		for key in ["master","voice"]:prefs[key] = clampi(prefs[key],0,10)
		prefs.speed = clampi(prefs.speed,8,80)
		prefs.small = clampi(prefs.small,0,2)
		prefs.paper = clampi(prefs.paper,7,10)
		if config.has_section_key("graphics","fullscreen"):full_screen(bool(config.get_value("graphics","fullscreen")))
	game.apply_pixelation(clampi(int(config.get_value("graphics","pixelation",0)),0,2))

static func row_y(i: int) -> int:
	return 72+i*25

static func row_rect(i: int) -> Rect2:
	return Rect2(172,row_y(i)-11,296,22)

# Label on the left, its current value on the right; the last row is Back.
static func draw_rows(ink: Control,prefs: Dictionary,focus: int,time: float,fade := 1.0):
	var rows := labels(prefs)
	rows.append("Back")
	for i in rows.size():
		var active := focus==i
		var y := row_y(i)+clampf(.3+i*.02-time,0,.3)*60
		var tint := Color(GOLD if active else Color("f4e7cf"),fade)
		if active:ink.board(Rect2(172,y-11,296,22),Color(Color("6b503d"),fade),true)
		var parts: PackedStringArray = rows[i].split("  ",false)
		if parts.size()<2:
			ink.body(parts[0],Vector2(320,y),260,13,tint)
			continue
		ink.body(parts[0],Vector2(268,y),148,12,tint,HORIZONTAL_ALIGNMENT_LEFT)
		ink.body("<  "+parts[1]+"  >" if active else parts[1],Vector2(396,y),120,12,tint,HORIZONTAL_ALIGNMENT_RIGHT)
