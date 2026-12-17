extends "res://scripts/menus/ink.gd"
const Organic = preload("res://scripts/art/organic.gd")
const Motion = preload("res://scripts/transitions/motion.gd")
const Places = preload("res://scripts/region/places.gd")
const GOLD = Color("ffcc77")
# City landmarks that have a pin of their own shape; the rest are marked as places.
const CITY_PINS = {"home":"house","inn":"inn","odd_shop":"shop","workshop":"workshop","archive":"library","training_grounds":"cave"}
const DARK = Color("382428")
var game
var world
var expanded := false
var pan := Vector2.ZERO
var zoom := 1.0
var zoom_target := 1.0
var sheet = preload("res://scripts/map/sheet.gd").new()
var fog: ImageTexture
var here := ""
var rect: Rect2
var phase := 0.0
var pins := {}
var legend := {}
var icons := {}
var marker := ""
var mini_phase := 0.0
var fit := true
var dragging := false

func _ready():
	hide()
	sheet.atlas = self
	sheet.clip_contents = true
	sheet.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(sheet)
	for file in ["nobody","puddle","house","inn","shop","workshop","kettle","library","land","cave","cut","entrance","fight","clear","rest","puzzle","reward","secret","seal"]:
		icons[file] = load("res://assets/roots/pin_"+file+".svg")

	for id in ["rat","clown","mole","magician","toaster","brick","turtle","zombie","pigeon","moth","mermaid","ghost","dj","necromancer","hyppoe"]:
		icons[id] = load("res://assets/illustrated/order_"+id+"_portrait.svg")

func allowed():
	return not game.journal.visible and is_instance_valid(world) and world==game.current and not game.get_node("Wipe").busy and not world.get("picking_tier") and not world.get("sheet") and not world.get("tier_closing") and not world.stopped and not world.bubble.active and not world.departing and world.defeat<=0 and not (world.dungeon and (world.confirm_exit or world.panel_closing>0 or world.opening>0 or not world.modal.is_empty()))

func _input(e):
	if not allowed():return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_M or (expanded and e.keycode==KEY_ESCAPE):
			expanded = not expanded
			if expanded:
				fit = true
				world.process_mode = PROCESS_MODE_DISABLED
				pan = Vector2.ZERO
				zoom = 1.0
				zoom_target = 1.0
			dragging = false
			get_viewport().set_input_as_handled()
			return
		if expanded:
			match e.keycode:
				KEY_C:
					fit = false
					pan = Vector2.ZERO
				KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:change_zoom(1.25)
				KEY_MINUS,KEY_KP_SUBTRACT:change_zoom(.8)
	if not expanded:return
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT:dragging = e.pressed
		if e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_UP:change_zoom(1.25)
		if e.pressed and e.button_index==MOUSE_BUTTON_WHEEL_DOWN:change_zoom(.8)
	if dragging and e is InputEventMouseMotion:pan -= e.relative

func change_zoom(factor):
	zoom_target = clampf(zoom_target*factor,.55,2.5)

func _process(dt):
	world = game.current
	if not world is Node2D or world.training or (world.get("region_id") and not world.has_method("district")):
		world = null
		hide()
		return
	var prefs = game.prefs
	marker = world.player.profile.title.trim_prefix("The ").to_lower()
	var city: bool = world.has_method("district")
	if not city and not world.dungeon and not world.indoors and not world.departing:
		if prefs.memory.survey(world.player.position) or fog==null:
			if not fog:fog = ImageTexture.create_from_image(prefs.memory.fog)
			else:fog.update(prefs.memory.fog)
		survey_sites()
	if not allowed():
		hide()
		return
	if expanded:
		zoom = lerpf(zoom,zoom_target,1.0-exp(-17.0*dt))
		pan += Input.get_vector("left","right","up","down")*dt*234
		var limit = Vector2(420,320)*zoom if world.dungeon else Vector2(610,471)*zoom
		pan = pan.clamp(-limit,limit)
	var reduced = prefs.still or not prefs.waves
	phase = Motion.sample(phase,expanded,dt,reduced)
	if not expanded and phase==0 and world.process_mode==PROCESS_MODE_DISABLED:
		world.process_mode = PROCESS_MODE_INHERIT
	var big = phase>0
	var w = [112,140,164][prefs.small]
	rect = Rect2(24,54,430,248) if big else Rect2(628-w,13,w,w*.56)
	var overlap = world.hint.visible and rect.grow(30).has_point(world.hint.position)
	if world.dungeon:
		for f in world.fighters:
			if rect.grow(37).has_point(f.global_position-Vector2(0,24)):overlap = true
	# City rooms fill the screen; the small map would only cover their furniture.
	mini_phase = Motion.sample(mini_phase,prefs.mini and not overlap and not (world.has_method("district") and world.indoors),dt,reduced)
	visible = big or mini_phase>0
	if not visible:return
	position.y = roundf(21*(1-Motion.eased(phase))) if big else 0.0
	modulate.a = prefs.paper*.1*Motion.eased(phase if big else mini_phase)
	sheet.position = rect.position
	sheet.size = rect.size.round()
	if city:
		survey_city()
	elif world.dungeon:
		here = world.template.title
		legend = {"entrance":"Way out","fight":"Battle","clear":"Cleared","puzzle":"Bells","reward":"Reward","rest":"Rest","seal":"Approach"}
		if world.running():
			legend.land = "Encounter"
			legend.boss = world.style.boss if world.get("style") else "Gardener"
			legend.puzzle = {"":"Bells","conservatory":"Shutters","mushrooms":"Chorus"}.get(world.get("theme"),"Bells")
			icons.boss = icons.fight
			if world.visit.rooms.garden and not world.visit.states.has("garden"):legend.erase("boss")
		if world.visit.secret:legend.secret = "Secret"
	elif world.indoors:
		here = Places.TITLES[world.inside]
		legend = {"entrance":"Way out","land":"Object"}
	else:legend = {"house":"Building","land":"Landmark","cave":"Entrance","cut":"Shortcut"}
	queue_redraw()
	sheet.queue_redraw()

