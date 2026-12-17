extends "res://scripts/menus/ink.gd"
const Organic = preload("res://scripts/art/organic.gd")
const Roads = preload("res://resources/region/roads.gd")
const CHART = preload("res://assets/roots/chart.svg")
const GRAIN = preload("res://assets/roots/grain.svg")
const INK = Color("4a3026")
const CITY = preload("res://assets/nowhere/map.svg")
var atlas
var center: Vector2
var big: bool
var scale_px: float
var at: Vector2
var player_point: Vector2
var plotted := []

func point(p):return center+(p-at)*scale_px
func pin(id,p,s):
	draw_texture_rect(atlas.icons[id],Rect2((p-Vector2.ONE*s*.5).round(),Vector2.ONE*s),false)
func _draw():
	var w = atlas.world
	if not is_instance_valid(w):return
	big = atlas.phase>0
	center = size*.5-atlas.pan if big else size*.5
	at = w.player.position
	player_point = center
	draw_rect(Rect2(Vector2.ZERO,size),Color("c2a56b") if w.dungeon or w.indoors else Color("614639"))
	plotted.clear()
	if w.dungeon:graph(w.visit)
	elif w.has_method("district"):city(w)
	elif w.indoors:
		scale_px = .57*atlas.zoom if big else .23
		draw_rect(Rect2(point(Vector2(-260,1559)),Vector2(520,186)*scale_px),INK,false,4)
		for id in w.sites:
			if not w.sites[id].resident:pin("entrance" if id=="leave" else "land",point(w.sites[id].position),16)
	else:forest()
	draw_texture_rect(GRAIN,Rect2(Vector2.ZERO,size),true,Color(1,1,1,.19))
	var p = player_point.round()
	var actor = w.player
	var v = actor.stride.normalized() if actor.stride.length()>5 else actor.get_node("Actor").facing
	var r = 13 if big else 10
	Organic.dot(self,p,r,Color("fff2b9"))
	var tip = p+v*(r+8)
	var side = v.orthogonal()*4
	var arrow = PackedVector2Array([p+v*r+side,tip,p+v*r-side,p+v*r+side])
	draw_colored_polygon(arrow,Color("e36834"))
	draw_polyline(arrow,INK,2)
	pin(atlas.marker,p,24 if big else 18)

# The whole city drawn as one chart; the guest's mark moves across it.
func city(w):
	scale_px = .074*atlas.zoom if big else .066
	var bounds: Rect2 = w.city_bounds
	at = w.landmark(w.inside) if w.indoors else w.player.position
	# The full map rests on the city's middle; the small one follows the guest.
	var focus: Vector2 = bounds.get_center() if big else at
	center = size*.5-atlas.pan if big else size*.5
	draw_rect(Rect2(Vector2.ZERO,size),Color("4a3560"))
	draw_texture_rect(w.map_art if w.get("map_art") else CITY,Rect2(center+(bounds.position-focus)*scale_px,bounds.size*scale_px),false)
	player_point = center+(at-focus)*scale_px
	for id in atlas.pins:
		var item = atlas.pins[id]
		var p: Vector2 = center+(item[0]-focus)*scale_px
		plotted.append(id)
		pin(item[1],p,19 if big else 11)
		if big and atlas.zoom>=1.2:write(item[2],p+Vector2(0,-15),.66)

func forest():
	scale_px = .152*atlas.zoom if big else .134
	var area = Rect2(point(Vector2(-900,-2400)),CHART.get_size()*6*scale_px)
	draw_texture_rect(CHART,area,false,Color("c5bbab"))
	var seen = atlas.game.prefs.memory.seen
	for i in 4:
		if seen.has(["cut","lookout","nook","puddle.shallows"][i]):
			var row = Roads.SECRET[i] if i<3 else [[1260,-565],[1466,-565]]
			var path = PackedVector2Array()
			for p in row:path.append(point(Vector2(p[0],p[1])))
			draw_polyline(path,Color("efd584"),maxf(3,44*scale_px))
	Organic.dot(self,center,184*scale_px,Color("ffe29160"))
	draw_texture_rect(atlas.fog,area,false)
	for id in atlas.pins:
		var item = atlas.pins[id]
		var p = point(item[0])
		plotted.append(id)
		pin(item[1],p,20 if big else 14)
		if big and item[2]!="" and (atlas.zoom>=1.2 or id in ["Nowhere","Rotten Roots","Teapot Hollow","Mushroom Grove","Forgotten Pond"]):
			var label = p+Vector2(0,-17)
			if absf(label.y-center.y)<17 and absf(label.x-center.x)<measure(item[2])*.36+16:label.y = center.y-25
			if label.y>7 and label.y<size.y-7 and absf(label.x-size.x*.5)+measure(item[2])*.36<size.x*.5:
				write(item[2],label,.72)

func graph(visit):
	var step = Vector2(124,54)*atlas.zoom if big else Vector2(size.x*.216,size.y*.30)
	var current = visit.rooms[visit.current]
	if big and atlas.fit:
		var bounds = Rect2(current.cell,Vector2.ZERO)
		for room_id in visit.states:bounds = bounds.expand(visit.rooms[room_id].cell)
		center -= (bounds.get_center()-current.cell)*step
	if big and atlas.fit and atlas.zoom==1.0 and visit.states.size()>5:
		var extent := Rect2(current.cell,Vector2.ZERO)
		for id in visit.states:extent = extent.expand(visit.rooms[id].cell)
		var sm := minf(1,192.0/maxf(54,extent.size.y*54))
		center += (extent.get_center()-current.cell)*step*(1-sm)
		step *= sm
	var radius = step*Vector2(.335,.32)
	for id in visit.states:
		var p = center+(visit.rooms[id].cell-current.cell)*step
		for dir in visit.edges[id]:
			var edge = visit.edges[id][dir]
			if not visit.known(edge):continue
			var end = p+dir*step*(1 if visit.states.has(edge.id) else .57)
			draw_line(p,end,INK,6)
			draw_line(p,end,Color("ffda8a"),2)
			if edge.id=="outside" and not big:pin("entrance",end,12)
	for id in visit.states:
		plotted.append(id)
		var spec = visit.rooms[id]
		var p = center+(spec.cell-current.cell)*step
		var pts = PackedVector2Array()
		for j in 12:
			var a = TAU*j/12
			pts.append(p+Vector2.from_angle(a)*radius*(1+.12*sin(id.hash()%39+j%12*5)))
		draw_colored_polygon(pts,Color("ffdf88") if id==visit.current else Color("ae8659"))
		pts.append(pts[0])
		draw_polyline(pts,INK,3)
		var icon = {"combat":"fight","hard":"fight","secret":"secret","strange":"land","merchant":"land"}.get(spec.type,spec.type)
		if visit.states[id] in ["cleared","collected"]:icon = "clear"
		if id!=visit.current or big:pin(icon,p+Vector2(-17,0) if id==visit.current else p,21 if big else 14)
		if visit.states[id]=="solved":pin("clear",p+Vector2(radius.x*.58,-radius.y*.45),16 if big else 10)
		if big and atlas.zoom>=.9:write(spec.title,p+Vector2(0,radius.y+5),minf(.74,step.x*.93/measure(spec.title)))
	player_point = center+(Vector2(8,0) if big else Vector2.ZERO)
