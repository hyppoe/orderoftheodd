extends "res://scripts/combat/order_field.gd"
# Toaster, Brick, Turtle and Zombie: heat, stagger, absorption and lifesteal.
# Shared abilities keep the same behaviour whichever guest equips them.
const STAGGER = {"brick_jab":1.0,"brick_cross":1.0,"keystone":2.0,"demolition":3.0,"stone_orbit":.5,
	"tremor_line":2.0,"cathedral_fall":2.0}
const STAGGER_LIMIT := 4.0
const FLINCH := .2
const STONE := Color("9b5f4e")
const CRUST := Color("c67f3f")
const BREAD := Color("f4c86c")
const SPARK := Color("f7dc82")
const LIGHT := Color("efcb78")
const BONE := Color("a2a873")
const BLOSSOM := Color("e2a196")
const TOAST_STONES = [preload("res://assets/illustrated/brick_s1.svg"),preload("res://assets/illustrated/brick_s2.svg"),
	preload("res://assets/illustrated/brick_s3.svg")]

var heat := 0.0
var heat_rest := 0.0
var resolve_stored := 0
var empowered := false
var guard_open := false
var moss_bank := 0
var moss_heals := 0
var blows_taken := 0
var stubborn_used := false
var drink := 0.0
var drink_gap := 0.0
var stagger := {}
var credit_count := {}

func hero() -> String:
	return owner_f.hero_id

func note(tag: String):
	owner_f.progress_event(tag)

# Repeatable events stop paying after a few from the same foe, so one long-lived
# target or an endless stream of summons cannot be farmed.
func limited(tag: String, target, most: int) -> bool:
	var key := tag+str(target.get_instance_id())
	var count: int = credit_count.get(key,0)
	if count>=most:return false
	credit_count[key] = count+1
	return true

func desperate() -> bool:
	return owner_f.passive("desperate_manners") and owner_f.health.hp<=owner_f.health.maximum*.35

# ------------------------------------------------------------------ Casting
func stoke(attack: Dictionary):
	if hero()!="toaster" or attack.id in Data.ULTIMATES:return
	var value: float = Data.HEAT.borrowed
	if attack.id in owner_f.kit.combo:value = Data.HEAT.main
	elif attack.id in Data.KITS.toaster.specials:value = Data.HEAT.special
	heat = minf(Data.HEAT.maximum,heat+value)
	heat_rest = Data.HEAT.rest
	if heat>=Data.HEAT.maximum:vent()

func vent():
	heat = Data.HEAT.after_vent
	ground("shock",owner_f.global_position,{"id":"vent","damage":7,"push":190},72,.42,.02)
	ground("sparks",owner_f.global_position,{},46,.4)
	note("vent")

