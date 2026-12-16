extends "res://scripts/world/combat_field.gd"
# The developer testing ground: a station per guest, three linked sequences and a
# reset post. Reached only through the development sandbox, which never saves.

const STATIONS = preload("res://scenes/world/proving_stations.tscn")
const Data = preload("res://resources/progression/odd.gd")
const AREA := "proving"
const SIZE := Vector2(2100,1300)

var memory
var start := Vector2(150,1190)
var message := ""
var duration := 0.0
var stations: Node2D

func setup(_screen,roster,selected,settings):
	index = selected
	prefs = settings
	memory = settings.memory
	gate = Vector2(60,1190)
	training = true
	add_child(audio)
	if prefs.has("dev"):
		for id in Data.HEROES:prefs.progression.unlock(id,true)
		prefs.progression.notices.clear()
	rng.seed = 808
	var ground: Texture2D = $Ground.texture
	for x in 2:
		for y in range(0,2):
			if x==0 and y==0:continue
			var tile := Sprite2D.new()
			tile.texture = ground
			tile.centered = false
			tile.flip_h = x==1
			tile.flip_v = y==1
			tile.position = Vector2(x*ground.get_width(),y*ground.get_height())
			$Ground.add_child(tile)
	for x in [-30,SIZE.x+30]:obstacle(Vector2(x,SIZE.y*.5),Vector2(100,SIZE.y+100))
	for y in [-30,SIZE.y+30]:obstacle(Vector2(SIZE.x*.5,y),Vector2(SIZE.x,100))
	for x in range(30,int(SIZE.x),96):
		plant("oak"+str(rng.randi()%4),Vector2(x+rng.randi_range(-14,14),SIZE.y+rng.randi_range(20,50)))
	player.position = start
	player.collision_mask = 6
	player.setup(roster[index])
	player.fighter = preload("res://scripts/combat/fighter.gd").new()
	player.add_child(player.fighter)
	player.fighter.setup(self,player.profile.kit,true,player.profile.radius)
	player.fighter.health.defeated.connect(fall)
	trail()
	stations = STATIONS.instantiate()
	$Depth.add_child(stations)
	$Depth.y_sort_enabled = true
	stations.y_sort_enabled = true
	circuit = preload("res://scripts/environment/circuit.gd").new()
	add_child(circuit)
	move_child(circuit,$Overlay.get_index())
	circuit.setup(self,AREA)
	var camera = $Depth/Player/Camera
	camera.limit_right = int(SIZE.x)
	camera.limit_bottom = int(SIZE.y)
	camera.limit_top = 0
	camera.limit_left = 0
	camera.reset_smoothing()

func notify(text: String):
	message = text
	duration = 2.6

func respawn():
	navigate.emit("proving",index)

func _process(dt):
	super(dt)
	if stopped:return
	duration -= dt
	player.locked = bubble.active or circuit.travel_time>0
	circuit.diagnostics = prefs.get("dev",{}).get("hitboxes",false)

func _input(e):
	if e.is_echo() or get_parent().get_node("Wipe").busy:return
	if not stopped and not bubble.active and not player.wheeling:
		if e.is_action_pressed("inspect") and circuit.interact():
			get_viewport().set_input_as_handled()
			return
		if e.is_action_pressed("reset_grove"):
			circuit.reset()
			notify("Stations reset")
			get_viewport().set_input_as_handled()
			return
	super(e)
