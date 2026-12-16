extends "res://scripts/combat/guest_field.gd"
# Pigeon, Moth, Mermaid and Ghost, plus the control effects any kit can borrow:
# confusion, charm, weakening, immobilizing, curses, light and possession.
# Control timers live on enemy fighters. Bosses shrug off loss of control.
const BIRDS = [preload("res://assets/illustrated/fx_bird0.svg"),preload("res://assets/illustrated/fx_bird1.svg")]
const FEATHERS = [preload("res://assets/illustrated/fx_feather0.svg"),preload("res://assets/illustrated/fx_feather1.svg")]
const NOTES = [preload("res://assets/illustrated/fx_note0.svg"),preload("res://assets/illustrated/fx_note1.svg")]
const WISPS = [preload("res://assets/illustrated/fx_wisp0.svg"),preload("res://assets/illustrated/fx_wisp1.svg")]
const BUBBLE = preload("res://assets/illustrated/fx_bubble.svg")
const DUSTS = preload("res://assets/illustrated/fx_dust.svg")
const ORB = preload("res://assets/illustrated/fx_orb.svg")
const WATER := Color("7fc0d2")
const PINKISH := Color("dba0c4")
const SPECTRE := Color("b9d7c6")
const MOON := Color("f4e3ac")
const PAPERY := Color("e6d2a4")

# Damage dealt by a body the Ghost is wearing.
const HOSTED := {"bite":9,"spit":7,"slam":16}
const CURSE_GENERATIONS := 2

var host
var host_time := 0.0
var cocoon := 0.0
var intangible := 0.0
var shaded := false
var phased := false
var flow_time := 0.0
var flowing_edge := false
var resonance := {}
var curses := {}
var birds_made := 0
var pearls := 0
var pearl_heals := 0

# ------------------------------------------------------------------ Control
func boss(target) -> bool:
	return target.get_parent().get("state")!=null

func control_time(target, base: float) -> float:
	if boss(target) or target.health.practice:return 0.0
	return base*(.5 if target.kit.resistance<=.5 else 1.0)

func confuse(target, seconds: float):
	var time := control_time(target,seconds)
	if time<=0:return
	target.confused = maxf(target.confused,time)
	target.charmed = 0.0
	target.move = {}

func charm(target, seconds: float):
	var time := control_time(target,seconds)
	if time<=0 or target.confused>0:return
	target.charmed = maxf(target.charmed,time)
	target.move = {}

# Weakening is the one effect the Gardener also feels.
func weaken(target, seconds: float):
	target.weak = maxf(target.weak,seconds)
	target.slow = maxf(target.slow,seconds*.5)

func nearest(at: Vector2, reach: float, aim := Vector2.ZERO, arc := 180.0, skip := []):
	var best
	for f in opponents(at,reach):
		if f in skip or f.health.practice and not skip.is_empty():continue
		var side: Vector2 = f.global_position-at
		if aim!=Vector2.ZERO and side.length()>30 and absf(aim.angle_to(side))>deg_to_rad(arc):continue
		if not best or side.length()<at.distance_to(best.global_position):best = f
	return best

# ------------------------------------------------------------------ Light
func lit() -> bool:
	if not owner_f.passive("drawn_to_light"):return false
	return near_light()

func near_light() -> bool:
	var at: Vector2 = owner_f.global_position
	for e in effects:
		if e.kind in ["orb","ward","bloom_light"] and at.distance_to(e.at)<maxf(112.0,e.radius):return true
	for lamp in get_tree().get_nodes_in_group("light_source"):
		if lamp.is_inside_tree() and at.distance_to(lamp.global_position)<84:return true
	return false

func tactic(at: Vector2) -> Dictionary:
	for e in effects:
		if e.kind=="orb" and at.distance_to(e.at)<170 and not owner_f.blocked(at,e.at):return e
	return super.tactic(at)

# ------------------------------------------------------------------ Possession
func possessable(f) -> bool:
	if boss(f) or f.health.practice or f.health.hp<=0:return false
	var limit := .25 if f.kit.resistance<=.5 else .4
	return f.health.hp<=ceili(f.health.maximum*limit)

func possession_target():
	var best
	for f in opponents(owner_f.global_position,110):
		if not possessable(f):continue
		if not best or owner_f.global_position.distance_to(f.global_position)<owner_f.global_position.distance_to(best.global_position):best = f
	return best