func cast(attack: Dictionary) -> bool:
	stoke(attack)
	var effect: String = Data.EFFECTS.get(attack.id,"")
	var origin := here()
	var aim: Vector2 = owner_f.aim
	match effect:
		"toast":
			var e := ground("toast",origin,attack,10 if attack.id!="toast_c" else 14,attack.reach/340.0)
			e.dir = aim
			e.speed = 340.0
		"pop":
			var far := resolve(origin,aim,128)
			var e := ground("pop",origin,attack,36+heat*.28,maxf(.12,origin.distance_to(far)/300.0))
			e.dir = origin.direction_to(far)
			e.speed = 300.0
		"arc":
			chain_from(origin,aim,attack)
		"crumbs":
			for i in 5:
				var p := resolve(origin,aim.rotated((i-2)*.36),42.0+(i%2)*30)
				var e := ground("crumbs",p,attack,23,2.8,.14+i*.05)
				e.dir = aim
		"breakfast":
			for i in 10:
				var p := origin+Vector2.from_angle(i*2.399+aim.angle())*(24+(i%4)*29)*Vector2(1,.8)
				ground("toast_rain",p,attack,42,.72+i*.09,.3+i*.09)
		"demolition":
			ground("shock",origin,attack,attack.reach,.5,.02)
			soil().toss(origin,22,135)
			jolt(3.4)
		"orbit":
			ground("orbit",origin,attack,attack.reach,3.0,.05)
		"tremor_line":
			for i in 5:
				var p := resolve(origin,aim,30.0+i*30)
				if i>0 and effects.back().at.distance_to(p)<13:break
				ground("eruption",p,attack,34,.64+i*.09,.08+i*.09)
		"cathedral":
			for i in 9:
				var p := origin if i==0 else resolve(origin,Vector2.from_angle(i*2.399+aim.angle()),36+(i%4)*27)
				ground("boulder",p,attack,46,.85+i*.08,.34+i*.08)
		"guard":
			guard_open = true
			resolve_stored = 0
		"ward":
			ground("ward",origin,attack,attack.reach,4.0,.1)
		"bloom":
			var e := ground("ward",origin,attack,116,4.5,.06)
			e.follow = true
			ground("shock",origin,attack,128,.6,.02)
			mend(2)
		"grasp","limb":
			var far := resolve(origin,aim,attack.reach)
			var e := ground(effect,origin,attack,13,maxf(.12,origin.distance_to(far)/285.0))
			e.dir = origin.direction_to(far)
			e.speed = 285.0
		"waltz":
			ground("waltz",origin,attack,attack.reach,attack.live,.04)
		"night":
			for i in 8:
				var p := origin+Vector2.from_angle(i*TAU/8+aim.angle())*(48+(i%3)*30)*Vector2(1,.75)
				ground("grip",p,attack,44,1.5,.28+i*.07)
		_:return super.cast(attack)
	return true

func chain_from(origin: Vector2, aim: Vector2, attack: Dictionary):
	var best
	var score := INF
	for f in opponents(origin,attack.reach):
		var side: Vector2 = f.global_position-origin
		if side.length()>30 and absf(aim.angle_to(side))>deg_to_rad(attack.arc):continue
		if side.length()<score:
			best = f
			score = side.length()
	var points := [origin+Vector2(0,-18)]
	var struck := []
	var leaps := 4 if owner_f.passive("conductive") else 3
	while best and struck.size()<leaps:
		struck.append(best)
		var from: Vector2 = best.global_position
		points.append(from+Vector2(0,-15))
		if struck.size()>1:note("chain")
		fx_hit(best,attack,points[points.size()-2],"terrain")
		best = null
		score = 96.0
		for f in opponents(from,96):
			if f in struck or from.distance_to(f.global_position)>=score:continue
			best = f
			score = from.distance_to(f.global_position)
	if struck.is_empty():points.append(origin+aim*attack.reach*.7+Vector2(0,-18))
	var e := ground("arc",origin,attack,8,.24)
	e.points = points

func soil():
	var arena = owner_f.arena
	var node = arena.get_node_or_null("Soil")
	if not node:
		node = preload("res://scripts/combat/earth.gd").new()
		node.name = "Soil"
		node.tint = node.terrain(arena)
		arena.add_child(node)
		arena.move_child(node,arena.get_node("Depth").get_index())
	return node

func jolt(amount: float):
	if owner_f.arena.prefs.waves:owner_f.arena.shake = maxf(owner_f.arena.shake,amount)

func mend(amount: int) -> int:
	var before: int = owner_f.health.hp
	owner_f.health.hp = mini(owner_f.health.maximum,before+amount)
	return owner_f.health.hp-before

# ------------------------------------------------------------------ Defence
func guarding() -> bool:
	return not owner_f.move.is_empty() and owner_f.move.id=="shell_guard" and owner_f.active()

func reflecting(at: Vector2) -> bool:
	if guarding() or owner_f.move.get("id")=="shell_spin":return true
	return effects.any(func(e):return e.kind=="ward" and e.total-e.life>.1 and at.distance_to(e.at)<e.radius)

func reflected():
	note("reflect")
	owner_f.gain_charge("absorb")

