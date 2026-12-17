extends "res://scripts/world/region_host.gd"
# The Discarded Woods in play: monsters that hold their ground, the lantern camp, the few
# who live here and their errands, hidden things, guest-only ways, lost doorways and the
# three descents. Screens are "region/discarded_woods/<arrival>".

const Data = preload("res://resources/world/wilds_data.gd")
const Bestiary = preload("res://resources/world/bestiary.gd")
const Town = preload("res://resources/world/town_data.gd")
const Life = preload("res://scripts/world/nowhere_town.gd")
const Board = preload("res://scripts/menus/town_panel.gd")
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Dungeons = preload("res://resources/world/dungeons.gd")
const Spot = preload("res://scripts/world/nowhere_host.gd").Spot
const Passage = preload("res://scripts/environment/passage.gd")
const Mechanism = preload("res://scripts/environment/mechanism.gd")

const CAMP := Vector2(1350,1010)
const CAMP_REACH := 250.0
# How near wakes a band of monsters, and how far lets it sleep again.
const WAKE := 520.0
const SLEEP := 940.0
# Dungeon id: spot position, map name, arrival on returning.
const DESCENTS := {
	"rotten_roots":[Vector2(-640,-244),"Rotten Roots","roots"],
	"overgrown_conservatory":[Vector2(-1560,-1100),"Overgrown Conservatory","conservatory"],
	"beneath_mushrooms":[Vector2(-1900,986),"Beneath the Mushrooms","deep"]
}
const DISTRICTS := [["The Forest Gate",Vector2(1900,1430),320.0],["Lantern Camp",Vector2(1350,1010),340.0],["The Old Stump",Vector2(-640,-260),340.0],
	["The Drowned Grove",Vector2(-880,640),440.0],["The Fungal Hollow",Vector2(-1880,1060),420.0],["The Great Head",Vector2(-1960,80),420.0],
	["The Conservatory Grounds",Vector2(-1560,-1000),520.0],["The Shrine",Vector2(-300,-1060),320.0],["Rustworks Gate",Vector2(-720,-1650),280.0],
	["The Carnival Road",Vector2(1580,-1600),340.0],["The Bell Hollow",Vector2(1000,-700),400.0],["The Eastern Glade",Vector2(1930,-300),340.0],
	["The Lost Village",Vector2(1880,480),380.0],["The North Mill",Vector2(420,-1420),320.0],["The Mother Oak",Vector2(0,180),300.0]]
const PINS := {"camp":["house","Lantern Camp",Vector2(1350,1010)],"bell":["land","Fallen Bell",Vector2(1060,-780)],
	"head":["land","Great Head",Vector2(-2040,40)],"oak":["land","Mother Oak",Vector2(60,100)],"shrine":["land","Shrine",Vector2(-300,-1120)],
	"mill":["workshop","North Mill",Vector2(330,-1440)],"village":["land","Lost Village",Vector2(1880,480)],
	"rustgate":["seal","To the Rustworks",Vector2(-720,-1700)],"carnival":["seal","To the Carnival",Vector2(1580,-1650)],
	"nowhere":["cut","To Nowhere",Vector2(1900,1600)]}

var memory
var sheet
var focus
var spots: Array = []
var folk := {}
var zones := {}
var message := ""
var duration := 0.0
var start := Vector2.ZERO
var picking_tier := false
var tier_choice := 0
var tier_closing := false
var descending := false
var dungeon_id := "rotten_roots"
var city_bounds := Rect2(-2600,-1900,5200,3700)
var map_art: Texture2D = preload("res://assets/wilds/map.svg")
var map_title := "Discarded Woods"
# Only the map looks for these.
var NAMES := {}
var inside := ""
var chests := {}
var flames := {}
var span_body: StaticBody2D
var span_view: Node2D
var span_lever

