extends "res://scripts/world/region_content.gd"
# The City of Nowhere, assembled from the drawn pieces and layout that
# art_source/nowhere.py writes. Set room_name before adding it to build an interior.

const DATA := "res://resources/world/nowhere_city.json"
const ART := "res://resources/world/nowhere_art.json"
const Exit = preload("res://scripts/world/region_exit.gd")
const Buildings = preload("res://resources/world/buildings.gd")
const Town = preload("res://resources/world/town_data.gd")
# Where the ways out stand: region, arrival there, position.
const WAYS := [["discarded_woods","start",Vector2(-760,-1182)],["dustlands","start",Vector2(2102,300)]]
const ARRIVALS := {"start":Vector2(300,1290),"roots":Vector2(-360,-1062),"woods":Vector2(-760,-1112),
	"dustlands":Vector2(2030,300),"training":Vector2(-1400,500)}
# Waterfall heads: two springs in the northern hills and the two edges where the streams leave.
const FALLS := [Vector2(-868,-1616),Vector2(1002,-1508),Vector2(-2228,252),Vector2(2232,500)]
const CHUNK_MARGIN := 240.0

var room_name := ""
var city: Dictionary
var art: Dictionary
var ground: Node2D
var depth: Node2D
var tiles := {}
var waiting := {}
var tall: Array = []
var swaying: Array = []
var falls: Array = []
var clouds: Array = []
var smoke: Array = []
var glows: Array = []
var sails: Node2D
var water: Sprite2D
var clock := 0.0
var frame := -1
var still := false

static var textures := {}

static func texture(name: String) -> Texture2D:
	if not textures.has(name):textures[name] = load("res://assets/nowhere/"+name+".svg")
	return textures[name]

func _ready():
	city = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	art = JSON.parse_string(FileAccess.get_file_as_string(ART))
	region_id = "nowhere"
	ground = group("Ground",-2)
	depth = group("Depth",0)
	group("Arrivals",0)
	group("Exits",0)
	if room_name=="":build_city()
	else:build_room()

func group(id: String,order: int) -> Node2D:
	var node := Node2D.new()
	node.name = id
	node.z_index = order
	if id=="Depth":node.y_sort_enabled = true
	add_child(node)
	return node

# One drawn piece, anchored where the layout says its foot stands.
func piece(name: String,at: Vector2,flip := false,parent: Node = null) -> Node2D:
	var node := Node2D.new()
	node.position = at
	var sprite := Sprite2D.new()
	sprite.name = "Art"
	sprite.centered = false
	dress(sprite,name,flip)
	node.add_child(sprite)
	(parent if parent else depth).add_child(node)
	return node

func dress(sprite: Sprite2D,name: String,flip := false):
	var box: Array = art[name]
	sprite.texture = texture(name)
	sprite.flip_h = flip
	sprite.offset = Vector2(-(box[0]+box[2]) if flip else box[0],box[1])

func marker(id: String,at: Vector2):
	var spot := Marker2D.new()
	spot.name = id
	spot.position = at
	get_node("Arrivals").add_child(spot)

func wall(body: StaticBody2D,shape: Shape2D,at := Vector2.ZERO):
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = at
	body.add_child(col)

func block(body: StaticBody2D,r: Rect2):
	var box := RectangleShape2D.new()
	box.size = r.size
	wall(body,box,r.get_center())

func edge(body: StaticBody2D,a: Vector2,b: Vector2):
	var line := SegmentShape2D.new()
	line.a = a
	line.b = b
	wall(body,line)

func solid() -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = "Solid"
	body.collision_layer = 2
	body.collision_mask = 0
	add_child(body)
	return body

