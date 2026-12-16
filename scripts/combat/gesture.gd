extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
var f
const INK = Color("31232a")
const CREAM = Color("ffdf94")
const WATER = Color("70cbbf")
func _ready():
	z_index = 2

# Swings, bites and water are drawn frames: gathering, striking, breaking up.
const SWINGS = {"plain":[preload("res://assets/combat/swing_plain0.svg"),preload("res://assets/combat/swing_plain1.svg"),preload("res://assets/combat/swing_plain2.svg")],
	"brick":[preload("res://assets/combat/swing_brick0.svg"),preload("res://assets/combat/swing_brick1.svg"),preload("res://assets/combat/swing_brick2.svg")],
	"turtle":[preload("res://assets/combat/swing_turtle0.svg"),preload("res://assets/combat/swing_turtle1.svg"),preload("res://assets/combat/swing_turtle2.svg")],
	"zombie":[preload("res://assets/combat/swing_zombie0.svg"),preload("res://assets/combat/swing_zombie1.svg"),preload("res://assets/combat/swing_zombie2.svg")],
	"mole":[preload("res://assets/combat/swing_mole0.svg"),preload("res://assets/combat/swing_mole1.svg"),preload("res://assets/combat/swing_mole2.svg")],
	"pigeon":[preload("res://assets/combat/swing_pigeon0.svg"),preload("res://assets/combat/swing_pigeon1.svg"),preload("res://assets/combat/swing_pigeon2.svg")],
	"ghost":[preload("res://assets/combat/swing_ghost0.svg"),preload("res://assets/combat/swing_ghost1.svg"),preload("res://assets/combat/swing_ghost2.svg")],
	"water":[preload("res://assets/combat/swing_water0.svg"),preload("res://assets/combat/swing_water1.svg"),preload("res://assets/combat/swing_water2.svg")]}
const BITES = [preload("res://assets/combat/bite0.svg"),preload("res://assets/combat/bite1.svg"),preload("res://assets/combat/bite2.svg")]
const WAVES = [preload("res://assets/combat/wave0.svg"),preload("res://assets/combat/wave1.svg"),preload("res://assets/combat/wave2.svg")]
const SURGES = [preload("res://assets/combat/surge0.svg"),preload("res://assets/combat/surge1.svg"),preload("res://assets/combat/surge2.svg")]
const PUNCH = preload("res://assets/combat/bead1.svg")

# Which frame of a three-part swing this moment belongs to.
func beat_of(t: float) -> int:
	return 0 if t<.28 else (1 if t<.72 else 2)

# Draws a swing frame centred on the fighter, pointing along the aim. turn mirrors a backhand.
func stamp_swing(style: String, frame: int, reach: float, turn: float, tint: Color):
	var scale_to := maxf(26.0,reach)/88.0
	draw_set_transform(Vector2(0,-17),f.aim.angle(),Vector2(scale_to,scale_to*turn))
	draw_texture_rect(SWINGS[style][frame],Rect2(-100,-100,200,200),false,tint)
	draw_set_transform(Vector2.ZERO)

# A heavy limb stroke ending in a knuckle, inked underneath.
func limb_stroke(path: PackedVector2Array, shade: Color, width: float):
	Organic.brush(self,path,INK,width+3.5)
	Organic.brush(self,path,shade,width)