func setup(screen,roster,selected,settings):
	memory = settings.memory
	super(screen,roster,selected,settings)
	start = player.position
	var state = prefs.progression
	if not state.facts.has("region.discarded_woods"):
		state.facts["region.discarded_woods"] = true
		state.changed.emit()
	if memory.discover("Discarded Woods"):
		state.discover("Discarded Woods")
		state.event(state.Data.HEROES[index],"explore")
		notify("The Discarded Woods")
	if not memory.has_meta("woods_cleared"):memory.set_meta("woods_cleared",{})
	# Coming up out of a descent, the guards at its door have already seen you pass.
	var guard: String = {"roots":"rot_door","conservatory":"glass_court","deep":"deep_mouth"}.get(str(screen).get_slice("/",2),"")
	if guard!="":cleared()[guard] = true
	span()
	landmarks()
	people()
	finds()
	ways()
	doorways()
	circuit = preload("res://scripts/environment/circuit.gd").new()
	circuit.process_priority = -1
	add_child(circuit)
	circuit.setup(self,"woods")
	var view := preload("res://scripts/world/wilds_overlay.gd").new()
	view.room = self
	$Overlay.add_child(view)
	$Overlay.move_child(view,1)
	$Overlay/Leaves.visible = prefs.waves
	$Depth/Player/Camera.reset_smoothing()
	$Depth/Player/Camera.force_update_scroll()
	content.animate(0.0,player.position,view_rect(),prefs.waves)

func cleared() -> Dictionary:
	return memory.get_meta("woods_cleared")

func view_rect() -> Rect2:
	return Rect2($Depth/Player/Camera.get_screen_center_position()-Vector2(320,180),Vector2(640,360))

func save():
	get_parent().request_save()

func notify(text):
	message = text
	duration = 3.2

func spot(id: String,kind: String,at: Vector2,label: String,reach := 44.0,height := 60.0) -> Spot:
	var item = Spot.new()
	item.key = id
	item.kind = kind
	item.label = label
	item.position = at
	item.reach = reach
	item.height = height
	add_child(item)
	spots.append(item)
	return item

func put(name: String,at: Vector2) -> Node2D:
	return content.piece(name,at,false,$Depth)

# ------------------------------------------------------------------ the place
func landmarks():
	for id in DESCENTS:
		var row: Array = DESCENTS[id]
		spot(id,"descent",row[0],row[1],58.0,90.0)
	for at in Data.SIGNS:
		var item := spot("sign","note",at+Vector2(0,10),"",46.0,62.0)
		item.story = Data.SIGNS[at]
	put("bench",Data.SECRETS.bench[0])
	var rest := spot("campfire","rest",Vector2(1340,1010),"The camp fire",46.0,48.0)
	rest.story = ["Camp fire","You warm your hands. Nothing out there comes this close to it."]

func people():
	for id in Data.FOLK:
		var row: Array = Data.FOLK[id]
		folk[id] = put(id,row[1])
		content.block(content.get_node("Solid"),Rect2(row[1].x-11,row[1].y-10,22,12))
		var item := spot(id,"folk",row[1]+Vector2(0,12),row[0],50.0,88.0)
		item.resident = true
		item.pitch = row[2]

func finds():
	for id in Data.CHESTS:
		var row: Array = Data.CHESTS[id]
		var open: bool = memory.flags.has("wchest."+id)
		chests[id] = put("chest_open" if open else "chest",row[0])
		spot(id,"chest",row[0]+Vector2(0,8),"",40.0,44.0)
	for id in Data.SECRETS:
		var row: Array = Data.SECRETS[id]
		spot(id,"secret",row[0],"",row[1],56.0).story = [row[2]]+row[3]
	for id in Data.NAME_TREES:
		spot(id,"name",Data.NAME_TREES[id][0]+Vector2(0,10),"",44.0,80.0)
	for id in Data.CANDLES:
		var at: Vector2 = Data.CANDLES[id]
		flames[id] = put("lampstone_lit" if memory.flags.has("candle."+id) else "lampstone",at)
		content.block(content.get_node("Solid"),Rect2(at.x-16,at.y-8,32,10))
		spot(id,"candle",at+Vector2(0,10),"",42.0,56.0)

