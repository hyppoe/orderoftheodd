extends Node
# Brings Nowhere to life on top of the city host: residents and what they say, errands,
# restorations as they look, shops and boards, the lost doorways and the decorations.

const Data = preload("res://resources/world/town_data.gd")
const Town = preload("res://scripts/world/town.gd")
const Notes = preload("res://resources/world/nowhere_notes.gd")
const Regions = preload("res://resources/world/regions.gd")
const Stars = preload("res://resources/progression/stars.gd")
const Accomplishments = preload("res://resources/progression/accomplishments.gd")
const Board = preload("res://scripts/menus/town_panel.gd")
const Decorator = preload("res://scripts/world/decorator.gd")

# Errand things out in the streets.
const LAMPS := {"moon":Vector2(-62,-560),"bell":Vector2(66,-664),"star":Vector2(-60,-744)}
const KEY_AT := Vector2(1642,556)
const ROPE := Vector2(-352,-818)
const HATCH := Vector2(-704,-826)
# How long the back way stays open after the rope is pulled.
const AJAR := 6.0
const BRIDGES := [Vector2(-1185,-50),Vector2(1150,62),Vector2(1545,462),Vector2(1072,-700),Vector2(-1135,-905)]
const HUMMING := Vector2(-1135,-905)
# Wheel, the spouts it turns over.
const VALVES := [[Vector2(712,1072),[0,1]],[Vector2(800,1094),[1,2]],[Vector2(892,1070),[1]]]
const SPOUTS := [Vector2(682,990),Vector2(788,930),Vector2(898,992)]
const BEDS := [Vector2(736,1008),Vector2(808,966),Vector2(868,1014)]
const DRILL_SECONDS := 8.0
# Where restoration shows: the building's door, and lamp posts that come with it.
const FRONTS := {"inn":Vector2(776,-639),"archive":Vector2(-612,-849)}
const FRONT_LAMPS := {"inn":[Vector2(664,-612),Vector2(896,-614)],"archive":[Vector2(-690,-842),Vector2(-520,-838)]}

var room
var memory
var progression
var folk := {}
var after := Callable()
var lamps := 0
var spouts := [false,false,false]
var hits := {}
var ajar := 0.0
var clock := 0.0
var decor: Array = []
var things := {}

func setup(host):
	room = host
	memory = room.memory
	progression = room.prefs.progression
	Town.sync(progression,memory)
	residents()
	if room.indoors:furnish()
	else:streets()
	arrange()
	chests()

func content():
	return room.content

func piece(name: String,at: Vector2,parent: Node = null) -> Node2D:
	return room.content.piece(name,at,false,parent if parent else room.get_node("Depth"))

func active(id: String) -> bool:
	return Town.quest(id,memory)=="active" and not Town.ready(id,memory)

func finished(id: String) -> bool:
	return Town.quest(id,memory)=="done"

func save():
	room.get_parent().request_save()

# ------------------------------------------------------------------ residents
# The round a resident keeps just now: [place, points], or nothing when they are not about.
func round_of(id: String) -> Array:
	var found := []
	for row in Data.ROUNDS[id]:
		var need: String = row[0]
		if need=="" or (Data.PROJECTS.has(need) and Town.restored(need,memory)) or (Data.QUESTS.has(need) and finished(need)):
			found = [row[1],row[2]]
	return found

func residents():
	var here: String = "in_"+room.inside if room.indoors else ""
	for id in Data.CAST:
		var row := round_of(id)
		if row.is_empty() or row[0]!=here:continue
		add_resident(id,row[1])

func add_resident(id: String,points: Array):
	var who: Dictionary = Data.CAST[id]
	var node: Node2D
	if who.has("old"):
		node = preload("res://scripts/region/resident.gd").new()
		room.get_node("Depth").add_child(node)
		node.setup(id,who.old,points[0],1.0)
	else:
		node = preload("res://scripts/world/townsfolk.gd").new()
		room.get_node("Depth").add_child(node)
		node.setup(id,points,room.content)
	folk[id] = node
	var spot = room.spot(id,"folk",points[0]+Vector2(0,10),who.name,46.0,66.0)
	spot.resident = true
	spot.pitch = who.pitch
	things[id] = spot

