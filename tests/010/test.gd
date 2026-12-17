extends SceneTree
# The Discarded Woods: every place reachable, the world bounded, monsters, errands, finds.
# godot --headless --path . -s tests/010/test.gd
const Codec = preload("res://scripts/save/codec.gd")
const Data = preload("res://resources/world/wilds_data.gd")
const Bestiary = preload("res://resources/world/bestiary.gd")
const Town = preload("res://resources/world/town_data.gd")
const STEP := 16.0
const HEROES := 17

var game
var fails := 0
var checks := 0
var reached := {}
var origin := Vector2.ZERO

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/010-test-"+str(OS.get_process_id()))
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

func arrive(screen: String,hero := 0):
	while game.get_node("Wipe").busy:await wait(1)
	game.go(screen,hero)
	await settle()
	await ticks(3)

func stand(at: Vector2):
	var player = game.current.player
	player.position = at
	player.stride = Vector2.ZERO
	if player.fighter:player.fighter.health.god = true
	await ticks(4)
	await wait(3)

func run():
	await wait(3)
	await arrive("region/discarded_woods/start")
	var host = game.current
	ok(host.region_id=="discarded_woods","the Woods load")
	if not host.get("region_id"):
		quit(1)
		return
	await survey()
	await monsters()
	await errands()
	await doorways()
	await forms()
	print("010 checks: %d, failures: %d" % [checks,fails])
	quit(1 if fails else 0)

# ------------------------------------------------------------------ walking
func near(at: Vector2,reach: float) -> bool:
	var span := int(reach/STEP)+1
	var base := Vector2i(((at-origin)/STEP).round())
	for y in range(-span,span+1):
		for x in range(-span,span+1):
			var cell := base+Vector2i(x,y)
			if reached.has(cell) and at.distance_to(origin+Vector2(cell)*STEP)<=reach:return true
	return false

func survey() -> void:
	var host = game.current
	var space: PhysicsDirectSpaceState2D = host.get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = 15.0
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	# Walls only: guest-only ways are checked on their own.
	query.collision_mask = 2
	origin = host.player.position
	var bounds: Rect2 = host.content.bounds
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	reached = {Vector2i.ZERO:true}
	var escaped := false
	while not queue.is_empty():
		var here: Vector2i = queue.pop_back()
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = here+step
			if reached.has(next):continue
			var at := origin+Vector2(next)*STEP
			if not bounds.grow(-24).has_point(at):
				escaped = true
				continue
			query.transform = Transform2D(0,at)
			if not space.intersect_shape(query,1).is_empty():continue
			reached[next] = true
			queue.append(next)
	ok(not escaped,"walking never reaches the edge of the world")
	print("walkable cells: ",reached.size())
	# Behind a gate, over water or past the broken span until mended.
	var hidden := ["nook","cellar","isle","grotto"]
	for item in host.spots:
		if item.key in hidden:ok(not near(item.position,item.reach),"%s waits behind its way" % item.key)
		else:ok(near(item.position,item.reach),"reachable: %s %s at %s" % [item.kind,item.key,item.position])
	for marker in host.content.get_node("Arrivals").get_children():ok(near(marker.position,STEP*2),"arrival %s at %s" % [marker.name,marker.position])
	for exit in host.content.exits():ok(near(exit.position,exit.reach),"exit to %s" % exit.to_region)
	for id in Data.ENCOUNTERS:
		if id not in ["nook","cellar","grotto"]:ok(near(Data.ENCOUNTERS[id][0],90),"encounter %s" % id)
	for m in host.circuit.mechanisms:
		if m.id=="isle_water":continue
		else:ok(near(m.position,62 if m.solid!=Vector2.ZERO else 48),"mechanism %s at %s" % [m.id,m.position])
	ok(host.span_body!=null,"the span starts broken")
	# Once the drum answers, the grotto and its dive lie open.
	for m in host.circuit.mechanisms:
		if m.id in ["grotto_drum","grotto_growth"]:m.solve()
	await ticks(6)
	reached = {Vector2i.ZERO:true}
	var again: Array[Vector2i] = [Vector2i.ZERO]
	while not again.is_empty():
		var here: Vector2i = again.pop_back()
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = here+step
			if reached.has(next) or not bounds.grow(-24).has_point(origin+Vector2(next)*STEP):continue
			query.transform = Transform2D(0,origin+Vector2(next)*STEP)
			if not space.intersect_shape(query,1).is_empty():continue
			reached[next] = true
			again.append(next)
	for m in host.circuit.mechanisms:
		if m.id=="isle_water":
			if not near(m.position,42):
				var line := ""
				for at in [Vector2(-596,960),Vector2(-596,1004),Vector2(-590,1045),Vector2(-570,1085),Vector2(-540,1105),Vector2(-500,1125),Vector2(-440,1185),Vector2(-360,1255),Vector2(-250,1360),Vector2(-160,1345)]:line += "%s=%s " % [at,near(at,24)]
				print(line)
			ok(near(m.position,42),"the dive's near end")