# ------------------------------------------------------------------ the city
func build_city():
	var b: Array = city.bounds
	bounds = Rect2(b[0],b[1],b[2],b[3])
	sky()
	for entry in city.sprites:
		var name: String = entry[0]
		var at := Vector2(entry[1],entry[2])
		var node := piece(name,at,bool(entry[3]))
		var box: Array = art[name]
		if box[3]>110:tall.append([node,float(box[2]),float(box[3])])
		if name.begins_with("tree_") or name.begins_with("banner") or name.begins_with("pine") or name in ["cypress","reeds","tuft","clothesline"]:
			swaying.append([node,.035 if name in ["reeds","tuft","clothesline"] else (.022 if name.begins_with("banner") else .009)])
		if name=="fountain":
			var spray := Sprite2D.new()
			spray.centered = false
			dress(spray,"fountain_water0")
			node.add_child(spray)
			water = spray
		if name=="windmill":
			sails = Node2D.new()
			sails.position = Vector2(0,-176)
			var blades := Sprite2D.new()
			blades.centered = false
			dress(blades,"windmill_sails")
			sails.add_child(blades)
			node.add_child(sails)
	for at in FALLS:
		var fall := piece("fall0",at,false,ground)
		fall.z_index = 1
		falls.append(fall.get_node("Art"))
	for spot in city.smoke:
		for i in 3:
			var puff := piece("smoke",Vector2(spot[0],spot[1]),false,self)
			puff.z_index = 3
			smoke.append([puff,Vector2(spot[0],spot[1]),i/3.0])
	var light := CanvasItemMaterial.new()
	light.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	for spot in city.lamps:
		var glow := piece("glow",Vector2(spot[0],spot[1]-83),false,self)
		glow.z_index = 2
		glow.material = light
		glow.get_node("Art").use_parent_material = true
		glow.scale = Vector2.ONE*.7
		glow.modulate.a = .5
		glows.append([glow,float(spot[0])*.07+float(spot[1])*.11])
	var body := solid()
	for s in city.segments:edge(body,Vector2(s[0],s[1]),Vector2(s[2],s[3]))
	for r in city.rects:block(body,Rect2(r[0],r[1],r[2],r[3]))
	for id in ARRIVALS:marker(id,ARRIVALS[id])
	for id in Town.DOORWAYS:
		var door: Array = Town.DOORWAYS[id]
		if door[1]=="nowhere":marker(door[2],door[3]+Vector2(0,44))
	for name in city.landmarks:
		var row: Array = city.landmarks[name]
		marker("door_"+name,Vector2(row[0]+row[2],row[1]+32))
	for way in WAYS:
		var gate := Exit.new()
		gate.to_region = way[0]
		gate.to_arrival = way[1]
		gate.position = way[2]
		gate.reach = 34.0
		get_node("Exits").add_child(gate)
	stream_tiles(Rect2(ARRIVALS.start-Vector2(320,180),Vector2(640,360)),true)

# Dusk above and below: the city stands on a shelf of rock among slow clouds.
func sky():
	var back := group("Sky",-6)
	var sheet := Polygon2D.new()
	var r := bounds.grow(400)
	sheet.polygon = PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
	sheet.vertex_colors = PackedColorArray([Color("352447"),Color("352447"),Color("7a5474"),Color("7a5474")])
	back.add_child(sheet)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	for i in 30:
		var at := Vector2(rng.randf_range(bounds.position.x,bounds.end.x),rng.randf_range(bounds.position.y,bounds.end.y))
		# Most hang about the rim, where they can be seen.
		if i%3!=0:at.x = bounds.position.x+rng.randf_range(0,230) if i%2 else bounds.end.x-rng.randf_range(0,230)
		var cloud := piece("cloud%d" % (i%3),at,i%2==0,back)
		cloud.modulate.a = .65
		clouds.append([cloud,rng.randf_range(2.5,7.0)])