func say(spot,speaker: String,lines: Array,then := Callable()):
	if lines.is_empty():
		if then.is_valid():then.call()
		return
	spot.story = [speaker]+lines
	after = then
	room.speak(spot)

# A line that is said only once.
func once(key: String) -> bool:
	if memory.flags.has("said."+key):return false
	memory.flags["said."+key] = true
	save()
	return true

# Restoration and shape remarks, shared by every resident; empty when there is nothing new.
func remark(id: String) -> Array:
	var words: Dictionary = Data.WORDS.get(id,{})
	for key in words:
		if not key.begins_with("after."):continue
		var what: String = key.trim_prefix("after.")
		var happened: bool = Town.restored(what,memory) if Data.PROJECTS.has(what) else finished(what)
		if happened and once(id+"."+what):return words[key]
	var hero: String = progression.Data.HEROES[room.index]
	if words.has("form."+hero) and once(id+"."+hero):return words["form."+hero]
	return []

func talk(spot):
	var id: String = spot.key
	var speaker: String = Data.CAST[id].name
	var words: Dictionary = Data.WORDS[id]
	var service := service_of(id)
	if once(id+".first"):
		say(spot,speaker,words.first,service)
		return
	for errand in Data.QUESTS:
		var quest: Dictionary = Data.QUESTS[errand]
		if quest.giver!=id or finished(errand):continue
		if Town.quest(errand,memory)=="new":
			Town.accept(errand,memory)
			save()
			progression.toast("Errand: "+quest.title)
			say(spot,speaker,quest.offer,errand_begun.bind(errand))
		elif Town.ready(errand,memory):
			Town.complete(errand,progression,memory)
			save()
			say(spot,speaker,quest.thanks)
		else:say(spot,speaker,quest.wait,service)
		return
	# A first forgotten name, once the town has been helped a little.
	if id=="posy" and Town.finished(memory)>=2 and not memory.flags.has("lore.name"):
		Town.learn("name",progression,memory)
		save()
		say(spot,speaker,["Would you tell... the roof one. Little. Very good with leaks.","...Their name. I had it a moment ago. I've had it for years.","Tack. Tack! How silly. Forget I said anything."])
		return
	if id=="index" and Town.restored("archive",memory) and not memory.flags.has("lore.catalogue"):
		Town.learn("catalogue",progression,memory)
		save()
		say(spot,speaker,["I was filing an old card and it stopped me.","\"A paper bag opens the door.\" The ink is older than the door."])
		return
	var line := remark(id)
	if line.is_empty():
		var key := "talk."+id
		var turn: int = memory.conversations.get(key,0)
		memory.conversations[key] = turn+1
		line = words.talk[turn%words.talk.size()]
	say(spot,speaker,line,service)

# Residents who also run something open it after speaking.
func service_of(id: String) -> Callable:
	match id:
		"posy":return open_shop.bind("posy")
		"quill":return open_hall
		"pincushion":return open_loadouts
	return Callable()

func errand_begun(errand: String):
	# Some things only appear once somebody has asked for them.
	if errand in ["keys","hum"]:refresh()

func open_loadouts():
	room.get_parent().journal.open(false)

# The workshop and Odd Shop keepers: a greeting, anything new to say, then their counter.
func keeper(spot):
	var id: String = spot.key
	var name: String = Notes.GREET[id][0]
	var counter: Callable = open_shop.bind("heel") if id=="heel" else open_workshop
	if memory.discover("nowhere.met."+id):
		save()
		say(spot,name,Notes.GREET[id].slice(1))
		return
	var line := remark(id)
	if line.is_empty():counter.call()
	else:say(spot,name,line,counter)

func open_workshop():
	room.get_parent().journal.open(true)

# ------------------------------------------------------------------ rooms
func furnish():
	match room.inside:
		"home":
			piece("in_display_stand",Vector2(16,-24))
			if Town.owned("gardener_trophy",memory)>0 or not progression.accomplishments.is_empty():
				var cup := piece("deco_gardener_trophy",Vector2(16,-23))
				cup.get_node("Art").position.y = -58
				cup.scale = Vector2.ONE*.7
			room.spot("trophies","trophies",Vector2(16,2),"Trophy stand",42.0,84.0)
		"inn":
			room.spot("guestbook","guestbook",Vector2(0,26),"Guestbook",50.0,70.0)
			room.spot("inn_bed","note",Vector2(204,14),"A spare bed",56.0,70.0).story = ["Spare bed","Someone has turned the blanket down. It is exactly your size, which is difficult."]
		"archive":
			room.spot("desk","desk",Vector2(0,20),"Reading desk",56.0,70.0)

