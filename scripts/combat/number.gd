extends "res://scripts/menus/ink.gd"
var value: String
var red: bool
func _draw():
	write(value,Vector2.ZERO,1.15,Color("ff9674") if red else Color("fff190"))
