extends RefCounted

const ENTER := .24
const EXIT := .18
const INPUT := .15

static func sample(value: float, opening: bool, dt: float, reduced := false) -> float:
	return move_toward(value,float(opening),1.0 if reduced else dt/(ENTER if opening else EXIT))

static func eased(value: float) -> float:
	return 1.0-pow(1.0-clampf(value,0.0,1.0),3.0)

static func panel(target: Control, opening: bool, travel := Vector2(0,12), origin := Vector2.ZERO, reduced := false) -> Tween:
	if opening:
		target.position = origin+travel
		target.modulate.a = 0.0
	var tween := target.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var seconds := .01 if reduced else (ENTER if opening else EXIT)
	tween.set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN)
	tween.tween_property(target,"position",origin if opening else origin+travel*.77,seconds)
	tween.tween_property(target,"modulate:a",1.0 if opening else 0.0,seconds)
	return tween
