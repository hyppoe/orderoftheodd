extends SceneTree
# Nowhere at home: residents, errands, restoration, shops, decorating, doorways and saves.
# godot --headless --path . -s tests/009c/test.gd
const Town = preload("res://scripts/world/town.gd")
const Data = preload("res://resources/world/town_data.gd")
const Codec = preload("res://scripts/save/codec.gd")
const Decorator = preload("res://scripts/world/decorator.gd")
const STEP := 20.0

var game
var fails := 0
var checks := 0

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/009c-test-"+str(OS.get_process_id()))
	root.add_child(game)
	call_deferred("run")

func ok(value,what: String):
	checks += 1
	if not value:
		fails += 1
		print("FAIL ",what)

func wait(frames: int):
	for i in frames:await process_frame

func ticks(frames: int):
	for i in frames:await physics_frame

func settle():
	await wait(3)
	while game.get_node("Wipe").busy:await wait(1)
	await wait(3)
	await ticks(3)

func arrive(screen: String,hero := 0):
	while game.get_node("Wipe").busy:await wait(1)
	game.go("region/nowhere/"+screen,hero)
	await settle()

func press(action: String):
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	await wait(2)
	var up := InputEventAction.new()
	up.action = action
	Input.parse_input_event(up)
	await wait(2)

func stand(at: Vector2):
	var player = game.current.player
	player.position = at
	player.stride = Vector2.ZERO
	await ticks(4)
	await wait(3)

func spot(key: String):
	for item in game.current.spots:
		if item.key==key:return item
	return null

# Reads through whatever is being said.
func hush():
	for i in 60:
		if not game.current.bubble.active:break
		await press("confirm")
		await wait(8)
	await wait(4)

func use(key: String,quiet := true):
	var item = spot(key)
	ok(item!=null,"spot "+key)
	if not item:return
	await stand(item.position)
	ok(game.current.focus==item,"can use "+key+" (%s)" % (game.current.focus.key if game.current.focus else "none"))
	await press("inspect")
	await wait(4)
	if quiet:await hush()

# Boards ignore input while they slide in; headless frames are too quick to count.
func beat():
	await create_timer(.45).timeout
	await wait(2)

func shut():
	if game.journal.visible:await game.journal.close()
	if game.current.sheet:
		await beat()
		await press("back")
		await beat()
	ok(game.current.sheet==null,"the board closes")

func memory():return game.prefs.memory
func state():return game.prefs.progression

func run():
	await wait(3)
	await arrive("start")
	state().scraps = 0
	await residents()
	await errands()
	await restoration()
	await shops()
	await decorating()
	await doorways()
	saves()
	print("009C checks: %d, failures: %d" % [checks,fails])
	quit(1 if fails else 0)

# ------------------------------------------------------------------
# Every errand spot, resident, doorway and doorway arrival can be walked to.
func reachable():
	var host = game.current
	var space: PhysicsDirectSpaceState2D = host.get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12
	query.shape = shape
	query.collision_mask = 2
	var origin := Vector2(300,1290)
	var seen := {Vector2i.ZERO:true}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var head := 0
	while head<queue.size():
		var here := queue[head]
		head += 1
		for by in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = here+by
			if seen.has(next):continue
			var at := origin+Vector2(next)*STEP
			if not host.city_bounds.has_point(at):continue
			query.transform = Transform2D(0,at)
			if not space.intersect_shape(query,1).is_empty():continue
			seen[next] = true
			queue.append(next)
	var near := func(at: Vector2,reach: float) -> bool:
		var cell := Vector2i(((at-origin)/STEP).round())
		var span := int(reach/STEP)+1
		for y in range(-span,span+1):
			for x in range(-span,span+1):
				var other := cell+Vector2i(x,y)
				if seen.has(other) and (origin+Vector2(other)*STEP).distance_to(at)<reach:return true
		return false
	for item in host.spots:
		if item.kind in ["folk","lamp","valve","key","bridge","hatch","rope","doorway","decorate"]:
			ok(near.call(item.position,item.reach),"%s can be reached at %s" % [item.key,item.position])
	for id in Data.DOORWAYS:
		var at: Vector2 = Data.DOORWAYS[id][3]+Vector2(0,44)
		ok(near.call(at,24),"doorway %s arrival is clear" % id)
	for id in Data.ROUNDS:
		for row in Data.ROUNDS[id]:
			if row[1]!="":continue
			for point in row[2]:ok(near.call(point,30),"%s's round at %s" % [id,point])

