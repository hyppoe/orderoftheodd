extends SceneTree
# Nowhere: reachability, boundaries, rooms, services, the root stair, saves and switching.
# godot --headless --path . -s tests/009b/test.gd
const Buildings = preload("res://resources/world/buildings.gd")
const Codec = preload("res://scripts/save/codec.gd")
const STEP := 20.0
const WIDEST := 17.0

var game
var fails := 0
var checks := 0
var reached := {}
var origin := Vector2.ZERO

func _init():
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/009b-test-"+str(OS.get_process_id()))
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

func press(action: String):
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	await wait(3)
	var up := InputEventAction.new()
	up.action = action
	Input.parse_input_event(up)
	await wait(3)

func stand(at: Vector2):
	var player = game.current.player
	player.position = at
	player.stride = Vector2.ZERO
	await ticks(4)
	await wait(3)

func close_bubble():
	for i in 40:
		if not game.current.bubble.active:return
		await press("confirm")
		await wait(6)

func run():
	await wait(3)
	await arrive("region/nowhere/start")
	var host = game.current
	ok(host.region_id=="nowhere","Nowhere loads")
	ok(host.city_bounds.size.x>4000,"city bounds")
	ok(game.prefs.progression.facts.has("region.nowhere"),"visiting is remembered")
	await survey()
	await buildings()
	await services()
	await passages()
	await boundaries()
	await rewards()
	await stair()
	saves()
	await switching()
	print("009B checks: %d, failures: %d" % [checks,fails])
	quit(1 if fails else 0)

# ------------------------------------------------------------------ walking
func cell(at: Vector2) -> Vector2i:
	return Vector2i(((at-origin)/STEP).round())

func survey():
	var host = game.current
	var space: PhysicsDirectSpaceState2D = host.get_world_2d().direct_space_state
	var shape := CircleShape2D.new()
	shape.radius = WIDEST
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 2|8|16|32|64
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
	for item in host.spots:
		if item.key=="rim":ok(not near(item.position,item.reach),"the island key is out of a walker's reach")
		else:ok(near(item.position,item.reach),"reachable: %s at %s" % [item.key,item.position])
	for name in host.content.get_node("Arrivals").get_children():
		ok(near(name.position,STEP),"arrival %s at %s" % [name.name,name.position])
	for exit in host.content.exits():
		ok(near(exit.position,exit.reach),"exit to %s" % exit.to_region)
	for id in host.EXPEDITIONS:
		var site: Dictionary = host.EXPEDITIONS[id]
		ok(near(site.at,39),"expedition %s at %s" % [id,site.at])
		if site.has("exit"):ok(near(site.exit,STEP),"expedition %s lands at %s" % [id,site.exit])
	for spot in host.DUMMIES:
		ok(near(spot,40),"dummy at %s" % spot)
	for m in host.circuit.mechanisms:
		ok(near(m.position,34),"mechanism %s at %s" % [m.id,m.position])
		if "exit" in m:ok(near(m.far_end(),34),"mechanism %s far end %s" % [m.id,m.far_end()])

func near(at: Vector2,reach: float) -> bool:
	var span := ceili(reach/STEP)
	var home := cell(at)
	for x in range(-span,span+1):
		for y in range(-span,span+1):
			var c := home+Vector2i(x,y)
			if reached.has(c) and (origin+Vector2(c)*STEP).distance_to(at)<=reach:return true
	return false

# ------------------------------------------------------------------ buildings
func buildings():
	var host = game.current
	ok(Buildings.LIST.size()==15,"fifteen major buildings")
	var placed := {}
	for entry in host.content.city.sprites:placed[entry[0]] = true
	for id in Buildings.LIST:
		ok(placed.has(id) or id=="training_grounds",id+" stands in the city")
	var shut: Array = host.RESTORED
	for id in host.ROOMS:
		# 009C's restored rooms stay shut until the city repairs them (tests/009c).
		if id in shut:continue
		await arrive("region/nowhere/door_"+id)
		var item = game.current.focus
		ok(item!=null and item.key==id,"at the door of "+id+" (focus %s)" % (item.key if item else "none"))
		await press("inspect")
		await settle()
		ok(game.current.indoors and game.current.inside==id,"entered "+id)
		ok(game.world_scene=="region/nowhere/in_"+id,"saved inside "+id)
		# Walk down onto the mat.
		Input.action_press("down")
		for i in 240:
			await physics_frame
			if game.get_node("Wipe").busy:break
		Input.action_release("down")
		await settle()
		ok(not game.current.indoors,"left "+id+" by the mat")
		var row: Array = game.current.doors[id]
		ok(game.current.player.position.distance_to(Vector2(row[0]+row[2],row[1]+32))<60,"set down outside "+id)
	for id in ["inn","archive","wardrobe","laboratory","curiosity_shop","observatory","locked_house","clocktower"]:
		await arrive("region/nowhere/door_"+id)
		ok(game.current.focus!=null and game.current.focus.key==id,"note at "+id)
		await press("inspect")
		ok(game.current.bubble.active,id+" says why it is shut")
		await close_bubble()