func mechanism(id: String,look: String,at: Vector2,accepts: Array,solid := Vector2.ZERO) -> Node2D:
	var node := Mechanism.new()
	node.id = id
	node.name = id
	node.look = look
	node.accepts = PackedStringArray(accepts)
	node.solid = solid
	node.position = at
	$Depth.add_child(node)
	return node

# A star for working something out, given once.
func prize(node,star: String,scraps := 0):
	node.reward = scraps
	node.solved_changed.connect(func(on):
		if on and prefs.progression.award_star(star):
			memory.discover(star)
			save())

# Ways that answer to particular guests. Nothing essential hides behind them.
func ways():
	mechanism("nook_brambles","bramble",Vector2(-2110,-500),["ignite","break","limb"],Vector2(116,26))
	mechanism("cellar_wall","wall",Vector2(2142,-508),["break"],Vector2(104,24))
	var drum := mechanism("grotto_drum","drum",Vector2(-480,934),["rhythm","handle"])
	drum.beats = 3
	prize(drum,"puzzle/grotto_drum")
	var growth := mechanism("grotto_growth","bramble",Vector2(-508,984),[],Vector2(132,26))
	growth.follows = true
	growth.requires.append(NodePath("../grotto_drum"))
	var dive := Passage.new()
	dive.id = "isle_water"
	dive.look = "basin"
	dive.accepts = PackedStringArray(["swim","fly","dive","wade"])
	dive.style = "dive"
	dive.exit = Vector2(332,-132)
	dive.position = Vector2(-102,1334)
	$Depth.add_child(dive)
	# Three wicks at the shrine, lit in the order the old hymn went: middle, left, right.
	var mid := mechanism("wick_middle","lamp",Vector2(-300,-992),["any"])
	var west := mechanism("wick_west","lamp",Vector2(-372,-1016),["any"])
	var east := mechanism("wick_east","lamp",Vector2(-228,-1016),["any"])
	west.requires.append(NodePath("../wick_middle"))
	east.requires.append(NodePath("../wick_west"))
	prize(east,"puzzle/shrine_lamps",10)
	prize(mechanism("mill_coil","coil",Vector2(352,-1398),["power"]),"puzzle/mill_coil",8)
	prize(mechanism("bear_eye","eye",Vector2(-1984,84),["light","reveal","commune"]),"puzzle/bear_eye",8)
	span_lever = mechanism("span_lever","lever",Vector2(604,-338),["any"])
	span_lever.solved_changed.connect(func(on):
		if on:
			mend()
			notify("The old span settles back into place"))

# The broken bridge: whoever reaches its far end can mend it for good.
func span():
	var row: Array = content.city.span
	if row.is_empty():return
	var dir := Vector2(row[2],row[3])
	span_view = Node2D.new()
	span_view.position = Vector2(row[0],row[1])
	span_view.rotation = dir.angle()
	span_view.z_index = -1
	add_child(span_view)
	span_view.draw.connect(draw_span.bind(float(row[4])))
	span_body = StaticBody2D.new()
	span_body.collision_layer = 2
	span_body.position = span_view.position
	span_body.rotation = span_view.rotation
	var box := RectangleShape2D.new()
	box.size = Vector2(46,row[4]*2.0+24)
	content.wall(span_body,box)
	add_child(span_body)
	if memory.flags.has("env.woods.span_lever"):mend()

func mend():
	if span_body:
		span_body.queue_free()
		span_body = null
	span_view.queue_redraw()

