extends "res://scripts/world/combat_field.gd"
const Places = preload("res://scripts/region/places.gd")
const Lives = preload("res://resources/region/lives.gd")
var memory
var inside := ""
var sites := {}
var people := []
var tall := []
var enemies := []
var focus
var message := ""
var duration := 0.0
var lock
var cut
var sounds
var area := "forest"
var reactive := []
var gaze := 0.0
var picking_tier := false
var tier_choice := 0
var tier_closing := false
var order_sites
const Difficulty = preload("res://resources/dungeon/difficulty.gd")

func setup(screen,roster,selected,settings):
	memory = settings.memory
	rng.seed = 402
	indoors = screen.begins_with("room/")
	var camera = player.get_node("Camera")
	if indoors:
		audio.free()
		index = selected
		prefs = settings
		inside = screen.get_slice("/",1)
		player.position = Vector2(0,1688)
		player.setup(roster[index])
		Places.interior(self,inside)
		trail()
		camera.limit_left = -320
		camera.limit_right = 320
		camera.limit_top = 1420
		camera.limit_bottom = 1780
		area = "room"
	else:
		super(screen,roster,selected,settings)
		camera.limit_left = -900
		camera.limit_right = 3200
		camera.limit_top = -2400
		add_child(audio)
		player.fighter = preload("res://scripts/combat/fighter.gd").new()
		player.add_child(player.fighter)
		player.fighter.setup(self,player.profile.kit,true,player.profile.radius)
		player.fighter.health.defeated.connect(fall)
		player.peaceful = true
		Places.outdoors(self)
		order_sites = preload("res://scripts/region/order_sites.gd").new()
		order_sites.room = self
		$Depth.add_child(order_sites)
		if memory.seen.has("roots.gardener"):
			add_site("sprout","gardener_sprout",Places.DESTINATIONS.inn+Vector2(-71,48),0,.82)
		lock = obstacle(Vector2(-337,-1254),Vector2(140,20))
		cut = obstacle(Vector2(10,-790),Vector2(155,32))
		refresh()
		if screen=="surface":
			player.position = sites.roots.position+Vector2(0,61)
			if settings.visit:settings.visit.restore(player.fighter)
		elif screen.begins_with("door/"):
			player.position = Places.DESTINATIONS[screen.get_slice("/",1)]+Vector2(0,42)
		elif screen=="woods" and not memory.seen.has("Nowhere"):
			notify("Find Nowhere   -   north through the trees")
		for enemy in enemies:
			enemy.set_physics_process(false)
			enemy.visible = false
	camera.reset_smoothing()
	camera.force_update_scroll()
	sounds = preload("res://scripts/audio/landscape.gd").new()
	add_child(sounds)
	$Overlay/Leaves.visible = not indoors and prefs.waves
	var view := preload("res://scripts/region/atmosphere.gd").new()
	view.room = self
	$Overlay.add_child(view)
	$Overlay.move_child(view,0)

func add_site(id,texture,at,width=0,factor=1.0,thickness=22):
	var item := preload("res://scripts/region/resident.gd").new()
	$Depth.add_child(item)
	if texture!="":
		item.setup(id,texture,at,factor)
		if item.height>146 and texture!="reed":tall.append(item)
		if texture=="lamp":reactive.append(item)
	else:
		item.add_child(item.art)
		item.key = id
		item.position = at
	if width:
		obstacle(at-Vector2(0,thickness*.5+3),Vector2(width,thickness))
		shadow(at,width*.63)
	if item.resident:people.append(item)
	if id!="":sites[id] = item

func refresh():
	lock.get_child(0).disabled = memory.flags.has("rain")
	cut.get_child(0).disabled = memory.flags.has("cut")
	sites.barrier.visible = not lock.get_child(0).disabled
	sites.cut.visible = not cut.get_child(0).disabled
	sites.stopper.visible = not memory.flags.has("cork")
	for i in 3:
		sites[["small","medium","large"][i]].art.modulate = Color(1.6,1.45,.8) if i<memory.sequence else Color.WHITE

func notify(text):
	message = text
	duration = 3.2

func mark(id,text):
	if memory.discover(id):
		prefs.progression.discover(id)
		if id=="puddle.shallows":prefs.progression.event(prefs.progression.Data.HEROES[index],"shallows")
		elif not id.begins_with("order."):prefs.progression.event(prefs.progression.Data.HEROES[index],"explore")
		notify(text)