# ------------------------------------------------------------------ streets
func streets():
	for id in Data.PROJECTS:front(id)
	doorways()
	if not finished("overdue"):
		things.hatch = piece("quest_hatch",HATCH)
		room.spot("hatch","hatch",HATCH+Vector2(0,10),"A back way",42.0,56.0)
		piece("quest_rope",ROPE)
		room.spot("rope","rope",ROPE+Vector2(10,10),"Bell rope",40.0,72.0)
	for charm in LAMPS:
		things["lamp_"+charm] = piece("quest_lamp_%s0" % charm,LAMPS[charm])
		room.spot("lamp_"+charm,"lamp",LAMPS[charm]+Vector2(0,10),"",36.0,78.0)
	for i in VALVES.size():
		piece("quest_valve",VALVES[i][0])
		room.spot("valve%d" % i,"valve",VALVES[i][0]+Vector2(0,10),"",34.0,46.0)
	for i in 3:
		things["bed%d" % i] = piece("quest_bed0",BEDS[i])
		things["spout%d" % i] = piece("quest_spout0",SPOUTS[i])
	things.key = piece("quest_key",KEY_AT)
	room.spot("key","key",KEY_AT+Vector2(0,8),"",36.0,40.0)
	for i in BRIDGES.size():room.spot("bridge%d" % i,"bridge",BRIDGES[i],"",30.0,40.0)
	for enemy in room.enemies:enemy.f.health.hurt.connect(struck.bind(enemy))
	refresh()

# A building looks neglected until it is restored, then dressed for company.
func front(id: String):
	var at: Vector2 = FRONTS[id]
	if not Town.restored(id,memory):
		piece("boards",at+Vector2(0,1))
		piece("rubble",at+Vector2(-86,26))
		piece("rubble",at+Vector2(94,22))
		return
	var swag := piece("bunting",at+Vector2(0,1))
	swag.get_node("Art").position.y = -76
	for side in [-64,66]:piece("window_box",at+Vector2(side,10))
	for post in FRONT_LAMPS[id]:
		piece("lamppost",post)
		room.content.block(room.content.get_node("Solid"),Rect2(post.x-7,post.y-10,14,10))

# Set pictures to match the errands; spots that are not wanted are skipped by the host.
func refresh():
	if room.indoors:return
	things.key.visible = active("keys")
	var lit: bool = Town.ready("lamps",memory) or finished("lamps")
	var order := ["moon","bell","star"]
	for i in 3:
		var on: bool = lit or i<lamps
		room.content.dress(things["lamp_"+order[i]].get_node("Art"),"quest_lamp_%s%d" % [order[i],int(on)])
	var watered: bool = Town.ready("water",memory) or finished("water")
	for i in 3:
		var flowing: bool = watered or spouts[i]
		room.content.dress(things["spout%d" % i].get_node("Art"),"quest_spout%d" % int(flowing))
		room.content.dress(things["bed%d" % i].get_node("Art"),"quest_bed%d" % int(watered))

func gone(item) -> bool:
	match item.kind:
		"key":return not active("keys")
		"bridge":return not active("hum")
		"hatch","rope":return finished("overdue")
	return false

# ------------------------------------------------------------------ doorways
func doorways():
	for id in Data.DOORWAYS:
		var row: Array = Data.DOORWAYS[id]
		if row[1]!=room.region_id:continue
		var at: Vector2 = row[3]
		var awake: bool = memory.flags.has("doorway."+id)
		# The south doorway is the city's own landmark; the others are smaller stones.
		if id!="south":
			things["door_"+id] = piece("doorway%d" % int(awake),at)
			room.content.block(room.content.get_node("Solid"),Rect2(at.x-30,at.y-12,60,14))
		elif awake:light(at)
		room.spot("doorway_"+id,"doorway",at+Vector2(0,20),"Lost Doorway",44.0,80.0)

func light(at: Vector2):
	var glow := piece("glow",at+Vector2(0,1))
	glow.get_node("Art").position.y = -52
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.get_node("Art").material = add
	glow.modulate = Color(.72,.66,1.0,.7)