func possess(f):
	host = f
	host_time = 4.5 if f.kit.resistance<=.5 else 7.0
	var body = f.get_parent()
	body.set_physics_process(false)
	body.get_node("Feet").disabled = true
	f.move = {}
	f.confused = 0.0
	f.charmed = 0.0
	ground("wisps",owner_f.global_position,{},30,.5)
	ground("wisps",f.global_position,{},34,.6)
	owner_f.get_parent().position = body.position
	note("possess")

# Every way out of a host runs through here, so control always returns.
func unpossess():
	if host==null:return
	var f = host
	host = null
	host_time = 0.0
	owner_f.health.immunity = maxf(owner_f.health.immunity,.6)
	owner_f.move = {}
	if not is_instance_valid(f):return
	var body = f.get_parent()
	body.set_physics_process(true)
	body.modulate = Color.WHITE
	if f.health.hp>0:
		body.get_node("Feet").disabled = false
		f.stun = 1.2
		var aside: Vector2 = body.position-owner_f.aim*20
		if not owner_f.blocked(body.position,aside):body.position = aside
	ground("wisps",owner_f.global_position,{},34,.55)

func hold_host(dt: float):
	if host==null:return
	if not is_instance_valid(host) or host.health.hp<=0 or owner_f.health.hp<=0:
		unpossess()
		return
	host_time -= dt
	var body = host.get_parent()
	if host_time<=0 or (not owner_f.arena.dungeon and body.position.distance_to(body.home)>300):
		unpossess()
		return
	body.position = owner_f.get_parent().position
	host.blink = maxf(0.0,host.blink-dt)
	host.health.immunity = maxf(0.0,host.health.immunity-dt)
	var art: Sprite2D = body.get_node("Body")
	var frame := 1+int(clock*8)%2 if owner_f.get_parent().velocity.length()>5 else 0
	if not owner_f.move.is_empty():frame = 3 if owner_f.elapsed<owner_f.move.wind else 4
	art.frame = frame
	art.position.y = -28
	art.scale = Vector2.ONE
	art.rotation = 0.0
	art.modulate = Color(2.0,1.5,1.4) if host.blink>.07 else Color.WHITE
	body.modulate = Color(1.05,1.3,1.2,.92)

# ------------------------------------------------------------------ Casting
func cast(attack: Dictionary) -> bool:
	var effect: String = Data.EFFECTS.get(attack.id,"")
	var origin := here()
	var aim: Vector2 = owner_f.aim
	match effect:
		"dive":
			var e := ground("dive",resolve(origin,aim,attack.drive*attack.live),attack,attack.reach,.5,attack.live)
			e.dir = aim
		"delivery":
			var e := ground("splat",resolve(origin,aim,88),attack,attack.reach,3.0,.32)
			e.from = origin
		"gust":
			ground("gust",origin,attack,attack.reach,.34).dir = aim
			return false
		"flock":
			for i in 9:
				var e := ground("bird",origin+Vector2.from_angle(i*TAU/9)*26,attack,14,5.0,.1+i*.09)
				e.dir = Vector2.from_angle(i*TAU/9+1.2)
				e.index = i
		"dust":
			var e := ground("dust",origin+aim*20,attack,17 if not owner_f.passive("lingering_dust") else 22,
				.85*(1.5 if owner_f.passive("lingering_dust") else 1.0),.04)
			e.dir = aim
			e.speed = 150.0
		"hypnosis":
			ground("hypnosis",origin,attack,attack.reach,.6,.05).dir = aim
		"orb":
			ground("orb",resolve(origin,aim,96),attack,64,2.6,.05)
		"cocoon":
			cocoon = 4.0
		"bloom_waves":
			ground("bloom_light",origin,{},150,3.2)
			for i in 4:ground("wave",origin,attack,56.0+i*34,.55,.18+i*.42).tint = MOON
		"note":
			var e := ground("note",origin+aim*12,attack,11,attack.reach/280.0)
			e.dir = aim
			e.speed = 280.0
			serial += 1
			e.index = serial
		"siren":
			ground("song",origin,attack,attack.reach,.7,.05).dir = aim
		"bubble":
			var f = nearest(origin,attack.reach,aim,attack.arc)
			if f:
				var held := control_time(f,2.4)
				if held<=0:
					f.slow = maxf(f.slow,2.0)
					held = .7
				else:
					f.stun = maxf(f.stun,held)
					f.move = {}
				var e := ground("bubble",f.global_position,attack,30,held)
				e.target = weakref(f)
		"undertow","riptide":
			ground("whirl",resolve(origin,aim,76),attack,attack.reach,2.2,.12)
		"sea_song":
			for i in 5:ground("wave",origin,attack,46.0+i*30,.6,.2+i*.38).tint = WATER if i%2 else PINKISH
		"haunt":
			var e := ground("hex",origin+aim*14,attack,13,attack.reach/240.0)
			e.dir = aim
			e.speed = 240.0
		"wail":
			ground("shock",origin,attack,attack.reach,.42,.02)
			ground("wisps",origin,{},attack.reach,.5)
		"other_side":
			intangible = 2.6
			owner_f.health.immunity = maxf(owner_f.health.immunity,2.6)
			for i in 4:ground("wave",origin,attack,54.0+i*32,.6,.15+i*.55).follow = true
		"scrap":
			var e := ground("scrap",origin+aim*12,attack,10,attack.reach/300.0)
			e.dir = aim
			e.speed = 300.0
		"whirl":
			ground("shock",origin,attack,attack.reach,.42,.02)
			ground("gust",origin,{},attack.reach,.4).dir = aim
		"possess":
			var f = possession_target()
			if f:possess(f)
		_:return super.cast(attack)
	return true

