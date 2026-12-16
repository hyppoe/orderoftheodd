extends CharacterBody2D
var profile: Resource
var pointer := Vector2.ZERO
var fighter
var buffered := ""
var buffer_time := 0.0
var stride := Vector2.ZERO
var locked := false
var peaceful := false
var shallow := false
var trail_time := 0.0
var peaceful_speed := 1.0
# Terrain layers this guest cannot cross, and whether the character wheel is up.
var env_mask := 0
var wheeling := false
# Set around menus: a button that closed one must be let go before it acts.
var held := false
const ACTIONS := ["basic","primary","secondary","third","dodge","ultimate"]

func hold_actions():
	held = true
	buffered = ""
	buffer_time = 0.0

func setup(data):
	pointer = get_viewport().get_mouse_position()
	profile = data
	$Actor.setup(data)
	var shape := CircleShape2D.new()
	shape.radius = data.radius
	$Feet.shape = shape
	$Actor.position.y = -28

func _input(event):
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		pointer = event.position

func fight(dt,axis):
	fighter.tick(dt)
	if held:
		held = ACTIONS.any(func(action):return Input.is_action_pressed(action))
		return
	if fighter.health.hp<=0 or locked or wheeling or (peaceful and fighter.hero_id!="mole"):return
	if fighter.hero_id=="hyppoe" and fighter.field:
		if Input.is_action_just_pressed("rune"):fighter.field.cycle()
		if Input.is_action_just_pressed("rune_back"):fighter.field.cycle(-1)
	for action in ACTIONS:
		if Input.is_action_just_pressed(action):
			# Mole may still tunnel in peaceful places.
			if peaceful and action!="dodge" and not (action=="primary" and fighter.hero_id=="mole"):continue
			buffered = action
			buffer_time = .14
	buffer_time -= dt
	if buffer_time<=0:return
	var aim := Input.get_vector("aim_left","aim_right","aim_up","aim_down")
	if aim.is_zero_approx():aim = pointer-get_global_transform_with_canvas().origin+Vector2(0,17)
	var kit = fighter.kit
	var id: String = kit.combo[fighter.combo]
	match buffered:
		"primary":id = fighter.ability(0)
		"secondary":id = fighter.ability(1)
		"third":id = fighter.ability(2)
		"ultimate":id = fighter.ultimate_id()
		"dodge":
			id = kit.evade
			if not axis.is_zero_approx():aim = axis
	if fighter.start(id,aim):buffer_time = 0

func _physics_process(dt):
	var axis := Vector2.ZERO if locked else Input.get_vector("left","right","up","down").limit_length()
	var fast := Input.is_action_pressed("sprint") and axis != Vector2.ZERO
	if fighter:
		fight(dt,axis)
		if fighter.health.hp<=0:return
		$Actor.rapid = fighter.dodging() or fighter.move.get("id") in ["flash_flood","shell_cannon","dive_bomb","delivery"] or (fighter.field!=null and fighter.field.intangible>0)
		collision_mask = (2 if $Actor.rapid else 6)|env_mask
		$Actor.action_facing = Vector2.ZERO if fighter.move.is_empty() else fighter.aim
		if not fighter.move.is_empty():fast = fighter.dodging() or fighter.move.id=="flash_flood"
	var speed: float = profile.sprint if fast else profile.walk
	speed *= get_parent().get_parent().prefs.get("dev",{}).get("speed",1.0)
	if fighter:
		if fighter.boost>0:speed *= 1.24
		speed *= fighter.speed_modifier()
		if fighter.curios:speed *= fighter.curios.speed()
	else:speed *= peaceful_speed
	stride = stride.move_toward(axis*speed,dt*(2250 if stride.dot(axis)<=0 else 1640))
	velocity = fighter.motion(stride) if fighter else stride
	move_and_slide()
	$Actor.position.y = move_toward($Actor.position.y,0,dt*95)
	$Actor.animate(dt,get_real_velocity(),fast or shallow)
	if fighter:
		$Actor.buried = fighter.is_burrowed()
		fighter.fluid(dt,get_real_velocity().length(),fast and not peaceful)
		fighter.pose.bend($Actor/Body,profile.pivot)
		if fighter.dodging():axis = fighter.aim
	trail_time -= dt
	if fast and get_real_velocity().length()>55 and trail_time<=0:
		trail_time = .026 if $Actor.rapid else .065
		var speck := Polygon2D.new()
		speck.polygon = PackedVector2Array([Vector2(-3,0),Vector2(-1,-3),Vector2(2,-2),Vector2(3,1),Vector2(-1,2)])
		speck.color = Color("a6e1ce") if profile.liquid else Color("e4bd86")
		get_parent().add_child(speck)
		speck.position = position-axis*12+Vector2(randf_range(-6,6),0)
		var tw := speck.create_tween()
		tw.tween_property(speck,"position:y",speck.position.y-9,.23)
		tw.parallel().tween_property(speck,"scale",Vector2.ZERO,.23)
		tw.tween_callback(speck.queue_free)