func residents():
	ok(Data.CAST.size()+3>=8 and Data.CAST.size()+3<=12,"a first handful of residents")
	await reachable()
	await use("bell")
	ok(memory().flags.has("said.bell.first"),"a first meeting is remembered")
	await use("bell")
	ok(int(memory().conversations.get("talk.bell",0))==1,"then ordinary talk")
	await use("posy")
	await shut()
	await arrive("in_town_hall")
	await use("quill")
	await shut()
	await arrive("in_town_hall",1)
	await use("quill")
	ok(memory().flags.has("said.quill.puddle"),"a remark for Puddle")
	await shut()
	await arrive("start",0)

func errands():
	var stars: int = state().star_count()
	# Lamps: nothing to do before asking; wrong order resets.
	await use("lamp_moon")
	ok(Town.quest("lamps",memory())=="new","a cold lamp alone starts nothing")
	await use("orrin")
	await use("orrin")
	ok(Town.quest("lamps",memory())=="active","Orrin asks")
	await use("lamp_star")
	ok(game.current.life.lamps==0,"the star is not first")
	for charm in ["moon","bell","star"]:await use("lamp_"+charm)
	ok(Town.ready("lamps",memory()),"lamps lit in order")
	await use("orrin")
	ok(Town.quest("lamps",memory())=="done" and state().star_count()==stars+1,"Orrin pays a Star")
	var scraps: int = state().scraps
	Town.complete("lamps",state(),memory())
	ok(state().scraps==scraps and state().star_count()==stars+1,"and only once")
	ok(Town.owned("paper_lantern",memory())==1,"with a lantern")
	# The key.
	await stand(game.current.life.KEY_AT)
	ok(game.current.focus==null or game.current.focus.key!="key","no key before it is asked for")
	await use("marlow")
	await use("marlow")
	await use("key")
	await use("marlow")
	ok(Town.quest("keys",memory())=="done","the key goes back")
	# The back way.
	await use("hatch")
	ok(Town.quest("overdue",memory())=="active","Index asks through the door")
	await use("rope",false)
	ok(game.current.life.ajar>0,"the rope lifts the hatch")
	await use("hatch")
	ok(Town.quest("overdue",memory())=="done" and game.current.life.folk.has("index"),"Index is out")
	# The drill: four different dummies.
	await use("pincushion")
	await shut()
	await use("pincushion",true)
	ok(Town.quest("drill",memory())=="active","the drill is set")
	await shut()
	for enemy in game.current.enemies:enemy.f.health.damage(1,Vector2.ZERO,0.0)
	ok(Town.ready("drill",memory()),"four straw soldiers")
	await use("pincushion")
	await shut()
	ok(Town.quest("drill",memory())=="done","the Sergeant approves")
	# Humming.
	await use("pim")
	await use("pim")
	await use("bridge0")
	ok(not Town.ready("hum",memory()),"the wrong bridge only hums")
	await use("bridge4")
	await use("pim")
	ok(Town.quest("hum",memory())=="done" and memory().flags.has("lore.tune"),"the box under the bridge")
	# Water: all three wheels once.
	await use("posy")
	await shut()
	await use("posy")
	ok(Town.quest("water",memory())=="active","Posy asks")
	await shut()
	for i in 3:await use("valve%d" % i)
	ok(Town.ready("water",memory()),"three wheels run three spouts")
	await use("posy")
	await shut()
	ok(Town.finished(memory())==Data.QUESTS.size(),"every errand done")
	ok(state().star_count()==stars+Data.QUESTS.size(),"one Star each")
	await use("posy")
	await shut()
	ok(memory().flags.has("lore.name"),"a name goes missing")
	# The clock, looked at twice.
	await use("clocktower")
	await use("clocktower")
	ok(memory().flags.has("lore.hands"),"the hands moved")

