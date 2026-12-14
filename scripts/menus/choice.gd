extends "res://scripts/menus/ink.gd"
var active = false
var label = ""
var phase := 0.0
func _process(dt):
	phase += dt
	scale = scale.lerp(Vector2.ONE*(1.08 if active else .95),1-exp(-dt*16))
	queue_redraw()
func _draw():
	if active:
		var dx = sin(phase*4)*1.7
		var tip = Vector2(-measure(label)*.68-19+dx,0)
		var leaf = PackedVector2Array([tip+Vector2(-10,-7),tip+Vector2(1,-5),tip+Vector2(9,0),tip+Vector2(1,6),tip+Vector2(-9,7),tip+Vector2(-6,0),tip+Vector2(-10,-7)])
		draw_colored_polygon(leaf.slice(0,6),Color("ffb044"))
		draw_polyline(leaf,Color("30202a"),3)
	write(label,Vector2.ZERO,1.34,Color("ffcc68") if active else Color.WHITE)
