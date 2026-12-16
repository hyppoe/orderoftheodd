extends RefCounted
# Drawn stand-ins for circles, rings and stains. Every mark is inked art from
# art_source/brush.py, picked by seed so the same thing never changes between frames.

const BEADS = [preload("res://assets/combat/bead0.svg"),preload("res://assets/combat/bead1.svg"),preload("res://assets/combat/bead2.svg"),preload("res://assets/combat/bead3.svg")]
const POOLS = [preload("res://assets/combat/pool0.svg"),preload("res://assets/combat/pool1.svg"),preload("res://assets/combat/pool2.svg"),preload("res://assets/combat/pool3.svg")]
const RINGS = [preload("res://assets/combat/brush_ring0.svg"),preload("res://assets/combat/brush_ring1.svg"),preload("res://assets/combat/brush_ring2.svg")]
const THIN = [preload("res://assets/combat/brush_thin0.svg"),preload("res://assets/combat/brush_thin1.svg"),preload("res://assets/combat/brush_thin2.svg")]

static func contour(at: Vector2, rx: float, ry: float, seed_value := 0, rough := .1, points := 0) -> PackedVector2Array:
	var count := points if points>0 else clampi(roundi((rx+ry)*.3)+7,8,22)
	var out := PackedVector2Array()
	for i in count:
		var angle := TAU*i/count+sin(seed_value*1.7)*.4
		var k := 1.0+sin(i*2.3+seed_value*3.1)*rough+sin(i*5.7+seed_value)*rough*.45
		out.append(at+Vector2(cos(angle)*rx,sin(angle)*ry)*k)
	return out

# A droplet of light, liquid or grit; faint ones become soft stains.
static func dot(canvas: CanvasItem, at: Vector2, radius: float, color: Color, seed_value := 0):
	if radius<.6 or color.a<=0.0:return
	if color.a<.5:
		pool(canvas,at,radius,radius,color,seed_value)
		return
	var half := radius*1.38
	canvas.draw_texture_rect(BEADS[absi(seed_value+roundi(radius))%4],Rect2(at-Vector2(half,half),Vector2(half,half)*2),false,color)

static func pool(canvas: CanvasItem, at: Vector2, rx: float, ry: float, color: Color, seed_value := 0):
	if rx<1.0 or color.a<=0.0:return
	var half := Vector2(rx,ry)*1.17
	canvas.draw_texture_rect(POOLS[absi(seed_value)%4],Rect2(at-half,half*2),false,color)

# A broken brush circle. A partial sweep (a charging warning) is drawn stroke by stroke.
static func ring(canvas: CanvasItem, at: Vector2, rx: float, ry: float, color: Color, width := 1.7, seed_value := 0, sweep := 1.0):
	if rx<2.0 or color.a<=0.0:return
	if sweep>=1.0:
		var half := Vector2(rx,ry)*1.085
		var set_: Array = THIN if width<2.1 or rx>60.0 else RINGS
		canvas.draw_texture_rect(set_[absi(seed_value)%3],Rect2(at-half,half*2),false,color)
		return
	var path := contour(at,rx,ry,seed_value,.03,44)
	path.append(path[0])
	var last := clampi(roundi((path.size()-1)*sweep),2,path.size()-1)
	brush(canvas,path.slice(0,last+1),color,width*1.3)

# A stroke that swells in the middle and lifts off at both ends, like a loaded brush.
static func brush(canvas: CanvasItem, path: PackedVector2Array, color: Color, width: float):
	if color.a<=0.0 or width<.3 or path.size()<2:return
	for i in path.size()-1:
		var u := (i+.5)/(path.size()-1)
		canvas.draw_line(path[i],path[i+1],color,maxf(.5,width*(.25+.95*sin(PI*u))),true)