func _process(dt):
	super(dt)
	if stopped or picking_tier:return
	if departing:
		player.locked = true
		hint.wanted = false
		return
	if not bubble.active:duration -= dt
	var at: Vector2 = player.position
	if not indoors:
		var village := at.x>1650 and at.y<-930
		var pond := at.distance_to(Vector2(1520,-565))<338
		var roots := at.distance_to(Vector2(322,-2059))<410
		area = "town" if village else ("roots" if roots else ("pond" if pond else "forest"))
		wild = not village and at.y < -204 and at.x<1650 and not pond and at.distance_to(Places.DESTINATIONS.kettle)>215
		player.peaceful = not wild
		player.shallow = index==1 and at.x>1260 and at.x<1466 and absf(at.y+565)<45
		for title in Places.LANDMARKS:
			if at.distance_squared_to(Places.LANDMARKS[title])<43500:
				mark(title,title)
		if village:mark("Nowhere","Nowhere")
		if at.distance_to(Vector2(-707,-821))<70:mark("nook","The dry nook")
		if at.distance_to(Vector2(1065,-1470))<72:mark("lookout","The lost lookout")
		if player.shallow:mark("puddle.shallows","A path under the water")
		update_enemies(at)
		frame_view(at,dt)
	sounds.blend(area,dt)
	for item in tall:
		var diff: Vector2 = item.position-at
		if absf(diff.x)>420 or absf(diff.y)>410:continue
		var behind = diff.y>5 and diff.y<item.height and absf(diff.x)<item.art.texture.get_width()*.48*item.art.scale.x
		item.modulate.a = move_toward(item.modulate.a,.33 if behind else 1.0,dt*6)
	for person in people:
		if person.position.distance_squared_to(at)<165000:
			person.live(dt,player,bubble.active and bubble.anchor==person,prefs.waves)
	if not indoors and area=="town" and not bubble.active:
		var wick = sites.wick
		var moth = sites.moth
		if fmod(time,17)<3.6 and wick.position.distance_to(at)>86 and moth.position.distance_to(at)>86:
			wick.target = wick.origin+Vector2(45,0)
			moth.target = moth.origin-Vector2(45,0)
			wick.art.flip_h = false
			moth.art.flip_h = true
	if prefs.waves and not indoors:
		sites.fork.art.rotation = .026*sin(time*1.8)
		sites.roots.art.scale.x = 1+sin(time*1.4)*.016
	focus = null
	var best := 68.0
	for id in sites:
		var item = sites[id]
		if not item.visible or id in ["arch","barrier","window","lamp","seat","bench","shelf","shut","junk","bottle"]:continue
		var d := at.distance_to(item.position)
		if d<best:
			best = d
			focus = item
	if order_sites and order_sites.nearby():
		hint.wanted = false
		focus = null
	if focus and focus.key=="hidden" and not memory.flags.has("rain"):focus = null
	if focus and not bubble.active:
		hint.wanted = focus.key not in ["leave","cut","switch"]
		var point: Vector2 = focus.get_global_transform_with_canvas().origin
		hint.position = point-Vector2(0,clampf(focus.height+5,32,90))
		hint.position.y = maxf(18,hint.position.y)
		if focus.key in ["fork","roots","bell","notice"] or Places.DESTINATIONS.has(focus.key):hint.position = point+Vector2(49,-21)

func frame_view(at,dt):
	var target := 0.0
	for id in ["kettle","roots","fork","bell","inn","shop","workshop","library","arch","well"]:
		var offset: Vector2 = at-sites[id].position
		if offset.y<0:continue
		var height := clampf(sites[id].height+offset.y-146,0,119)
		target = maxf(target,height*(1-smoothstep(92,236,offset.length())))
	gaze = lerpf(gaze,target,1-exp(-dt*6.5))
	$Depth/Player/Camera.position.y = -gaze

func update_enemies(at):
	for enemy in enemies:
		if not is_instance_valid(enemy):continue
		var near = at.distance_squared_to(enemy.home)<270400
		if enemy.f.health.hp<=0:
			enemy.set_physics_process(true)
			continue
		if near and not enemy.visible:
			enemy.visible = true
		if near and not bubble.active:
			enemy.set_physics_process(true)
		else:
			enemy.set_physics_process(false)
			if not near and enemy.visible:
				enemy.visible = false
				enemy.position = enemy.home
				enemy.f.move = {}
				enemy.f.push = Vector2.ZERO
				enemy.f.health.hp = enemy.f.health.maximum

