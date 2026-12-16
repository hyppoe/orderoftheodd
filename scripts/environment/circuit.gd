extends Node2D
# Joins an arena's mechanisms to the guest standing in it: who may work what,
# what is remembered, what pays out, and what it is safe to change into.
# Add one to any arena with a player; it adopts every mechanism and terrain below the arena.

const Traits = preload("res://resources/environment/traits.gd")
const Moves = preload("res://resources/combat/moves.gd")
const Passage = preload("res://scripts/environment/passage.gd")
const ENV_BITS := 8|16|32|64

var arena
var area := ""
var mechanisms := []
var terrain := []
var focus
var diagnostics := false
var queued: Array[Dictionary] = []
var shield := 0.0
var travel_time := 0.0
var spent: Array = []

func setup(room, area_id: String):
	arena = room
	area = area_id
	z_index = 6
	for node in get_tree().get_nodes_in_group("env"):
		if room.is_ancestor_of(node):
			mechanisms.append(node)
			node.circuit = self
	for node in get_tree().get_nodes_in_group("env_terrain"):
		if room.is_ancestor_of(node):terrain.append(node)
	# Recall permanent work without fanfare or payment.
	for m in mechanisms:
		if m.keep==m.Keep.PERMANENT and arena.memory.flags.has(key(m)):m.solve(true)

func key(m) -> String:
	return "env."+area+"."+m.id

func hero() -> String:
	return arena.prefs.progression.Data.HEROES[arena.index]

func element() -> String:
	var f = arena.player.fighter
	return f.field.element_id() if f and f.field else ""

func player_position() -> Vector2:
	return arena.player.global_position

# The mechanism the current guest would act on: the closest thing within their reach.
func nearest(tags: Array):
	var at := player_position()
	var best
	var score := INF
	for m in mechanisms:
		if not m.present() and not (m.wants(tags) and ("reveal" in tags or "dig" in tags)):continue
		var d: float = at.distance_to(m.global_position)
		var within: bool = d<=m.reach_for(tags)
		if m is Passage and m.end_at(at,Traits.ARM+4)>=0:
			within = true
			d = minf(d,at.distance_to(m.far_end()))
		if not within:continue
		if m.solved and m.keep!=m.Keep.TIMED and not m is Passage and m.look!="reset":continue
		# Prefer what this guest can actually work.
		var weight: float = d+(0.0 if m.wants(tags) or m is Passage else 400.0)
		if weight<score:
			score = weight
			best = m
	return best

func interact() -> bool:
	var f = arena.player.fighter
	if travel_time>0 or (f and (f.health.hp<=0 or not f.move.is_empty())):return false
	var tags := Traits.tags(hero())
	# A raised shell is its own answer to anything flying this way.
	if "reflect" in tags:raise_shell()
	var m = nearest(tags)
	if not m:return false
	arena.player.get_node("Actor").facing = player_position().direction_to(m.global_position)
	var far: bool = player_position().distance_to(m.global_position)>Traits.ARM
	var ok: bool = m.attempt(tags,"touch")
	if ok:
		gesture(m)
		if far:send(m,tags)
	return true

# The guest's own action, performed without harm, cooldown or cost.
func gesture(m):
	var f = arena.player.fighter
	if not f or m is Passage:return
	var attack: Dictionary = Moves.get_move(Traits.GESTURE[hero()])
	attack.merge({"damage":0,"drive":0,"push":0,"cool":0,"wind":minf(attack.get("wind",.1),.18),"live":.14,"rest":.18},true)
	f.move = attack
	f.elapsed = 0.0
	f.fired = true
	f.aim = player_position().direction_to(m.global_position)

# A visible messenger for work done at a distance.
func send(m,tags: Array):
	var texture := ""
	if "summon" in tags:texture = "order_bunny"
	elif "limb" in tags:texture = "fx_arm"
	elif "decoy" in tags:texture = "fx_box"
	elif "element" in tags:texture = "fx_arcane"
	elif "sing" in tags:texture = "fx_note0"
	elif "light" in tags:texture = "fx_orb"
	else:return
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/illustrated/"+texture+".svg")
	if texture=="order_bunny":
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0,0,192,168)
		sprite.scale = Vector2.ONE*.18
	else:sprite.scale = Vector2.ONE*22.0/maxf(sprite.texture.get_width(),1)
	add_child(sprite)
	sprite.global_position = player_position()+Vector2(0,-18)
	var from := sprite.global_position
	var to: Vector2 = m.global_position+Vector2(0,-14)
	var tween := sprite.create_tween()
	tween.tween_method(func(t: float):sprite.global_position = from.lerp(to,t)+Vector2(0,-26*sin(t*PI)-absf(sin(t*TAU*1.5))*7),0.0,1.0,.42)
	tween.tween_property(sprite,"modulate:a",0.0,.25)
	tween.tween_callback(sprite.queue_free)

# An ability was used: after its wind-up it acts on whatever it reaches.
func cast(move: Dictionary, origin: Vector2, aim: Vector2):
	var tags := Traits.cast_tags(move.id)
	if tags.is_empty():return
	if "reflect" in tags:raise_shell()
	queued.append({"wait":float(move.wind),"tags":tags,"origin":origin,"aim":aim,"reach":float(move.get("reach",60))})

