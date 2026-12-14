extends Control
const ATLAS = preload("res://assets/illustrated/pen.png")
const WIDTH = preload("res://scripts/menus/metrics.gd").WIDTHS

func glyph(c: String) -> int:
	var id := c.unicode_at(0)-32
	return id if id >= 0 and id < WIDTH.size() else 31

func measure(s: String) -> int:
	var w := 0
	for c in s:
		w += WIDTH[glyph(c)]
	return w

func write(s: String, center: Vector2, size_factor := 1.0, tint := Color.WHITE, reveal := 9999, wave := 0.0, logo := false):
	var x := -measure(s)*0.5
	for i in mini(s.length(),reveal):
		var id := glyph(s[i])
		var offset_y := sin(i*3.1+wave)*float(wave>0)
		var angle := .025*sin(id*2.61+i*.87)
		if logo:
			offset_y = -4.0+0.001*x*x+sin(i*4.0)*1.3
			angle = x*.002+cos(i*4.0)*.1
		var p := center+Vector2(x+WIDTH[id]*.5,offset_y)*size_factor
		draw_set_transform(p.round(),angle,Vector2.ONE*size_factor)
		draw_texture_rect_region(ATLAS,Rect2(-WIDTH[id]*.5-1,-11,24,24),Rect2(id%16*96,floori(id/16.0)*96,96,96),tint)
		x += WIDTH[id]
	draw_set_transform(Vector2.ZERO)

func board(r: Rect2,color: Color,selected := false):
	var a := r.position
	var b := r.end
	var cut := minf(8.0,minf(r.size.x,r.size.y)*.30)
	var grain := minf(1.0,cut*.25)
	var pts := PackedVector2Array([a+Vector2(cut,0),a+Vector2(r.size.x*.48,grain),Vector2(b.x-cut,a.y-grain),
		Vector2(b.x,a.y+cut),Vector2(b.x-grain,b.y-cut),b+Vector2(-cut,0),
		Vector2(a.x+r.size.x*.38,b.y-grain),Vector2(a.x+cut,b.y+grain),Vector2(a.x-grain,b.y-cut),a+Vector2(0,cut)])
	draw_colored_polygon(pts,color)
	pts.append(pts[0])
	draw_polyline(pts,Color("352827"),6,true)
	draw_polyline(pts,Color("f3cd91") if selected else Color("ad8e6d"),2 if selected else 1.2,true)