func _draw():
	if not f:return
	if f.scorch>0:
		draw_texture_rect(preload("res://assets/combat/surge0.svg"),Rect2(4,-56,36,36),false,Color("f0964f"))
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
		# An enemy's warning: the shape of the blow, growing to its full reach.
		var reach: float = minf(m.reach,87)*(2.0 if m.id=="bite" else 1.0)
		var warn := Color("ff9257")
		if m.id=="bite":
			draw_set_transform(center+dir*reach*.6*wind,dir.angle()-PI*.5,Vector2.ONE*(.34+.1*wind))
			draw_texture_rect(BITES[0],Rect2(-48,-48,96,96),false,warn)
			draw_set_transform(Vector2.ZERO)
		else:
			stamp_swing("plain",0,reach*(.6+.4*wind),1.0,Color(warn,.5+.5*wind))
		draw_set_transform(Vector2(0,-67-4*wind))
		limb_stroke(PackedVector2Array([Vector2(-2,-14),Vector2(-1,-9),Vector2(0,-4)]),CREAM,4.5)
		Organic.dot(self,Vector2(1,2),3.2,CREAM)
		draw_set_transform(Vector2.ZERO)
		return
	if m.id in ["roll","surge","spit","glob","burrow","vanishing_act","scurry","slapstick"]:return
	if m.id=="flash_flood":
		var frame := beat_of(t)
		draw_set_transform(Vector2(0,-9),dir.angle(),Vector2.ONE*(.62+.12*sin(t*PI)))
		draw_texture_rect(WAVES[frame],Rect2(-100,-100,200,200),false,Color(Color("8fd6c8"),fade))
		draw_set_transform(Vector2.ZERO)
		return
	if m.id in ["gnaw","rotten_bite","excavate_left","excavate_right","excavate_up"]:
		if not f.active():return
		if m.id in ["gnaw","rotten_bite"]:
			draw_set_transform(center+dir*(m.reach*.62+t*8.0),dir.angle()-PI*.5,Vector2.ONE*.42)
			draw_texture_rect(BITES[beat_of(t)],Rect2(-48,-48,96,96),false,Color("e2e4ac"))
			draw_set_transform(Vector2.ZERO)
		else:
			stamp_swing("mole",beat_of(t),m.reach,-1.0 if m.id=="excavate_right" else 1.0,Color("e9c99a"))
		return
	if m.id=="burst":
		if fade<.1:return
		var frame := 0 if t<.3 else (1 if t<1.0 else 2)
		var half: float = (30.0+68.0*sqrt(t))*wind
		draw_texture_rect(SURGES[frame],Rect2(Vector2(-half,-half*.9),Vector2(half,half*.9)*2),false,Color(Color("7fd3c4"),fade))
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
		limb_stroke(limb,WATER if wet else Color("654435"),8 if wet else 6)
		var size := 17.0 if m.id=="finish" else 12.0
		draw_texture_rect(PUNCH,Rect2(end-Vector2(size,size),Vector2(size,size)*2),false,WATER if wet else Color("a9774f"))
	if f.active():
		var k := -1.0 if m.id=="hook" else 1.0
		stamp_swing("water" if m.id=="lash" else "plain",beat_of(t),m.reach+4,k,WATER if m.id=="lash" else CREAM)

# Guests' frames carry the body motion; each leaves its own kind of mark in the air.
func draw_swing():
	var m: Dictionary = f.move
	if not f.active() or m.damage==0 or m.id not in f.kit.combo and m.id not in ["shell_cannon","wing_gust"]:return
	if f.hero_id in ["toaster","moth","mermaid","dj","necromancer","hyppoe"]:return
	var t: float = clampf((f.elapsed-m.wind)/m.live,0,1)
	var tint: Color = {"brick":Color("e0a57c"),"turtle":Color("dcd58f"),"zombie":Color("d3d89c"),"mole":Color("e6c696"),"pigeon":Color("efe4cb"),"ghost":Color("c6e6d4")}[f.hero_id]
	var turn := -1.0 if m.id in ["brick_cross","cane_hook","excavate_right"] else 1.0
	stamp_swing(f.hero_id,beat_of(t),m.reach,turn,tint)

func bend(sprite: Sprite2D, pivot: Vector2):
	sprite.modulate = Color(2.4,1.6,1.2) if f.blink>.09 else Color.WHITE
	if f.health.immunity>0 and f.dig_phase().is_empty() and int(f.health.immunity*17)%2:sprite.modulate.a = .57
	if f.move.is_empty() or f.hero_id in ["rat","clown","magician","toaster","brick","turtle","zombie","mole","dj","necromancer","hyppoe"]:return
	# These two have drawn frames now; only the bag roll still turns over.
	if f.hero_id in ["nobody","puddle"] and f.move.id!="roll":return
	sprite.scale = Vector2.ONE
	var m: Dictionary = f.move
	var t: float = f.elapsed/(m.wind+m.live+m.rest)
	var action: float = sin(PI*t)
	var k := signf(f.aim.x)
	if m.id=="roll":
		sprite.rotation = (1 if k==0 else k)*TAU*minf(f.elapsed/m.live,1)
		sprite.scale = Vector2(1+.16*action,1-.41*action)
	elif m.id=="bash":
		var bend_amount := -.33 if f.elapsed<m.wind else .98
		sprite.rotation = k*bend_amount*action
		sprite.scale = Vector2(1+.28*action,1-.28*action)
	elif m.id!="surge":
		sprite.rotation = action*k*(-.36 if m.id=="hook" else .29)
		sprite.scale = Vector2(1+.18*action,1-.13*action)
	sprite.position = pivot+Vector2(0,24*(1-sprite.scale.y))
	sprite.scale *= .25
