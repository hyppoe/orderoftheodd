@tool
extends "res://scripts/environment/mechanism.gd"
# Something heavy that slides (Brick) or hops (a possessing Ghost) along an authored
# track, so it can never be pushed somewhere it cannot come back from.

# End of the track, relative to the start.
@export var track := Vector2(64,0)

var travel := 0.0
var moving := false
var home := Vector2.ZERO

func _ready():
	solid = Vector2.ZERO
	super()
	home = position
	if Engine.is_editor_hint():return
	body = StaticBody2D.new()
	body.collision_layer = 2
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(30,18)
	shape.position = Vector2(0,-7)
	body.add_child(shape)
	add_child(body)

func restore():
	travel = 0.0
	moving = false
	position = home
	solved = false
	shown = not hidden
	solved_changed.emit(false)
	queue_redraw()

func solve(silent := false):
	if solved:return
	solved = true
	travel = 1.0
	position = home+track
	if not silent:cheer()
	if circuit:circuit.settled(self,silent)
	solved_changed.emit(true)

func attempt(tags: Array, how := "touch") -> bool:
	if solved:return false
	if not wants(tags) or not dependencies_met():
		refuse()
		return false
	moving = true
	bounce = 1.0
	return true

func _physics_process(dt: float):
	if Engine.is_editor_hint() or solved or not circuit:return
	# Brick shoves it simply by walking into it along the track.
	var pushing: bool = "push" in accepts and circuit.shoving(self,track.normalized())
	if not moving and not pushing:return
	travel = minf(1.0,travel+dt*(38.0 if pushing else 90.0)/maxf(1,track.length()))
	var next := home+track*travel
	if not circuit.occupies(Rect2(next+Vector2(-15,-16),Vector2(30,18))):position = next
	else:travel = (position-home).length()/maxf(1,track.length())
	if travel>=1.0:
		moving = false
		solve()

func _draw():
	var lift := Vector2.ZERO
	if look=="pot" and moving:lift.y = -absf(sin(travel*PI*4))*14
	var at := Vector2(sin(clock*70)*shake*9,0)+lift
	var name := look
	if look=="pot" and (moving or solved):name = "pot_on"
	stamp(picture(name),at,sin(bounce*PI))