# Ground paintings are large, so only those near the view are held.
func stream_tiles(view: Rect2,now := false):
	var near := view.grow(CHUNK_MARGIN)
	var keep := view.grow(CHUNK_MARGIN+120)
	var size := Vector2.ONE*float(city.chunk)
	for entry in city.tiles:
		var name: String = entry[0]
		var area := Rect2(Vector2(entry[1],entry[2]),size)
		var path := "res://assets/nowhere_ground/"+name+".svg"
		if tiles.has(name):
			if not keep.intersects(area):
				tiles[name].queue_free()
				tiles.erase(name)
			continue
		if not near.intersects(area):continue
		var picture: Texture2D
		if now or view.intersects(area):
			picture = ResourceLoader.load_threaded_get(path) if waiting.has(path) else load(path)
		elif not waiting.has(path):
			ResourceLoader.load_threaded_request(path)
			waiting[path] = true
			continue
		elif ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_LOADED:
			picture = ResourceLoader.load_threaded_get(path)
		else:continue
		waiting.erase(path)
		var sprite := Sprite2D.new()
		sprite.texture = picture
		sprite.centered = false
		sprite.position = area.position
		sprite.scale = size/picture.get_size()
		ground.add_child(sprite)
		tiles[name] = sprite

# ------------------------------------------------------------------ interiors
func build_room():
	bounds = Rect2(-320,-185,640,360)
	var sheet := Polygon2D.new()
	sheet.polygon = PackedVector2Array([Vector2(-400,-260),Vector2(400,-260),Vector2(400,260),Vector2(-400,260)])
	sheet.color = Color("21162a")
	ground.add_child(sheet)
	piece("shell_"+room_name,Vector2.ZERO,false,ground)
	var body := solid()
	for item in city.rooms[room_name]:
		piece(item[0],Vector2(item[1],item[2]))
		block(body,Rect2(item[1]-item[3]*.5,item[2]-item[4],item[3],item[4]))
	# Walls, with the near edge left open only across the mat.
	for r in [Rect2(-340,-200,680,150),Rect2(-340,-60,50,250),Rect2(292,-60,50,250),Rect2(-340,168,296,30),Rect2(44,168,296,30),Rect2(-60,196,120,20)]:
		block(body,r)
	marker("start",Vector2(0,112))

# ------------------------------------------------------------------ life
func animate(dt: float,player_at: Vector2,view: Rect2,waves: bool):
	clock += dt
	if room_name=="":
		stream_tiles(view)
		move_world(dt,player_at,view,waves)
	for entry in tall:
		var node: Node2D = entry[0]
		var diff: Vector2 = node.position-player_at
		if absf(diff.x)>460 or absf(diff.y)>460:continue
		var behind: bool = diff.y>6 and diff.y<entry[2]*.9 and absf(diff.x)<entry[1]*.42
		node.modulate.a = move_toward(node.modulate.a,.36 if behind else 1.0,dt*5.0)

func move_world(dt: float,_player_at: Vector2,view: Rect2,waves: bool):
	var t := clock if waves else 0.0
	var step := int(t*7.0)
	if step!=frame:
		frame = step
		if water:dress(water,"fountain_water%d" % (step%3))
		for i in falls.size():dress(falls[i],"fall%d" % ((step+i)%4))
	if sails and waves:sails.rotation += dt*.55
	var near := view.grow(220)
	for entry in swaying:
		var node: Node2D = entry[0]
		if near.has_point(node.position):
			node.get_node("Art").skew = sin(t*1.5+node.position.x*.031+node.position.y*.017)*entry[1]
	for entry in smoke:
		var puff: Node2D = entry[0]
		var age: float = fposmod(t*.22+entry[2],1.0)
		puff.position = entry[1]+Vector2(sin(age*4.0)*8+age*14,-age*66)
		puff.scale = Vector2.ONE*(.55+age*.9)
		puff.modulate.a = .75*(1.0-age)*minf(1.0,age*5.0)
	for entry in glows:
		entry[0].modulate.a = .46+(.09*sin(t*5.3+entry[1])+.05*sin(t*11.7+entry[1]*2.0) if waves else 0.0)
	for entry in clouds:
		var cloud: Node2D = entry[0]
		if waves:cloud.position.x += dt*entry[1]
		if cloud.position.x>bounds.end.x+300:cloud.position.x = bounds.position.x-300