# Why travelling is not possible right now; empty when it is.
func travel_block(id: String) -> String:
	var game = room.get_parent()
	if room.dungeon or not game.saved_run.is_empty():return "Not while the roots hold a run"
	if room.wild or game.in_combat() or room.defeat>0:return "Not in a fight"
	if room.player.shallow or (room.circuit and room.circuit.travel_time>0):return "Find your feet first"
	if not memory.flags.has("doorway."+id):return "That doorway has not met you"
	var region: String = Data.DOORWAYS[id][1]
	if region!=room.region_id and not path_open(region,progression):return "No path leads there yet"
	return ""

# The chart a doorway's far side is marked on.
static func chart(row: Array,city_bounds: Rect2) -> Array:
	if row[1]=="discarded_woods":
		var b: Array = JSON.parse_string(FileAccess.get_file_as_string("res://resources/world/wilds_layout.json")).bounds
		return [row[3],Rect2(b[0],b[1],b[2],b[3]),load("res://assets/wilds/map.svg")]
	return [row[3],city_bounds if row[1]=="nowhere" else Rect2(-2420,-1920,4840,3600)]

# A doorway never skips the way into a region: it must exist, be found and be earned.
static func path_open(region: String,progression) -> bool:
	return Regions.built(region) and progression.facts.has("region."+region) and progression.star_count()>=Regions.REGIONS[region].stars

func travel(id: String):
	if travel_block(id)!="":return
	var row: Array = Data.DOORWAYS[id]
	room.departing = true
	close_sheet()
	room.navigate.emit("region/%s/%s" % [row[1],row[2]],room.index)

func open_doorway(id: String,spot):
	if not memory.flags.has("doorway."+id):
		memory.flags["doorway."+id] = true
		save()
		if id!="south":room.content.dress(things["door_"+id].get_node("Art"),"doorway1")
		else:light(Data.DOORWAYS[id][3])
		var lines: Array = Notes.LORE.lost_doorway.slice(1) if id=="south" else ["A doorway with nothing on either side of it."]
		say(spot,"Lost Doorway",lines+["It remembers you now."])
		return
	var here := func(to):return to==id
	open_panel("Lost Doorways",
		func():
			return Data.DOORWAYS.keys().filter(func(to):return memory.flags.has("doorway."+to)).map(func(to):
				return {"id":to,"label":Data.DOORWAYS[to][0],"note":"here" if here.call(to) else ""}),
		func(to):
			var row: Array = Data.DOORWAYS[to]
			var why: String = "You are standing in it" if here.call(to) else travel_block(to)
			return {"title":row[0],"map":chart(row,room.city_bounds),"lines":[why if why!="" else "The frame is warm."],"action":"Step through","enabled":why==""},
		travel)

# ------------------------------------------------------------------ panels
func open_panel(title: String,rows: Callable,detail: Callable,act: Callable):
	if room.sheet:return
	var panel := Board.new()
	panel.title = title
	panel.rows = rows
	panel.detail = detail
	panel.act = act
	panel.progression = progression
	panel.still = not room.prefs.waves
	panel.closed.connect(release)
	room.sheet = panel
	room.player.hold_actions()
	room.get_node("Depth").process_mode = PROCESS_MODE_DISABLED
	room.get_node("Overlay").add_child(panel)

func close_sheet():
	if room.sheet is Board:room.sheet.close()

func release():
	room.sheet = null
	room.get_node("Depth").process_mode = PROCESS_MODE_INHERIT
	room.player.hold_actions()

func open_shop(seller: String):
	open_panel("The Odd Shop" if seller=="heel" else "Posy's Barrow",
		func():
			return Data.DECOR.keys().filter(func(id):return Data.DECOR[id][3]==seller).map(func(id):
				return {"id":id,"label":Data.DECOR[id][0],"note":"%d" % Data.DECOR[id][2]+(" / own %d" % Town.owned(id,memory) if Town.owned(id,memory) else "")}),
		func(id):
			var row: Array = Data.DECOR[id]
			var have := Town.owned(id,memory)
			var full := have>=Data.MOST
			var places := {"in":"indoors","out":"outdoors","any":"indoors or out","wall":"a wall at home"}
			return {"title":row[0],"art":content().texture(row[7]),"lines":[row[1],"%s, %s, owned %d" % [row[6],places[row[5]],have]],
				"action":"Enough of these" if full else "Buy for %d" % row[2],"enabled":not full and progression.scraps>=row[2]},
		func(id):
			if Town.buy(id,seller,progression,memory):
				room.audio.play_cue("punch")
				save())

