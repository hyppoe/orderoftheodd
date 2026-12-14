extends "res://scripts/menus/ink.gd"
const Motion = preload("res://scripts/transitions/motion.gd")
var panel_motion: Tween
const DARK = Color("352928")
const PAPER = Color("f7ecd2")
var active := false
var closing := false
var prefs: Dictionary
var profile: Object
var speaker: String
var pages: Array
var lines: Array
var count := 0
var total := 0
var time := 0.0
var next := 0.0
var anchor: Node2D
var width := 0

func open(prop, settings, actor):
	if active:return
	active = true
	anchor = prop
	prefs = settings
	profile = actor
	speaker = prop.story[0]
	pages = []
	for paragraph in prop.story.slice(1):
		var rows := [""]
		for word in paragraph.split(" "):
			while measure(word)>320:
				var cut := 1
				while measure(word.left(cut+1))<=320:
					cut += 1
				if rows[-1]!="":rows.append("")
				rows[-1] = word.left(cut)
				rows.append("")
				word = word.substr(cut)
			var candidate = (str(rows[-1])+" "+word).strip_edges()
			if measure(candidate)>320:
				rows.append(word)
			else:
				rows[-1] = candidate
		while rows.size():
			pages.append(rows.slice(0,3))
			rows = rows.slice(3)
	show_page()
	show()
	scale = Vector2(.85,.69)
	modulate.a = .16
	panel_motion = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel()
	panel_motion.tween_property(self,"scale",Vector2.ONE,Motion.ENTER).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	panel_motion.tween_property(self,"modulate:a",1.0,Motion.ENTER)

func show_page():
	lines = pages.pop_front()
	width = measure(speaker)+32
	total = 0
	for line in lines:
		width = maxi(width,measure(line)+36)
		total += line.length()
	count = 0
	next = .1

func advance(cancel := false):
	if closing:return
	$Voice.stop()
	if not cancel and count<total:
		count = total
	elif not cancel and pages.size():
		show_page()
	else:
		closing = true
		if panel_motion:panel_motion.kill()
		var tw := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel()
		tw.tween_property(self,"scale",Vector2(.86,.65),.15).set_trans(Tween.TRANS_CUBIC)
		tw.tween_property(self,"modulate:a",0.0,.15)
		await tw.finished
		hide()
		active = false
		closing = false

func _process(dt):
	if not active or closing:return
	time += dt
	next -= dt
	while count<total and next<=0:
		var ch := "".join(lines)[count]
		count += 1
		next += 1.0/prefs.speed
		if ch in ".?!,":next += .14
		elif ch!=" ":$Voice.chirp(profile,prefs.voice)
		if count==total:$Voice.stop()
	var point := anchor.get_global_transform_with_canvas().origin
	position = Vector2(clampf(point.x,width*.5+12,619-width*.5),point.y-133 if point.y>216 else minf(point.y+76,286)).round()
	queue_redraw()

func panel(w: float,h: float,c: Color,r: float):
	var x := w*.5
	var y := h*.5
	draw_colored_polygon(PackedVector2Array([Vector2(-x+r,-y+.7),Vector2(-x*.32,-y-.6),Vector2(x*.65,-y+.4),Vector2(x-r,-y),Vector2(x,-y+r),Vector2(x-.6,2),Vector2(x,y-r),Vector2(x-r,y),Vector2(x*.28,y-.5),Vector2(-x*.7,y+.6),Vector2(-x+r,y),Vector2(-x,y-r),Vector2(-x-.5,-3),Vector2(-x,-y+r)]),c)

func _draw():
	if not active:return
	var h := 30+lines.size()*25
	panel(width+6,h+6,DARK,8)
	panel(width,h,PAPER,6)
	panel(width-8,h-8,Color("60574e"),4)
	write(speaker,Vector2((measure(speaker)-width)*.5+1,-h*.5-15))
	var left := count
	for i in lines.size():
		write(lines[i],Vector2(0,(i-(lines.size()-1)*.5)*25),1,Color.WHITE,maxi(0,left),time*3 if prefs.waves else 0.0)
		left -= lines[i].length()
	if count==total:
		draw_set_transform(Vector2(width*.5-1,h*.5-1))
		panel(30,30,PAPER,4)
		panel(22,22,Color("60574e"),2)
		var y := roundf(sin(time*6)*2) if prefs.waves else 0.0
		draw_polyline(PackedVector2Array([Vector2(-7,y-2),Vector2(0,y+4),Vector2(7,y-2)]),PAPER,4)
