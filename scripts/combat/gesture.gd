extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
var f
const INK = Color("31232a")
const CREAM = Color("ffdf94")
const WATER = Color("70cbbf")
func _ready():
	z_index = 2

func stroke(path, shade, width):
	draw_polyline(path,INK,width+4)
	draw_polyline(path,shade,width)

func _draw():
	if not f:return
	if f.scorch>0:
		draw_colored_polygon(PackedVector2Array([Vector2(15,-29),Vector2(18,-42),Vector2(21,-36),Vector2(26,-49),Vector2(25,-28)]),Color("d58b4e"))
	if f.move.is_empty():return
	var guest: bool = f.hero and f.hero_id in ["toaster","brick","turtle","zombie","mole","pigeon","moth","mermaid","ghost","dj","necromancer","hyppoe"]
	if guest:
		draw_swing()
		return
	var m: Dictionary = f.move
	var t: float = clampf((f.elapsed-m.wind)/m.live,0,1)
	var wind: float = minf(f.elapsed/maxf(.001,m.wind),1)
	var fade: float = clampf(1-(f.elapsed-m.wind-m.live)/m.rest,0,1)
	var dir: Vector2 = f.aim
	var side := dir.orthogonal()
	var center := Vector2(0,-17)
	if not f.hero and t==0:
		var tip := dir*minf(m.reach,87)
		if m.id=="bite":tip *= 2
		var path := PackedVector2Array([tip-dir*11+side*6,tip,tip-dir*11-side*6])
		stroke(path,Color("ff9257"),3)
		for k in [-1,1]:
			var a := dir.rotated(k*deg_to_rad(m.arc))
			draw_line(a*19,a*tip.length()*wind,Color("f3af66bb"),2)
		draw_set_transform(Vector2(0,-67-4*wind))
		stroke(PackedVector2Array([Vector2(-2,-12),Vector2(0,-4)]),CREAM,4)
		Organic.dot(self,Vector2(1,2),4,INK)
		Organic.dot(self,Vector2(1,2),2,CREAM)
		return
	if m.id in ["roll","surge","spit","glob","burrow","vanishing_act","scurry","slapstick"]:return
	if m.id=="flash_flood":
		var high := sin(t*PI)*26.0
		var wake := PackedVector2Array()
		for i in 21:
			var a := i*TAU/20.0
			wake.append(dir*cos(a)*(36+high*.4)+side*sin(a)*(21+high*.6)+Vector2(0,-8+sin(a*3+t*12)*3))
		draw_colored_polygon(wake,Color(.25,.60,.58,.25*fade))
		draw_polyline(wake,Color(.50,.79,.72,.8*fade),3.0,true)
		for i in 5:
			var p := dir*(17.0-i*13)+side*(15+5*sin(i*3+t*25))
			draw_line(p,p-dir*(9+i),Color(.79,.91,.76,fade),2.0,true)
		return
	if m.id in ["gnaw","rotten_bite","excavate_left","excavate_right","excavate_up"]:
		if not f.active():return
		var bite: bool = m.id in ["gnaw","rotten_bite"]
		for i in 3:
			var p: Vector2 = center+dir*(m.reach*.44+t*10.0)+side*(i-1)*7
			var tip := p+dir*(13+i*2)+side*(3.0 if bite else -9.0)
			var curve := PackedVector2Array([p-dir*4,p,tip])
			stroke(curve,Color("c8cb83") if bite else Color("e3c093"),3.0*fade)
		return
	if m.id=="burst":
		var edge := PackedVector2Array()
		for i in 65:
			var a := i*TAU/64
			var r := (13+73*sqrt(t)+sin(a*5)*6+cos(a*7)*4)*wind
			var p := Vector2.from_angle(a)*r
			edge.append(p)
			
		if fade<.1:return
		var rim := edge.duplicate()
		for j in range(63,-1,-1):
			rim.append(edge[j]*(.59+sin(j*.9)*.1))
		draw_colored_polygon(rim,Color("449692").lerp(Color.TRANSPARENT,1-fade))
		stroke(edge,WATER,9*fade)
		for i in range(0,64,5):
			var v := edge[i]
			var unit := v.normalized()
			var fin := v+unit*(13+sin(i)*7)*fade
			var curve := PackedVector2Array([v*.78,v,fin+unit.orthogonal()*5])
			stroke(curve,WATER,7*fade)
			Organic.dot(self,curve[2],5*fade,INK)
			Organic.dot(self,curve[2],4*fade,WATER)
			draw_line(v,v+unit*6,Color("e4f7ce"),2)
			Organic.dot(self,fin+unit*10,3*fade,Color("acf2d2"))
		return
	if m.id in ["punch","hook","finish","lash"]:
		var wet: bool = m.id=="lash"
		var k := -1 if m.id=="hook" else 1
		var start := center+side*k*8
		var end := start-dir*wind*6
		if f.elapsed>=m.wind:
			end = center+dir.rotated(k*(t-.5)*deg_to_rad(m.arc)*1.36)*(m.reach-6)*fade
		var limb := PackedVector2Array()
		for i in 12:
			var u := i/11.0
			limb.append(start.lerp(end,u)+side*sin(u*PI)*(sin(u*6-t*7)*9 if wet else k*4))
		stroke(limb,WATER if wet else Color("654435"),8 if wet else 6)
		var size := 12 if m.id=="finish" else 8
		Organic.dot(self,end,size+2,INK)
		Organic.dot(self,end,size,WATER if wet else Color("845c42"))
		draw_line(end-Vector2(3,4),end+Vector2(2,-5),CREAM,2)
	if f.active():
		var arc := PackedVector2Array()
		for i in 14:
			var angle := deg_to_rad(m.arc)*(i/7.0-1)
			arc.append(center+dir.rotated(angle)*(m.reach+sin(i*.7)*2))
		draw_polyline(arc,WATER if m.id=="lash" else CREAM,4 if m.push>200 else 2)

