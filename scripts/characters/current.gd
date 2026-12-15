extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
# Build the liquid contour in ground space. The front tracks the stick first.
var flow := Vector2.RIGHT
var tail := Vector2.LEFT
var cycle := 0.0
var surge := false
func swim(dt,heading,rapid):
	cycle += dt*(16 if rapid else 10)
	flow = flow.lerp(heading,1-exp(-dt*25))
	tail = tail.lerp(-heading,1-exp(-dt*9))
	surge = rapid
	queue_redraw()

func _draw():
	var contour := PackedVector2Array()
	var front := flow*(18+sin(cycle)*3+(10 if surge else 0))
	var rear := tail*(22+cos(cycle)*4+(12 if surge else 0))
	for i in 44:
		var t := TAU*i/44
		var c := cos(t)
		var unit := Vector2(c,sin(t))
		var v := unit*(13+sin(t*4-cycle)*1.5)
		v += front*pow(maxf(0,unit.dot(flow)),3)*.7
		v += rear*pow(maxf(0,unit.dot(tail)),3)*.65
		contour.append(Vector2(v.x,v.y*.43-5).round())
	draw_colored_polygon(contour,Color("499596"))
	contour.append(contour[0])
	draw_polyline(contour,Color("27212a"),3)
	var head := Vector2(front.x*.6,front.y*.21-8)
	draw_set_transform(head,0,Vector2(1,.62))
	Organic.dot(self,Vector2.ZERO,10,Color("72c6ba"))
	Organic.dot(self,Vector2(-3,-5),2,Color("dcf5c9"))
	if flow.y>-.6:
		for k in [-1,1]:Organic.dot(self,Vector2(k*4+flow.x*2,1),1.7,Color("281f24"))
	draw_set_transform(Vector2.ZERO)
	for j in 3:
		var t := cycle+j*2
		var p := tail*(17+sin(t)*10)+tail.orthogonal()*cos(t)*8
		var center := Vector2(p.x,p.y*.42-6)
		Organic.dot(self,center,3,Color("2e3331"))
		Organic.dot(self,center,2,Color("88d7c2"))
		var wave := Vector2(p.x*.54,p.y*.18-7)
		draw_line(wave,wave+Vector2(5,1),Color("bde7bc"),2)
