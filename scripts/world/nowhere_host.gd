extends "res://scripts/world/region_host.gd"
# The City of Nowhere in play: doors, keepers, the training yard, the root stair,
# the guests' expeditions and a few environmental ways. Screens are
# "region/nowhere/<arrival>"; an arrival of "in_<building>" is that building's room.

const Notes = preload("res://resources/world/nowhere_notes.gd")
const Lives = preload("res://resources/region/lives.gd")
const Buildings = preload("res://resources/world/buildings.gd")
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Passage = preload("res://scripts/environment/passage.gd")
const Terrain = preload("res://scripts/environment/terrain.gd")
const Mechanism = preload("res://scripts/environment/mechanism.gd")
const YARD := Rect2(-1890,330,760,390)
const FORD := Rect2(-1160,-468,118,62)
const GAP := Rect2(1110,-440,160,74)
# A shallow pool with something on its island; only waders can reach it.
const POOL := Rect2(-1405,880,130,100)
# Old overworld discoveries, under their old keys. Walking up to these two is enough.
const WALKED := {"Overgrown Trail":Vector2(-760,-1060),"Crooked Crossroads":Vector2(960,130)}
# id, picture, position, size, what reading it finds (and the words shown).
const KEEPSAKES := [
	["vista","bench",Vector2(1890,-1080),1.0,"lookout","The lost lookout"],
	["cave","cave",Vector2(-1960,-280),.6,"nook","The dry nook"],
	["rim","key",Vector2(-1340,932),.4,"puddle.key","An island key"],
	["hidden","journal",Vector2(-1510,-1168),.5,"rain.diary","The rain diary"],
	["hint","journal",Vector2(-1362,-1092),.5,"",""],
	["spoon","spoon",Vector2(900,772),.8,"",""]
]
# Rain caps, sung smallest first.
const CAPS := [["smallcap",Vector2(-1580,-1100)],["bellcap",Vector2(-1508,-1108)],["toad",Vector2(-1430,-1098)]]
const TACK := Vector2(580,1110)
const CORK := Vector2(952,790)
const DUMMIES := [Vector2(-1700,520),Vector2(-1560,560),Vector2(-1420,580),Vector2(-1300,510)]
# Buildings that can be entered, and what to call them.
const ROOMS := {"home":"Home","odd_shop":"The Odd Shop","workshop":"Workshop","town_hall":"Town Hall","inn":"Odd Inn","archive":"The Archive"}
# Rooms that stand shut until their building is restored.
const RESTORED := ["inn","archive"]
const Life = preload("res://scripts/world/nowhere_town.gd")
const NAMES := {"home":"Home","odd_shop":"The Odd Shop","workshop":"Workshop","town_hall":"Town Hall","training_grounds":"Training Grounds",
	"lost_doorway":"Lost Doorway","archive":"Archive","inn":"Odd Inn","wardrobe":"Wardrobe","laboratory":"Laboratory","curiosity_shop":"Curiosity Shop",
	"observatory":"Observatory","forgotten_well":"Forgotten Well","locked_house":"Locked House","clocktower":"Clocktower"}
# The same expeditions and keys as the old overworld, set among Nowhere's streets.
const EXPEDITIONS := {
	"rat":{"at":Vector2(330,472),"exit":Vector2(470,472),"key":"order.drain"},
	"clown":{"at":Vector2(-285,165),"key":"order.plate"},
	"mole":{"at":Vector2(-770,842),"exit":Vector2(-880,770),"key":"order.tunnel"},
	"magician":{"at":Vector2(890,-240),"key":"order.relay"},
	"toaster":{"at":Vector2(930,-585),"key":"order.stove"},
	"brick":{"at":Vector2(-1890,70),"key":"order.cairn"},
	"turtle":{"at":Vector2(-1262,-318),"key":"order.lantern"},
	"zombie":{"at":Vector2(-1845,-745),"key":"order.grave"},
	"pigeon":{"at":Vector2(1690,-190),"exit":Vector2(1700,-262),"key":"order.perch"},
	"moth":{"at":Vector2(-905,-815),"key":"order.markings"},
	"mermaid":{"at":Vector2(1262,292),"key":"order.sluice"},
	"ghost":{"at":Vector2(1855,715),"exit":Vector2(1935,715),"key":"order.veil"},
	"dj":{"at":Vector2(1510,-465),"key":"order.pane"},
	"necromancer":{"at":Vector2(-1940,-610),"key":"order.soul"},
	"hyppoe":{"at":Vector2(1800,-1010),"key":"order.anomaly"}
}

