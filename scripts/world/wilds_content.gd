extends "res://scripts/world/nowhere_content.gd"
# The Discarded Woods, assembled from the pieces and layout art_source/wilds.py writes.

const WOODS_DATA := "res://resources/world/wilds_layout.json"
const WOODS_ART := "res://resources/world/wilds_art.json"
# Scenery further from the path sinks into the dusk.
const DEPTHS := [Color(1,1,1),Color(.76,.70,.82),Color(.54,.49,.66)]

static var drawn := {}

static func picture(name: String) -> Texture2D:
	if not drawn.has(name):drawn[name] = load("res://assets/wilds/"+name+".svg")
	return drawn[name]

var sway: Array = []

func _ready():
	city = JSON.parse_string(FileAccess.get_file_as_string(WOODS_DATA))
	art = JSON.parse_string(FileAccess.get_file_as_string(WOODS_ART))
	region_id = "discarded_woods"
	ground = group("Ground",-2)
	depth = group("Depth",0)
	group("Arrivals",0)
	group("Exits",0)
	var b: Array = city.bounds
	bounds = Rect2(b[0],b[1],b[2],b[3])
	var back := Polygon2D.new()
	var r := bounds.grow(400)
	back.polygon = PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
	back.color = Color("1b1628")
	back.z_index = -6
	add_child(back)
	for entry in city.sprites:
		var name: String = entry[0]
		var node := piece(name,Vector2(entry[1],entry[2]),bool(entry[3]))
		node.modulate = DEPTHS[entry[4]]
		var box: Array = art[name]
		if box[3]>100:tall.append([node,float(box[2]),float(box[3])])
		if name in ["grass","fern_a","fern_b","willow","reeds","thorns"]:sway.append([node,.03 if name in ["grass","reeds"] else .012])
	var body := solid()
	for chain in city.chains:
		for i in chain.size()-1:edge(body,Vector2(chain[i][0],chain[i][1]),Vector2(chain[i+1][0],chain[i+1][1]))
	for row in city.rects:block(body,Rect2(row[0],row[1],row[2],row[3]))
	for id in city.arrivals:marker(id,Vector2(city.arrivals[id][0],city.arrivals[id][1]))
	for id in city.doorways:marker("lost_"+id,Vector2(city.doorways[id][0],city.doorways[id][1]+46))
	for row in city.exits:
		var way := Exit.new()
		way.to_region = row[0]
		way.to_arrival = row[1]
		way.position = Vector2(row[2],row[3])
		way.reach = 40.0
		get_node("Exits").add_child(way)
	var at := arrival("start")
	stream_tiles(Rect2(at-Vector2(320,180),Vector2(640,360)),true)

func dress(sprite: Sprite2D,name: String,flip := false):
	var box: Array = art[name]
	sprite.texture = picture(name)
	sprite.flip_h = flip
	sprite.offset = Vector2(-(box[0]+box[2]) if flip else box[0],box[1])

func stream_tiles(view: Rect2,now := false):
	var near := view.grow(CHUNK_MARGIN)
	var keep := view.grow(CHUNK_MARGIN+120)
	var size := Vector2.ONE*float(city.chunk)
	for entry in city.tiles:
		var name: String = entry[0]
		var area := Rect2(Vector2(entry[1],entry[2]),size)
		var path := "res://assets/wilds_ground/"+name+".svg"
		if tiles.has(name):
			if not keep.intersects(area):
				tiles[name].queue_free()
				tiles.erase(name)
			continue
		if not near.intersects(area):continue
		var sheet: Texture2D
		if now or view.intersects(area):
			sheet = ResourceLoader.load_threaded_get(path) if waiting.has(path) else load(path)
		elif not waiting.has(path):
			ResourceLoader.load_threaded_request(path)
			waiting[path] = true
			continue
		elif ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_LOADED:
			sheet = ResourceLoader.load_threaded_get(path)
		else:continue
		waiting.erase(path)
		var sprite := Sprite2D.new()
		sprite.texture = sheet
		sprite.centered = false
		sprite.position = area.position
		sprite.scale = size/sheet.get_size()
		ground.add_child(sprite)
		tiles[name] = sprite

func animate(dt: float,player_at: Vector2,view: Rect2,waves: bool):
	clock += dt
	stream_tiles(view)
	var near := view.grow(120)
	if waves:
		for entry in sway:
			var node: Node2D = entry[0]
			if near.has_point(node.position):
				node.get_node("Art").skew = sin(clock*1.3+node.position.x*.031+node.position.y*.017)*entry[1]
	for entry in tall:
		var node: Node2D = entry[0]
		var diff: Vector2 = node.position-player_at
		if absf(diff.x)>460 or absf(diff.y)>460:continue
		var behind: bool = diff.y>6 and diff.y<entry[2]*.9 and absf(diff.x)<entry[1]*.42
		node.modulate.a = move_toward(node.modulate.a,.34 if behind else 1.0,dt*5.0)
