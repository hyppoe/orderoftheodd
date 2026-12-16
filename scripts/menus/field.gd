extends "res://scripts/menus/ink.gd"
var room
const HEART = preload("res://assets/illustrated/heart.svg")
const GOLD = Color("ffca77")

func _process(_dt):
	queue_redraw()

func _draw():
	var p = room.player
	var close = p.position.distance_to(room.gate)<72
	var pos: Vector2 = room.get_canvas_transform()*room.gate
	if not room.bubble.active and not room.indoors and p.position.y>135:
		if close:
			write("E  Clearing" if room.training else "E  Training grove",Vector2(clampf(pos.x,128,512),clampf(pos.y-81,65,325)),1,GOLD)
		elif not room.training and p.position.x<room.gate.x and pos.y<355 and pos.x<640:
			write("Training  >",Vector2(minf(pos.x,548),clampf(pos.y-72,143,296)),.88)
	if room.training or room.wild:
		var f = p.fighter
		for i in ceili(f.health.maximum*.5):
			var tint := Color.WHITE if f.health.hp>=2*i+2 else (GOLD if f.health.hp==2*i+1 else Color(.25,.23,.26,.8))
			draw_texture_rect(HEART,Rect2(10+29*i,8+sin(i*2),30,26),false,tint)
			if f.health.hp==2*i+1:draw_line(Vector2(26+29*i,14),Vector2(24+29*i,28),Color("40262b"),3)
		if f.ability(0)!="":slot(f,f.ability(0),"RMB",27)
		if f.ability(1)!="":slot(f,f.ability(1),"Q",102)
		if f.ability(2)!="":slot(f,f.ability(2),"F",177)
		var ultimate: String = f.ultimate_id()
		if not ultimate.is_empty():
			var r := Rect2(12,71,147,8)
			board(r,Color("463237"))
			var fill: float = f.charge/f.Order.CHARGE.maximum
			draw_rect(Rect2(r.position+Vector2(3,2),Vector2(141*fill,4)),Color("efc17c") if fill>=1 else Color("b19875"))
			var label: String = f.Order.ULTIMATES[ultimate][0]
			write(("X  " if fill>=1 else "")+label,Vector2(86,89),minf(.72,147.0/measure(label)),GOLD if fill>=1 else Color("dcc7a0"))
		if f.boost>0:write("Swift!",Vector2(193,23),1,Color("93eee7"))
		if room.training:write("R  Reset",Vector2(570,24),.89)
		if f.health.hp<=0:write("Back to the path...",Vector2(320,153),1.5)
	var sites = room.get("order_sites")
	if sites and sites.nearby():
		write(sites.Data.EXPEDITIONS[sites.hero()].hint,Vector2(320,291),.93,GOLD)
	if room.pause_phase>0:
		var phase: float = room.Motion.eased(room.pause_phase)
		var offset := Vector2(0,(1-phase)*14)
		draw_rect(Rect2(0,0,640,360),Color(.14,.10,.13,.68*phase))
		board(Rect2(Vector2(154,92)+offset,Vector2(332,176)),Color(.29,.22,.19,.96*phase))
		write("Rest a moment",Vector2(320,129)+offset,1.6,Color(GOLD,phase))
		write("Esc  Resume",Vector2(320,191)+offset,1.3,Color(1,1,1,phase))
		write("E  Abandon run" if room.dungeon and room.running() else "E  Title",Vector2(320,236)+offset,1.3,Color(1,1,1,phase))


func slot(f,id,key,x):
	var cd: float = f.cooldown.get(id,0)
	write(key,Vector2(x,51),.83)
	var center := Vector2(x+31,51)
	if cd>0:
		write(str(ceili(cd)),center,1.0,Color("ffb188"))
	else:
		var check := PackedVector2Array([center+Vector2(-6,0),center+Vector2(-3,4),center+Vector2(-1,5),center+Vector2(3,-1),center+Vector2(7,-5)])
		draw_polyline(check,Color("342125"),8)
		draw_polyline(check,GOLD,4)