var memory
var life
# The open town panel or decorating tool; the street waits while it is up.
var sheet
var inside := ""
var doors := {}
var focus
var spots: Array = []
var sites := {}
var keeper
var order_sites
var message := ""
var duration := 0.0
var start := Vector2.ZERO
var area := "town"
var enemies := []
var people := []
var gaze := 0.0
var picking_tier := false
var tier_choice := 0
var tier_closing := false
var descending := false
var sounds
var city_bounds := Rect2(-2420,-1920,4840,3600)

# One thing in the world that answers to E.
class Spot extends Node2D:
	var story := []
	var key := ""
	var kind := "note"
	var label := ""
	var reach := 44.0
	var height := 60.0
	var resident := false
	var pitch := 1.0
	# A discovery made by using it, its words, and the picture that goes with it.
	var find := ""
	var found := ""
	var note := 0
	var picture: Node2D

func setup(screen,roster,selected,settings):
	memory = settings.memory
	var layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(preload("res://scripts/world/nowhere_content.gd").DATA))
	doors = layout.landmarks
	city_bounds = Rect2(layout.bounds[0],layout.bounds[1],layout.bounds[2],layout.bounds[3])
	var parts: PackedStringArray = screen.split("/")
	if parts.size()>2 and parts[2].begins_with("in_"):inside = parts[2].trim_prefix("in_")
	indoors = inside!=""
	super(screen,roster,selected,settings)
	start = player.position
	progression_visit()
	if indoors:furnish()
	else:populate()
	life = Life.new()
	add_child(life)
	life.setup(self)
	circuit = preload("res://scripts/environment/circuit.gd").new()
	circuit.process_priority = -1
	add_child(circuit)
	circuit.setup(self,"nowhere")
	var view := preload("res://scripts/world/nowhere_overlay.gd").new()
	view.room = self
	$Overlay.add_child(view)
	$Overlay.move_child(view,1)
	sounds = preload("res://scripts/audio/landscape.gd").new()
	add_child(sounds)
	$Overlay/Leaves.visible = not indoors and prefs.waves
	$Depth/Player/Camera.reset_smoothing()
	$Depth/Player/Camera.force_update_scroll()
	content.animate(0.0,player.position,view_rect(),prefs.waves)

# Called by the region host before the content scene builds itself.
func prepare(node):
	node.room_name = inside

func progression_visit():
	var state = prefs.progression
	if not state.facts.has("region.nowhere"):
		state.facts["region.nowhere"] = true
		state.changed.emit()
	if memory.discover("Nowhere"):
		state.discover("Nowhere")
		state.event(state.Data.HEROES[index],"explore")
		notify("Nowhere")

func view_rect() -> Rect2:
	return Rect2($Depth/Player/Camera.get_screen_center_position()-Vector2(320,180),Vector2(640,360))

func spot(id: String,kind: String,at: Vector2,label: String,reach := 44.0,height := 60.0) -> Spot:
	var item := Spot.new()
	item.key = id
	item.kind = kind
	item.label = label
	item.position = at
	item.reach = reach
	item.height = height
	add_child(item)
	spots.append(item)
	return item

func keeper_at(id: String,at: Vector2):
	var person := preload("res://scripts/region/resident.gd").new()
	$Depth.add_child(person)
	person.setup(id,id,at,1.0)
	people.append(person)
	var item := spot(id,"keeper",at+Vector2(0,48),"",54.0,78.0)
	item.resident = true
	item.pitch = person.pitch
	keeper = item
	item.story = Notes.GREET[id]
	sites[id] = item

