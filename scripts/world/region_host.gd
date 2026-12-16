extends "res://scripts/world/combat_field.gd"
# Runs one permanent-world region at a time: screen IDs are "region/<id>/<arrival>".
const Regions = preload("res://resources/world/regions.gd")
var region_id := ""
var arrival := "start"
var content
# Exits stay quiet until the guest has stepped clear of every one, so arriving cannot bounce back.
var armed := false

func setup(screen,roster,selected,settings):
	index = selected
	prefs = settings
	var parts: PackedStringArray = screen.split("/")
	region_id = parts[1]
	if parts.size()>2:arrival = parts[2]
	$Ground.queue_free()
	content = load(Regions.scene_path(region_id)).instantiate()
	prepare(content)
	add_child(content)
	move_child(content,0)
	if content.has_node("Depth"):
		for child in content.get_node("Depth").get_children():child.reparent($Depth)
	gate = Vector2(-10000000,-10000000)
	player.setup(roster[index])
	player.position = content.arrival(arrival)
	player.fighter = preload("res://scripts/combat/fighter.gd").new()
	player.add_child(player.fighter)
	player.fighter.setup(self,player.profile.kit,true,player.profile.radius)
	player.fighter.health.defeated.connect(fall)
	player.peaceful = true
	add_child(audio)
	hud = preload("res://scripts/menus/field.gd").new()
	hud.room = self
	$Overlay.add_child(hud)
	pause = preload("res://scripts/menus/pause.gd").new()
	pause.room = self
	$Overlay.add_child(pause)
	var camera = player.get_node("Camera")
	camera.limit_left = int(content.bounds.position.x)
	camera.limit_top = int(content.bounds.position.y)
	camera.limit_right = int(content.bounds.end.x)
	camera.limit_bottom = int(content.bounds.end.y)
	camera.reset_smoothing()
	camera.force_update_scroll()
	$Overlay/Leaves.visible = prefs.waves

# A region's own host may set up its content before it enters the tree.
func prepare(_content):pass

func _process(dt):
	super(dt)
	if stopped or departing or defeat>0:return
	var at = null
	for exit in content.exits():
		if player.position.distance_to(exit.global_position)<exit.reach:at = exit
	if not at:
		armed = true
		return
	if not armed:return
	armed = false
	var state = prefs.progression
	var why: String = Regions.refusal(region_id,at.to_region,state)
	if why!="":
		state.toast(why)
		return
	departing = true
	state.facts["region."+at.to_region] = true
	state.changed.emit()
	navigate.emit("region/%s/%s" % [at.to_region,at.to_arrival],index)

func respawn():
	navigate.emit("region/%s/%s" % [region_id,arrival],index)
