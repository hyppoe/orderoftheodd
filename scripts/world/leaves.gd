extends Node2D
var time := 0.0
func _process(dt):
	time += dt
	queue_redraw()

func _draw():
	for i in 16:
		var y := fmod(87*i+time*(12+i%6),390)-10
		var x := fmod(257*i+time*9+sin(y*.06+i)*14,680)-20
		draw_set_transform(Vector2(x,y).round(),sin(time*1.7+i),Vector2(1,.6+.35*cos(time*3+i)))
		draw_colored_polygon(PackedVector2Array([Vector2(-5,0),Vector2(-1,-3),Vector2(4,-1),Vector2(0,2)]),Color("e5a043be") if i%2 else Color("f7e49a99"))