func stepped(id: String, aim: Vector2):
	super.stepped(id,aim)
	var at: Vector2 = owner_f.global_position
	match id:
		"flutter":ground("plumes",at,{},24,.6)
		"wing_flicker":ground("motes",at,{},22,.55)
		"tidal_glide":ground("splashes",at,{},26,.5)
		"phase_shift":
			phased = false
			ground("wisps",at,{},26,.5)

# ------------------------------------------------------------------ Defence
func absorbs(amount: int) -> bool:
	if owner_f.health.god:return false
	# Intangible: nothing solid enough to strike.
	if intangible>0:return true
	if host!=null:
		# The borrowed body takes the blow instead.
		var f = host
		f.health.damage(amount,Vector2.ZERO,.06)
		if f.health.hp<=0:unpossess()
		return true
	if cocoon>0:
		cocoon = 0.0
		ground("shock",owner_f.global_position,{"id":"silk_cocoon","damage":6,"push":200},66,.4,.02)
		ground("motes",owner_f.global_position,{},40,.6)
		return true
	var soaked := super.absorbs(amount)
	if not soaked and owner_f.passive("skittish"):owner_f.boost = maxf(owner_f.boost,2.0)
	return soaked

# ------------------------------------------------------------------ Damage
func damage_for(target, attack: Dictionary) -> int:
	var mode: String = attack.get("source_kind","")
	if mode in ["turned","curse"]:return attack.damage
	var amount := super.damage_for(target,attack)
	if amount<=0 or mode in ["echo","poison","ultimate"]:return amount
	var extra := 0.0
	var id: String = attack.get("id","")
	if lit():extra += Data.PASSIVE.light
	if owner_f.passive("soft_glow") and (target.weak>0 or target.confused>0):extra += Data.PASSIVE.soft
	if owner_f.passive("encore") and (target.charmed>0 or bubbled(target)):extra += Data.PASSIVE.encore
	if owner_f.passive("resonance"):
		var key: int = target.get_instance_id()
		var stacks: int = resonance.get("stacks",0) if resonance.get("key",0)==key else 0
		extra += stacks*Data.PASSIVE.resonance
		if stacks+1==Data.PASSIVE.resonance_cap and limited("resonant",target,3):note("resonance_max")
		resonance = {"key":key,"stacks":mini(Data.PASSIVE.resonance_cap,stacks+1)}
	if owner_f.passive("between_worlds") and shaded:
		shaded = false
		extra += Data.PASSIVE.between
	if owner_f.passive("fluid_form") and flowing_edge:
		flowing_edge = false
		extra += Data.PASSIVE.flow
	var card: Array = owner_f.ProgressData.ABILITIES.get(id,[])
	if owner_f.passive("making_do") and not card.is_empty() and card[1]!=hero():extra += Data.PASSIVE.making_do
	return amount+roundi(amount*extra)