# Returns true when the blow is soaked instead of costing health.
func absorbs(amount: int) -> bool:
	if owner_f.health.god:return false
	if guarding():
		resolve_stored = mini(12,resolve_stored+amount)
		for i in amount:note("absorb")
		owner_f.gain_charge("absorb")
		if owner_f.passive("moss_mend") and moss_heals<3:
			moss_bank += amount
			while moss_bank>=3 and moss_heals<3:
				moss_bank -= 3
				moss_heals += 1
				if mend(1)>0:note("mend")
		ground("glitter",owner_f.global_position,{},30,.26)
		return true
	if owner_f.passive("mortar"):
		blows_taken += 1
		if blows_taken%3==0:
			note("shrug")
			soil().toss(owner_f.global_position,5,55)
			return true
	return false

# A blow that would end the visit is refused once in each room.
func refuses() -> bool:
	if stubborn_used or not owner_f.passive("refuses_rest"):return false
	stubborn_used = true
	owner_f.health.immunity = 1.4
	ground("glitter",owner_f.global_position,{},42,.6)
	note("refuse")
	return true

func struck_by(attacker):
	if not owner_f.passive("thorned_ruins") or attacker.health.hp<=0:return
	if attacker.global_position.distance_to(owner_f.global_position)>100:return
	if fx_hit(attacker,{"id":"thorns","damage":3,"push":80},owner_f.global_position,"echo"):note("thorn")

func release_guard():
	guard_open = false
	var attack := Moves.get_move("shell_guard")
	attack.damage = 9+mini(14,resolve_stored*2)+owner_f.progression.owned("shell_guard")
	ground("shock",owner_f.global_position,attack,attack.reach+resolve_stored*2,.46,.01)
	soil().toss(owner_f.global_position,8,90)
	if resolve_stored>0:
		note("counter")
		if owner_f.passive("elder_patience"):empowered = true
		jolt(3.0)
	resolve_stored = 0

# ------------------------------------------------------------------ Damage
func damage_for(target, attack: Dictionary) -> int:
	var amount := super.damage_for(target,attack)
	var mode: String = attack.get("source_kind","")
	if amount<=0 or mode in ["echo","poison","ultimate"]:return amount
	var extra := 0.0
	if heat>=Data.HEAT.hot and owner_f.passive("thermostat"):extra += Data.PASSIVE.hot_bonus
	if target.stun>FLINCH and owner_f.passive("crumbling_blow"):
		extra += Data.PASSIVE.crumble
		if limited("crumble",target,6):note("crumble")
	if desperate():extra += Data.PASSIVE.desperate
	if empowered and attack.get("id","") in owner_f.kit.combo:
		extra += Data.PASSIVE.patience
		empowered = false
	return amount+roundi(amount*extra)

func on_hit(target, attack: Dictionary):
	var key: int = target.get_instance_id()
	var status: Dictionary = statuses.get(key,{}).duplicate()
	var dead: bool = target.health.hp<=0
	var mode: String = attack.get("source_kind","")
	var id: String = attack.get("id","")
	super.on_hit(target,attack)
	if mode=="poison" and target.get_parent().get_script().resource_path.ends_with("gardener.gd") and limited("boss_poison",target,160):note("boss_poison")
	if mode in ["summon","offspring"]:
		if allies.size()>=6 and limited("troupe",target,8):note("troupe")
		if dead and status.get("mark",0)>0:note("marked_kill")
	if id=="flash_flood":note("flood_hit")
	if mode in ["trap","decoy","balloon"] and dead and effects.any(func(e):return e.kind=="decoy"):note("trick_mix")
	if id=="surprise_excavation" and limited("under",target,2):note("under_strike")
	if id=="thorns":return
	if dead:
		if heat>=Data.HEAT.hot and hero()=="toaster":note("hot_kill")
		if owner_f.health.hp<=owner_f.health.maximum*.35:note("low_kill")
		if id in owner_f.kit.combo and hero()=="rat" and status.get("poison",0)>0:note("gnaw_kill")
		if owner_f.ProgressData.ABILITIES.has(id) and owner_f.ProgressData.ABILITIES[id][1]!=hero():note("shared_kill")
		stagger.erase(key)
	elif STAGGER.has(id) and target.stun<=FLINCH:
		stagger[key] = stagger.get(key,0.0)+STAGGER[id]
		if stagger[key]>=STAGGER_LIMIT:
			stagger.erase(key)
			target.stun = .95
			if target.kit.resistance>.5:target.move = {}
			ground("stars",target.global_position,{},target.radius+6,.95)
			note("stagger")
			owner_f.gain_charge("stagger")
	if id=="keystone" and owner_f.passive("rubble") and effects.filter(func(e):return e.kind=="rubble").size()<4:
		ground("rubble",target.global_position,{},36,2.6)
		soil().toss(target.global_position,7,70)
	if owner_f.passive("second_helping") and mode!="poison":
		var share: float = Data.PASSIVE.drink*(2.0 if desperate() else 1.0)
		drink = minf(2.0,drink+attack.get("damage",1)*share)