func draw_span(half: float):
	var whole: bool = span_body==null
	var ink := Color("241522")
	for side in [-1,1]:
		var y: float = side*(half+1)
		var reach := 92.0 if whole else 40.0
		for end in ([[-92.0,92.0]] if whole else [[-92.0,-40.0],[40.0,92.0]]):
			var run := PackedVector2Array([Vector2(end[0],y),Vector2((end[0]+end[1])*.5,y-3),Vector2(end[1],y)])
			preload("res://scripts/art/organic.gd").brush(span_view,run,ink,8)
			preload("res://scripts/art/organic.gd").brush(span_view,run,Color("a0805c"),4)
	var u := -90.0
	var k := 0
	while u<88:
		if whole or absf(u+7)>44:
			var plank := PackedVector2Array([Vector2(u+1,-half+k%3),Vector2(u+13,-half-(k%2)*2),Vector2(u+14,half-k%3),Vector2(u+2,half+(k%2)*3)])
			span_view.draw_colored_polygon(plank,[Color("8a6a54"),Color("7c5c4c"),Color("93745a")][k%3])
			preload("res://scripts/art/organic.gd").brush(span_view,PackedVector2Array([plank[0],plank[1],plank[2],plank[3],plank[0]]),Color("5c443e"),1.6)
		u += 15
		k += 1

# ------------------------------------------------------------------ doorways
func doorways():
	for id in Town.DOORWAYS:
		var row: Array = Town.DOORWAYS[id]
		if row[1]!=region_id:continue
		var at: Vector2 = row[3]
		var awake: bool = memory.flags.has("doorway."+id)
		var door: Node2D = content.piece("post",at,false,$Depth)
		door.get_node("Art").texture = load("res://assets/nowhere/doorway%d.svg" % int(awake))
		var box: Array = JSON.parse_string(FileAccess.get_file_as_string("res://resources/world/nowhere_art.json"))["doorway%d" % int(awake)]
		door.get_node("Art").offset = Vector2(box[0],box[1])
		content.block(content.get_node("Solid"),Rect2(at.x-20,at.y-10,40,12))
		var item := spot("doorway_"+id,"doorway",at+Vector2(0,14),"Lost Doorway",44.0,86.0)
		item.picture = door

func travel_block(id: String) -> String:
	var game = get_parent()
	if not game.saved_run.is_empty():return "Not while the roots hold a run"
	if game.in_combat() or defeat>0:return "Not in a fight"
	if circuit and circuit.travel_time>0:return "Find your feet first"
	if not memory.flags.has("doorway."+id):return "That doorway has not met you"
	var region: String = Town.DOORWAYS[id][1]
	if region!=region_id and not Life.path_open(region,prefs.progression):return "No path leads there yet"
	return ""

func open_doorway(item):
	var id: String = item.key.trim_prefix("doorway_")
	if not memory.flags.has("doorway."+id):
		memory.flags["doorway."+id] = true
		item.picture.get_node("Art").texture = load("res://assets/nowhere/doorway1.svg")
		save()
		item.story = ["Lost Doorway","A doorway with nothing on either side of it.","It remembers you now."]
		speak(item)
		return
	var panel := Board.new()
	panel.title = "Lost Doorways"
	panel.progression = prefs.progression
	panel.still = not prefs.waves
	panel.rows = func():
		return Town.DOORWAYS.keys().filter(func(to):return memory.flags.has("doorway."+to)).map(func(to):
			return {"id":to,"label":Town.DOORWAYS[to][0],"note":"here" if to==id else ""})
	panel.detail = func(to):
		var row: Array = Town.DOORWAYS[to]
		var why: String = "You are standing in it" if to==id else travel_block(to)
		return {"title":row[0],"map":Life.chart(row,Rect2(-2420,-1920,4840,3600)),"lines":[why if why!="" else "The frame is warm."],"action":"Step through","enabled":why==""}
	panel.act = func(to):
		if travel_block(to)!="":return
		departing = true
		panel.close()
		var row: Array = Town.DOORWAYS[to]
		navigate.emit("region/%s/%s" % [row[1],row[2]],index)
	panel.closed.connect(func():
		sheet = null
		$Depth.process_mode = PROCESS_MODE_INHERIT
		player.hold_actions())
	sheet = panel
	player.hold_actions()
	$Depth.process_mode = PROCESS_MODE_DISABLED
	$Overlay.add_child(panel)

