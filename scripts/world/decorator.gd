extends Node2D
# Placing the town's keepsakes by hand: pick from storage, move, turn, set down, lift and
# put away. Rearranging is free. Nothing may sit where it would block a way or a person.

const Town = preload("res://scripts/world/town.gd")
const Data = preload("res://resources/world/town_data.gd")
const Organic = preload("res://scripts/art/organic.gd")
const SPEED := 110.0
const CELL := 10.0
# The guest is this round; a gap narrower than that is a wall.
const BODY := 11.0
const MAT := Vector2(0,120)

# The strip at the bottom of the screen.
class Strip extends "res://scripts/menus/ink.gd":
	var owner_tool
	func _process(_dt):
		queue_redraw()
	func _draw():
		owner_tool.draw_strip(self)

var town
var room
var area := ""
var cursor := Vector2.ZERO
var held := ""
var flip := false
var pick := 0
var reason := ""
var ghost := Sprite2D.new()
var strip := Strip.new()
var checked := ""
var done := false

func setup(host_town,at: Vector2):
	town = host_town
	room = host_town.room
	area = "home" if room.indoors else "city"
	cursor = at
	z_index = 20
	ghost.centered = false
	ghost.z_index = 19
	add_child(ghost)
	strip.owner_tool = self
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.get_node("Overlay").add_child(strip)

func memory():
	return room.memory

# Shop pieces and keepsakes waiting in storage.
func stored() -> Array:
	return Data.DECOR.keys().filter(func(id):return Town.stored(id,memory())>0)

func showing() -> String:
	if held!="":return held
	var rows := stored()
	if rows.is_empty():return ""
	pick = posmod(pick,rows.size())
	return rows[pick]

# The zone under a point that could take this piece, or "".
func zone_at(at: Vector2,id: String) -> String:
	for zone in Data.ZONES:
		var row: Array = Data.ZONES[zone]
		if row[0]!=area or not row[1].has_point(at):continue
		if id=="":return zone
		var place: String = Data.DECOR[id][5]
		if (row[2]=="wall")!=(place=="wall"):continue
		if (place=="out" and area=="home") or (place=="in" and area=="city"):continue
		return zone
	return ""

static func footprint(id: String,at: Vector2) -> Rect2:
	var size: Vector2 = Data.DECOR[id][4]
	return Rect2(at-Vector2(size.x*.5,size.y),size)

# The piece already under the cursor, as an index into the arrangement.
func under() -> int:
	var best := -1
	for i in memory().town.placed.size():
		var item: Dictionary = memory().town.placed[i]
		if not Data.DECOR.has(item.id) or Data.ZONES[item.zone][0]!=area:continue
		var box := footprint(item.id,Vector2(item.x,item.y))
		# Reach up over the drawn piece, not only its foot.
		if box.grow_individual(2,30,2,6).has_point(cursor):
			if best<0 or item.y>memory().town.placed[best].y:best = i
	return best

# Why the piece cannot go at `at`; empty when it can.
func refusal(id: String,at: Vector2) -> String:
	var zone := zone_at(at,id)
	if zone=="":
		if Data.DECOR[id][5]=="wall":return "That one hangs on the wall at home"
		if Data.DECOR[id][5]=="in" and area=="city":return "That one belongs indoors"
		if Data.DECOR[id][5]=="out" and area=="home":return "That one belongs outdoors"
		return "Outside the decorating space"
	var box := footprint(id,at)
	var row: Array = Data.ZONES[zone]
	if not row[1].encloses(box):return "Too near the edge"
	var others: Array = []
	for item in memory().town.placed:
		if not Data.DECOR.has(item.id) or Data.ZONES[item.zone][0]!=area:continue
		var other := footprint(item.id,Vector2(item.x,item.y))
		if other.intersects(box):return "Something is already there"
		if Data.ZONES[item.zone][2]=="floor":others.append(other)
	if row[2]=="wall":return ""
	for spot in town.keep_clear():
		if box.grow(14).has_point(spot):return "Leave room to get by"
	if blocked(box.grow(1),null):return "Something is already there"
	return "" if not walls_in(box,others,row[1]) else "That would wall something in"