func services():
	await arrive("region/nowhere/in_workshop")
	await stand(Vector2(6,40))
	ok(game.current.focus!=null and game.current.focus.key=="brass","Ratchet keeps the workshop")
	await press("inspect")
	ok(game.current.bubble.active,"Ratchet greets")
	await close_bubble()
	await press("inspect")
	await wait(20)
	ok(game.journal.visible and game.journal.vendor,"workshop shop opens")
	var state = game.prefs.progression
	state.scraps = 500
	var id: String = preload("res://resources/progression/odd.gd").GLOBALS.keys()[0]
	var before: int = state.owned(id)
	game.journal.activate(["buy",id]) if game.journal.has_method("activate") else state.purchase(id,true)
	ok(state.owned(id)==before+1,"a purchase works")
	await game.journal.close()
	await arrive("region/nowhere/in_odd_shop")
	await stand(Vector2(0,20))
	ok(game.current.focus!=null and game.current.focus.key=="heel","Lefty keeps the Odd Shop")
	await press("inspect")
	await close_bubble()
	await press("inspect")
	await wait(40)
	ok(game.current.sheet!=null,"Odd Shop sells")
	await shut_board()
	await arrive("region/nowhere/in_home")
	await stand(Vector2(-190,44))
	await press("inspect")
	await wait(20)
	ok(game.journal.visible,"the bed opens the journal")
	await game.journal.close()
	await arrive("region/nowhere/in_town_hall")
	await stand(Vector2(0,40))
	await press("inspect")
	await wait(40)
	ok(game.current.sheet!=null,"the ledger opens restoration")
	await shut_board()
	# The training yard fights; the streets do not.
	await arrive("region/nowhere/training")
	ok(game.current.wild and not game.current.player.peaceful,"the yard is for practice")
	await stand(Vector2(0,250))
	ok(not game.current.wild and game.current.player.peaceful,"the square is peaceful")
	await stand(Vector2(-1500,400))
	ok(game.current.focus!=null and game.current.focus.key=="grove","the practice grove sign")
	await press("inspect")
	await settle()
	ok(game.current.training,"into the grove")
	await stand(game.current.gate)
	await press("inspect")
	await settle()
	ok(game.current.get("region_id")=="nowhere" and game.current.player.position.distance_to(Vector2(-1400,500))<10,"back to the yard")

# ------------------------------------------------------------------ passages and boundaries
func passages():
	await arrive("region/nowhere/start",2)
	await stand(Vector2(-400,452))
	await press("inspect")
	await ticks(50)
	ok(game.current.player.position.y<380,"Rat squeezes up the terrace (%s)" % game.current.player.position)
	await arrive("region/nowhere/start",0)
	await stand(Vector2(330,472))
	await press("inspect")
	ok(not game.prefs.memory.seen.has("order.drain"),"Nobody does not take Rat's expedition")
	await arrive("region/nowhere/start",2)
	await stand(Vector2(330,472))
	await press("inspect")
	await wait(20)
	ok(game.prefs.memory.seen.has("order.drain"),"Rat's expedition keeps its old key")

func boundaries():
	# Fly, rush and tunnel at the rim; nobody gets past it.
	for hero in [10,13,4,1]:
		await arrive("region/nowhere/start",hero)
		for trial in [[Vector2(-2120,0),"left"],[Vector2(2180,-150),"right"],[Vector2(400,-1240),"up"],[Vector2(300,1360),"down"]]:
			await stand(trial[0])
			Input.action_press(trial[1])
			Input.action_press("sprint")
			Input.action_press("dodge")
			await ticks(90)
			Input.action_release(trial[1])
			Input.action_release("sprint")
			Input.action_release("dodge")
			var at: Vector2 = game.current.player.position
			ok(Rect2(-2300,-1680,4600,3200).has_point(at),"hero %d held %s at %s" % [hero,trial[1],at])