# ------------------------------------------------------------------ monsters
func watch(at: Vector2):
	var done := cleared()
	for id in Data.ENCOUNTERS:
		if done.has(id):continue
		var row: Array = Data.ENCOUNTERS[id]
		if id=="hollow" and memory.flags.has("wilds.hollow"):continue
		var d := at.distance_to(row[0])
		if not zones.has(id):
			if d<WAKE:rouse(id,row)
			continue
		var live: Array = zones[id].filter(func(foe):return is_instance_valid(foe) and foe.f.health.hp>0)
		if live.is_empty():
			done[id] = true
			zones.erase(id)
			quelled(id)
		elif d>SLEEP and live.all(func(foe):return foe.f.health.hp==foe.f.health.maximum and foe.position.distance_to(foe.home)<60):
			for foe in zones[id]:
				if is_instance_valid(foe):
					fighters.erase(foe.f)
					foe.queue_free()
			zones.erase(id)

func rouse(id: String,row: Array):
	var band := []
	for i in row[1].size():
		var one: Array = row[1][i]
		var at: Vector2 = row[0]+Vector2(one[1],one[2])
		var foe = Bestiary.spawn(self,one[0],at,i in row[2])
		if i==0:foe.reward_id = "woods_"+id
		band.append(foe)
	zones[id] = band

func quelled(id: String):
	if id=="hollow":
		memory.flags["wilds.hollow"] = true
		var state = prefs.progression
		state.discover("woods.hollow_stag")
		state.award_star("mini/hollow_stag")
		state.credit("env/woods/hollow_stag",30)
		notify("The Hollow Stag is at rest")
		save()
	elif Data.CANDLES.has(id):
		notify("The lamp stone is quiet now")

# ------------------------------------------------------------------ errands
func flag(key: String) -> bool:
	return memory.flags.has(key)

func state_of(quest: String) -> String:
	if flag("wq."+quest+".done"):return "done"
	return "taken" if flag("wq."+quest+".taken") else "new"

func roots_won(id: String) -> bool:
	return Difficulty.ORDER.any(func(t):return prefs.progression.stars.has("dungeon/%s/%s" % [id,t]))

func ready(quest: String) -> bool:
	match quest:
		"something_roots":return roots_won("overgrown_conservatory") and flag("wq.something_roots.second")
		"hunt":return flag("wilds.hollow")
		"names":return Data.NAME_TREES.keys().all(func(id):return flag("name."+id))
		"candles":return Data.CANDLES.keys().all(func(id):return flag("candle."+id))
		"wheel":return flag("wchest.cog")
	return false

func talk(item):
	var id: String = item.key
	var name: String = Data.FOLK[id][0]
	var words: Dictionary = Data.LINES[id]
	var say := func(lines: Array):
		item.story = [name]+lines
		speak(item)
	if not flag("said.woods."+id):
		memory.flags["said.woods."+id] = true
		save()
		say.call(words.greet)
		return
	# News first, then anything new to ask, then a reminder of what is still open.
	var mine: Array = Data.QUESTS.keys().filter(func(q):return Data.QUESTS[q].giver==id and state_of(q)!="done")
	for quest in mine:
		if state_of(quest)!="taken":continue
		if quest=="something_roots" and not flag("wq.something_roots.second"):
			if not roots_won("rotten_roots"):continue
			memory.flags["wq.something_roots.second"] = true
			learn("glove")
			save()
			say.call(words["something_roots.second"])
			return
		if not ready(quest):continue
		var row: Dictionary = Data.QUESTS[quest]
		memory.flags["wq."+quest+".done"] = true
		var state = prefs.progression
		state.award_star("quest/"+quest)
		state.credit("env/woods/quest_"+quest,row.scraps)
		if quest=="something_roots":learn("afternoons")
		save()
		say.call(words[quest+".thanks"])
		return
	for quest in mine:
		if state_of(quest)!="new" or (quest=="hunt" and state_of("something_roots")=="new"):continue
		memory.flags["wq."+quest+".taken"] = true
		prefs.progression.toast("Errand: "+Data.QUESTS[quest].title)
		save()
		say.call(words[quest+".offer"])
		return
	for quest in mine:
		if state_of(quest)!="taken":continue
		say.call(words["something_roots.wait2" if quest=="something_roots" and flag("wq.something_roots.second") else quest+".wait"])
		return
	say.call(words.done)

