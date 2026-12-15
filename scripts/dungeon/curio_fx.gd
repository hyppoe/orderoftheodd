extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
var source: Node2D
var kind: String
var skip: int
var travel: Vector2
var age := 0.0
var bounces := 0

func _physics_process(dt):
	if not is_instance_valid(source) or source.health.hp<=0:
		queue_free()
		return
	age += dt
	if age>(1.8 if kind=="soap" else 1.15):
		queue_free()
		return
	if kind=="marble":
		var next: Vector2 = position+travel*dt*235
		if source.blocked(position,next):
			if bounces>=2:
				queue_free()
				return
			var hit := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(position,next,2))
			travel = travel.bounce(hit.normal) if hit.has("normal") else -travel
			bounces += 1
		else:position = next
	for foe in source.arena.fighters:
		if foe.hero or foe.health.hp<=0 or foe.get_instance_id()==skip:continue
		if position.distance_to(foe.global_position)>foe.radius+(19 if kind=="soap" else 7):continue
		if kind=="soap":
			foe.slow = maxf(foe.slow,.32+.14*source.curios.count("soap")+(.22 if source.boost>0 else 0.0))
		elif foe.health.damage(2+source.curios.count("marble"),travel*65,.07):
			skip = foe.get_instance_id()
			travel = travel.rotated(1.25)
			bounces += 1
			if bounces>=3:queue_free()
			break
	queue_redraw()

func _draw():
	if kind=="soap":
		for i in 3:
			var p := Vector2(i*8-7,sin(i*2.0)*4)
			Organic.dot(self,p,6-i,Color(.69,.79,.68,.7*(1-age/1.8)))
	else:
		Organic.dot(self,Vector2(0,-8),6,Color("493536"))
		Organic.dot(self,Vector2(0,-8),4,Color("bd9ca7"))
		draw_line(Vector2(-2,-10),Vector2(1,-7),Color("ffe3b5"),1)