# ------------------------------------------------------------------ carried-over finds
# Every discovery that only the old overworld held can be made in the city.
func rewards():
	var memory = game.prefs.memory
	var state = game.prefs.progression
	await arrive("region/nowhere/start",0)
	for id in game.current.WALKED:
		await stand(game.current.WALKED[id])
		ok(state.facts.has(id),"walking finds "+id)
	await read("forgotten_well")
	await read("vista")
	await read("cave")
	ok(state.facts.has("well") and state.facts.has("lookout") and state.facts.has("nook"),"well, lookout and nook")
	ok(not state.facts.has("rain.diary"),"no diary before the rain song")
	for key in ["large","small","medium","large"]:await read(key)
	ok(state.facts.has("rain"),"the caps sung smallest first")
	await read("hidden")
	ok(state.facts.has("rain.diary"),"the diary")
	await read("thimble")
	ok(not state.facts.has("patched"),"Tack wants the cork first")
	await read("stopper")
	await read("thimble")
	ok(memory.flags.has("cork") and state.facts.has("patched"),"the cork mends Tack's roof")
	await arrive("region/nowhere/start",1)
	await stand(game.current.POOL.get_center())
	ok(game.current.player.shallow and state.facts.has("puddle.shallows"),"Puddle wades the pool")
	await read("rim")
	ok(state.facts.has("puddle.key"),"the island key")
	var scraps: int = state.scraps
	await read("rim")
	ok(state.scraps==scraps,"a find pays only once")

func read(key: String):
	var item = null
	for spot in game.current.spots:
		if spot.key==key:item = spot
	ok(item!=null,"spot "+key)
	if not item:return
	await stand(item.position)
	ok(game.current.focus==item,"can use "+key+" (%s)" % (game.current.focus.key if game.current.focus else "none"))
	await press("inspect")
	await close_bubble()

# ------------------------------------------------------------------ the root stair, now in the Woods
func stair():
	await arrive("region/discarded_woods/roots",0)
	await stand(Vector2(-640,-228))
	ok(game.current.focus!=null and game.current.focus.key=="rotten_roots","at the stump stair")
	await press("inspect")
	ok(game.current.picking_tier,"difficulty ladder opens")
	await press("back")
	await wait(30)
	ok(not game.current.picking_tier and not game.current.stopped,"and closes again")
	while game.current.tier_closing:await wait(5)
	await press("inspect")
	ok(game.current.picking_tier,"ladder reopens")
	await press("confirm")
	for i in 600:
		if game.current.get("dungeon") and not game.get_node("Wipe").busy:break
		await wait(1)
	await settle()
	ok(game.current.dungeon,"descends into Rotten Roots")
	ok(game.home_screen()=="region/discarded_woods/roots","the run returns to the stair")
	await arrive(game.home_screen(),0)
	ok(not game.current.dungeon and game.current.region_id=="discarded_woods","back in the Woods")

# ------------------------------------------------------------------ saves
func saves():
	for old in ["woods","surface","return","room/inn","room/workshop","door/inn","door/library"]:
		ok(game.resume_scene(old)=="region/nowhere/start","old save at %s wakes in Nowhere" % old)
	ok(game.resume_scene("grove")=="region/nowhere/training","old grove save wakes in the yard")
	ok(game.resume_scene("region/nowhere/in_home")=="region/nowhere/in_home","a save indoors stays indoors")
	ok(game.resume_scene("region/rustworks/start")=="region/nowhere/start","an unbuilt region falls back")
	ok(Codec.scene_known("region/nowhere/door_inn"),"door arrivals are valid saves")
	ok(game.store.directory.contains("009b-test"),"test saves stay apart")

func switching():
	await arrive("region/nowhere/start",0)
	var state = game.prefs.progression
	for i in game.ROSTER.size():
		var id: String = Codec.Progress.Data.HEROES[i]
		state.unlock(id,true)
	var moved := 0
	for i in game.ROSTER.size():
		var id: String = Codec.Progress.Data.HEROES[i]
		if not game.switch_guest(id,true):
			ok(false,"switch to "+id+": "+game.switch_block(id))
			continue
		await stand(Vector2(300,1290))
		Input.action_press("up")
		await ticks(20)
		Input.action_release("up")
		if game.current.player.position.y<1270:moved += 1
		await ticks(20)
	ok(moved==17,"all seventeen walk the streets (%d)" % moved)

# 009C's boards replace the journal at the shop and the ledger.
func shut_board():
	await create_timer(.5).timeout
	if game.current.sheet!=null:game.current.sheet.close()
	await create_timer(.5).timeout