func open_hall():
	open_panel("Town Hall",
		func():
			var list := []
			for id in Data.PROJECTS:
				list.append({"id":"p."+id,"label":Data.PROJECTS[id].name,"note":"open" if Town.restored(id,memory) else ("ready" if Town.ready_to_restore(id,progression,memory) else "waiting")})
			for id in Data.QUESTS:
				var state := Town.quest(id,memory)
				if state=="new":continue
				list.append({"id":"q."+id,"label":Data.QUESTS[id].title,"note":"done" if state=="done" else ("report" if Town.ready(id,memory) else "errand")})
			for id in Data.LATER:list.append({"id":"l."+id,"label":Data.LATER[id][0],"note":"later","open":false})
			for id in Data.CAST:
				var about := round_of(id)
				if about.is_empty() or not memory.flags.has("said."+id+".first"):continue
				list.append({"id":"r."+id,"label":Data.CAST[id].name,"note":"resident"})
			return list,
		hall_detail,
		func(key):
			var id: String = key.trim_prefix("p.")
			if key.begins_with("p.") and Town.restore(id,progression,memory):
				room.audio.play_cue("punch")
				save())

func hall_detail(key: String) -> Dictionary:
	var id := key.substr(2)
	match key.left(2):
		"p.":
			var project: Dictionary = Data.PROJECTS[id]
			var lines := [project.words]
			if Town.restored(id,memory):
				lines.append("Restored. %s keeps it now." % Data.CAST[project.resident].name)
				return {"title":project.name,"art":content().texture(id),"lines":lines}
			for row in Town.needs(id,progression,memory):lines.append(("Have:  " if row[1] else "Need:  ")+row[0])
			return {"title":project.name,"art":content().texture(id),"lines":lines,"action":"Restore","enabled":Town.ready_to_restore(id,progression,memory)}
		"q.":
			var quest: Dictionary = Data.QUESTS[id]
			var who: String = Data.CAST[quest.giver].name if quest.giver!="" else "Index"
			var line := "Done." if Town.quest(id,memory)=="done" else ("Tell %s." % who if Town.ready(id,memory) else "")
			if line=="":
				line = "Pull the bell rope behind the Archive, then reach the back way before it shuts." if id=="overdue" else quest.wait[0]
			return {"title":quest.title,"lines":["For "+who+".",line]}
		"l.":
			return {"title":Data.LATER[id][0],"art":content().texture(id),"lines":[Data.LATER[id][1]]}
	var about := round_of(id)
	var where: String = "Out in the streets" if about[0]=="" else "In "+room.NAMES[about[0].trim_prefix("in_")]
	return {"title":Data.CAST[id].name,"lines":[Data.CAST[id].role,where]}

func roots_clears() -> int:
	return progression.tier_clears.keys().filter(func(k):return not "/" in k).size()

func open_trophies():
	open_panel("Trophies",
		func():
			var list := [{"id":"stars","label":"Stars kept","note":str(progression.star_count())}]
			list.append({"id":"clears","label":"Rotten Roots","note":"%d of 5" % roots_clears()})
			list.append({"id":"errands","label":"Errands run","note":"%d of %d" % [Town.finished(memory),Data.QUESTS.size()]})
			for id in Accomplishments.ITEMS:
				var row: Array = Accomplishments.ITEMS[id]
				var got: bool = progression.accomplishments.get(id,0)>=row[3]
				list.append({"id":id,"label":row[0],"note":"kept" if got else "","open":got})
			return list,
		func(id):
			if id=="stars":return {"title":"Stars","art":load("res://assets/illustrated/odd_star.svg"),"lines":["%d of %d in all the Odd." % [progression.star_count(),Stars.TOTAL]]}
			if id=="clears":return {"title":"Rotten Roots","art":content().texture("deco_gardener_trophy"),"lines":["First clears kept: %d." % roots_clears()]}
			if id=="errands":return {"title":"Errands","lines":["Small things put right around town."]}
			var row: Array = Accomplishments.ITEMS[id]
			var got: bool = progression.accomplishments.get(id,0)>=row[3]
			var art = load("res://assets/illustrated/kept_"+id+".svg") if got else null
			return {"title":row[0],"art":art,"lines":[row[1],"Kept." if got else "Not yet."]},
		func(_id):pass)

