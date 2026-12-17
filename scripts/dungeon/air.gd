extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
const ARCH = preload("res://assets/roots/arch.svg")
# Barrier growth per descent: shadow, stem, light.
const BARS := {"":["321e24","88462d","bf7643"],"conservatory":["1e2a1c","55743a","9cb45a"],"mushrooms":["2a2038","8a7c9c","cfe8e0"]}
var room
# Held, or the picture is freed before it is drawn.
var doorway: Texture2D
func _ready():
	if room.theme!="":doorway = load("res://assets/dens/arch_%s.svg" % room.theme)
func _process(_dt):queue_redraw()
func _draw():
	draw_pressure()
	var t = room.time if room.prefs.waves else 0.0
	for dir in room.doors:
		var edge = room.visit.edges[room.visit.current][dir]
		var pt = room.doors[dir]
		if not room.visit.known(edge):
			draw_polyline(PackedVector2Array([pt+Vector2(-14,1),pt+Vector2(1,9),pt+Vector2(-4,18),pt+Vector2(9,37)]),Color("1c1622"),5)
			Organic.dot(self,pt+Vector2(0,11),2,Color("fbb34f"))
			continue
		draw_set_transform(pt,Vector2.UP.angle_to(dir),Vector2(1,.56 if dir!=Vector2.UP else 1))
		if room.theme=="":draw_texture(ARCH,Vector2(-54,-85))
		else:draw_texture(doorway,Vector2(-54,-90))
		if room.barrier>0 and (edge.tag=="choir" or room.template.wave.size()>0 or room.template.type=="boss"):
			for j in 5:
				var a = Vector2(-41 if j%2 else 41,-12-j*13)
				var b = Vector2(-a.x, -66+j*13)
				var end = a.lerp(b,room.barrier)
				var path = PackedVector2Array([a,(a+end)*.5+Vector2(0,sin(t+j)*6),end])
				var bars: Array = BARS[room.theme]
				draw_polyline(path,Color(bars[0]),15)
				draw_polyline(path,Color(bars[1]),8)
				draw_polyline(path,Color(bars[2]),2)
		draw_set_transform(Vector2.ZERO)
	if room.theme!="":
		drift(t)
		return
	for x in [93,184,437,520]:
		for k in 3:
			var a = Vector2(x+k*8,0)
			var b = a+Vector2(6*sin(t+x+k),46+k*14)
			draw_line(a,b,Color("28222a"),6)
			draw_line(a,b,Color("626438"),3)
			Organic.dot(self,b,5,Color("899042"))
		Organic.dot(self,Vector2(x,78),35+sin(t+x)*3,Color("ffc55c15"))
	if room.template.type=="rest":
		for r in [57,83,110]:Organic.dot(self,Vector2(320,162),r+sin(t)*3,Color("ffc54e1e"))
	if not room.prefs.waves:return
	for i in 30:
		var p = Vector2(38+fmod(i*137+t*4,563)+12*sin(i+t),315-fmod(t*12+i*73,284))
		if i%4==0:
			Organic.dot(self,p,7,Color("f8e17a28"))
			Organic.dot(self,p,2,Color("ffde80"))
		else:Organic.dot(self,p,1,Color("ffdda292"))
	var phase = fmod(t,2.6)
	if phase<1:draw_line(Vector2(141,251*phase*phase),Vector2(141,251*phase*phase+6),Color("9abcb1"),3)
	elif phase<2:
		draw_set_transform(Vector2(141,254),0,Vector2(1,.28))
		Organic.ring(self,Vector2.ZERO,(phase-1)*26,(phase-1)*26,Color(.8,.9,.8,2-phase),2.0,3)
		draw_set_transform(Vector2.ZERO)
	if fmod(t,6)>4.6:
		for x in [395,405]:Organic.dot(self,Vector2(x+4*sin(t*5),21),3,Color("e49f62"))

# Pollen under broken glass; slow spores in the caves.
func drift(t: float):
	if room.template.type=="rest":
		for r in [57,83,110]:Organic.dot(self,Vector2(320,162),r+sin(t)*3,Color("ffc54e1e"))
	if not room.prefs.waves:return
	var cave: bool = room.theme=="mushrooms"
	for i in 26:
		var p := Vector2(40+fmod(i*149+t*(3 if cave else 9),560)+10*sin(i+t*.7),325-fmod(t*(7 if cave else -5)+i*67+2800,250))
		var glow := Color("7ce8d4") if cave else Color("ffe9a8")
		if i%3==0:
			Organic.dot(self,p,6,Color(glow,.13))
			Organic.dot(self,p,1.8,Color(glow,.85))
		else:Organic.dot(self,p,1.1,Color(glow,.5))

func draw_pressure():
	if room.root_clock<=0 or room.root_clock>room.ROOT_WARNING or room.state()!="active" or room.boss:return
	Organic.pool(self,room.root_mark,room.ROOT_RADIUS,room.ROOT_RADIUS,Color("a363447c"),2)
	Organic.ring(self,room.root_mark,room.ROOT_RADIUS,room.ROOT_RADIUS,Color("dfaf74"),3.0,1)
	Organic.ring(self,room.root_mark,room.ROOT_RADIUS-5,room.ROOT_RADIUS-5,Color("ecc68e"),2.4,5,1-room.root_clock/room.ROOT_WARNING)

