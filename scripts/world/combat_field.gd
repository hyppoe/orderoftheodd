extends "res://scripts/world/woods.gd"
var fighters := []
var audio := preload("res://scripts/audio/foley.gd").new()
var shake := 0.0
var defeat := 0.0
# Set by arenas that hold environmental mechanisms.
var circuit
# Lingering ground dangers, made the first time something leaves one.
var hazards

func hazard(kind: String,at: Vector2,radius: float,life: float,delay := .6,drift := Vector2.ZERO) -> Dictionary:
	if not hazards:
		hazards = preload("res://scripts/combat/hazards.gd").new()
		hazards.arena = self
		hazards.z_index = 1
		add_child(hazards)
	return hazards.add(kind,at,radius,life,delay,drift)
func fall():
	defeat = .88

func _process(dt):
	super(dt)
	if stopped:return
	if defeat>0:
		defeat -= dt
		player.modulate.a = maxf(0,defeat)
		player.get_node("Actor").rotation += dt*3
		if defeat<=0:respawn()
	shake = maxf(0,shake-25*dt)
	$Depth/Player/Camera.offset = Vector2.from_angle(time*137)*shake

func respawn():
	navigate.emit("grove" if training else "woods",index)

func impact(target,amount,impulse):
	var dead: bool = target.health.hp<=0
	var large = amount>=8 or (target.hero and amount>=2)
	if prefs.waves:shake = 3.6 if large else 1.6
	audio.play_cue("gone" if dead else ("ouch" if target.hero else ("thump" if large else "hit")))
	var at: Vector2 = target.global_position-Vector2(0,23)
	var number := preload("res://scripts/combat/number.gd").new()
	number.value = str(amount)
	number.red = target.hero
	$Depth.add_child(number)
	number.position = at-Vector2(0,41)
	number.z_index = 5
	var tw := number.create_tween()
	tw.tween_property(number,"position:y",at.y-64,.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(number,"modulate:a",0.0,.29).set_delay(.2)
	tw.tween_callback(number.queue_free)
	spark(at,impulse.normalized(),player.profile.liquid and not target.hero)

func spark(at,dir,wet):
	for i in (8 if prefs.waves else 2):
		var fleck := Polygon2D.new()
		fleck.polygon = PackedVector2Array([Vector2(-5,0),Vector2(1,-2),Vector2(4,-1),Vector2(3,2)])
		fleck.color = Color("aff6df") if wet else Color("ffe397")
		$Depth.add_child(fleck)
		fleck.z_index = 4
		fleck.position = at
		fleck.rotation = dir.angle()+randf_range(-2.2,2.2)
		var tw := fleck.create_tween()
		tw.tween_property(fleck,"position",at+Vector2.from_angle(fleck.rotation)*randf_range(15,38),.21)
		tw.parallel().tween_property(fleck,"scale",Vector2.ZERO,.22)
		tw.tween_callback(fleck.queue_free)