func bubbled(target) -> bool:
	return effects.any(func(e):return e.kind=="bubble" and e.target.get_ref()==target)

func on_hit(target, attack: Dictionary):
	var mode: String = attack.get("source_kind","")
	var id: String = attack.get("id","")
	var dead: bool = target.health.hp<=0
	var key: int = target.get_instance_id()
	var card: Array = owner_f.ProgressData.ABILITIES.get(id,[])
	if mode=="turned":
		if limited("confused",target,12):note("confused_hit")
		if dead:note("confused_kill")
	if mode=="possessed" and limited("hosted",target,10):note("possess_hit")
	if id in ["dive_bomb","delivery","birds_feather"] or (id in ["peck_a","peck_b","peck_c"] and owner_f.follow_time>0):
		if limited("aerial",target,10):
			note("aerial_hit")
			owner_f.gain_charge("aerial")
	if mode not in ["turned","curse","echo","ultimate"]:
		if target.charmed>0 and limited("charmed",target,10):
			note("charmed_hit")
			owner_f.gain_charge("charm")
		if bubbled(target) and id!="bubble_prison" and limited("bubble",target,8):note("bubble_combo")
		if near_light() and hero()=="moth" and limited("lit",target,20):
			note("light_hit")
			owner_f.gain_charge("light")
		if (target.weak>0 or target.confused>0) and hero()=="moth" and limited("dazed",target,10):note("dazed_hit")
	if id in ["touch_a","touch_b","touch_c"] and target.kit.resistance<=.5 and not dead:
		# Spirit Touch reaches past a heavy foe's bulk.
		target.stun = maxf(target.stun,.14)
	super.on_hit(target,attack)
	if not dead:return
	resonance.erase("key")
	if curses.has(key):spread_curse(target,curses[key])
	if owner_f.passive("pearl_diver") and not target.health.practice:
		pearls += 1
		if pearls%4==0 and pearl_heals<2 and mend(1)>0:
			pearl_heals += 1
			note("pearl")
	if owner_f.passive("shiny_things") and rng.randf()<Data.PASSIVE.shiny:
		if owner_f.arena.dungeon and owner_f.arena.running():
			owner_f.arena.visit.unbanked += 1
			note("shiny")
		elif not owner_f.arena.training and target.get_parent().get("reward_id"):
			if owner_f.progression.credit("shiny/"+target.get_parent().reward_id,1):note("shiny")

# ------------------------------------------------------------------ Curses
func curse(target, generation := 0):
	if target.health.hp<=0:return
	var long: bool = owner_f.passive("long_shadow")
	curses[target.get_instance_id()] = {"target":weakref(target),"time":5.5 if long else 4.0,"tick":.5,"generation":generation}
	owner_f.gain_charge("phase")

# A curse moves on at most twice, so it can never chain for ever.
func spread_curse(from, entry: Dictionary):
	curses.erase(from.get_instance_id())
	if entry.generation>=CURSE_GENERATIONS:return
	var left := 3 if owner_f.passive("long_shadow") else 2
	for f in opponents(from.global_position,110):
		if left<=0 or f==from or curses.has(f.get_instance_id()) or f.health.practice:continue
		curse(f,entry.generation+1)
		ground("wisps",f.global_position,{},20,.4)
		note("haunt_spread")
		left -= 1

func update_curses(dt: float):
	for key in curses.keys():
		if not curses.has(key):continue
		var entry: Dictionary = curses[key]
		var target = entry.target.get_ref()
		if not target or target.health.hp<=0:
			curses.erase(key)
			continue
		entry.time -= dt
		entry.tick -= dt
		if entry.tick<=0:
			entry.tick = .8
			fx_hit(target,{"id":"haunting","damage":2,"push":0},target.global_position,"curse")
		if entry.time<=0:curses.erase(key)

# ------------------------------------------------------------------ Time
func turned_hit(source, target, attack: Dictionary):
	var rule := {"id":"turned","damage":attack.damage*5,"push":attack.push}
	fx_hit(target,rule,source.global_position,"turned")

