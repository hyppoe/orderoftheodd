extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
var story := []
var key: String
var art := Sprite2D.new()
var origin: Vector2
var step := 0.0
var walk := 0.0
var delay := 0.0
var target: Vector2
var speed: float
var home_span: float
var resident := false
var pitch := 1.0
var height := 0.0

func setup(id,texture,at,factor):
	key = id
	position = at
	origin = at
	target = at
	add_child(art)
	var drawn = texture in ["library","shop","workshop","inn","empty","shelf","journal","cap","bush","gardener_sprout"]
	if drawn:factor /= 3.0
	var path: String = ("res://assets/illustrated/" if drawn else "res://assets/region/")+texture+(".svg" if texture=="gardener_sprout" else ".png")
	# Redrawn room props share the old sprites' size, so placement is unchanged.
	if texture in ["bed","junk","map","lamp","seat"]:path = "res://assets/illustrated/prop_"+texture+".svg"
	art.texture = load(path)
	# Lamps count as light for anyone drawn to it.
	if texture=="lamp":add_to_group("light_source")
	art.scale = Vector2.ONE*factor
	height = art.texture.get_height()*factor
	art.position.y = -height*.5+5
	resident = preload("res://resources/region/lives.gd").CAST.has(id)
	if resident:
		pitch = preload("res://resources/region/lives.gd").CAST[id][1]
		speed = 9+id.hash()%14
		delay = 1+id.hash()%5
		home_span = 25 if id not in ["wick","moth","pip"] else 57
		step = id.hash()%12

func live(dt,player,talking,fx):
	var v: Vector2 = player.position-position
	step += dt
	if v.length()<75 or talking:
		art.flip_h = v.x<0
		delay = 1.1
		target = position
	elif position.distance_to(target)>1:
		art.flip_h = target.x<position.x
		position = position.move_toward(target,dt*speed)
		walk += dt*10
	else:
		delay -= dt
		if delay<0:
			delay = randf_range(2.0,6.0)
			target = origin+Vector2(randf_range(-home_span,home_span),randf_range(-10,10))
		elif delay<.65:art.flip_h = sin(step*2)>0
	var moving := position.distance_to(target)>1
	art.rotation = sin(walk)*.12 if moving else (sin(step*2)*.035 if fx else 0.0)
	art.position.y = -height*.5+5-(absf(sin(walk))*3 if moving else 0.0)
	art.scale.y = art.scale.x*(1.0+(.035*sin(step*3) if fx else 0.0)-(.12 if delay>4.0 and not moving else 0.0))
	queue_redraw()

func _draw():
	if resident:
		draw_set_transform(Vector2.ZERO,0,Vector2(1,.32))
		Organic.dot(self,Vector2.ZERO,16,Color("25183266"))