func blocked(box: Rect2,circle) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	if circle==null:
		var shape := RectangleShape2D.new()
		shape.size = box.size
		query.shape = shape
		query.transform = Transform2D(0,box.get_center())
	else:
		var shape := CircleShape2D.new()
		shape.radius = BODY*.8
		query.shape = shape
		query.transform = Transform2D(0,circle)
	query.collision_mask = 2
	query.exclude = town.decor_bodies()
	return not get_world_2d().direct_space_state.intersect_shape(query,1).is_empty()

# Flood the space around a zone with and without the new piece: nothing else may be cut off.
func walls_in(box: Rect2,others: Array,zone: Rect2) -> bool:
	var field := zone.grow(50)
	if area=="home":field = field.expand(MAT+Vector2(0,20))
	var size := Vector2i((field.size/CELL).ceil())
	var free := {}
	for y in size.y:
		for x in size.x:
			var p := field.position+Vector2(x,y)*CELL
			if blocked(Rect2(),p):continue
			if others.any(func(r):return r.grow(BODY*.8).has_point(p)):continue
			free[Vector2i(x,y)] = true
	var before := flood(free,size,field)
	var shut := box.grow(BODY*.8)
	var after_free := {}
	var covered := 0
	for cell in free:
		if shut.has_point(field.position+Vector2(cell)*CELL):
			if before.has(cell):covered += 1
		else:after_free[cell] = true
	return before.size()-flood(after_free,size,field).size()-covered>0

