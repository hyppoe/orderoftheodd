extends Node2D
# One resident: three drawn faces, a short round to walk, and a turn of the head for company.

const Organic = preload("res://scripts/art/organic.gd")

var key: String
var art := Sprite2D.new()
var frames: Array = []
var offsets: Array = []
var route: Array = []
var target := 0
var wait := 2.0
var clock := 0.0
var blink := 2.0
var walk := 0.0

func setup(id: String,points: Array,content):
	key = id
	route = points
	position = points[0]
	clock = float(id.hash()%100)*.1
	wait = 1.0+float(id.hash()%30)*.1
	for i in 3:
		var box: Array = content.art["folk_%s%d" % [id,i]]
		frames.append(content.texture("folk_%s%d" % [id,i]))
		offsets.append(Vector2(box[0],box[1]))
	art.centered = false
	add_child(art)
	face(0)

func face(i: int):
	art.texture = frames[i]
	art.offset = offsets[i]

func live(dt: float,player_at: Vector2,talking: bool,typing: bool,motion: bool):
	clock += dt
	var near := player_at.distance_to(position)<72
	var moving := false
	if near or talking:
		art.flip_h = false
		wait = maxf(wait,1.0)
	elif route.size()>1:
		if position.distance_to(route[target])>1:
			moving = true
			position = position.move_toward(route[target],dt*16.0)
			walk += dt*9.0
		else:
			wait -= dt
			if wait<=0:
				wait = 3.0+fposmod(clock,3.0)
				target = (target+1)%route.size()
	blink -= dt
	if blink< -.14:blink = 2.2+fposmod(clock*1.7,2.6)
	if talking and typing and int(clock*7.0)%2==0:face(2)
	else:face(1 if blink<0 else 0)
	var breathe := sin(clock*2.4)*.022 if motion else 0.0
	art.scale = Vector2(1.0-breathe*.5,1.0+breathe)
	art.rotation = sin(walk)*.07 if moving and motion else 0.0
	art.position.y = -absf(sin(walk))*2.5 if moving and motion else 0.0

func _draw():
	draw_set_transform(Vector2(1,0),0,Vector2(1,.32))
	Organic.dot(self,Vector2.ZERO,17,Color("25183255"))