# ------------------------------------------------------------------ the city
func populate():
	var city: Dictionary = content.city
	for id in city.landmarks:
		var row: Array = city.landmarks[id]
		var door := Vector2(row[0]+row[2],row[1])
		if ROOMS.has(id) and (id not in RESTORED or Buildings.state_of(id,memory)=="open"):
			spot(id,"door",door+Vector2(0,18),ROOMS[id],46.0,86.0)
		elif Notes.SHUT.has(id) and Buildings.state_of(id,memory)!="open":
			var item := spot(id,"note",door+Vector2(0,18),NAMES[id],48.0,86.0)
			item.story = Notes.SHUT[id]
		elif Notes.LORE.has(id) and id!="lost_doorway":
			var item := spot(id,"note",door+Vector2(0,24),NAMES[id],58.0,86.0)
			item.story = Notes.LORE[id]
	for entry in city.sprites:
		var at := Vector2(entry[1],entry[2])
		if entry[0]=="signpost" and Notes.SIGNS.has(at):
			var item := spot("sign","note",at+Vector2(0,10),"",40.0,62.0)
			item.story = Notes.SIGNS[at]
		elif entry[0] in ["tally_stone","plaque","eye_stone","broken_arch"]:
			var item := spot(entry[0],"note",at+Vector2(0,10),"",48.0,54.0)
			item.story = Notes.LORE[entry[0]]
	var basin := spot("fountain","note",Vector2(0,104),"",52.0,90.0)
	basin.story = Notes.LORE.fountain
	spot("roots","roots",Vector2(-360,-1108),"Rotten Roots",54.0,88.0)
	spot("grove","grove",Vector2(-1500,372),"The practice grove",48.0,120.0)
	order_sites = preload("res://scripts/region/order_sites.gd").new()
	order_sites.sites = EXPEDITIONS
	order_sites.room = self
	$Depth.add_child(order_sites)
	for at in DUMMIES:
		var dummy = preload("res://scenes/combat/enemy.tscn").instantiate()
		$Depth.add_child(dummy)
		dummy.setup(self,"dummy",at)
		enemies.append(dummy)
	ways()
	keepsakes()

func drawn(id: String,texture: String,at: Vector2,factor := 1.0) -> Node2D:
	var item := preload("res://scripts/region/resident.gd").new()
	$Depth.add_child(item)
	item.setup(id,texture,at,factor)
	return item

# The small finds carried over from the old overworld.
func keepsakes():
	for row in KEEPSAKES:
		var at: Vector2 = row[2]
		var item := spot(row[0],"note",at+Vector2(0,8),"",40.0,48.0)
		# The lookout is one of the city's own benches, turned to the drop.
		item.picture = content.piece("bench",at,false,$Depth) if row[1]=="bench" else drawn("",row[1],at,row[3])
		item.story = Lives.NOTES[row[0]]
		item.find = row[4]
		item.found = row[5]
		sites[row[0]] = item
	for i in CAPS.size():
		var item := spot(["small","medium","large"][i],"cap",CAPS[i][1]+Vector2(0,8),"",34.0,48.0)
		item.picture = drawn("",CAPS[i][0],CAPS[i][1])
		item.note = i
		sites[item.key] = item
	var tack := drawn("thimble","thimble",TACK)
	people.append(tack)
	var talk := spot("thimble","tack",TACK+Vector2(0,10),"",52.0,70.0)
	talk.resident = true
	talk.pitch = tack.pitch
	sites.thimble = talk
	var cork := spot("stopper","cork",CORK+Vector2(0,6),"",40.0,36.0)
	cork.picture = drawn("","stopper",CORK,.5)
	sites.stopper = cork
	refresh()

func refresh():
	sites.stopper.picture.visible = not memory.flags.has("cork")
	sites.hidden.picture.visible = memory.flags.has("rain")
	for i in 3:
		sites[["small","medium","large"][i]].picture.modulate = Color(1.6,1.45,.8) if i<memory.sequence else Color.WHITE

# Spots that are not there yet, or not any more.
func gone(item: Spot) -> bool:
	if life and life.gone(item):return true
	return (item.key=="stopper" and memory.flags.has("cork")) or (item.key=="hidden" and not memory.flags.has("rain"))