func open_desk():
	open_panel("Reading desk",
		func():
			return Data.LORE.keys().filter(func(id):return memory.flags.has("lore."+id)).map(func(id):return {"id":id,"label":Data.LORE[id][0],"note":""}),
		func(id):return {"title":Data.LORE[id][0],"art":content().texture("in_shelf"),"lines":[Data.LORE[id][1]]},
		func(_id):pass)

# ------------------------------------------------------------------ decorating
func chests():
	for at in Data.CHESTS["home" if room.indoors else "city"]:
		if room.indoors and room.inside!="home":continue
		var box := piece("in_crate_stack",at)
		box.scale = Vector2.ONE*.55
		room.spot("decorate","decorate",at+Vector2(0,10),"Decorate",40.0,52.0)

# Every spot somebody must be able to stand at, for the decorator.
func keep_clear() -> Array:
	var points := [room.player.position]
	for spot in room.spots:
		if not gone(spot):points.append(spot.position)
	for marker in room.content.get_node("Arrivals").get_children():points.append(marker.position)
	for way in room.content.exits():points.append(way.position)
	for node in folk.values():points.append(node.position)
	if room.indoors:points.append_array([Vector2(0,120),Vector2(0,150),Vector2(0,100)])
	return points

func decor_bodies() -> Array[RID]:
	var found: Array[RID] = []
	for entry in decor:
		if entry[1]:found.append(entry[1].get_rid())
	return found

func dress(sprite: Sprite2D,id: String,flip: bool):
	var name: String = Data.DECOR[id][7]
	room.content.dress(sprite,name,flip)
	sprite.position = Vector2.ZERO

# Rebuild what is standing from the saved arrangement.
func arrange():
	for entry in decor:
		entry[0].queue_free()
		if entry[1]:entry[1].free()
	decor.clear()
	var area := "home" if room.indoors else "city"
	if room.indoors and room.inside!="home":return
	for item in memory.town.placed:
		if not Data.DECOR.has(item.id) or not Data.ZONES.has(item.zone) or Data.ZONES[item.zone][0]!=area:continue
		var at := Vector2(item.x,item.y)
		var wall: bool = Data.ZONES[item.zone][2]=="wall"
		var node: Node2D = room.content.piece(Data.DECOR[item.id][7],at,item.flip,room.content.ground if wall else room.get_node("Depth"))
		var body: StaticBody2D = null
		if not wall:
			body = StaticBody2D.new()
			body.collision_layer = 2
			body.collision_mask = 0
			room.content.block(body,Decorator.footprint(item.id,at))
			room.add_child(body)
		decor.append([node,body])

func decorate(at: Vector2):
	if room.sheet:return
	var start := at
	for zone in Data.ZONES:
		var row: Array = Data.ZONES[zone]
		if row[0]==("home" if room.indoors else "city") and row[2]=="floor":
			if start==at or row[1].get_center().distance_to(at)<start.distance_to(at):start = row[1].get_center()
	var tool := Decorator.new()
	room.sheet = tool
	room.player.hold_actions()
	room.get_node("Depth").process_mode = PROCESS_MODE_DISABLED
	room.add_child(tool)
	tool.setup(self,start)

func stop_decorating():
	var tool = room.sheet
	release()
	tool.queue_free()
	room.player.get_node("Camera").position = Vector2(0,-room.gaze)
	save()

# ------------------------------------------------------------------ errands
func struck(_amount,_impulse,enemy):
	if not active("drill"):return
	var now := clock
	if hits.is_empty() or now-hits.values().min()>DRILL_SECONDS:hits.clear()
	hits[enemy.get_instance_id()] = now
	if hits.size()>=room.enemies.size():
		hits.clear()
		Town.set_ready("drill",memory)
		save()
		room.notify("All four! Tell the Sergeant.")

