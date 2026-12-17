extends CharacterBody2D
const Organic = preload("res://scripts/art/organic.gd")
var brain := "idle"
var kind: String
var reward_id := ""
var f := preload("res://scripts/combat/fighter.gd").new()
var home: Vector2
var time := 0.0
var wander := Vector2.RIGHT
var dead := 0.0
var lift := 28.0
var turns := false

func setup(arena,id,at):
	kind = id
	position = at
	home = at
	add_child(f)
	var kit = load("res://resources/combat/"+kind+".tres")
	f.setup(arena,kit,false,23 if kind=="stump" else 14)
	f.health.practice = kind=="dummy"
	$Feet.shape = CircleShape2D.new()
	$Feet.shape.radius = f.radius*.83
	$Body.texture = load("res://assets/illustrated/training_dummy.svg" if kind=="dummy" else "res://assets/combat/"+kind+".svg")
	$Body.hframes = 7
	if kind in ["grub","spore","stump"]:
		# The Roots' own creatures, redrawn as the monsters they are.
		$Body.texture = load("res://assets/beasts/"+kind+".svg")
		$Body.hframes = 12
		lift = 30.0
		turns = true
		$Body.position.y = -lift
	time = at.x*.04
	queue_redraw()

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(1,.32))
	Organic.dot(self,Vector2.ZERO,f.radius+5,Color("28152470"))

func think() -> Vector2:
	var delta: Vector2 = f.arena.player.position-position
	var d := delta.length()
	var stats = f.kit
	if f.health.practice:return Vector2.ZERO
	if f.stun>0:
		brain = "stagger"
		return Vector2.ZERO
	if not f.move.is_empty():
		brain = "anticipation" if f.elapsed<f.move.wind else ("attack" if f.active() else "recover")
		return Vector2.ZERO
	var engaged: bool = f.arena.dungeon or not f.arena.player.peaceful and d<stats.notice and f.arena.player.position.distance_to(home)<stats.notice+65
	if not engaged:
		if position.distance_to(home)>39:
			brain = "return"
			return position.direction_to(home)*stats.speed
		if fmod(time,3.5)<1.6:
			brain = "idle"
			wander = Vector2.from_angle(time*3)
			return Vector2.ZERO
		brain = "wander"
		return wander*17
	var ranged := kind=="spore"
	var target_at: Vector2 = f.arena.player.position
	var field = f.arena.player.fighter.field
	if f.charmed>0:
		# Drawn to the singer, and in no mood to fight.
		brain = "charmed"
		var toward := target_at-position
		return toward.normalized()*stats.speed*.8 if toward.length()>36 else Vector2.ZERO
	var prey = null
	if f.confused>0:
		for other in f.arena.fighters:
			if other==f or other.hero or other.health.hp<=0:continue
			if field and other==field.host:continue
			if not prey or position.distance_to(other.global_position)<position.distance_to(prey.global_position):prey = other
		if not prey:
			brain = "confused"
			return Vector2.from_angle(time*4)*20
		target_at = prey.global_position
	if field and not prey:
		var alternative: Dictionary = field.tactic(position)
		if not alternative.is_empty():target_at = alternative.at
	delta = target_at-position
	d = delta.length()
	if d<stats.approach and not f.blocked(position,target_at):
		if f.start(stats.combo[0],delta):return Vector2.ZERO
	brain = "position" if ranged else "pursue"
	if ranged and d<114:return -delta.normalized()*stats.speed
	if f.arena.dungeon and f.arena.running() and f.blocked(position,target_at):
		for angle in [1.0,-1.0,1.58,-1.58,2.45,-2.45]:
			var detour := delta.normalized().rotated(angle)
			if not f.blocked(position,position+detour*46):return detour*stats.speed
	if d<stats.approach*.84:return Vector2.ZERO
	return delta.normalized()*stats.speed

func _physics_process(dt):
	if f.health.hp<=0:
		dead += dt
		brain = "dead"
		$Feet.disabled = true
		$Body.frame = 6
		$Body.rotation = dead*3
		$Body.position.y = -lift-sin(dead*8)*11
		modulate.a = maxf(0,1-dead*2.6)
		if dead>.4:
			f.arena.fighters.erase(f)
			queue_free()
		return
	f.tick(dt)
	if f.freeze>0:return
	time += dt
	var desired := think()
	if not f.health.practice and f.move.is_empty():
		for other in f.arena.fighters:
			var away: Vector2 = position-other.global_position
			if other!=f and away.length()<f.radius+other.radius+9:
				desired += away.normalized()*64
	velocity = f.motion(desired)
	move_and_slide()
	var moving := velocity.length()>4
	var frame := (1+int(time*8)%2) if moving else 0
	var squash := .035*sin(time*5)
	if not f.move.is_empty():
		if f.elapsed<f.move.wind:
			frame = 3
			squash = -.27*f.elapsed/f.move.wind
		elif f.active():
			frame = 4
			squash = .17
		else:squash = -.1
	if f.blink>0:frame = 5
	$Body.frame = frame
	if turns:
		var look: float = velocity.x if moving else f.arena.player.position.x-position.x
		if absf(look)>4:$Body.flip_h = look<0
	$Body.scale = Vector2(1-squash*.55,1+squash)
	$Body.position.y = -lift*$Body.scale.y
	$Body.rotation = sin(time*14)*.09 if moving else 0.0
	$Body.modulate = Color(2.6,1.65,1.5) if f.blink>.07 else Color.WHITE