# A scrap of the Fading, kept for the Archive's reading desk.
func learn(id: String):
	preload("res://scripts/world/town.gd").learn(id,prefs.progression,memory)

# ------------------------------------------------------------------ use
func gone(item) -> bool:
	match item.kind:
		"chest":return flag("wchest."+item.key)
		"candle":return flag("candle."+item.key) or state_of("candles")=="new"
		"name":return state_of("names")=="new"
	return false

func speak(site):
	if site.story.is_empty():return
	player.locked = true
	bubble.open(site,prefs,site if site.resident else player.profile)

func guarded(encounter: String) -> bool:
	return encounter!="" and not cleared().has(encounter)

func use(item):
	match item.kind:
		"note":speak(item)
		"rest":
			player.fighter.health.hp = player.fighter.health.maximum
			memory.set_meta("woods_rest","camp")
			speak(item)
		"folk":talk(item)
		"doorway":open_doorway(item)
		"chest":
			var row: Array = Data.CHESTS[item.key]
			if guarded(row[2]):
				notify("Something is still watching it")
				return
			memory.flags["wchest."+item.key] = true
			content.dress(chests[item.key].get_node("Art"),"chest_open")
			audio.play_cue("punch")
			if prefs.progression.credit("env/woods/chest_"+item.key,row[1]):notify("+%d Scraps" % row[1])
			if item.key=="cog":
				learn("cog")
				notify("A heavy iron cog, and %d Scraps" % row[1])
			save()
		"secret":
			var row: Array = Data.SECRETS[item.key]
			var star: String = "secret/"+str(item.key)
			if memory.discover("woods."+item.key):
				prefs.progression.discover("woods."+item.key)
				prefs.progression.event(prefs.progression.Data.HEROES[index],"explore")
				prefs.progression.award_star(star)
				if row[4]!="":learn(row[4])
				save()
			speak(item)
		"name":
			var tree: Array = Data.NAME_TREES[item.key]
			if not flag("name."+item.key):
				memory.flags["name."+item.key] = true
				audio.play_cue("glob")
				save()
			item.story = ["Name tree","The cuts are shallow and closing.","You read it aloud: "+tree[1]+"."]
			speak(item)
		"candle":
			if guarded(item.key):
				notify("Too much is prowling here to light it")
				return
			memory.flags["candle."+item.key] = true
			content.dress(flames[item.key].get_node("Art"),"lampstone_lit")
			audio.play_cue("pop_bomb")
			notify("The wick catches")
			save()
		"descent":descend_at(item)

# ------------------------------------------------------------------ descents
func descend_at(item):
	dungeon_id = item.key
	if not Dungeons.implemented(dungeon_id):
		item.story = [DESCENTS[dungeon_id][1],"The way down is still knotted shut."]
		speak(item)
		return
	if dungeon_id=="rotten_roots" and not prefs.progression.access("roots").open:
		item.story = ["Rotten Roots","The roots are too tight for you as you are. Grow a little stronger first."]
		speak(item)
		return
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
	if e.is_action_pressed("back") or (choose and prefs.progression.tier_open(id,dungeon_id)):
		picking_tier = false
		if choose:
			$Depth.process_mode = PROCESS_MODE_INHERIT
			descend(id)
		else:tier_closing = true

