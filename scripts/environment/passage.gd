@tool
extends "res://scripts/environment/mechanism.gd"
# A character-specific route between two places: a crack, a door's gap, a tunnel,
# a dive. It only ever joins its two authored ends.

# Far end, relative to this mouth.
@export var exit := Vector2(0,-90)
@export_enum("squeeze","seep","tunnel","dive","drop") var style := "squeeze"
# Anyone may come back from the far side, so switching there never strands a guest.
@export var return_anyone := true
# A tunnel or concealed way is opened once (dug out, revealed) and then travelled.
@export var opened_by := PackedStringArray()

var opened := false

func _ready():
	super()
	opened = opened_by.is_empty()

func restore():
	super()
	opened = opened_by.is_empty()

func far_end() -> Vector2:
	return global_position+exit

# Which end the guest stands at: 0 mouth, 1 far side, -1 neither.
func end_at(point: Vector2, reach: float) -> int:
	var near := point.distance_to(global_position)
	var far := point.distance_to(far_end()) if style!="drop" else INF
	if minf(near,far)>reach:return -1
	return 0 if near<=far else 1

func attempt(tags: Array, how := "touch") -> bool:
	if not dependencies_met():
		refuse()
		return false
	var side := end_at(circuit.player_position(),Traits.ARM+4)
	if not opened:
		for t in tags:
			if t in opened_by:
				opened = true
				solve()
				return true
		refuse()
		return false
	if how!="touch" or side<0:return false
	if not (side==1 and return_anyone) and not accepts.is_empty() and not wants(tags):
		refuse()
		return false
	circuit.travel(self,far_end() if side==0 else global_position)
	return true

func solve(silent := false):
	opened = true
	super(silent)

func _draw():
	if not Engine.is_editor_hint() and not present() and not circuit.glimpses(self):return
	var name := look
	if look=="mound" and opened:name = "mound_on"
	var at := Vector2(sin(clock*70)*shake*9,0)
	var alpha := 1.0
	if not Engine.is_editor_hint() and not present():alpha = .4
	if style=="drop":
		draw_texture_rect(preload("res://assets/illustrated/env_plankway.svg"),Rect2(at+Vector2(-18,-9),Vector2(36,18)),false,Color(1,1,1,alpha))
		return
	if style=="dive":
		for spot in [at,exit]:draw_texture_rect(picture(look),Rect2(spot+Vector2(-23,-17),Vector2(46,30)),false,Color(1,1,1,alpha))
	else:
		stamp(picture(name),at,sin(bounce*PI),alpha)
		if opened:stamp(picture(name),exit+at,0,alpha)
	if shake>0:
		draw_texture_rect(preload("res://assets/illustrated/fx_puff0.svg"),Rect2(-9,-14,18,14),false,Color(1,1,1,shake*3))