func _physics_process(dt: float):
	if owner_f.health.hp<=0:
		unpossess()
		return
	if not owner_f.arena.stopped and not owner_f.arena.bubble.active:
		hold_host(dt)
		cocoon = maxf(0.0,cocoon-dt)
		intangible = maxf(0.0,intangible-dt)
		update_curses(dt)
		if owner_f.passive("royal_presence"):
			for f in opponents(owner_f.global_position,62):f.slow = maxf(f.slow,.12)
		if owner_f.move.get("id","")=="phase_shift" and not phased:
			for f in opponents(owner_f.global_position,14,false):
				phased = true
				shaded = true
				note("phase")
				owner_f.gain_charge("phase")
				break
		var body = owner_f.get_parent()
		if owner_f.passive("fluid_form") and body.velocity.length()>110:
			flow_time += dt
			if flow_time>=.7:flowing_edge = true
		else:flow_time = 0.0
	super._physics_process(dt)

func _exit_tree():
	unpossess()

func step_effect(e: Dictionary,dt: float):
	if e.kind in ["note","dust","hex","scrap"]:
		e.life -= dt
		e.wait -= dt
		var old: Vector2 = e.at
		e.at += e.dir*e.speed*dt
		if not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(old,e.at,2)).is_empty():
			e.at = old
			e.life = 0.0
		if e.kind=="dust":e.speed = maxf(20.0,e.speed-dt*170)
		if e.wait<=0:
			for f in opponents(e.at,e.radius):
				var key: int = f.get_instance_id()
				if e.hits.has(key) or not fx_hit(f,e.attack,e.at,""):continue
				e.hits[key] = true
				if e.kind=="hex":
					curse(f)
					e.life = 0.0
				elif e.kind=="scrap":e.life = 0.0
		if e.life<=0:effects.erase(e)
		return
	if e.kind=="bird":
		e.life -= dt
		e.wait -= dt
		var prey = nearest(e.at,240)
		var goal: Vector2 = prey.global_position if prey and e.wait<=0 else owner_f.global_position+Vector2.from_angle(clock*2.4+e.index*.7)*46
		e.dir = e.dir.lerp(e.at.direction_to(goal),minf(1,dt*7)).normalized()
		e.at += e.dir*dt*215
		if prey and e.wait<=0 and e.at.distance_to(prey.global_position)<e.radius+prey.radius:
			fx_hit(prey,e.attack,e.at,"ultimate")
			e.wait = .85
		if e.life<=0:effects.erase(e)
		return
	if e.kind in ["dive","splat","hypnosis","song","orb","whirl","wave","bubble","gust","plumes","motes","splashes","wisps","bloom_light"]:
		e.life -= dt
		e.wait -= dt
		if e.get("follow",false):e.at = owner_f.global_position
		match e.kind:
			"dive":
				if e.wait<=0 and not e.get("landed",false):
					e.landed = true
					e.at = owner_f.global_position
					splash(e,"terrain")
					soil().toss(e.at,10,100)
					ground("plumes",e.at,{},44,.7)
					jolt(2.8)
			"splat":
				if e.wait<=0:
					splash(e,"terrain")
					e.wait = .5
					for f in opponents(e.at,e.radius):f.slow = maxf(f.slow,.7)
			"hypnosis","song":
				if e.wait<=0 and not e.get("sung",false):
					e.sung = true
					for f in opponents(e.at,e.radius):
						var side: Vector2 = f.global_position-e.at
						if side.length()>28 and absf(e.dir.angle_to(side))>deg_to_rad(e.attack.arc):continue
						if not fx_hit(f,e.attack,e.at,""):continue
						if e.kind=="hypnosis":confuse(f,4.5)
						else:charm(f,4.0)
			"orb":
				for f in opponents(e.at,150):
					var key: int = f.get_instance_id()
					if not e.hits.has(key) and not f.health.practice and e.total-e.life>.5:
						e.hits[key] = true
						note("drawn")
				if e.life<=0:
					e.hits.clear()
					splash(e,"terrain")
					ground("motes",e.at,{},e.radius,.6)
					ground("wave",e.at,{},e.radius,.45,0.0).tint = MOON
			"whirl":
				for f in opponents(e.at,e.radius):
					if control_time(f,1.0)<=0:continue
					f.push += f.global_position.direction_to(e.at)*minf(110.0,dt*760)
					f.push = f.push.limit_length(118)
					f.slow = maxf(f.slow,.15)
				if e.wait<=0:
					splash(e,"terrain")
					e.wait = .55
					e.hits.clear()
			"wave":
				if e.wait<=0 and e.attack.get("damage",0)>0 and not e.get("struck",false):
					e.struck = true
					var ultimate: bool = e.attack.id in Data.ULTIMATES
					for f in opponents(e.at,e.radius):
						fx_hit(f,e.attack,e.at,"ultimate" if ultimate else "terrain")
						weaken(f,3.5)
			"bubble":
				var target = e.target.get_ref()
				if target and target.health.hp>0:e.at = target.global_position
				else:e.life = 0.0
				if e.life<=0 and target:
					splash(e,"terrain")
					ground("splashes",e.at,{},34,.45)
		if e.life<=0:effects.erase(e)
		return
	super.step_effect(e,dt)