func sing(item: Spot):
	if memory.flags.has("rain"):
		item.story = ["Rain caps","Three small voices hum together."]
		speak(item)
		return
	if item.note==memory.sequence:
		memory.sequence += 1
		audio.play_cue(["roll","punch","glob"][item.note])
	else:
		memory.sequence = 0
		notify("The caps fall quiet")
	if memory.sequence==3:
		memory.flags.rain = true
		mark("rain","Somewhere, a page dries out")
	refresh()
	get_parent().request_save()

func tack_lines() -> Array:
	var words: Array = Lives.CAST.thimble
	if memory.flags.has("cork") and not memory.flags.has("patched"):
		memory.flags.patched = true
		mark("patched","A dry night for two")
		get_parent().request_save()
		return [words[0],"My cork! Just the right size for the sky.","Listen. That is the sound of it not raining."]
	if not memory.flags.has("cork"):
		return [words[0],words[2],"Could you fetch my cork? I dropped it by the giant spoon, north-east of here."]
	return [words[0],words[5]]

# A few optional routes for particular guests. Every place is also reachable on foot.
func ways():
	for row in [["ford","shallow",FORD],["washed_steps","gap",GAP],["island_pool","shallow",POOL]]:
		var ground := Terrain.new()
		# Lies on the ground, under anyone wading through it.
		ground.z_index = -1
		ground.kind = row[1]
		ground.name = row[0]
		ground.position = row[2].position
		ground.size = row[2].size
		add_child(ground)
	var crack := Passage.new()
	crack.id = "south_crack"
	crack.look = "crack"
	crack.accepts = PackedStringArray(["squeeze"])
	crack.style = "squeeze"
	crack.exit = Vector2(0,-92)
	crack.position = Vector2(-400,452)
	$Depth.add_child(crack)
	var tunnel := Passage.new()
	tunnel.id = "terrace_tunnel"
	tunnel.look = "mound"
	tunnel.opened_by = PackedStringArray(["dig"])
	tunnel.accepts = PackedStringArray(["dig"])
	tunnel.style = "tunnel"
	tunnel.exit = Vector2(0,-112)
	tunnel.position = Vector2(-760,-398)
	$Depth.add_child(tunnel)
	# A bricked-up corner in the north-east with something behind it.
	var bricks := Mechanism.new()
	bricks.id = "old_bricks"
	bricks.look = "wall"
	bricks.accepts = PackedStringArray(["break"])
	bricks.solid = Vector2(52,22)
	bricks.position = Vector2(1850,-430)
	bricks.name = "Bricks"
	$Depth.add_child(bricks)
	var cache := Mechanism.new()
	cache.id = "old_cache"
	cache.look = "cache"
	cache.accepts = PackedStringArray(["any"])
	cache.reward = 6
	cache.requires.append(NodePath("../Bricks"))
	cache.position = Vector2(1850,-462)
	$Depth.add_child(cache)

# ------------------------------------------------------------------ rooms
func furnish():
	spot("leave","leave",Vector2(0,150),"",0.0)
	match inside:
		"home":
			var bed := spot("bed","bed",Vector2(-190,34),"Rest a while",62.0,70.0)
			bed.story = []
		"odd_shop":keeper_at("heel",Vector2(0,-40))
		"workshop":keeper_at("brass",Vector2(6,-18))
		"town_hall":
			spot("ledger","ledger",Vector2(0,22),"The town ledger",60.0,76.0)
			var board := spot("notices","note",Vector2(-176,6),"",52.0,104.0)
			board.story = ["Notices","Lost: one shadow, answers to nothing.","The Clocktower is correct. Please adjust your mornings.","Meeting moved to the day before yesterday."]

# ------------------------------------------------------------------ map
# Where a landmark's door stands, for the map's pins.
func landmark(id: String) -> Vector2:
	if id=="training_grounds":return YARD.get_center()
	var row: Array = doors.get(id,[0,0,0])
	return Vector2(row[0]+row[2],row[1])