# Only places the guest has walked up to are named; nothing hidden is ever pinned.
func survey_city():
	var host = world
	if host.has_method("map_pins"):
		host.map_pins(self)
		return
	pins = {}
	for id in host.NAMES:
		if not game.prefs.memory.pins.has("nowhere."+id):continue
		var spot: Vector2 = host.landmark(id)
		pins[id] = [spot,CITY_PINS.get(id,"land"),host.NAMES[id]]
	for id in host.life.Data.DOORWAYS:
		if game.prefs.memory.flags.has("doorway."+id):pins["door_"+id] = [host.life.Data.DOORWAYS[id][3],"cut",host.life.Data.DOORWAYS[id][0]]
	legend = {"house":"Home","land":"Landmark","shop":"Shop","cut":"Lost Doorway"}
	here = host.NAMES.get(host.inside,"Nowhere") if host.indoors else host.district()

func survey_sites():
	var at = world.player.position
	var memory = game.prefs.memory
	here = "Nowhere" if world.area=="town" else ("Clearing" if at.y>=0 else "Discarded Woods")
	var nearest = 330.0
	for title in Places.LANDMARKS:
		var d = at.distance_to(Places.LANDMARKS[title])
		if d<nearest and memory.seen.has(title) and world.area!="town":
			here = title
			nearest = d
	for id in Places.DESTINATIONS:
		if at.distance_to(world.sites[id].position)<220:memory.pins[id] = true
	if at.distance_to(world.gate)<215:memory.pins.training = true
	pins = {}
	for id in memory.pins:
		if id!="training" and not Places.DESTINATIONS.has(id):continue
		pins[id] = [world.gate,"cave","Training"] if id=="training" else [world.sites[id].position,id,Places.TITLES[id]]
	for title in Places.LANDMARKS:
		if memory.seen.has(title) and title!="Teapot Hollow":
			pins[title] = [Places.LANDMARKS[title],"land",title]
	if memory.seen.has("Rotten Roots"):pins["Rotten Roots"] = [world.sites.roots.position,"cave","Rotten Roots"]
	for id in {"cut":"cut","well":"well","lookout":"vista","nook":"cave","puddle.key":"rim","rain.diary":"hidden"}:
		if memory.seen.has(id):
			var key = {"cut":"cut","well":"well","lookout":"vista","nook":"cave","puddle.key":"rim","rain.diary":"hidden"}[id]
			pins[id] = [world.sites[key].position,"cut" if id=="cut" else "land",""]

func frame(r):
	var a = r.position
	var b = r.end
	var pts = PackedVector2Array([a+Vector2(-5,2),a+Vector2(1,-5),Vector2(r.get_center().x,a.y-3),Vector2(b.x-6,a.y-6),Vector2(b.x+5,a.y-1),b+Vector2(4,3),b+Vector2(-9,6),Vector2(r.get_center().x,b.y+3),Vector2(a.x-5,b.y+4),a+Vector2(-5,2)])
	draw_colored_polygon(pts,Color("daa762"))
	draw_polyline(pts,DARK,5)
	draw_rect(r.grow(1),DARK,false,2)
	for p in [a-Vector2(2,2),b+Vector2(1,1)]:
		Organic.dot(self,p,5,DARK)
		Organic.dot(self,p,3,GOLD)

func _draw():
	if not rect.has_area():return
	if phase>0:
		draw_rect(Rect2(-5,-40,655,420),Color("21161efb"))
		write(world.map_title if world.get("map_title") else "Rotten Roots" if world.dungeon else ("Nowhere" if world.get("region_id") or (world.indoors and world.inside!="kettle") else "Discarded Woods"),Vector2(235,24),1.56,GOLD)
		write(here,Vector2(550,31),minf(.99,154.0/measure(here)),GOLD)
		var y = 72
		var entries = {marker:"You"}
		entries.merge(legend)
		for id in entries:
			draw_texture(icons[id],Vector2(479,y-12))
			write(entries[id],Vector2(565,y),.9)
			y += 24 if world.dungeon and world.running() else 29
		if not world.dungeon and not world.indoors and not world.get("region_id"):
			for i in 3:
				Organic.dot(self,Vector2(491,y),8,[Color("eaca83"),Color("a08559"),Color("614639")][i])
				write(["Nearby","Visited","Unknown"][i],Vector2(565,y),.88)
				y += 29
		write("WASD  Pan     Wheel  Zoom     C  Center     M  Close",Vector2(320,334),.98,GOLD)
	else:
		write(here,Vector2(rect.get_center().x,rect.end.y+16),minf(.86,rect.size.x/measure(here)),GOLD)
	frame(rect)