# ------------------------------------------------------------------ Drawing
func stamp_at(texture: Texture2D, at: Vector2, size: float, turn := 0.0, fade := 1.0, flip := false):
	var box := Vector2(texture.get_width(),texture.get_height())
	box *= size/maxf(box.x,box.y)
	draw_set_transform(at,turn,Vector2(-1 if flip else 1,1))
	draw_texture_rect(texture,Rect2(-box*.5,box),false,Color(1,1,1,fade))
	draw_set_transform(Vector2.ZERO)

# A crest of water or light: a broken ring with small curls riding it.
func crest(at: Vector2, radius: float, tint: Color, fade: float, seed_value: int):
	Organic.ring(self,at,radius,radius*.55,Color(tint,fade),3.6,seed_value)
	Organic.ring(self,at,radius*.84,radius*.46,Color(tint,fade*.55),1.8,seed_value+3)
	for i in 7:
		var p: Vector2 = at+Vector2.from_angle(i*TAU/7+seed_value)*radius*Vector2(1,.55)
		Organic.brush(self,PackedVector2Array([p+Vector2(-6,1),p+Vector2(-2,-6),p+Vector2(3,-6),p+Vector2(4,-2),p+Vector2(1,-1)]),Color(tint,fade),2.2*1.25)

func scatter(texture: Texture2D, at: Vector2, count: int, spread: float, size: float, age: float, fade: float, rise := 20.0):
	for i in count:
		var dir := Vector2.from_angle(i*2.399+at.x)*Vector2(1,.55)
		var p: Vector2 = at+dir*spread*minf(1.0,.35+age*2.2)*(.6+.4*(i%3)/2.0)+Vector2(0,-14-age*rise-3*sin(clock*7+i))
		stamp_at(texture,p,size,sin(clock*4+i)*.7,fade)