func district() -> String:
	var at: Vector2 = player.position
	if YARD.has_point(at):return "Training Grounds"
	if at.length()>1900 or (at.x<-1000 and at.y<-500) or (at.x>1300 and at.y>500):return "The Outskirts"
	if at.y<-520:return "North"
	if at.y>400:return "South"
	if at.x<-520:return "West"
	if at.x>520:return "East"
	return "The Square"

# ------------------------------------------------------------------ play
func notify(text):
	message = text
	duration = 3.2

func mark(id,text):
	if memory.discover(id):
		prefs.progression.discover(id)
		var event := "shallows" if id=="puddle.shallows" else "explore"
		if not id.begins_with("order."):prefs.progression.event(prefs.progression.Data.HEROES[index],event)
		notify(text)

func speak(site):
	if site.story.is_empty():return
	player.locked = true
	bubble.open(site,prefs,site if site.resident else player.profile)

func _process(dt):
	super(dt)
	if stopped or picking_tier:
		hint.wanted = false
		return
	if descending:
		player.locked = true
		hint.wanted = false
		return
	life.tick(dt)
	if sheet:
		hint.wanted = false
		player.locked = true
		content.animate(dt,player.position if indoors else view_rect().get_center(),view_rect(),prefs.waves)
		return
	if not bubble.active:duration -= dt
	var at: Vector2 = player.position
	if indoors:
		area = "room"
		# Stepping onto the mat leaves the room.
		if not departing and at.y>150 and absf(at.x)<52:
			departing = true
			navigate.emit("region/nowhere/door_"+inside,index)
			return
	else:
		var yard := YARD.has_point(at)
		wild = yard
		player.peaceful = not yard
		player.shallow = index==1 and (FORD.has_point(at) or POOL.has_point(at))
		if player.shallow:mark("puddle.shallows","A path under the water")
		for id in WALKED:
			if at.distance_to(WALKED[id])<84:mark(id,id)
		for id in content.city.landmarks:
			var row: Array = content.city.landmarks[id]
			if at.distance_squared_to(Vector2(row[0]+row[2],row[1]+30))<28900:memory.pins["nowhere."+id] = true
		if YARD.grow(40).has_point(at):memory.pins["nowhere.training_grounds"] = true
		frame_view(at,dt)
	content.animate(dt,at,view_rect(),prefs.waves)
	for person in people:person.live(0.0,player,bubble.active and (bubble.anchor==keeper or bubble.anchor==sites.get("thimble")),prefs.waves)
	sounds.blend(area,dt)
	if circuit.travel_time<=0:player.locked = bubble.active
	focus = null
	var best := INF
	for item in spots:
		if item.kind=="leave" or gone(item):continue
		var d := at.distance_to(item.position)
		if d<item.reach and d<best:
			best = d
			focus = item
	if order_sites and order_sites.nearby():focus = null
	if bubble.active:
		hint.wanted = false
	elif focus:
		hint.wanted = true
		var point: Vector2 = focus.get_global_transform_with_canvas().origin
		hint.position = point-Vector2(0,clampf(focus.height,40,96)+sin(time*4)*2)
		hint.position.y = maxf(18,hint.position.y)
	elif circuit.focus:
		hint.wanted = true

# The camera lifts its gaze as a tall landmark comes near from the south.
func frame_view(at: Vector2,dt: float):
	var target := 0.0
	for id in content.city.landmarks:
		var row: Array = content.city.landmarks[id]
		var offset := at-Vector2(row[0],row[1])
		if offset.y<0 or absf(offset.x)>360:continue
		var height: float = content.art[id][3]
		var lift := clampf(height+offset.y-176,0,104)
		target = maxf(target,lift*(1-smoothstep(110,330,offset.length())))
	# The fountain's figure is worth looking up to as well.
	var basin := at-Vector2(0,46)
	if basin.y>0:target = maxf(target,clampf(230+basin.y-176,0,92)*(1-smoothstep(120,300,basin.length())))
	gaze = lerpf(gaze,target,1-exp(-dt*5.0))
	$Depth/Player/Camera.position.y = -gaze

func respawn():
	navigate.emit("region/nowhere/training",index)

