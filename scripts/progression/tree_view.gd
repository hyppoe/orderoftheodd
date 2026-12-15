extends "res://scripts/menus/ink.gd"
# The Odd: a wide, explorable family tree. It grows upward from the Nobody.
# The camera is a focus point and a zoom; everything off the page is clipped.
const Data = preload("res://resources/progression/odd.gd")
const Organic = preload("res://scripts/art/organic.gd")
const INK := Color("3a2a2c")
const PAPER := Color("cfae7a")
const GOLD := Color("f3d58c")
const CREAM := Color("f6ead0")
const RED := Color("b8443f")
const RADIUS := 36.0
const NEAR := 1.8
const FAR := .27
const DEFAULT := .74
const BOUNDS := Rect2(-410,-850,820,900)
var journal
var focus := Vector2.ZERO
var focus_goal := Vector2.ZERO
var zoom := DEFAULT
var zoom_goal := DEFAULT
# While zooming, this world point stays under this spot on the page.
var anchored := false
var anchor_world := Vector2.ZERO
var anchor_screen := Vector2.ZERO
var pressed := false
var dragging := false
var press_at := Vector2.ZERO
var hover := ""
var clock := 0.0

func _ready():
	clip_contents = true
	mouse_filter = MOUSE_FILTER_IGNORE

func point(id: String) -> Vector2:
	return Data.ROSTER_TREE[id].at

# Page coordinates, relative to this control.
func screen(world: Vector2) -> Vector2:
	return size*.5+(world-focus)*zoom

func world(local: Vector2) -> Vector2:
	return focus+(local-size*.5)/zoom

func node_rect(id: String) -> Rect2:
	var radius := RADIUS*zoom
	return Rect2(screen(point(id))-Vector2(radius,radius),Vector2(radius,radius)*2)

func node_at(local: Vector2) -> String:
	for id in Data.ROSTER_TREE:
		if screen(point(id)).distance_to(local)<=RADIUS*zoom*1.12:return id
	return ""

func clamped(at: Vector2) -> Vector2:
	return at.clamp(BOUNDS.position,BOUNDS.end)

func look_at_node(id: String,instant := false):
	anchored = false
	focus_goal = clamped(point(id))
	if instant:
		focus = focus_goal
		zoom = zoom_goal

func overview():
	anchored = false
	zoom_goal = minf(size.x/BOUNDS.size.x,size.y/BOUNDS.size.y)
	focus_goal = BOUNDS.get_center()

func zoom_by(factor: float,local: Vector2):
	var next := clampf(zoom_goal*factor,FAR,NEAR)
	anchor_screen = local
	anchor_world = world(local)
	anchored = true
	zoom_goal = next
	focus_goal = clamped(anchor_world-(local-size*.5)/next)

func drag(relative: Vector2):
	anchored = false
	focus = clamped(focus-relative/zoom)
	focus_goal = focus

func _process(dt: float):
	clock += dt
	var blend := 1.0-exp(-14.0*dt)
	zoom = lerpf(zoom,zoom_goal,blend)
	if anchored:
		focus = clamped(anchor_world-(anchor_screen-size*.5)/zoom)
		if absf(zoom-zoom_goal)<.001:
			anchored = false
			focus_goal = focus
	else:focus = focus.lerp(focus_goal,blend)
	if is_visible_in_tree():queue_redraw()

func state_of(id: String) -> String:
	return journal.game.progression.node_state(id)

func branch(from: String,to: String):
	var a := point(from)
	var b := point(to)
	var lift := (b.y-a.y)*.55
	var path := PackedVector2Array()
	for i in 25:path.append(screen(a.bezier_interpolate(a+Vector2(0,lift),b-Vector2(0,lift),b,i/24.0)))
	var state := state_of(to)
	var tint: Color = {"Unlocked":Color("6f8f4e"),"Available":Color("d9a441"),"Locked":Color("8c7762")}.get(state,Color("8c7762"))
	var width := maxf(2.2,7.0*zoom)
	draw_polyline(path,INK,width+maxf(1.6,3.0*zoom),true)
	draw_polyline(path,tint,width,true)

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),PAPER)
	# Paper grain that travels with the page, so panning is felt.
	var cell := 90.0
	var first := (world(Vector2.ZERO)/cell).floor()
	var last := (world(size)/cell).floor()
	for gx in range(int(first.x),int(last.x)+1):
		for gy in range(int(first.y),int(last.y)+1):
			var seed_value := absi(gx*92821+gy*68917)
			var at := screen((Vector2(gx,gy)+Vector2((seed_value%97)/97.0,(seed_value%89)/89.0))*cell)
			draw_colored_polygon(Organic.contour(at,(14+seed_value%17)*zoom,(6+seed_value%7)*zoom,seed_value,.3,14),Color(1,.93,.74,.13) if seed_value%2 else Color(.55,.38,.24,.09))
	for id in Data.ROSTER_TREE:
		if id=="hyppoe":continue
		for parent in Data.ROSTER_TREE[id].ranks:branch(parent,id)
	# The last node needs everyone; only the three highest branches are drawn to it.
	for parent in ["necromancer","dj","toaster"]:branch(parent,"hyppoe")
	for id in Data.ROSTER_TREE:
		if size.x<=0 or Rect2(-80,-80,size.x+160,size.y+160).has_point(screen(point(id))):draw_node(id)