func draw_guest(e: Dictionary, at: Vector2, tint: Color, age: float) -> bool:
	var fade := clampf(e.life/.3,0,1)
	match e.kind:
		"plumes":
			for i in 7:
				var dir := Vector2.from_angle(i*2.1)*Vector2(1,.6)
				stamp_at(FEATHERS[i%2],at+dir*e.radius*minf(1,age*3)+Vector2(sin(clock*5+i)*3,-22+age*26),13,clock*2+i,fade)
		"motes":scatter(DUSTS,at,6,e.radius,13,age,fade)
		"splashes":
			scatter(BUBBLE,at,6,e.radius,9,age,fade,34)
			crest(at,e.radius*minf(1,age*3+.3),WATER,fade*.8,2)
		"wisps":
			for i in 6:
				var angle := i*TAU/6+age*4
				stamp_at(WISPS[i%2],at+Vector2(cos(angle)*e.radius*.7,sin(angle)*e.radius*.35-18-age*24),17,sin(clock*5+i)*.3,fade)
		"gust":
			for i in 3:
				var path := PackedVector2Array()
				var base: float = e.dir.angle()+(i-1)*.42
				for j in 9:
					var reach: float = e.radius*(.25+.75*j/8.0)*minf(1,age*4+.25)
					path.append(at+Vector2(0,-16)+Vector2.from_angle(base+sin(j*.9+i)*.14)*reach)
				Organic.brush(self,path,Color(PAPERY,fade),2.6*1.25)
				stamp_at(FEATHERS[i%2],path[7],11,base,fade)
		"dive":
			if not e.get("landed",false):
				Organic.ring(self,at,e.radius*.5,e.radius*.28,Color(PAPERY,.7),1.8,4)
			else:
				crest(at,e.radius*(1.1-e.life),PAPERY,fade,6)
		"splat":
			if e.wait>0 and e.total-e.life<.32:
				var t: float = (e.total-e.life)/.32
				var p: Vector2 = e.from.lerp(at,t)+Vector2(0,-40*(1-t)-16)
				Organic.dot(self,p,6,INK)
				Organic.dot(self,p,4.4,Color("eee7d0"))
			else:
				Organic.pool(self,at,e.radius*.8,e.radius*.45,Color(.91,.88,.78,.62*fade),9)
				for i in 6:
					var p: Vector2 = at+Vector2.from_angle(i*1.9+1)*Vector2(1,.55)*e.radius*(.55+.3*(i%2))
					Organic.pool(self,p,7,4,Color(.95,.92,.82,.8*fade),i)
				Organic.dot(self,at+Vector2(-5,-2),5,Color(.63,.66,.52,.7*fade),3)
		"bird":
			stamp_at(BIRDS[int(clock*11+e.index)%2],at+Vector2(0,-24+sin(clock*9+e.index)*4),30,e.dir.y*.3,fade,e.dir.x<0)
		"dust":
			for i in 5:
				var angle := clock*2.6+i*1.26
				stamp_at(DUSTS,at+Vector2(cos(angle)*e.radius*.6,sin(angle)*e.radius*.35-16),18,angle*.4,.85*fade)
		"hypnosis":
			for i in 14:
				var angle: float = e.dir.angle()+(i/13.0-.5)*deg_to_rad(e.attack.arc*2)
				var p: Vector2 = at+Vector2.from_angle(angle)*e.radius*minf(1,age*2.6)*(.45+.55*((i*5)%7)/6.0)
				stamp_at(DUSTS,p+Vector2(0,-16),16,clock*3+i,fade)
				if i%3==0:spiral(p+Vector2(0,-30),7,Color(PINKISH,fade))
		"orb":
			var pulse: float = 1.0+.08*sin(clock*8)+maxf(0,.5-e.life)*.9
			for i in 8:
				var angle := i*TAU/8+clock*.8
				var p: Vector2 = at+Vector2(cos(angle)*e.radius*.5,sin(angle)*e.radius*.28-6)
				Organic.brush(self,PackedVector2Array([p,(p).lerp(p+Vector2.from_angle(angle)*Vector2(9,5),.5),p+Vector2.from_angle(angle)*Vector2(9,5)]),Color(MOON,.6),2.2*1.25)
			stamp_at(ORB,at+Vector2(0,-28+3*sin(clock*3)),38*pulse,sin(clock)*.2,1.0)
		"bloom_light":
			for i in 10:
				var angle := i*TAU/10+clock*.4
				var p: Vector2 = at+Vector2(cos(angle)*e.radius*.6,sin(angle)*e.radius*.34-10-6*sin(clock*2+i))
				stamp_at(ORB,p,15,angle,fade*.85)
		"wave":
			if e.wait<=0:
				var grow := minf(1.0,(-e.wait)/.22)
				var colour: Color = e.get("tint",SPECTRE)
				crest(at,e.radius*(.45+.55*grow),colour,fade,int(e.radius))
				if e.attack.get("id","")=="sea_song":scatter(NOTES[int(e.radius)%2],at,5,e.radius*.7,15,age,fade)
				elif e.attack.get("id","")=="other_side":scatter(WISPS[0],at,6,e.radius*.8,16,age,fade)
				else:scatter(DUSTS,at,6,e.radius*.8,13,age,fade)
		"note":
			var p := at+Vector2(0,-19+5*sin(age*26))
			stamp_at(NOTES[e.index%2],p,19,sin(age*18)*.3,fade)
			for i in 2:
				var back: Vector2 = p-e.dir*(10+i*8)
				var side: Vector2 = e.dir.orthogonal()*(8-i*2)
				Organic.brush(self,PackedVector2Array([back+side,back+e.dir*4,back-side]),Color(WATER,fade*(.8-i*.3)),2.2*1.25)
		"song":
			for i in 3:
				var reach: float = e.radius*fposmod(age*1.6+i*.33,1.0)
				var path := PackedVector2Array()
				for j in 11:
					var angle: float = e.dir.angle()+(j/10.0-.5)*deg_to_rad(e.attack.arc*2)
					path.append(at+Vector2(0,-16)+Vector2.from_angle(angle)*(reach+3*sin(j*2.2+clock*9)))
				Organic.brush(self,path,Color(PINKISH if i%2 else WATER,fade),3.0*1.25)
				stamp_at(NOTES[i%2],path[3+i*2]+Vector2(0,-6),16,sin(clock*6+i)*.4,fade)
		"whirl":
			for i in 4:
				var path := PackedVector2Array()
				for j in 10:
					var angle := clock*4.5+i*TAU/4+j*.28
					var reach: float = e.radius*(1.0-j/12.0)
					path.append(at+Vector2(cos(angle)*reach,sin(angle)*reach*.55))
				Organic.brush(self,path,Color(WATER,.9*fade),3.2-i*.3*1.25)
			scatter(BUBBLE,at,4,e.radius*.6,9,fmod(age,.7),fade,26)
		"bubble":
			var wobble := sin(clock*7)*.05
			stamp_at(BUBBLE,at+Vector2(0,-24+sin(clock*3)*3),62*(1.0+wobble),wobble,fade)
		"hex":
			stamp_at(WISPS[int(clock*9)%2],at+Vector2(0,-18),24,e.dir.angle()+PI*.5,fade)
		"scrap":
			var p := at+Vector2(0,-19)
			Organic.pool(self,p,7,6.4,PAPERY,int(clock*16))
			Organic.brush(self,PackedVector2Array([p+Vector2(-4,-2),p+Vector2(1,1),p+Vector2(-1,4)]),Color("8a6a4c"),1.4*1.25)
		_:return super.draw_guest(e,at,tint,age)
	return true

