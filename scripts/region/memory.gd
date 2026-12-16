extends RefCounted
# Stable keys and the outdoor fog mask belong to the overworld save.
var seen := {}
var flags := {}
var conversations := {}
# Nowhere's keepsakes: what is owned, and where each placed piece stands.
var town := {"owned":{},"placed":[]}
var sequence := 0

func discover(id: String) -> bool:
	if seen.has(id):return false
	seen[id] = true
	return true

func record(id: String,character: int) -> bool:
	var key: String = id+"."+["nobody","puddle"][character]
	conversations[key] = conversations.get(key,0)+1
	return conversations[key]==1
# Alpha is unexplored coverage.
var fog: Image
var pins := {}
var last_survey := Vector2.INF
func survey(at: Vector2):
	if not fog:
		fog = Image.create(684,520,false,Image.FORMAT_RGBA8)
		fog.fill(Color("614639"))
	if at.distance_squared_to(last_survey)<100:return false
	last_survey = at
	var cell = Vector2i((at+Vector2(900,2400))/6)
	for y in range(maxi(cell.y-52,0),mini(cell.y+53,520)):
		for x in range(maxi(cell.x-52,0),mini(cell.x+53,684)):
			var dist = Vector2i(x,y).distance_to(cell)
			if dist>51:continue
			var edge = dist+sin(x*.37)*2+cos(y*.35)*2+sin(x*.9+y)
			var opacity = smoothstep(34,46,edge)
			if opacity<fog.get_pixel(x,y).a:
				fog.set_pixel(x,y,Color(.38,.275,.224,opacity))
	return true
