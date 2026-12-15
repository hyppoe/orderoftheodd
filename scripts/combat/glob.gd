extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
var source
var attack: Dictionary
var dir: Vector2
var distance := 0.0
var wet: bool
var firer
func setup(f,definition):
	source = f
	attack = definition
	dir = f.aim
	global_position = f.global_position
	wet = f.hero
	firer = f
	z_index = 3
	if not f.hero and f.confused>0:
		# A confused spit counts as the guest's own doing.
		source = f.arena.player.fighter
		attack = attack.duplicate()
		attack.damage *= 5
		attack.source_kind = "turned"
		wet = true

func _physics_process(dt):
	if not is_instance_valid(source):
		queue_free()
		return
	var step: float = dt*attack.drive
	var dest := position+dir*step
	distance += step
	if source.blocked(position,dest) or distance>=attack.reach:
		pop()
		return
	position = dest
	if not wet:
		var field = source.arena.player.fighter.field
		if field and position.distance_to(source.arena.player.position)<19+source.arena.player.fighter.radius and field.reflecting(position):
			# Turned back toward whoever spat it.
			dir = position.direction_to(source.global_position)
			source = source.arena.player.fighter
			attack = attack.duplicate()
			attack.damage *= 4
			attack.source_kind = "terrain"
			distance = 0.0
			wet = true
			field.reflected()
			return
		if field and field.harm_allies(position,9,attack.damage,source):
			pop()
			return
	for target in source.arena.fighters:
		var foe: bool = target.hero!=wet and target!=firer
		var worn = source.arena.player.fighter.field
		if wet and worn and target==worn.host:foe = false
		if foe and target.health.hp>0 and target.global_position.distance_to(position)<target.radius+8:
			source.strike(target,attack,dir)
			pop()
			return
	queue_redraw()

func pop():
	source.arena.spark(position-Vector2(0,16),dir,wet)
	if wet:source.arena.audio.play_cue("burst")
	queue_free()

func _draw():
	draw_set_transform(position*0,0,Vector2(1,.34))
	Organic.dot(self,Vector2.ZERO,9,Color("39212a71"))
	var wobble := sin(distance*.13)*.12
	draw_set_transform(Vector2(0,-16),dir.angle(),Vector2(1.1+wobble,.95-wobble))
	var c := Color("7ed7cd") if wet else Color("ed7842")
	for i in 3:
		var p := Vector2(-i*10,2*sin(i+distance*.1))
		Organic.dot(self,p,10-i*4,Color("37212a"))
		Organic.dot(self,p,8-i*4,c)
	Organic.dot(self,Vector2(1,-3),3,Color("fff1b4"))