func spiral(at: Vector2, radius: float, color: Color):
	var path := PackedVector2Array()
	for i in 18:path.append(at+Vector2.from_angle(i*.6+clock*5)*radius*i/17.0)
	Organic.brush(self,path,color,1.8*1.25)

func _draw():
	super._draw()
	for f in owner_f.arena.fighters:
		if f.hero or f.health.hp<=0:continue
		var at: Vector2 = f.global_position
		if f.confused>0:
			spiral(at+Vector2(-8,-50),7,PINKISH)
			spiral(at+Vector2(9,-55),6,MOON)
		if f.charmed>0:
			for i in 2:stamp_at(NOTES[i],at+Vector2(-9+i*18,-52+3*sin(clock*6+i*2)),13,sin(clock*4+i)*.3)
		if f.weak>0:
			for i in 2:
				var p: Vector2 = at+Vector2(-7+i*14,-46+fmod(clock*14+i*6,10.0))
				Organic.brush(self,PackedVector2Array([p+Vector2(-4,-3),p,p+Vector2(4,-3)]),Color("9aa6d8"),2.2*1.25)
		if curses.has(f.get_instance_id()):
			stamp_at(WISPS[int(clock*5)%2],at+Vector2(10*sin(clock*3),-48),18)
	var here: Vector2 = owner_f.global_position
	if host!=null:
		stamp_at(WISPS[0],here+Vector2(0,-52+3*sin(clock*5)),22)
		for i in ceili(host_time):Organic.dot(self,here+Vector2(-14+i*5,9),2.0,SPECTRE,i)
	if cocoon>0:
		for i in 5:
			var path := PackedVector2Array()
			for j in 9:
				var angle := j*TAU/8+i*.7+clock*.6
				path.append(here+Vector2(cos(angle)*(17+i),sin(angle)*(9+i*.4)-30+i*6))
			Organic.brush(self,path,Color(MOON,.75),1.4*1.25)
	if shaded:Organic.ring(self,here,18,9,Color(SPECTRE,.9),1.8,6)
	if flowing_edge:Organic.ring(self,here,19,10,Color(WATER,.9),1.8,7)
	if lit():
		for i in 4:
			var angle := clock*2.2+i*PI/2
			Organic.dot(self,here+Vector2(cos(angle)*18,sin(angle)*8-26),2.2,MOON,i)