# ------------------------------------------------------------------ monsters
func monsters():
	var host = game.current
	await stand(Data.ENCOUNTERS.road[0]+Vector2(150,120))
	ok(host.zones.has("road"),"a band wakes as the guest comes near")
	var band: Array = host.zones.road
	ok(band.size()==Data.ENCOUNTERS.road[1].size(),"the whole band")
	var scraps: int = game.prefs.progression.scraps
	for foe in band:foe.f.health.damage(999,Vector2.ZERO,0)
	await ticks(90)
	await stand(host.player.position)
	ok(host.cleared().has("road"),"and stays quelled")
	ok(not host.zones.has("road"),"and is not roused again")
	ok(game.prefs.progression.scraps==scraps,"scripted damage pays nothing")
	# Every kind spawns, thinks and dies without error.
	await stand(Vector2(1350,1010))
	var made := []
	var i := 0
	for kind in Bestiary.LIST:
		var foe = Bestiary.spawn(host,kind,Vector2(640+i%6*40,700+i/6*40),i%5==0)
		made.append(foe)
		i += 1
	await stand(Vector2(700,640))
	await ticks(240)
	for foe in made:
		ok(is_instance_valid(foe),"%s survives its own behaviour" % (foe.kind if is_instance_valid(foe) else "one"))
		if is_instance_valid(foe):
			ok(foe.position.is_finite(),"stays on the map: "+foe.kind)
			foe.f.health.damage(9999,Vector2.ZERO,0)
	await ticks(100)
	ok(made.filter(func(f):return is_instance_valid(f)).is_empty(),"all fall and leave")
	# The camp is left alone.
	await stand(Vector2(1350,1010))
	ok(host.player.peaceful,"the camp is safe")

# ------------------------------------------------------------------ errands and finds
func close_bubble():
	var host = game.current
	for i in 60:
		if not host.bubble.active:return
		host.bubble.advance(false)
		await wait(6)

func use(key: String):
	var host = game.current
	var item = null
	for spot in host.spots:
		if spot.key==key:item = spot
	ok(item!=null,"spot "+key)
	if not item:return
	host.use(item)
	await wait(4)
	await close_bubble()

func errands():
	var host = game.current
	var state = game.prefs.progression
	var memory = game.prefs.memory
	var before: int = state.star_count()
	for id in ["wren","tallow","hobb"]:
		await use(id)
		await use(id)
	ok(host.state_of("something_roots")=="taken","the chapter begins")
	ok(host.state_of("wheel")=="taken","Hobb's errand")
	await use("wren")
	ok(host.state_of("hunt")=="taken","the hunt follows")
	await use("tallow")
	ok(host.state_of("candles")=="taken","Tallow's second errand")
	for id in Data.NAME_TREES:await use(id)
	for id in Data.CANDLES:
		host.cleared()[id] = true
		await use(id)
	host.cleared()["grove_heart"] = true
	await use("cog")
	await use("tallow")
	await use("tallow")
	await use("hobb")
	ok(host.state_of("names")=="done","names kept")
	ok(host.state_of("candles")=="done","candles lit")
	ok(host.state_of("wheel")=="done","cog returned")
	state.stars["dungeon/rotten_roots/standard"] = true
	await use("wren")
	ok(memory.flags.has("wq.something_roots.second"),"the glove is reported")
	state.stars["dungeon/overgrown_conservatory/standard"] = true
	memory.flags["wilds.hollow"] = true
	await use("wren")
	ok(host.state_of("something_roots")=="done","the chapter closes")
	await use("wren")
	ok(host.state_of("hunt")=="done","the hunt is paid")
	for id in ["head","bell","hollow_oak"]:await use(id)
	for m in host.circuit.mechanisms:
		if m.id in ["grotto_drum","wick_middle","wick_west","wick_east","mill_coil","bear_eye","span_lever"]:m.solve()
	await wait(6)
	ok(host.span_body==null,"the lever mends the span")
	print("Stars gathered without a descent: ",state.star_count()-before)
	ok(state.star_count()-before>=6+3+3+3,"quests, finds, puzzles and the Roots give their Stars")
	var again: int = state.star_count()
	await use("head")
	ok(state.star_count()==again,"a find pays once")
	# Everything just done survives a save.
	var data: Dictionary = Codec.memory_data(memory)
	ok(Codec.validate_memory(data),"memory saves")
	ok(Codec.scene_known("region/discarded_woods/camp"),"the Woods are a known place")

# ------------------------------------------------------------------ doorways
func doorways():
	var host = game.current
	var memory = game.prefs.memory
	for id in ["woods_camp","woods_west","woods_north"]:
		await use("doorway_"+id)
		ok(memory.flags.has("doorway."+id),"doorway wakes: "+id)
	memory.flags["doorway.south"] = true
	game.prefs.progression.facts["region.nowhere"] = true
	ok(host.travel_block("south")=="","the way back to Nowhere is open: "+host.travel_block("south"))
	await arrive("region/nowhere/lost_south")
	ok(game.current.region_id=="nowhere","arrived in Nowhere")
	ok(game.current.life.travel_block("woods_west")=="","and back again: "+game.current.life.travel_block("woods_west"))
	await arrive("region/discarded_woods/lost_west")
	ok(game.current.region_id=="discarded_woods","arrived in the Woods")
	var Regions = load("res://resources/world/regions.gd")
	ok(Regions.refusal("discarded_woods","rustworks",game.prefs.progression)!="","Rustworks stay shut")
	ok(Regions.refusal("discarded_woods","broken_carnival",game.prefs.progression)!="","the Carnival stays shut")

# ------------------------------------------------------------------ every guest
func forms():
	var heroes: Array = game.prefs.progression.Data.HEROES
	ok(heroes.size()==HEROES,"seventeen forms")
	for i in heroes.size():
		game.prefs.progression.unlocked_heroes[heroes[i]] = true
		await arrive("region/discarded_woods/camp",i)
		ok(game.current.index==i and game.current.player.position.is_finite(),"the Woods hold "+heroes[i])