func restoration():
	await arrive("in_town_hall")
	await use("ledger")
	ok(game.current.sheet!=null,"the hall's board opens")
	await shut()
	state().scraps = 10
	ok(not Town.restore("inn",state(),memory()) and state().scraps==10,"not without the Scraps")
	state().scraps = 100
	await use("ledger")
	await beat()
	ok(game.current.sheet.current()=="p.inn","the Inn heads the list")
	await press("confirm")
	ok(Town.restored("inn",memory()) and state().scraps==70,"the Inn is restored for 30")
	await press("confirm")
	ok(state().scraps==70,"never paid twice")
	await press("down")
	await press("confirm")
	ok(Town.restored("archive",memory()) and state().scraps==30,"the Archive for 40")
	await shut()
	await arrive("door_inn")
	await use("inn")
	await settle()
	ok(game.current.inside=="inn" and game.current.life.folk.has("marlow"),"Marlow keeps the Inn")
	await use("marlow")
	await use("guestbook")
	ok(memory().flags.has("lore.photograph"),"the photograph")
	await arrive("in_archive")
	ok(game.current.life.folk.has("index"),"Index keeps the Archive")
	await use("index")
	await use("index")
	ok(memory().flags.has("lore.catalogue"),"the catalogue card")
	await use("desk")
	ok(game.current.sheet!=null and game.current.sheet.list.size()==memory().flags.keys().filter(func(k):return k.begins_with("lore.")).size() and game.current.sheet.list.size()>=5,"the desk holds what was found")
	await shut()

func shops():
	await arrive("in_odd_shop")
	state().scraps = 100
	await use("heel")
	await use("heel")
	ok(game.current.sheet!=null,"Lefty's shelves open")
	await beat()
	var id: String = game.current.sheet.current()
	var price: int = Data.DECOR[id][2]
	await press("confirm")
	ok(Town.owned(id,memory())==1 and state().scraps==100-price,"bought for the price shown")
	await shut()
	ok(not Town.buy("music_box","heel",state(),memory()),"keepsakes are not for sale")
	ok(not Town.buy("potted_fern","heel",state(),memory()),"each sells their own")
	state().scraps = 0
	ok(not Town.buy("armchair","heel",state(),memory()),"nothing on credit")
	state().scraps = 100
	await arrive("in_workshop")
	await use("brass")
	await use("brass")
	ok(game.journal.visible and game.journal.vendor,"Ratchet sells upgrades")
	await shut()

func decorating():
	Town.grant("armchair",memory())
	memory().town.owned["potted_fern"] = 3
	await arrive("in_home")
	await use("decorate")
	var tool = game.current.sheet
	ok(tool!=null,"decorating starts at the chest")
	if not tool:return
	await ticks(3)
	ok(tool.refusal("armchair",Vector2(-60,70))=="","an armchair fits the floor (%s)" % tool.refusal("armchair",Vector2(-60,70)))
	ok(tool.refusal("armchair",Vector2(0,130))!="","but not on the way out")
	ok(tool.refusal("armchair",Vector2(-190,12))!="","nor on the bed")
	ok(tool.refusal("moon_picture",Vector2(-230,-100))=="","a picture hangs on the wall")
	ok(tool.refusal("moon_picture",Vector2(-60,70))!="","and not on the floor")
	ok(tool.refusal("bench",Vector2(-60,70))!="","the bench stays outdoors")
	ok(tool.refusal("armchair",Vector2(400,400))!="","nothing outside the space")
	tool.held = "armchair"
	tool.cursor = Vector2(-60,70)
	ok(tool.set_down(),"set down")
	ok(tool.refusal("potted_fern",Vector2(-60,70))!="","two things cannot share a place")
	ok(tool.lift() and tool.held=="armchair","lifted")
	tool.turn()
	tool.cursor = Vector2(-150,90)
	ok(tool.set_down() and memory().town.placed[-1].flip,"moved and turned (%s)" % tool.reason)
	ok(tool.store() and Town.placed("armchair",memory())==0,"put away")
	tool.held = "armchair"
	tool.cursor = Vector2(-60,70)
	ok(tool.set_down(),"set down again (%s)" % tool.reason)
	# A line across the whole floor may not be closed.
	var floor: Rect2 = Data.ZONES.home_floor[1]
	var line := [Rect2(-300,56,280,10),Rect2(40,56,300,10)]
	ok(not tool.walls_in(Rect2(-150,120,30,12),[],floor),"a fern in the open walls nothing in")
	ok(tool.walls_in(Rect2(-20,56,60,10),line,floor),"closing the last gap is refused")
	tool.finish()
	await wait(6)
	ok(game.current.sheet==null and Town.placed("armchair",memory())==1,"the arrangement stays")
	await arrive("in_home")
	ok(game.current.life.decor.size()==1,"and is there on return")
	await arrive("start")
	await stand(Data.CHESTS.city[0]+Vector2(0,10))
	await use("decorate")
	tool = game.current.sheet
	if tool:
		await ticks(3)
		for zone in ["garden","square_west","square_east"]:
			var area: Rect2 = Data.ZONES[zone][1]
			var fits := 0
			for x in range(int(area.position.x)+40,int(area.end.x)-40,30):
				for y in range(int(area.position.y)+30,int(area.end.y)-10,30):
					if tool.refusal("bench",Vector2(x,y))=="":fits += 1
			ok(fits>3,"%s has room for a bench (%d places)" % [zone,fits])
		tool.finish()
		await wait(6)

