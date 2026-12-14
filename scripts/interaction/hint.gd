extends "res://scripts/menus/ink.gd"
const Motion = preload("res://scripts/transitions/motion.gd")
var wanted := false
var phase := 0.0

func _process(dt: float):
	phase = Motion.sample(phase,wanted,dt)
	visible = phase>0
	modulate.a = Motion.eased(phase)
	scale = Vector2.ONE*(.88+phase*.12)

func _draw():
	write("E",Vector2.ZERO,1.35,Color("ffdc85"))