func strike(order: Dictionary):
	var spot: Vector2 = order.origin+order.aim*minf(order.reach,90.0)*.6
	for m in mechanisms:
		if m is Passage and m.opened:continue
		if not m.wants(order.tags) and not (m is Passage and order.tags.any(func(t):return t in m.opened_by)):continue
		var radius := clampf(order.reach*.6,40.0,95.0)
		if m.global_position.distance_to(spot)>radius and m.global_position.distance_to(order.origin)>radius:continue
		if m.look=="plate" and not "decoy" in order.tags:continue
		m.attempt(order.tags,"cast")

func raise_shell():
	shield = 1.1

func shield_at(point: Vector2) -> bool:
	return shield>0 and point.distance_to(player_position())<24

func glimpses(m) -> bool:
	var tags := Traits.tags(hero())
	if player_position().distance_to(m.global_position)>=95:return false
	for t in ["reveal","dig"]:
		if t in tags and (t in m.accepts or m is Passage and t in m.opened_by):return true
	return false

func shoving(m, way: Vector2) -> bool:
	if not "push" in Traits.tags(hero()) or not m.dependencies_met():return false
	var gap: Vector2 = m.global_position-player_position()
	return gap.length()<34 and gap.dot(way)>12 and Input.get_vector("left","right","up","down").dot(way)>.5

func occupies(area_rect: Rect2) -> bool:
	return area_rect.grow(arena.player.profile.radius).has_point(player_position())

func settled(m, silent: bool):
	if m.keep==m.Keep.PERMANENT:
		arena.memory.flags[key(m)] = true
	if silent:return
	if m.reward>0 and arena.prefs.progression.credit("env/"+area+"/"+m.id,m.reward):
		arena.notify("+%d Scraps" % m.reward)
	var owner_node = arena.get_parent()
	if owner_node and owner_node.has_method("request_save"):owner_node.request_save()

func travel(route, destination: Vector2):
	var player = arena.player
	var actor: Node2D = player.get_node("Actor")
	travel_time = .5
	player.stride = Vector2.ZERO
	player.velocity = Vector2.ZERO
	player.locked = true
	var flat := Vector2(1.5,.12) if route.style=="seep" else (Vector2(.45,.45) if route.style=="squeeze" else Vector2(.9,.08))
	if route.style=="drop":flat = Vector2(1.08,.86)
	var tween := actor.create_tween()
	tween.tween_property(actor,"scale",flat,.18).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(func():
		player.position = destination+Vector2(0,6)
		player.get_node("Camera").reset_smoothing())
	tween.tween_property(actor,"scale",Vector2.ONE,.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# May the guest become `next` where they stand?
func can_take(next: String) -> bool:
	var tags := Traits.tags(next)
	var radius: float = arena.player.profile.radius
	for t in terrain:
		if t.rect().grow(radius*.5).has_point(player_position()) and not t.allows(tags):return false
	return true

func mask_for(id: String) -> int:
	var tags := Traits.tags(id)
	var bits := ENV_BITS
	for kind in ["veil","deep","shallow","gap"]:
		var passes: Array = preload("res://scripts/environment/terrain.gd").PASSES[kind]
		if passes.any(func(t):return t in tags):bits &= ~preload("res://scripts/environment/terrain.gd").LAYERS[kind]
	return bits

# Puts the whole area back for another run. Claimed rewards stay claimed.
func reset():
	for m in mechanisms:
		arena.memory.flags.erase(key(m))
	for m in mechanisms:m.restore()
	queued.clear()
	for t in terrain:
		if t.rect().grow(14).has_point(player_position()):
			arena.player.position = arena.start

func _physics_process(dt: float):
	if not arena:return
	shield = maxf(0,shield-dt)
	if travel_time>0:
		travel_time -= dt
		if travel_time<=0:arena.player.locked = false
	for order in queued.duplicate():
		order.wait -= dt
		if order.wait<=0:
			queued.erase(order)
			strike(order)
	arena.player.env_mask = mask_for(hero())
	var at := player_position()
	for m in mechanisms:
		if m.look!="plate":continue
		var near: bool = at.distance_to(m.global_position)<18
		var weight: Array = ["step","weight"] if "weight" in Traits.tags(hero()) else ["step"]
		var down: bool = (near and m.wants(weight)) or m.decoy>0
		for other in mechanisms:
			if other!=m and other.has_method("restore") and "track" in other and other.global_position.distance_to(m.global_position)<20:down = true
		if down and m.dependencies_met():m.solve()
		elif m.solved and m.keep==m.Keep.SESSION:m.unsolve()

func _process(_dt: float):
	if not arena:return
	focus = nearest(Traits.tags(hero()))
	var hint = arena.hint
	hint.wanted = focus!=null and not arena.bubble.active and not arena.stopped
	if hint.wanted:
		var spot: Vector2 = focus.global_position
		if focus is Passage and focus.end_at(player_position(),Traits.ARM+4)==1:spot = focus.far_end()
		hint.position = get_viewport().get_canvas_transform()*spot-Vector2(0,92)
		hint.position.y = maxf(16,hint.position.y)
	queue_redraw()

func _draw():
	if not diagnostics:return
	var font := ThemeDB.fallback_font
	for m in mechanisms:
		var state := "solved" if m.solved else ("hidden" if not m.present() else ("waiting" if not m.dependencies_met() else "ready"))
		draw_string(font,to_local(m.global_position)+Vector2(-40,12),"%s [%s] %s" % [m.id,",".join(m.accepts),state],HORIZONTAL_ALIGNMENT_CENTER,80,6,Color.WHITE)
	for t in terrain:
		var r: Rect2 = t.rect()
		r.position = to_local(r.position)
		draw_rect(r,Color(1,.6,.3,.7),false,1.0)