# Everything walkable from the open street, or from the doormat indoors.
func flood(free: Dictionary,size: Vector2i,field: Rect2) -> Dictionary:
	var seen := {}
	var queue: Array[Vector2i] = []
	for cell in free:
		var start: bool = cell.x==0 or cell.y==0 or cell.x==size.x-1 or cell.y==size.y-1
		# A room's walls enclose it, so its way in is the mat.
		if area=="home":start = (field.position+Vector2(cell)*CELL).distance_to(MAT)<CELL
		if start:
			seen[cell] = true
			queue.append(cell)
	var head := 0
	while head<queue.size():
		var here := queue[head]
		head += 1
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = here+step
			if free.has(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen

# ------------------------------------------------------------------ actions
func set_down() -> bool:
	var id := showing()
	if id=="" or (held=="" and Town.stored(id,memory())<=0):return false
	reason = refusal(id,cursor)
	if reason!="":return false
	memory().town.placed.append({"id":id,"zone":zone_at(cursor,id),"x":cursor.x,"y":cursor.y,"flip":flip})
	held = ""
	changed()
	return true

func lift() -> bool:
	var i := under()
	if i<0 or held!="":return false
	var item: Dictionary = memory().town.placed[i]
	held = item.id
	flip = item.flip
	cursor = Vector2(item.x,item.y)
	memory().town.placed.remove_at(i)
	changed()
	return true

# Back into storage: whatever is in hand, else whatever is under the cursor.
func store() -> bool:
	if held!="":
		held = ""
		changed()
		return true
	var i := under()
	if i<0:return false
	memory().town.placed.remove_at(i)
	changed()
	return true

func turn():
	flip = not flip
	checked = ""

func cycle(by: int):
	if held=="":pick += by
	checked = ""

func changed():
	checked = ""
	town.arrange()
	room.get_parent().request_save()

func finish():
	if done:return
	done = true
	held = ""
	strip.queue_free()
	town.stop_decorating()

# ------------------------------------------------------------------ input
func move(by: Vector2):
	var limits := Rect2()
	for zone in Data.ZONES:
		var row: Array = Data.ZONES[zone]
		if row[0]==area:limits = row[1] if not limits.has_area() else limits.merge(row[1])
	cursor = (cursor+by).clamp(limits.position,limits.end)

func handle(e: InputEvent):
	if e.is_echo():return
	if e is InputEventMouseMotion:
		cursor = get_viewport().get_canvas_transform().affine_inverse()*e.position
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:
			cursor = get_viewport().get_canvas_transform().affine_inverse()*e.position
			if held=="" and under()>=0:lift()
			else:set_down()
		elif e.button_index==MOUSE_BUTTON_RIGHT:turn()
		elif e.button_index==MOUSE_BUTTON_WHEEL_UP:cycle(-1)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN:cycle(1)
		return
	if e is InputEventKey and e.pressed:
		match e.physical_keycode if e.physical_keycode else e.keycode:
			KEY_R:turn()
			KEY_Q:cycle(-1)
			KEY_E:cycle(1)
			KEY_X,KEY_DELETE,KEY_BACKSPACE:store()
			KEY_SPACE,KEY_ENTER:confirm()
			KEY_ESCAPE:finish()
		return
	if e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_A:confirm()
			JOY_BUTTON_B:finish()
			JOY_BUTTON_X:store()
			JOY_BUTTON_Y:turn()
			JOY_BUTTON_LEFT_SHOULDER:cycle(-1)
			JOY_BUTTON_RIGHT_SHOULDER:cycle(1)
		return
	if e.is_action_pressed("confirm"):confirm()
	elif e.is_action_pressed("back"):finish()

func confirm():
	if held=="" and under()>=0:lift()
	else:set_down()

func _process(dt):
	if done:return
	var steer := Input.get_vector("left","right","up","down")
	if steer!=Vector2.ZERO:move(steer*SPEED*dt)
	var id := showing()
	ghost.visible = id!=""
	if id!="":
		town.dress(ghost,id,flip)
		ghost.position += cursor
		# The test floods the zone, so it is only repeated when something moved.
		var key := "%s %d %d %s" % [id,roundi(cursor.x/3),roundi(cursor.y/3),flip]
		if key!=checked:
			checked = key
			reason = refusal(id,cursor)
		ghost.modulate = Color(1,1,1,.8) if reason=="" else Color(1,.55,.55,.62)
	var camera = room.player.get_node("Camera")
	camera.position = cursor-room.player.position
	queue_redraw()

func _draw():
	if done:return
	for zone in Data.ZONES:
		var row: Array = Data.ZONES[zone]
		if row[0]!=area:continue
		corners(row[1],Color("ffdc8599"))
	var id := showing()
	if id=="":
		Organic.dot(self,cursor,5,Color("ffdc85"))
		return
	var tint := Color("9fe08a") if reason=="" else Color("ff7d6b")
	corners(footprint(id,cursor),tint)
	Organic.dot(self,cursor,2.6,tint)

# Little drawn brackets mark the corners of a space.
func corners(r: Rect2,tint: Color):
	var reach := minf(9.0,minf(r.size.x,r.size.y)*.4)
	for row in [[r.position,Vector2(1,0),Vector2(0,1)],[Vector2(r.end.x,r.position.y),Vector2(-1,0),Vector2(0,1)],
			[r.end,Vector2(-1,0),Vector2(0,-1)],[Vector2(r.position.x,r.end.y),Vector2(1,0),Vector2(0,-1)]]:
		var at: Vector2 = row[0]
		Organic.brush(self,[at+row[1]*reach,at+(row[1]+row[2])*1.2,at+row[2]*reach*.8],tint,2.4)

func draw_strip(to):
	# It steps to the top of the screen rather than cover what is being placed.
	var low: bool = (get_viewport().get_canvas_transform()*cursor).y>230
	var top := 8 if low else 286
	to.board(Rect2(62,top,516,66),Color(.29,.22,.19,.96))
	var id := showing()
	if id=="":
		to.body("Nothing in storage. Lift a placed piece, or visit Lefty and Posy.",Vector2(320,top+20),480,11,Color("f4e7cf"))
	else:
		var label: String = Data.DECOR[id][0]
		var count: String = "in hand" if held!="" else "%d stored" % Town.stored(id,memory())
		to.body("<   %s,  %s   >" % [label,count] if held=="" and stored().size()>1 else "%s,  %s" % [label,count],Vector2(320,top+14),480,12,Color("ffca77"))
		to.body(reason if reason!="" else "It fits here",Vector2(320,top+31),480,11,Color("ff9d8a") if reason!="" else Color("b7e6a6"))
	to.body("WASD move    Space set / lift    R turn    Q E choose    X store    Esc done",Vector2(320,top+52),494,9,Color("d8c8b0"))