func splash(entry: Dictionary, mode: String, tainted := false):
	super.splash(entry,mode,tainted)
	if entry.hits.size()>=3 and not entry.get("multi",false):
		entry.multi = true
		note("multi")

func on_dodge():
	super.on_dodge()
	if owner_f.kit.evade=="scramble":note("scramble")

# A dodge was started, whether or not anything was evaded.
func stepped(id: String, aim: Vector2):
	if id=="pop_up":
		heat = maxf(0.0,heat-Data.HEAT.dodge)
		if owner_f.passive("warm_welcome"):
			ground("crumbs",owner_f.global_position,{"id":"warm_welcome","damage":2,"push":20},24,1.8,.2)
	if id in ["scramble","lurch","scatter","shell_spin","pop_up"]:
		soil().toss(owner_f.global_position,4 if id!="scramble" else 6,46,-aim)

# ------------------------------------------------------------------ Time
func _physics_process(dt: float):
	if owner_f.health.hp>0 and not owner_f.arena.stopped and not owner_f.arena.bubble.active:
		heat_rest = maxf(0.0,heat_rest-dt)
		if heat_rest<=0:heat = maxf(0.0,heat-Data.HEAT.decay*dt)
		if guard_open and not guarding() and (owner_f.move.is_empty() or owner_f.elapsed>=owner_f.move.wind+owner_f.move.live):
			release_guard()
		drink_gap = maxf(0.0,drink_gap-dt)
		if drink>=1.0 and drink_gap<=0:
			drink -= 1.0
			drink_gap = .55
			if mend(1)>0:
				note("lifesteal")
				owner_f.gain_charge("drain")
				ground("drink",owner_f.global_position,{},18,.5)
	super._physics_process(dt)