# A tapered brush swipe for guests whose frames carry the body motion.
func draw_swing():
	var m: Dictionary = f.move
	if not f.active() or m.damage==0 or m.id not in f.kit.combo and m.id not in ["shell_cannon","wing_gust"]:return
	if f.hero_id in ["toaster","moth","mermaid","dj","necromancer","hyppoe"]:return
	var t: float = clampf((f.elapsed-m.wind)/m.live,0,1)
	var tint: Color = {"brick":Color("d49a72"),"turtle":Color("d8cf8f"),"zombie":Color("cfd39b"),"mole":Color("e3c093"),"pigeon":Color("e8dcc2"),"ghost":Color("bfdccb")}[f.hero_id]
	var turn := -1.0 if m.id in ["brick_cross","cane_hook","excavate_right"] else 1.0
	for layer in 2:
		var arc := PackedVector2Array()
		for i in 12:
			var angle := deg_to_rad(m.arc)*(i/5.5-1)*turn*minf(1.0,.4+t)
			arc.append(Vector2(0,-17)+f.aim.rotated(angle)*(m.reach*(.86-layer*.2)+sin(i*1.9+layer)*2.5))
		draw_polyline(arc,Color(INK,.8-t*.5),5.0-layer*2.0,true)
		draw_polyline(arc,Color(tint,1.0-t*.55),2.8-layer,true)

func bend(sprite: Sprite2D, pivot: Vector2):
	sprite.modulate = Color(2.4,1.6,1.2) if f.blink>.09 else Color.WHITE
	if f.health.immunity>0 and f.dig_phase().is_empty() and int(f.health.immunity*17)%2:sprite.modulate.a = .57
	if f.move.is_empty() or f.hero_id in ["toaster","brick","turtle","zombie","mole","dj","necromancer","hyppoe"]:return
	sprite.scale = Vector2.ONE
	var m: Dictionary = f.move
	var t: float = f.elapsed/(m.wind+m.live+m.rest)
	var action: float = sin(PI*t)
	var k := signf(f.aim.x)
	if m.id=="roll":
		sprite.rotation = (1 if k==0 else k)*TAU*minf(f.elapsed/m.live,1)
		sprite.scale = Vector2(1+.16*action,1-.41*action)
	elif m.id=="scurry":
		sprite.rotation = k*.12
		sprite.scale = Vector2(1.28,.59)
	elif m.id=="slapstick":
		sprite.rotation = (1.0 if k==0 else k)*action*.94
		sprite.scale = Vector2(1.20,.70+.15*sin(t*TAU))
	elif m.id=="vanishing_act":
		sprite.modulate.a *= clampf(absf(t-.32)*4.3,.08,1.0)
		sprite.scale = Vector2(.96,1.0+.25*action)
	elif m.id=="bash":
		var bend_amount := -.33 if f.elapsed<m.wind else .98
		sprite.rotation = k*bend_amount*action
		sprite.scale = Vector2(1+.28*action,1-.28*action)
	elif m.id!="surge":
		sprite.rotation = action*k*(-.36 if m.id=="hook" else .29)
		sprite.scale = Vector2(1+.18*action,1-.13*action)
	sprite.position = pivot+Vector2(0,24*(1-sprite.scale.y))
	sprite.scale *= .25
