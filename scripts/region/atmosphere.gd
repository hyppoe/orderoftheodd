extends "res://scripts/menus/ink.gd"
const Organic = preload("res://scripts/art/organic.gd")
var room
const GOLD = Color("ffdc88")

func _process(_dt):
	queue_redraw()

func label_at(pos,text,factor=.8):
	var v: Vector2 = room.get_canvas_transform()*pos
	if Rect2(65,12,510,294).has_point(v):write(text,v,factor)

func _draw():
	if room.stopped:return
	var canvas: Transform2D = room.get_canvas_transform()
	var t: float = room.time if room.prefs.waves else 0
	var player: Vector2 = room.player.position
	if not room.indoors:
		label_at(Vector2(613,-1216),"Nowhere",.72)
		label_at(Vector2(603,-1186),"Elsewhere",.63)
		label_at(Vector2(612,-1159),"Here?",.71)
		label_at(Vector2(1724,-1297),"Nowhere",1.1)
		for id in room.Places.DESTINATIONS:
			if player.distance_to(room.Places.DESTINATIONS[id])<229:label_at(room.Places.DESTINATIONS[id]+Vector2(0,-188 if id!="kettle" else -228),room.Places.TITLES[id],.9)
		if player.distance_to(Vector2(1520,-565))<625:
			for i in 9:
				var pos := Vector2(1520+sin(i*4.2+t*.2)*165,-565+(-1 if i%2 else 1)*(79+16*cos(i+t)))
				var center := canvas*pos
				draw_set_transform(center,0,Vector2(1,.36))
				Organic.ring(self,Vector2.ZERO,11+fmod(t*6+i*5,18),11+fmod(t*6+i*5,18),Color("c8eab388"),1.2,i,.72)
				Organic.dot(self,Vector2.ZERO,5,Color("365f65"))
				draw_line(Vector2(3,0),Vector2(9,3),Color("33505c"),3)
				draw_set_transform(Vector2.ZERO)
		if room.area=="roots":
			var density := clampf(1-player.distance_to(Vector2(322,-2059))/410,0,1)
			draw_rect(Rect2(0,0,640,360),Color(.17,.05,.13,density*.38))
		if player.distance_to(Vector2(-390,-1100))<450:
			for i in 23:
				var v := Vector2(14+i*27+12*sin(t+i),355-fmod(i*83+t*13,350))
				Organic.dot(self,v,2,Color("ffe2979e"))
		for lamp in room.reactive:
			var v: Vector2 = canvas*(lamp.position-Vector2(0,52))
			if not Rect2(-20,-20,680,400).has_point(v):continue
			Organic.dot(self,v,14+2*sin(t*5+v.x),Color("ffb44742"))
		for id in ["inn","shop","workshop"]:
			var v: Vector2 = canvas*(room.sites[id].position+Vector2(51,-159))
			if absf(v.x-320)>380:continue
			for j in 4:
				var h := fmod(t*15+j*14,56)
				Organic.dot(self,v+Vector2(sin(h*.12)*6,-h),5+h*.14,Color(.93,.85,.7,.39-h*.006))
		if room.prefs.waves:
			for j in 9:
				var v := canvas*(Vector2(1985,-1315)+Vector2(j*36,10*sin(j)))
				draw_line(v,v+Vector2(3*sin(t*2+j),-7),Color("57552c"),2)
			for point in [Vector2(-351,-1050),Vector2(1850,-1200),Vector2(502,-415),Vector2(1523,-458)]:
				var v: Vector2 = canvas*point+Vector2(70*sin(t),21*cos(t*2))
				for k in [-1,1]:
					Organic.dot(self,v+Vector2(k*(3+sin(t*10)*2),-3),4,Color("f5ac4b"))
				draw_line(v,v+Vector2(0,-7),Color("39242b"),2)
			if not room.bubble.active and room.sites.wick.position.distance_to(room.sites.moth.position)<103 and fmod(t,17)<3.6:
				var speaker = room.sites.moth if fmod(t,17)>2.1 else room.sites.wick
				label_at(speaker.position-Vector2(0,89),"Soon." if speaker==room.sites.moth else "Dusk?",.84)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(296,106),Vector2(340,108),Vector2(230,311),Vector2(113,316)]),Color("ffdc8526"))
		for x in [223,395]:
			for j in 4:Organic.dot(self,Vector2(x,83),15+j*6+sin(t*3+x),Color("ffb3520b"))
		if room.inside=="kettle" and not room.memory.flags.has("patched"):
			Organic.dot(self,Vector2(387,73+fmod(t*71,159)),3,Color("97dacf"))
	if room.bubble.active:return
	if room.focus and room.focus.key in ["switch","leave","cut"]:
		var action = {"switch":"E   Change guest","leave":"E   Outside","cut":"E   Part branches"}[room.focus.key]
		write(action,Vector2(320,331),1,GOLD)
	elif room.duration>0:
		write(room.message,Vector2(320,331),minf(1.03,570.0/measure(room.message)),GOLD)