func draw_node(id: String):
	var s = journal.game.progression
	var at := screen(point(id))
	var r := RADIUS*zoom
	var state := state_of(id)
	var selected: bool = journal.node_id==id
	var current: bool = Data.HEROES[journal.game.index]==id
	var rank: int = s.rank(id)
	if state=="Available":
		var pulse := 1.0+.09*sin(clock*5)
		Organic.ring(self,at,r*1.3*pulse,r*1.3*pulse,Color(GOLD,.9),maxf(1.4,3.0*zoom),3,.05)
	draw_colored_polygon(Organic.contour(at,r+maxf(1.5,4*zoom),r+maxf(1.5,4*zoom),7,.035,32),INK)
	var rim: Color = {"Unlocked":Color("e3b35c") if rank==5 else Color("b9825a"),"Available":Color("d9a441"),"Locked":Color("6f625c")}.get(state,Color("6f625c"))
	draw_colored_polygon(Organic.contour(at,r,r,7,.035,32),rim)
	draw_colored_polygon(Organic.contour(at,r*.83,r*.83,11,.05,32),Color("efe0b8") if state=="Unlocked" else (Color("e6cf94") if state=="Available" else Color("52454a")))
	var art: Texture2D = journal.portraits.get(id)
	if art:
		var box := art.get_size()
		box *= r*2.16/maxf(box.x,box.y)
		draw_texture_rect(art,Rect2(at-Vector2(box.x*.5,box.y*.56),box),false,Color.WHITE if state!="Locked" else Color(.26,.21,.26,.95))
	if current:
		var loop := PackedVector2Array()
		for i in 44:
			var angle := -2.2+i*.152
			loop.append(at+Vector2.from_angle(angle)*(r*(1.34+.05*sin(i*.45))))
		draw_polyline(loop,RED,maxf(1.6,3.4*zoom),true)
		var spark := at+Vector2(-r*1.02,-r*.92)
		for axis in [Vector2(1,0),Vector2(0,1)]:draw_line(spark-axis*r*.3,spark+axis*r*.3,CREAM,maxf(1.0,2.0*zoom),true)
	if selected or hover==id:
		var reach := r*(1.46 if selected else 1.36)
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var p: Vector2 = at+corner*reach
			var arm := r*.42
			var wedge := PackedVector2Array([p,p-Vector2(corner.x*arm,0),p-Vector2(0,corner.y*arm)])
			draw_colored_polygon(wedge,CREAM if selected else Color(CREAM,.55))
			wedge.append(p)
			draw_polyline(wedge,INK,1.4,true)
	if zoom>=.45:
		if state=="Unlocked":medallion(at+Vector2(0,-r*.98),r*.36,Data.RANKS[rank],Color("f1c75f") if rank==5 else CREAM)
		var badge := at+Vector2(r*.86,-r*.66)
		if rank==5 and state=="Unlocked":
			draw_texture_rect(journal.star_icon,Rect2(badge-Vector2(r,r)*.3,Vector2(r,r)*.6),false)
		elif state=="Available":medallion(badge,r*.28,"!",Color("f6a94a"))
		elif state=="Locked":
			draw_arc(badge-Vector2(0,r*.1),r*.13,PI,TAU,10,INK,maxf(1.6,2.6*zoom),true)
			draw_rect(Rect2(badge-Vector2(r*.21,r*.09),Vector2(r*.42,r*.32)),INK)
			draw_rect(Rect2(badge-Vector2(r*.14,r*.03),Vector2(r*.28,r*.2)),Color("b9a58c"))
	if zoom>=.56 or selected or current:
		var title: String = Data.NAMES[id].trim_prefix("The ")
		var scale_text := clampf(.78*zoom,.56,.86)
		var width := measure(title)*scale_text+12
		var under := at+Vector2(0,r+9)
		var plate := Rect2(under-Vector2(width*.5,7),Vector2(width,14))
		draw_colored_polygon(Organic.contour(under,width*.56,9,int(width),.05,24),Color(INK,.92))
		write(title,plate.get_center(),scale_text,GOLD if selected else (CREAM if state!="Locked" else Color("b9aba0")))

func medallion(at: Vector2,r: float,letter: String,fill: Color):
	# The pen font carries its own ink, so the letter sits pale on a dark face.
	draw_colored_polygon(Organic.contour(at,r+1.8,r+1.8,5,.05,20),fill)
	draw_colored_polygon(Organic.contour(at,r,r,5,.05,20),INK)
	write(letter,at,r/10.0,fill)
