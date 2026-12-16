extends "res://scripts/menus/ink.gd"
# Pause panel shared by the outdoors and dungeon runs. The room decides what each choice does.
const Motion = preload("res://scripts/transitions/motion.gd")
const Settings = preload("res://scripts/menus/settings.gd")
const GOLD := Color("ffca77")
const NAMES := {"resume":"Resume","settings":"Settings","controls":"Controls","title":"Return to Title","abandon":"Abandon Run"}
const CONTROLS := [["W A S D","Move"],["Shift","Sprint"],["Space","Dodge"],["Left click","Main attack"],
	["Right click","First special"],["Q","Second special"],["F","Third special"],["X","Ultimate"],
	["E","Look, talk, enter"],["Tab","Change guest"],["P","The Odd journal"],["M","Map"],
	["I","Run finds"],["Wheel or C","Choose rune"],["R","Reset grounds"],["F5","Suspend a run"],
	["F11","Fullscreen"],["Esc","Pause or back"]]

var room
var page := "root"
var focus := 0
var phase := 0.0
var time := 0.0
var open := false

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()

func wanted() -> bool:
	return room.modal=="pause" if room.dungeon and room.modal!="" else room.stopped

func items() -> Array:
	var rows := ["resume","settings","controls","title"]
	if room.dungeon and room.running():rows.append("abandon")
	return rows

func root_rect(i: int) -> Rect2:
	return Rect2(206,117+i*34,228,30)

func _process(dt):
	var now := wanted()
	if now and not open:
		page = "root"
		focus = 0
		time = 0.0
	open = now
	time += dt
	phase = Motion.sample(phase,open,dt,not room.prefs.waves)
	visible = phase>0
	if visible:queue_redraw()

func turn(next: String,row := 0):
	page = next
	focus = row
	time = 0.0

# Returns "resume", "title", "abandon" or nothing.
func handle(e: InputEvent) -> String:
	if e.is_echo():return ""
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
	var pointer: bool = click or e is InputEventMouseMotion
	if click and time<.1:return ""
	var vertical := int(e.is_action_pressed("down"))-int(e.is_action_pressed("up"))
	var side := int(e.is_action_pressed("right"))-int(e.is_action_pressed("left"))
	var accept: bool = e.is_action_pressed("confirm")
	if e.is_action_pressed("back"):
		if page=="root":return "resume"
		turn("root",1 if page=="settings" else 2)
		return ""
	match page:
		"root":
			if e.is_action_pressed("inspect"):return "abandon" if "abandon" in items() else "title"
			var rows := items()
			var over := -1
			if pointer:
				for i in rows.size():
					if root_rect(i).has_point(e.position):over = i
				if over>=0:focus = over
			focus = posmod(focus+vertical,rows.size())
			if accept or (click and over>=0):
				var id: String = rows[focus]
				if id in ["settings","controls"]:turn(id)
				else:return id
		"settings":
			var over := -1
			if pointer:
				for i in Settings.COUNT+1:
					if Settings.row_rect(i).has_point(e.position):over = i
				if over>=0:focus = over
			focus = posmod(focus+vertical,Settings.COUNT+1)
			if focus==Settings.COUNT:
				if accept or (click and over>=0):turn("root",1)
			elif side or accept or (click and over>=0):
				Settings.adjust(room.get_parent(),focus,side if side else (-1 if click and e.position.x<320 else 1))
		"controls":
			if accept or click:turn("root",2)
	return ""

func _draw():
	var fade: float = Motion.eased(phase)
	var lift := Vector2(0,(1-fade)*14)
	draw_rect(Rect2(0,0,640,360),Color(.14,.10,.13,.68*fade))
	var wood := Color(.29,.22,.19,.97*fade)
	match page:
		"root":
			var rows := items()
			board(Rect2(Vector2(176,58)+lift,Vector2(288,70+rows.size()*34)),wood)
			write("Rest a moment",Vector2(320,88)+lift,1.5,Color(GOLD,fade))
			for i in rows.size():
				var r := root_rect(i)
				var shift := Vector2(clampf(.22+i*.035-time,0,.22)*70,0)+lift
				var active := focus==i
				if active:board(Rect2(r.position+shift,r.size),Color(.43,.31,.23,fade),true)
				var label: String = NAMES[rows[i]]
				var sway := sin(time*5)*1.5 if active else 0.0
				write(label,r.get_center()+shift+Vector2(sway,0),1.08 if active else .96,Color(GOLD if active else Color("f4e7cf"),fade))
			if focus<rows.size() and rows[focus]=="title" and room.dungeon and room.running():
				body("The run waits at this room's entrance",Vector2(320,338),300,9,Color(.95,.9,.8,fade))
		"settings":
			board(Rect2(156,12,328,338),wood)
			write("Settings",Vector2(320,38),1.75,Color(GOLD,fade))
			Settings.draw_rows(self,room.prefs,focus,time,fade)
		"controls":
			board(Rect2(70,24,500,312),wood)
			write("Controls",Vector2(320,52),1.6,Color(GOLD,fade))
			for i in CONTROLS.size():
				var x := 90+i/9*240
				var y := 88+i%9*23
				body(CONTROLS[i][0],Vector2(x+38,y),76,11,Color(GOLD,fade),HORIZONTAL_ALIGNMENT_LEFT)
				body(CONTROLS[i][1],Vector2(x+150,y),130,11,Color(.96,.91,.81,fade),HORIZONTAL_ALIGNMENT_LEFT)
			write("Back",Vector2(320,312),1.1,Color(GOLD,fade))