func descend(tier := "standard"):
	if not prefs.progression.tier_open(tier,dungeon_id):return
	var Run = preload("res://scripts/dungeon/run.gd")
	var visit = Run.create(index,randi(),tier,dungeon_id)
	if visit==null:visit = Run.create(index,0,tier,dungeon_id)
	if visit==null:
		notify("The way will not open")
		return
	departing = true
	descending = true
	player.locked = true
	player.peaceful = true
	player.stride = Vector2.ZERO
	prefs.visit = visit
	get_parent().underground.cue("wood")
	player.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(player,"position",player.position+Vector2(0,-30),.34)
	tw.parallel().tween_property(player,"modulate:a",0.0,.34)
	tw.tween_callback(func():navigate.emit("dungeon",index))

# ------------------------------------------------------------------ map
func district() -> String:
	var at: Vector2 = player.position
	for row in DISTRICTS:
		if at.distance_to(row[1])<row[2]:return row[0]
	return "The Deep Woods"

func landmark(_id: String) -> Vector2:
	return player.position

# Only places walked up to are named; secrets stay off until found.
func map_pins(atlas):
	var pins := {}
	for id in PINS:
		if memory.pins.has("woods."+id):pins[id] = [PINS[id][2],PINS[id][0],PINS[id][1]]
	for id in DESCENTS:
		if memory.pins.has("woods."+id):pins[id] = [DESCENTS[id][0],"cave",DESCENTS[id][1]]
	for id in Data.FOLK:
		if flag("said.woods."+id):pins["folk_"+id] = [Data.FOLK[id][1],"land",Data.FOLK[id][0]]
	for id in Data.SECRETS:
		if memory.seen.has("woods."+id):pins["secret_"+id] = [Data.SECRETS[id][0],"secret",Data.SECRETS[id][2]]
	for id in Town.DOORWAYS:
		if Town.DOORWAYS[id][1]==region_id and flag("doorway."+id):pins["door_"+id] = [Town.DOORWAYS[id][3],"cut",Town.DOORWAYS[id][0]]
	atlas.pins = pins
	atlas.legend = {"house":"Camp","cave":"Descent","cut":"Doorway","land":"Landmark","secret":"Secret","seal":"Sealed"}
	atlas.here = district()

# ------------------------------------------------------------------ play
func _process(dt):
	super(dt)
	if stopped or picking_tier:
		hint.wanted = false
		return
	if descending:
		player.locked = true
		hint.wanted = false
		return
	if sheet:
		hint.wanted = false
		player.locked = true
		return
	if not bubble.active:duration -= dt
	var at: Vector2 = player.position
	var camp := at.distance_to(CAMP)<CAMP_REACH
	wild = not camp
	player.peaceful = camp
	player.shallow = false
	content.animate(dt,at,view_rect(),prefs.waves)
	watch(at)
	for id in PINS:
		if at.distance_squared_to(PINS[id][2])<108900:memory.pins["woods."+id] = true
	for id in DESCENTS:
		if at.distance_squared_to(DESCENTS[id][0])<108900:memory.pins["woods."+id] = true
	if circuit.travel_time<=0:player.locked = bubble.active
	focus = null
	var best := INF
	for item in spots:
		if gone(item):continue
		var d := at.distance_to(item.position)
		if d<item.reach and d<best:
			best = d
			focus = item
	if bubble.active:
		hint.wanted = false
	elif focus:
		hint.wanted = true
		var point: Vector2 = focus.get_global_transform_with_canvas().origin
		hint.position = point-Vector2(0,clampf(focus.height,40,96)+sin(time*4)*2)
		hint.position.y = maxf(18,hint.position.y)
	elif circuit.focus:
		hint.wanted = true

func respawn():
	var rest: String = memory.get_meta("woods_rest","camp")
	navigate.emit("region/discarded_woods/"+rest,index)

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
		if focus:
			use(focus)
			get_viewport().set_input_as_handled()
			return
		if circuit and circuit.interact():
			get_viewport().set_input_as_handled()
			return
	super(e)
