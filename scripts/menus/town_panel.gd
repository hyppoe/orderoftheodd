extends "res://scripts/menus/ink.gd"
# One hand-built board for every town service: a list on the left, the chosen thing on the
# right. The owner supplies rows() -> [{id,label,note,open}], detail(id) -> {title,lines,
# art,action,enabled,map} and act(id).

const Motion = preload("res://scripts/transitions/motion.gd")
const GOLD := Color("ffca77")
const CREAM := Color("f4e7cf")
const FADED := Color("b9a693")
const MAP = preload("res://assets/nowhere/map.svg")
const SHOWN := 9
const BOX := Rect2(24,20,592,324)

var title := ""
var rows: Callable
var detail: Callable
var act: Callable
var progression
var still := false
var cursor := 0
var scroll := 0
var list: Array = []
var closing := false
var time := 0.0
var shake := 0.0
signal closed

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	list = rows.call()
	Motion.panel(self,true,Vector2(0,14),Vector2.ZERO,still)

func row_rect(i: int) -> Rect2:
	return Rect2(42,68+i*27,236,25)

func button() -> Rect2:
	return Rect2(348,286,204,30)

func current() -> String:
	return "" if list.is_empty() else str(list[cursor].id)

func choose():
	var info: Dictionary = detail.call(current()) if current()!="" else {}
	if info.get("action","")=="":return
	if not info.get("enabled",false):
		shake = .3
		return
	act.call(current())
	if closing:return
	var was := current()
	list = rows.call()
	cursor = clampi(cursor,0,maxi(0,list.size()-1))
	for i in list.size():
		if list[i].id==was:cursor = i

func close():
	if closing:return
	closing = true
	var tween := Motion.panel(self,false,Vector2(0,14),Vector2.ZERO,still)
	await tween.finished
	closed.emit()
	queue_free()

func handle(e: InputEvent):
	if closing or e.is_echo() or time<Motion.INPUT:return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		var click: bool = e is InputEventMouseButton and e.pressed
		if click and e.button_index==MOUSE_BUTTON_WHEEL_DOWN:step(1)
		elif click and e.button_index==MOUSE_BUTTON_WHEEL_UP:step(-1)
		elif click and e.button_index==MOUSE_BUTTON_RIGHT:close()
		else:
			for i in mini(SHOWN,list.size()-scroll):
				if row_rect(i).has_point(e.position):cursor = scroll+i
			if click and e.button_index==MOUSE_BUTTON_LEFT:
				if button().has_point(e.position):choose()
				elif not BOX.has_point(e.position):close()
		return
	if e.is_action_pressed("back"):close()
	elif e.is_action_pressed("up"):step(-1)
	elif e.is_action_pressed("down"):step(1)
	elif e.is_action_pressed("confirm") or e.is_action_pressed("inspect"):choose()

func step(by: int):
	if not list.is_empty():cursor = posmod(cursor+by,list.size())

func _process(dt):
	time += dt
	shake = maxf(0.0,shake-dt)
	scroll = clampi(scroll,maxi(0,cursor-SHOWN+1),cursor)
	queue_redraw()

func _draw():
	draw_rect(Rect2(-10,-30,660,420),Color(.14,.10,.13,.62))
	board(BOX,Color(.29,.22,.19,.98))
	write(title,Vector2(160,42),minf(1.3,230.0/maxf(1,measure(title))),GOLD)
	body("Scraps %d    Stars %d" % [progression.scraps,progression.star_count()],Vector2(452,40),250,11,CREAM)
	for i in mini(SHOWN,list.size()-scroll):
		var row: Dictionary = list[scroll+i]
		var r := row_rect(i)
		var on: bool = scroll+i==cursor
		if on:board(r,Color("6f4f3c"),true)
		var tint: Color = GOLD if on else (CREAM if row.get("open",true) else FADED)
		body(row.label,Vector2(r.position.x+78,r.get_center().y),140,11,tint,HORIZONTAL_ALIGNMENT_LEFT)
		body(row.get("note",""),Vector2(r.end.x-42,r.get_center().y),68,9,tint,HORIZONTAL_ALIGNMENT_RIGHT)
	if scroll>0:write("...",Vector2(160,60),.8,FADED)
	if scroll+SHOWN<list.size():write("...",Vector2(160,313),.8,FADED)
	body("E choose     Esc close",Vector2(160,329),230,9,FADED)
	if current()=="":
		body("Nothing here yet.",Vector2(450,170),250,11,FADED)
		return
	var info: Dictionary = detail.call(current())
	board(Rect2(290,58,310,272),Color("3c2c2c"))
	var y := 78.0
	body(info.get("title",""),Vector2(445,y),286,13,GOLD)
	y += 16
	if info.has("map"):
		# The chart of the city with one mark on it.
		var view := Rect2(362,y,166,124)
		draw_texture_rect(info.map[2] if info.map.size()>2 else MAP,view,false)
		var bounds: Rect2 = info.map[1]
		var at: Vector2 = view.position+(info.map[0]-bounds.position)/bounds.size*view.size
		board(Rect2(at-Vector2(6,6),Vector2(12,12)),GOLD,true)
		y += 134
	elif info.get("art")!=null:
		var art: Texture2D = info.art
		var size: Vector2 = art.get_size()
		var factor := minf(1.4,minf(220.0/size.x,98.0/size.y))
		draw_texture_rect(art,Rect2(Vector2(445-size.x*factor*.5,y+(100-size.y*factor)*.5),size*factor),false)
		y += 112
	else:y += 14
	for line in info.get("lines",[]):
		for part in body_lines(line,274,.62):
			if y>276:break
			body(part,Vector2(445,y),284,10,CREAM)
			y += 13
		y += 4
	if info.get("action","")!="":
		var r := button()
		r.position.x += sin(shake*60)*shake*14
		board(r,Color("7a5534") if info.get("enabled",false) else Color("4c3c3a"),info.get("enabled",false))
		body(info.action,r.get_center(),190,12,GOLD if info.get("enabled",false) else FADED)
