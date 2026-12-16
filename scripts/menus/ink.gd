extends Control
const ATLAS = preload("res://assets/illustrated/pen.svg")
const WIDTH = preload("res://scripts/menus/metrics.gd").WIDTHS

func glyph(c: String) -> int:
	var id := c.unicode_at(0)-32
	return id if id >= 0 and id < WIDTH.size() else 31

func measure(s: String) -> int:
	var w := 0
	for c in s:
		w += WIDTH[glyph(c)]
	return w

# Body text: a light, readable face for descriptions, captions and figures. The hand-lettered face stays for headings.
func body(s: String, center: Vector2, width: float, size := 9, tint := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER):
	var font := ThemeDB.fallback_font
	var left := center.x-width*.5
	var y := center.y+size*.36
	draw_string(font,Vector2(left+.8,y+.8),s,align,width,size,Color(.12,.08,.08,.75*tint.a))
	draw_string(font,Vector2(left,y),s,align,width,size,tint)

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

# A panel cut and inked by hand: no two corners share a radius and every side bows a little.
func board(r: Rect2,color: Color,selected := false):
	var pts := panel_outline(r)
	draw_colored_polygon(pts,color)
	var lit := pts.duplicate()
	lit.append(lit[0])
	draw_polyline(lit,Color("352827"),3.6,true)
	# A heavier pass along the shaded foot and right side.
	var third := pts.size()/4
	draw_polyline(pts.slice(third,third*3+2),Color("352827"),5.0,true)
	draw_polyline(lit,Color("f3cd91") if selected else Color("ad8e6d"),1.7 if selected else .9,true)

func panel_outline(r: Rect2) -> PackedVector2Array:
	var a := r.position
	var b := r.end
	var cut := minf(11.0,minf(r.size.x,r.size.y)*.34)
	var bow := minf(2.2,cut*.3)
	var corners := [a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)]
	var radii := [cut*1.1,cut*.7,cut*1.25,cut*.85]
	var bows := [Vector2(0,-bow),Vector2(bow*.6,0),Vector2(0,bow*.8),Vector2(-bow*.45,0)]
	var pts := PackedVector2Array()
	for i in 4:
		var here: Vector2 = corners[i]
		var before: Vector2 = (corners[(i+3)%4]-here).normalized()
		var after: Vector2 = (corners[(i+1)%4]-here).normalized()
		var from: Vector2 = here+before*radii[i]
		var to: Vector2 = here+after*radii[i]
		for k in 6:
			var u := k/5.0
			pts.append(from.lerp(here,u).lerp(here.lerp(to,u),u))
		var next: Vector2 = corners[(i+1)%4]-after*radii[(i+1)%4]
		var middle: Vector2 = to.lerp(next,.46+.09*(i%2))+bows[i]
		for k in range(1,7):
			var u := k/7.0
			pts.append(to.lerp(middle,u).lerp(middle.lerp(next,u),u))
	return pts