# ------------------------------------------------------------------ the root stair
func open_tiers():
	picking_tier = true
	tier_choice = 0
	$Depth.process_mode = PROCESS_MODE_DISABLED
	var selector := preload("res://scripts/dungeon/tier_panel.gd").new()
	selector.room = self
	$Overlay.add_child(selector)

func tier_input(e):
	if e.is_echo():return
	if e.is_action_pressed("up") or e.is_action_pressed("down"):
		tier_choice = posmod(tier_choice+(1 if e.is_action_pressed("down") else -1),Difficulty.ORDER.size())
	var choose: bool = e.is_action_pressed("confirm")
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		for i in Difficulty.ORDER.size():
			if preload("res://scripts/dungeon/tier_panel.gd").row(i).has_point(e.position):
				tier_choice = i
				choose = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
				break
	var id: String = Difficulty.ORDER[tier_choice]
	if e.is_action_pressed("back") or (choose and prefs.progression.tier_open(id)):
		picking_tier = false
		if choose:
			$Depth.process_mode = PROCESS_MODE_INHERIT
			descend(id)
		else:tier_closing = true

func descend(tier := "standard"):
	if not prefs.progression.tier_open(tier):return
	departing = true
	descending = true
	player.locked = true
	player.peaceful = true
	player.stride = Vector2.ZERO
	player.get_node("Actor").facing = Vector2.UP
	var run_seed := randi()
	prefs.visit = preload("res://scripts/dungeon/run.gd").create(index,run_seed,tier)
	if prefs.visit==null:prefs.visit = preload("res://scripts/dungeon/run.gd").create(index,0,tier)
	if prefs.visit==null:
		departing = false
		descending = false
		player.locked = false
		notify("The roots will not part.")
		return
	get_parent().underground.cue("wood")
	player.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(player,"position",Vector2(-360,-1134),.34)
	tw.parallel().tween_property(player,"modulate:a",0.0,.34)
	tw.tween_callback(func():navigate.emit("dungeon",index))

# ------------------------------------------------------------------ input
func use(item: Spot):
	if life.use(item):return
	match item.kind:
		"door":
			departing = true
			navigate.emit("region/nowhere/in_"+item.key,index)
		"note":
			# The well in the outskirts answers once.
			if item.key=="forgotten_well":mark("well","An echo with furniture")
			if item.find!="":mark(item.find,item.found)
			if item.key=="clocktower":watch_clock(item)
			speak(item)
		"cap":sing(item)
		"cork":
			memory.flags.cork = true
			mark("cork","A cork marked T")
			refresh()
			get_parent().request_save()
			item.story = ["Cork","It smells of tea. Someone has stitched a T into the side."]
			speak(item)
		"tack":
			item.story = tack_lines()
			speak(item)
		"bed":get_parent().journal.open(false)
		"roots":
			if prefs.progression.access("roots").open:open_tiers()
		"grove":
			departing = true
			prefs.grove_return = "region/nowhere/training"
			navigate.emit("grove",index)

# Looking again, after the town has changed a little, finds the hands elsewhere.
func watch_clock(item: Spot):
	item.story = Notes.SHUT.clocktower
	if memory.flags.has("seen.clock") and life.Town.finished(memory)>0:
		life.Town.learn("hands",prefs.progression,memory)
		item.story = ["Clocktower","The hands have moved since you last looked.","Backwards, all three."]
	memory.flags["seen.clock"] = true
	get_parent().request_save()

func _input(e):
	if departing or tier_closing or get_parent().get_node("Wipe").busy:return
	if sheet:
		sheet.handle(e)
		get_viewport().set_input_as_handled()
		return
	if picking_tier:
		tier_input(e)
		get_viewport().set_input_as_handled()
		return
	if not stopped and not bubble.active and defeat<=0 and e.is_action_pressed("inspect") and not e.is_echo():
		if order_sites and order_sites.inspect():
			get_viewport().set_input_as_handled()
			return
		if focus:
			use(focus)
			get_viewport().set_input_as_handled()
			return
		if circuit and circuit.interact():
			get_viewport().set_input_as_handled()
			return
	super(e)