func doorways():
	await arrive("start")
	var life = game.current.life
	ok(life.travel_block("west")!="","an unmet doorway cannot be chosen")
	var nowhere: Array = Data.DOORWAYS.keys().filter(func(id):return not id.begins_with("woods_"))
	for id in nowhere:await use("doorway_"+id)
	ok(nowhere.all(func(id):return memory().flags.has("doorway."+id)),"all four remember")
	await use("doorway_south")
	ok(game.current.sheet!=null and game.current.sheet.list.size()==4,"the list of doorways")
	await beat()
	await press("down")
	await press("confirm")
	await settle()
	var there: Vector2 = Data.DOORWAYS.west[3]+Vector2(0,44)
	ok(game.current.player.position.distance_to(there)<6,"arrives beside the west doorway (%s)" % game.current.player.position)
	await arrive("training")
	ok(game.current.life.travel_block("west")=="Not in a fight","not from a fight")
	await arrive("start")
	game.saved_run = {"dungeon":"rotten_roots"}
	ok(game.current.life.travel_block("west")!="","not during a run")
	game.saved_run = {}
	ok(Codec.Progress.Stars.value("quest/unknown")==0,"unlisted rewards count for nothing")
	region_gate()

# No doorway leads out of the city yet, so the rule is checked against a stand-in region.
func region_gate():
	var Regions = preload("res://resources/world/regions.gd")
	var Life = load("res://scripts/world/nowhere_town.gd")
	var fresh = Codec.Progress.new()
	ok(not Life.path_open("dustlands",fresh),"no travel to an unbuilt region")
	Regions.fixtures["dustlands"] = "res://scenes/regions/nowhere.tscn"
	ok(not Life.path_open("dustlands",fresh),"nor to one not yet found")
	fresh.facts["region.dustlands"] = true
	ok(not Life.path_open("dustlands",fresh),"nor without the Stars for it")
	for id in Codec.Progress.Stars.AUTHORED:fresh.award_star(id)
	Regions.fixtures["discarded_woods"] = "res://scenes/regions/nowhere.tscn"
	fresh.facts["region.discarded_woods"] = true
	ok(Life.path_open("discarded_woods",fresh),"a found and earned region is open")
	Regions.fixtures.clear()

func saves():
	var data := {"progress":Codec.snapshot(state()),"memory":Codec.memory_data(memory()),"scene":"region/nowhere/start","hero":"nobody","playtime":1.0,"run":{}}
	ok(Codec.validate(data),"the save is valid")
	var again = preload("res://scripts/region/memory.gd").new()
	Codec.apply_memory(again,bytes_to_var(var_to_bytes(data.memory)))
	ok(again.town.placed==memory().town.placed and again.town.owned==memory().town.owned,"keepsakes round-trip")
	ok(again.flags.has("quest.lamps.done") and again.flags.has("building.inn.open"),"errands and restorations round-trip")
	var old: Dictionary = data.duplicate(true)
	old.memory.erase("town")
	ok(Codec.validate(old),"a save from before 009C still loads")
	var bad: Dictionary = data.duplicate(true)
	bad.memory.town.placed = [{"id":"armchair","zone":"home_floor","x":"left","y":0,"flip":false}]
	ok(not Codec.validate(bad),"a broken arrangement is refused")
