extends RefCounted
# Hand-drawn stand-ins for circles and rings. Shapes are uneven but stable:
# the same seed always gives the same contour, so nothing boils between frames.

static func contour(at: Vector2, rx: float, ry: float, seed_value := 0, rough := .1, points := 0) -> PackedVector2Array:
	var count := points if points>0 else clampi(roundi((rx+ry)*.3)+7,8,22)
	var out := PackedVector2Array()
	for i in count:
		var angle := TAU*i/count+sin(seed_value*1.7)*.4
		var k := 1.0+sin(i*2.3+seed_value*3.1)*rough+sin(i*5.7+seed_value)*rough*.45
		out.append(at+Vector2(cos(angle)*rx,sin(angle)*ry)*k)
	return out

static func dot(canvas: CanvasItem, at: Vector2, radius: float, color: Color, seed_value := 0):
	if radius<.6 or color.a<=0.0:return
	canvas.draw_colored_polygon(contour(at,radius,radius,seed_value+roundi(radius),.11),color)

# A broken brush ring: a few strokes of uneven weight with small gaps.
static func ring(canvas: CanvasItem, at: Vector2, rx: float, ry: float, color: Color, width := 1.7, seed_value := 0, sweep := 1.0):
	if rx<2.0 or color.a<=0.0:return
	var path := contour(at,rx,ry,seed_value,.042,44)
	path.append(path[0])
	var last := clampi(roundi((path.size()-1)*sweep),1,path.size()-1)
	var start := 0
	for i in [17,14,19]:
		var end := mini(start+i,last)
		if end-start<1:break
		var stroke := path.slice(start,end+1)
		canvas.draw_polyline(stroke,color,width*(.8+.3*absf(sin(start+seed_value))),true)
		start = end+(1 if sweep>=1.0 else 0)
		if start>=last:break