# Handles the things this town added; false leaves it to the city host.
func use(spot) -> bool:
	match spot.kind:
		"folk":talk(spot)
		"keeper":keeper(spot)
		"ledger":open_hall()
		"trophies":open_trophies()
		"desk":open_desk()
		"decorate":decorate(spot.position)
		"doorway":open_doorway(spot.key.trim_prefix("doorway_"),spot)
		"guestbook":
			Town.learn("photograph",progression,memory)
			save()
			say(spot,"Guestbook",["A photograph is tucked between two pages: the square in winter.","Past the fountain stands a tall blue house. There is no house there. There never was."])
		"lamp":lamp(spot)
		"valve":valve(spot)
		"key":
			Town.set_ready("keys",memory)
			save()
			refresh()
			say(spot,"Key",["A warm brass key with a button tied to it."])
		"bridge":listen(spot)
		"rope":
			ajar = AJAR
			room.audio.play_cue("punch")
			room.notify("Something lifts, round the other side. Not for long.")
		"hatch":hatch(spot)
		_:return false
	return true

func lamp(spot):
	if finished("lamps") or Town.ready("lamps",memory):
		say(spot,"Lamp",["It burns evenly, pleased with itself."])
		return
	if Town.quest("lamps",memory)=="new":
		say(spot,"Cold lamp",["Somebody used to look after this one. A little %s hangs from its arm." % spot.key.trim_prefix("lamp_")])
		return
	if spot.key=="lamp_"+["moon","bell","star"][lamps]:
		lamps += 1
		room.audio.play_cue(["roll","punch","glob"][lamps-1])
		if lamps==3:
			Town.set_ready("lamps",memory)
			save()
			room.notify("The road lights up. Tell Orrin.")
	else:
		lamps = 0
		room.notify("Every lamp goes out")
	refresh()

func valve(spot):
	if finished("water") or Town.ready("water",memory):
		say(spot,"Wheel",["It turns easily now, and nothing needs it to."])
		return
	if not active("water"):
		say(spot,"Wheel",["Rusted shut, or sulking."])
		return
	for i in VALVES[int(spot.key.trim_prefix("valve"))][1]:spouts[i] = not spouts[i]
	room.audio.play_cue("glob")
	if spouts.all(func(on):return on):
		Town.set_ready("water",memory)
		save()
		room.notify("Water everywhere it should be. Tell Posy.")
	refresh()

func listen(spot):
	var at: Vector2 = BRIDGES[int(spot.key.trim_prefix("bridge"))]
	var far := at.distance_to(HUMMING)
	if far<1:
		Town.set_ready("hum",memory)
		Town.learn("tune",progression,memory)
		save()
		refresh()
		say(spot,"Under the bridge",["Wedged in the planks: a little box, still playing.","You know the tune. You cannot say from where. Tell Pim."])
		return
	var words := "A faint hum, far off to the north-west." if far>1400 else "A hum, plainer here. It comes from the north-west."
	say(spot,"Bridge",[words])

func hatch(spot):
	if ajar<=0:
		# Index asks through the door the first time anyone tries it.
		if once("index.door"):
			Town.accept("overdue",memory)
			save()
			say(spot,"A voice inside",["Oh, good. A visitor. The front door has swelled and I am behind it.","There is a bell rope round the far side. It lifts this hatch, briefly. I cannot reach both."])
		else:say(spot,"A voice inside",["The rope first, then this. Briskly, please."])
		return
	ajar = 0.0
	Town.accept("overdue",memory)
	Town.complete("overdue",progression,memory)
	save()
	add_resident("index",round_of("index")[1])
	things.hatch.hide()
	say(things.index,"Index",["Out. How bright. How badly filed.","I am Index. When the Archive stands straight again, come and read."])

# ------------------------------------------------------------------ each frame
func tick(dt: float):
	clock += dt
	if ajar>0:
		ajar -= dt
		if ajar<=0 and not finished("overdue"):room.notify("The hatch drops shut")
	var motion: bool = room.prefs.waves
	var talking = room.bubble.anchor if room.bubble.active else null
	var typing: bool = room.bubble.active and room.bubble.count<room.bubble.total
	for id in folk:
		var node = folk[id]
		var mine: bool = talking==things[id]
		if node.has_method("face"):
			node.live(dt,room.player.position,mine,typing,motion)
			node.queue_redraw()
		else:node.live(0.0,room.player,mine,motion)
		things[id].position = node.position+Vector2(0,10)
	if after.is_valid() and not room.bubble.active and not room.departing:
		var then := after
		after = Callable()
		then.call()