func descend(tier := "standard"):
	if not prefs.progression.tier_open(tier):return
	departing = true
	player.locked = true
	player.peaceful = true
	player.stride = Vector2.ZERO
	player.get_node("Actor").facing = Vector2.UP
	if prefs.get("archive_roots",false):
		prefs.visit = preload("res://scripts/dungeon/visit.gd").new()
		prefs.visit.remember(player.fighter)
	else:
		var run_seed := randi()
		prefs.visit = preload("res://scripts/dungeon/run.gd").create(index,run_seed,tier)
		if prefs.visit==null:
			prefs.visit = preload("res://scripts/dungeon/run.gd").create(index,0,tier)
		if prefs.visit==null:
			departing = false
			player.locked = false
			notify("The roots will not part.")
			return
	get_parent().underground.cue("wood")
	var tw = create_tween()
	sites.roots.art.texture = preload("res://assets/roots/mouth.svg")
	var vines = Sprite2D.new()
	vines.texture = preload("res://assets/roots/brambles.svg")
	sites.roots.art.add_child(vines)
	vines.offset.y = 121
	vines.position.y = -121
	tw.tween_property(vines,"scale:y",.38,.32)
	tw.parallel().tween_property(vines,"modulate:a",0.0,.35)
	player.set_physics_process(false)
	player.z_index = 1
	tw.tween_property(player,"position",sites.roots.position+Vector2(0,-19),.3)
	tw.parallel().tween_property(player,"modulate:a",0.0,.3)
	tw.tween_callback(func():navigate.emit("dungeon",index))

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

func _input(e):
	if departing or tier_closing or get_parent().get_node("Wipe").busy:return
	if order_sites and not stopped and e.is_action_pressed("inspect") and not e.is_echo() and order_sites.inspect():
		get_viewport().set_input_as_handled()
		return
	if picking_tier:
		tier_input(e)
		get_viewport().set_input_as_handled()
		return
	if stopped or bubble.active or not focus or not e.is_action_pressed("inspect"):
		super(e)
		return
	if defeat>0:return
	var id: String = focus.key
	if id=="brass" and inside=="workshop" and memory.conversations.has("brass."+prefs.progression.Data.HEROES[index]):
		get_parent().journal.open(true)
		return
	if id=="roots":
		if prefs.progression.access("roots").open:
			if prefs.get("archive_roots",false):descend()
			else:open_tiers()
		return
	if Places.DESTINATIONS.has(id):
		navigate.emit("room/"+id,index)
		return
	if id=="leave":
		navigate.emit("door/"+inside,index)
		return
	if id=="switch":
		var journal = get_parent().journal
		if get_parent().active_slot<0 and index<2:
			navigate.emit("room/inn",1-index)
		else:journal.open(false)
		return
	speak(focus)

func speak(site):
	var lines: Array = story_for(site.key)
	if not lines.is_empty():
		site.story = lines
		player.locked = true
		bubble.open(site,prefs,site if site.resident else player.profile)

func story_for(id: String) -> Array:
	if Lives.CAST.has(id):
		var words = Lives.CAST[id]
		var first: bool = memory.record(id,index)
		get_parent().request_save()
		if id=="thimble" and memory.flags.has("cork") and not memory.flags.has("patched"):
			memory.flags.patched = true
			mark("patched","A dry night for two")
			return [words[0],"My cork! Just the right size for the sky.","Listen. That's the sound of it not raining in here."]
		if id=="thimble" and not memory.flags.has("cork"):
			return [words[0],words[3+index],"Could you fetch my cork? I dropped it by the giant spoon east of here."]
		return [words[0],words[2] if first else words[5],words[3+index]]
	match id:
		"sprout":
			return ["The Gardener's Sprout","It has started leaning toward the window. Leave it."]
		"stopper":
			memory.flags.cork = true
			mark("cork","A cork marked T")
			refresh()
			return ["Cork","It smells of tea. Someone has stitched a T into the side."]
		"cut":
			memory.flags.cut = true
			mark("cut","A shortcut through the brambles")
			refresh()
			return []
		"small","medium","large":
			if memory.flags.has("rain"):return ["Rain caps","Three small voices hum together."]
			var note := ["small","medium","large"].find(id)
			if note==memory.sequence:
				memory.sequence += 1
				audio.play_cue(["roll","punch","glob"][note])
			else:
				memory.sequence = 0
				notify("The caps fall quiet")
			if memory.sequence==3:
				memory.flags.rain = true
				mark("rain","The hedge parts to the north")
			refresh()
			get_parent().request_save()
			return []
		"shore":
			return ["Shallows","Paper and deep water make pulp. Only a puddle can slip along the pale green shallows." if index!=1 else "The pale shallows lead east. Even the fish have to walk here."]
		"rim":mark("puddle.key","An island key")
		"hidden":mark("rain.diary","The rain diary")
		"well":mark("well","An echo with furniture")
	return Lives.NOTES.get(id,[])