func step_effect(e: Dictionary,dt: float):
	if e.kind in ["toast","pop","grasp","limb"]:
		e.life -= dt
		e.wait -= dt
		var old: Vector2 = e.at
		e.at += e.dir*e.speed*dt
		var walled: bool = not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(old,e.at,2)).is_empty()
		if walled:
			e.at = old
			e.life = 0.0
		if e.kind=="pop" and not opponents(e.at,e.radius*.35).is_empty():e.life = 0.0
		if e.kind in ["toast","grasp"]:
			for f in opponents(e.at,e.radius):
				if e.kind=="grasp":
					var cling := ground("cling",f.global_position,e.attack,18,1.25,.02)
					cling.target = weakref(f)
					cling.ticks = 4
					fx_hit(f,e.attack,e.at,"terrain")
				else:
					fx_hit(f,e.attack,e.at,"")
					if heat>=Data.HEAT.hot:ground("sparks",f.global_position,{},22,.25)
				e.life = 0.0
				break
		if e.life<=0:
			if e.kind=="pop":
				ground("shock",e.at,e.attack,e.radius,.38,.01)
				ground("sparks",e.at,{},e.radius,.34)
				jolt(2.2)
			elif e.kind=="limb":
				ground("shock",e.at,e.attack,46,.34,.01)
				soil().toss(e.at,7,80)
			effects.erase(e)
		return
	if e.kind=="cling":
		e.life -= dt
		e.wait -= dt
		var target = e.target.get_ref()
		if target and target.health.hp>0:
			e.at = target.global_position
			if e.wait<=0 and e.ticks>0:
				e.ticks -= 1
				e.wait = .3
				fx_hit(target,{"id":"grasping_hand","damage":2,"push":0},e.at,"terrain")
		else:e.life = 0.0
		if e.life<=0:effects.erase(e)
		return
	if e.kind in ["shock","boulder","toast_rain","grip","orbit","ward","waltz","crumbs"]:
		e.life -= dt
		e.wait -= dt
		if e.kind in ["orbit","waltz"] or e.get("follow",false):e.at = owner_f.global_position
		if e.wait<=0 and e.attack.get("damage",0)>0:
			var ultimate: bool = e.attack.id in Data.ULTIMATES
			match e.kind:
				"shock":
					splash(e,"ultimate" if ultimate else ("echo" if e.attack.id in ["vent","shell_guard"] else "terrain"))
					e.wait = 9.0
				"boulder","toast_rain":
					splash(e,"ultimate")
					e.wait = 9.0
					soil().toss(e.at,6 if e.kind=="boulder" else 3,75)
					if e.kind=="boulder":jolt(2.0)
				"grip":
					splash(e,"ultimate")
					e.wait = .42
					e.hits.clear()
					if not opponents(e.at,e.radius).is_empty() and owner_f.passive("second_helping"):drink = minf(2.0,drink+.35)
				"orbit","waltz","crumbs","ward":
					splash(e,"terrain")
					e.wait = {"orbit":.55,"waltz":.17,"crumbs":.8,"ward":1.0}[e.kind]
					e.hits.clear()
		if e.life<=0:effects.erase(e)
		return
	if e.kind=="rubble":
		for f in opponents(e.at,e.radius):f.slow = .15
	if e.kind=="eruption" and not e.get("thrown",false) and e.wait<=dt:
		e.thrown = true
		soil().toss(e.at,9,95)
		jolt(2.4)
	if e.kind=="sink" and Engine.get_physics_frames()%7==0:
		soil().disturb(e.at+Vector2.from_angle(e.life*9)*e.radius*.55*Vector2(1,.55),Vector2.from_angle(e.life*9+1.6),1.0)
	super.step_effect(e,dt)

# ------------------------------------------------------------------ Drawing
const TOASTS = [preload("res://assets/illustrated/fx_toast0.svg"),preload("res://assets/illustrated/fx_toast1.svg")]
const CRUMBS = [preload("res://assets/illustrated/fx_crumb0.svg"),preload("res://assets/illustrated/fx_crumb1.svg"),preload("res://assets/illustrated/fx_crumb2.svg"),preload("res://assets/illustrated/fx_crumb3.svg")]
const ZAPS = [preload("res://assets/illustrated/fx_zap0.svg"),preload("res://assets/illustrated/fx_zap1.svg"),preload("res://assets/illustrated/fx_zap2.svg")]
const HANDS = [preload("res://assets/illustrated/fx_hand0.svg"),preload("res://assets/illustrated/fx_hand1.svg")]
const ARM = preload("res://assets/illustrated/fx_arm.svg")
const LEG = preload("res://assets/illustrated/fx_leg.svg")
const STARS = [preload("res://assets/illustrated/fx_star0.svg"),preload("res://assets/illustrated/fx_star1.svg")]

func piece(points: Array, at: Vector2, turn: float, fill: Color, width := 2.0):
	var shape := PackedVector2Array()
	for v in points:shape.append(at+v.rotated(turn))
	draw_colored_polygon(shape,fill)
	shape.append(shape[0])
	draw_polyline(shape,Color(INK,fill.a),width,true)

func toast_slice(at: Vector2, turn: float, size: float, fade := 1.0):
	var scale := size*15.0
	Earth.stamp(self,TOASTS[int(at.x+at.y)%2 if size<1.0 else 0],at,Vector2(scale,scale*1.09),turn,Color(1,1,1,fade))

func severed_hand(at: Vector2, turn: float, size: float):
	Earth.stamp(self,HANDS[int(at.x)%2],at,Vector2(26,17)*size*.9,turn,Color.WHITE)

func bolt(a: Vector2, b: Vector2, fade: float):
	var span := a.distance_to(b)
	if span<2.0:return
	var variant := (int(a.x+a.y)+int(clock*18.0))%3
	draw_set_transform(a,a.angle_to_point(b)+PI,Vector2(span/120.0,1.0))
	draw_texture_rect(ZAPS[variant],Rect2(-120,-14,120,28),false,Color(1,1,1,fade))
	draw_set_transform(Vector2.ZERO)

