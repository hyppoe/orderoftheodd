extends Node2D
signal navigate(screen,index)
const Motion = preload("res://scripts/transitions/motion.gd")
@onready var player := $Depth/Player
@onready var bubble := $Overlay/Bubble
@onready var hint := $Overlay/Hint
var gate := Vector2(940,370)
var dungeon := false
var departing := false
var training := false
var wild := false
var indoors := false
var stopped := false
var pause_phase := 0.0
var pause_closing := false
var hud
var pause
var index: int
var prefs: Dictionary
var props := []
var trees := []
var nearest: Node2D
var time := 0.0
var rng := RandomNumberGenerator.new()

func _ready():
	var shade = Sprite2D.new()
	shade.texture = preload("res://assets/illustrated/shade.png")
	shade.centered = false
	shade.scale = Vector2.ONE*2
	shade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	$Overlay.add_child(shade)
	$Overlay.move_child(shade,0)

func obstacle(p: Vector2, extent: Vector2):
	var body := StaticBody2D.new()
	body.collision_layer = 2
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = extent
	body.add_child(col)
	add_child(body)
	body.position = p
	return body

func plant(id: String, p: Vector2, solid := Vector2.ZERO):
	var node := Node2D.new()
	node.position = p
	$Depth.add_child(node)
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/illustrated/"+id+".svg")
	sprite.scale = Vector2.ONE/3
	sprite.position.y = 4-sprite.texture.get_height()/6.0
	sprite.flip_h = rng.randf()>.5
	node.add_child(sprite)
	if id.begins_with("oak"):
		trees.append(node)
	if solid.x>0:
		obstacle(p-Vector2(0,7),solid)
		shadow(p,solid.x*.73,id.begins_with("oak"))

# Cast shadows are drawn shapes: a crown's lumps for trees, a soft pool for everything else.
const SHADOWS = {true:preload("res://assets/illustrated/shadow_tree.svg"),false:preload("res://assets/illustrated/shadow_prop.svg")}

func shadow(p: Vector2,r: float,tree := false):
	var reach := minf(39.0 if indoors else 144.0,r*2.6)
	var shade := Sprite2D.new()
	shade.texture = SHADOWS[tree]
	shade.centered = false
	# The texture is 420 x 300 with its anchor at (352,56) and falls 220 across.
	var size := Vector2(maxf(reach,r*1.5)/220.0,reach*.78/170.0*1.05)
	shade.scale = size
	shade.offset = Vector2(-352,-56)
	shade.position = p+Vector2(r*.35,-r*.06)
	shade.modulate = Color("58323f47")
	shade.z_index = -1
	add_child(shade)

func trail():
	var way := Sprite2D.new()
	way.texture = preload("res://assets/combat/way.svg")
	way.position = gate-Vector2(0,38)
	way.flip_h = training
	$Depth.add_child(way)
	hud = preload("res://scripts/menus/field.gd").new()
	hud.room = self
	$Overlay.add_child(hud)
	pause = preload("res://scripts/menus/pause.gd").new()
	pause.room = self
	$Overlay.add_child(pause)

func setup(_screen,roster,selected,settings):
	index = selected
	prefs = settings
	player.setup(roster[index])
	if _screen=="return":player.position = gate-Vector2(66,0)
	trail()
	rng.seed = 321
	for x in [42,1078]:obstacle(Vector2(x,360),Vector2(100,720))
	obstacle(Vector2(560,676),Vector2(1120,100))
	obstacle(Vector2(240,76),Vector2(524,100))
	obstacle(Vector2(934,76),Vector2(411,100))
	for y in [67,140,752,816]:
		for x in range(0,1190,84):
			var id := "oak"+str(rng.randi()%4)
			var point := Vector2(x+rng.randi_range(-18,18),y+rng.randi_range(-12,12))
			if y>200 or absf(point.x-614)>125:plant(id,point)
	for x in [28,1096]:
		for y in range(195,730,69):
			plant("oak3",Vector2(x+rng.randi_range(-21,21),y))
	for p in [Vector2(188,284),Vector2(360,247),Vector2(455,200),Vector2(750,237),Vector2(988,290),Vector2(265,535),Vector2(408,590),Vector2(725,590),Vector2(897,519)]:
		plant("oak"+str(rng.randi()%3),p,Vector2(50,22))
		plant("patch0",p+Vector2(40,9))
	for p in [Vector2(337,438),Vector2(831,311),Vector2(570,568),Vector2(171,190)]:
		plant("patch2",p,Vector2(61,18))
	var places := {"sign":Vector2(439,334),"book":Vector2(677,385),"clock":Vector2(279,349),"rock":Vector2(534,496),"door":Vector2(875,248)}
	for id in places:
		var prop := preload("res://scenes/components/prop.tscn").instantiate()
		$Depth.add_child(prop)
		prop.position = places[id]
		prop.setup(id)
		props.append(prop)
		shadow(prop.position,30)
	for i in 68:
		var point := Vector2(rng.randi_range(110,1020),rng.randi_range(155,638))
		if absf(point.y-360)<65 or absf(point.x-590)<60:continue
		if props.any(func(obj):return obj.position.distance_to(point)<55):continue
		plant("patch"+str([0,1,3,3][i%4]),point)
	$Depth/Player/Camera.reset_smoothing()

func _process(dt):
	time += dt
	pause_phase = Motion.sample(pause_phase,stopped,dt,not prefs.waves)
	if pause_closing and pause_phase<=0:
		pause_closing = false
		$Depth.process_mode = Node.PROCESS_MODE_INHERIT
	for tree in trees:
		var diff: Vector2 = tree.position-player.position
		if absf(diff.x)>400 or absf(diff.y)>380:continue
		var behind := absf(diff.x)<83 and diff.y>0 and diff.y<181
		tree.modulate.a = move_toward(tree.modulate.a,.31 if behind else 1.0,dt*5.0)
	player.locked = bubble.active
	nearest = null
	var best := INF
	for prop in props:
		var distance = player.position.distance_squared_to(prop.position)
		if prop.get_node("Reach").overlaps_body(player) and distance<best:
			best = distance
			nearest = prop
	hint.wanted = nearest!=null and not bubble.active
	if hint.wanted:
		hint.position = nearest.get_global_transform_with_canvas().origin-Vector2(0,83+sin(time*4)*2)
		hint.position.y = maxf(16,hint.position.y)

func _input(e):
	if e.is_echo() or pause_closing or get_parent().get_node("Wipe").busy:return
	var back = e.is_action_pressed("back")
	if stopped:
		match pause.handle(e):
			"resume":
				stopped = false
				pause_closing = true
				player.hold_actions()
			"title":navigate.emit("title",index)
		get_viewport().set_input_as_handled()
		return
	if bubble.active:
		if back or e.is_action_pressed("confirm") or e.is_action_pressed("inspect"):
			bubble.advance(back)
	elif back:
		stopped = true
		player.hold_actions()
		$Depth.process_mode = Node.PROCESS_MODE_DISABLED
	elif e.is_action_pressed("inspect") and player.position.distance_to(gate)<72:
		if not training:prefs.erase("grove_return")
		navigate.emit(prefs.get("grove_return","return") if training else "grove",index)
	elif training and e.is_action_pressed("reset_grove"):
		navigate.emit("grove",index)
	elif nearest and e.is_action_pressed("inspect"):
		bubble.open(nearest,prefs,player.profile)
