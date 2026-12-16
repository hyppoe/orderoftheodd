@tool
extends "res://scripts/environment/mechanism.gd"
# A stone face that spits embers along a lane. A raised shell sends one back into
# whatever this is aimed at.

@export var direction := Vector2.RIGHT
@export var lane := 150.0
@export var interval := 1.6
@export var target: NodePath

var shots: Array[Dictionary] = []
var wait := 1.0

func attempt(_tags: Array, _how := "touch") -> bool:
	return false

func restore():
	super()
	shots.clear()

func _physics_process(dt: float):
	if Engine.is_editor_hint() or not circuit:return
	var mark = get_node_or_null(target)
	if mark and mark.solved:
		shots.clear()
		return
	var near: bool = circuit.player_position().distance_to(global_position)<lane+90
	wait -= dt
	if near and wait<=0:
		wait = interval
		shots.append({"at":Vector2(14,-10),"way":1.0})
	for shot in shots.duplicate():
		shot.at += direction*shot.way*95.0*dt
		var world: Vector2 = global_position+shot.at+Vector2(0,10)
		if shot.way>0 and circuit.shield_at(world):
			shot.way = -1.0
			cheer()
		elif shot.way<0 and mark and world.distance_to(mark.global_position)<18:
			mark.solve()
			shots.erase(shot)
		elif (shot.at-Vector2(14,-10)).dot(direction)>lane or (shot.way<0 and (shot.at-Vector2(14,-10)).dot(direction)<-(lane+40)):
			shots.erase(shot)

func _draw():
	stamp(picture("spitter_on" if wait<.35 else "spitter"),Vector2.ZERO,sin(bounce*PI))
	for shot in shots:
		draw_texture_rect(preload("res://assets/illustrated/fx_fire.svg"),Rect2(shot.at-Vector2(8,10),Vector2(16,20)),false,Color(1,1,1) if shot.way>0 else Color(.8,1.3,1.1))