func draw_guest(e: Dictionary, at: Vector2, tint: Color, age: float) -> bool:
	var fade := clampf(e.life/.3,0,1)
	match e.kind:
		"toast":
			toast_slice(at+Vector2(0,-19),age*17,1.25 if e.attack.id=="toast_c" else .9)
			Organic.brush(self,PackedVector2Array([at+Vector2(0,-19)-e.dir*13,(at+Vector2(0,-19)-e.dir*13).lerp(at+Vector2(0,-19)-e.dir*25,.5),at+Vector2(0,-19)-e.dir*25]),Color("e77b45"),3.0*1.25)
		"pop":
			var p := at+Vector2(0,-18-sin(PI*clampf(age/e.total,0,1))*30)
			toast_slice(p,age*13,1.3)
			Organic.dot(self,p+Vector2(6,-9),3.0,Color("f08a3f"),1)
		"arc":
			for i in e.points.size()-1:bolt(e.points[i],e.points[i+1],fade)
		"sparks":
			for i in 6:
				var dir := Vector2.from_angle(i*1.07+e.radius)*Vector2(1,.6)
				var p: Vector2 = at+Vector2(0,-12)+dir*e.radius*minf(1,age*6)
				bolt(p,p+dir*9,fade)
		"crumbs":
			for i in 6:
				var p: Vector2 = at+Vector2.from_angle(i*2.4+e.total)*Vector2(1,.55)*(6+i*3)
				Earth.stamp(self,CRUMBS[i%4],p,Vector2(7,7)*(.8+.1*(i%3)),i*1.3,Color(1,1,1,fade))
				if i%2==0:Organic.dot(self,p+Vector2(1,-6-3*sin(clock*9+i)),2.2,Color("ef9a45",fade),i)
		"toast_rain":
			if e.wait>0 and e.wait<5.0:
				ring_art(at,e.radius*.5,Color(CRUST,.7))
				toast_slice(at+Vector2(0,-minf(170,e.wait*330)-12),clock*9,1.4)
			else:
				ring_art(at,e.radius*(1.2-e.life),Color(SPARK,fade))
				toast_slice(at+Vector2(0,-6),.4,1.2,fade)
		"boulder":
			var art: Texture2D = TOAST_STONES[int(e.total*10)%3]
			if e.wait>0 and e.wait<5.0:
				Organic.ring(self,at,e.radius*.6,e.radius*.34,Color(STONE,.8),2.0,int(e.total*7))
				draw_texture_rect(art,Rect2(at+Vector2(-19,-minf(190,e.wait*360)-38),Vector2(38,38)),false)
			else:
				draw_texture_rect(art,Rect2(at+Vector2(-19,-30),Vector2(38,38)),false,Color(1,1,1,fade))
		"shock":
			if e.total-e.life>.02:
				var grow := minf(1.0,(e.total-e.life)/.22)
				fade = clampf(e.life/(e.total*.7),0,1)
				var shade: Color = {"shell_guard":LIGHT,"vent":SPARK,"pop_bomb":Color("e98d46"),"sanctuary_bloom":BLOSSOM,"limb_lob":BONE}.get(e.attack.id,EARTH)
				ring_art(at,e.radius*grow,Color(shade,fade))
				for i in 9:
					var dir := Vector2.from_angle(i*.7+e.radius)*Vector2(1,.55)
					var p: Vector2 = at+dir*e.radius*grow*.9
					Earth.stamp(self,Earth.CLODS[i%7],p+Vector2(0,-9*sin(PI*grow)),Vector2.ONE*(7+i%3*2),i*.9,Color(shade.lerp(Color.WHITE,.6),fade))
		"orbit":
			for i in 4:
				var angle := clock*5.2+i*TAU/4
				var p: Vector2 = at+Vector2(cos(angle)*e.radius*.82,sin(angle)*e.radius*.45-17)
				draw_texture_rect(TOAST_STONES[i%3],Rect2(p-Vector2(10,10),Vector2(20,20)),false,Color(1,1,1,fade))
		"ward":
			Organic.ring(self,at,e.radius,e.radius*.55,Color(LIGHT,.8*fade),2.6,5)
			for i in 7:
				var angle := i*TAU/7+clock*.8
				var p: Vector2 = at+Vector2(cos(angle)*e.radius,sin(angle)*e.radius*.55-8-5*sin(clock*3+i))
				if e.radius>100:piece([Vector2(-4,0),Vector2(0,-4),Vector2(4,0),Vector2(0,3)],p,angle,Color(BLOSSOM,fade),1.4)
				else:
					Organic.dot(self,p,3.6,Color(INK,fade),i)
					Organic.dot(self,p,2.3,Color(LIGHT,fade),i)
		"waltz":
			for i in 3:
				var angle := clock*15+i*TAU/3
				var path := PackedVector2Array()
				for j in 8:path.append(at+Vector2(cos(angle-j*.16)*e.radius,sin(angle-j*.16)*e.radius*.55-18))
				Organic.brush(self,path,Color(INK,fade),6.0*1.25)
				Organic.brush(self,path,Color(BONE,fade),3.0*1.25)
				severed_hand(path[0],angle+1.5,.8)
		"grasp":
			severed_hand(at+Vector2(0,-18),e.dir.angle(),1.15)
		"limb":
			var p := at+Vector2(0,-16-sin(PI*clampf(age/e.total,0,1))*34)
			if int(e.total*100)%3==0:Earth.stamp(self,LEG,p,Vector2(26,14),age*13,Color.WHITE)
			elif int(e.total*100)%3==1:Earth.stamp(self,ARM,p,Vector2(30,14),age*15,Color.WHITE)
			else:severed_hand(p,age*14,1.1)
		"cling":
			severed_hand(at+Vector2(0,-22+2*sin(clock*14)),1.2+sin(clock*11)*.25,.95)
		"grip":
			if e.total-e.life>.28:
				var rise := minf(1.0,(e.total-e.life-.28)*4.0)*fade
				for k in [-1,1]:severed_hand(at+Vector2(k*11,-6-12*maxf(0,rise)+2*sin(clock*13+k)),-1.55+k*.3,1.2)
			Organic.dot(self,at+Vector2(0,3),7.0,Color("4f3930",.8*fade),2)
		"rubble":
			for i in 5:
				var p: Vector2 = at+Vector2.from_angle(i*2.3)*Vector2(1,.5)*(8+i*5)
				Earth.stamp(self,Earth.CLODS[4+i%3],p,Vector2.ONE*(10+i%2*4),i*.8,Color(1,1,1,fade))
		"stars":
			for i in 3:
				var p: Vector2 = at+Vector2(cos(clock*8+i*2.1)*13,sin(clock*8+i*2.1)*4-49)
				Earth.stamp(self,STARS[i%2],p,Vector2(9,9),clock*2+i,Color.WHITE)
		"drink":
			for i in 3:
				var p: Vector2 = at+Vector2((i-1)*9,-14-age*46-i*3)
				piece([Vector2(0,-4),Vector2(3,1),Vector2(0,4),Vector2(-3,1)],p,0,Color("b9c470",fade),1.4)
		_:return false
	return true

func _draw():
	super._draw()
	var at: Vector2 = owner_f.global_position
	if owner_f.hero_id=="toaster" and heat>1:
		var hot := heat>=Data.HEAT.hot
		for i in 5:
			var lit := heat>=20.0*i+4
			var p := at+Vector2(-16+i*8,9)
			Organic.dot(self,p,3.6,INK,i)
			Organic.dot(self,p,2.5,(Color("e8703f") if hot else Color("e6b45f")) if lit else Color("6d5648"),i)
	if guarding():
		Organic.ring(self,at+Vector2(0,-19),34,30,Color(LIGHT,.9),2.6,9)
		for i in mini(12,resolve_stored):Organic.dot(self,at+Vector2(-22+i*4,9),2.0,LIGHT,i)
	if empowered:Organic.ring(self,at,19,9,Color(SPARK,.85),1.8,4)
