extends Node2D
const Data = preload("res://resources/characters/order.gd")
const Moves = preload("res://resources/combat/moves.gd")
const BUNNY = preload("res://assets/illustrated/order_bunny.svg")
const RAT = preload("res://assets/illustrated/order_rat.svg")
const Organic = preload("res://scripts/art/organic.gd")
const Earth = preload("res://scripts/combat/earth.gd")
const CARDS = [preload("res://assets/illustrated/fx_card0.svg"),preload("res://assets/illustrated/fx_card1.svg"),preload("res://assets/illustrated/fx_card2.svg"),
	preload("res://assets/illustrated/fx_card3.svg"),preload("res://assets/illustrated/fx_card4.svg"),preload("res://assets/illustrated/fx_card5.svg"),
	preload("res://assets/illustrated/fx_card6.svg"),preload("res://assets/illustrated/fx_card7.svg")]
const BALLOONS = [preload("res://assets/illustrated/fx_balloon0.svg"),preload("res://assets/illustrated/fx_balloon1.svg"),preload("res://assets/illustrated/fx_balloon2.svg"),
	preload("res://assets/illustrated/fx_balloon3.svg"),preload("res://assets/illustrated/fx_balloon4.svg")]
const PROPS = [preload("res://assets/illustrated/fx_ball0.svg"),preload("res://assets/illustrated/fx_ball1.svg"),preload("res://assets/illustrated/fx_club2.svg"),
	preload("res://assets/illustrated/fx_club3.svg"),preload("res://assets/illustrated/fx_ring4.svg"),preload("res://assets/illustrated/fx_pin5.svg"),
	preload("res://assets/illustrated/fx_cube6.svg")]
const BOX = preload("res://assets/illustrated/fx_box.svg")
const CONFETTI = [preload("res://assets/illustrated/fx_confetti0.svg"),preload("res://assets/illustrated/fx_confetti1.svg"),preload("res://assets/illustrated/fx_confetti2.svg"),
	preload("res://assets/illustrated/fx_confetti3.svg"),preload("res://assets/illustrated/fx_confetti4.svg"),preload("res://assets/illustrated/fx_confetti5.svg"),
	preload("res://assets/illustrated/fx_confetti6.svg"),preload("res://assets/illustrated/fx_confetti7.svg"),preload("res://assets/illustrated/fx_confetti8.svg")]
const DUST_RINGS = [preload("res://assets/illustrated/fx_dustring0.svg"),preload("res://assets/illustrated/fx_dustring1.svg"),preload("res://assets/illustrated/fx_dustring2.svg")]
const INK = Color("3a282b")
const POISON = Color("a1aa55")
const CIRCUS = Color("d38a6e")
const EARTH = Color("b88a60")
const MAGIC = Color("d6b294")

var owner_f
var rng := RandomNumberGenerator.new()
var effects: Array[Dictionary] = []
var allies: Array[Dictionary] = []
var statuses := {}
var clock := 0.0
var trail := 0.0
var trail_attack := {}
var rally := 0.0
var critical := 0.0
var ambush := 0.0
var aftershock := 0.0
var serial := 0
var hitboxes := false
var cast_from = null

func here() -> Vector2:
	return owner_f.global_position if cast_from==null else cast_from

func _ready():
	z_index = 3
	rng.seed = owner_f.arena.rng.randi()
	if owner_f.arena.dungeon and owner_f.arena.running():
		rng.seed = owner_f.arena.visit.seed_value ^ 78371

func opponents(at: Vector2, radius: float, require_sight := true) -> Array:
	var targets := []
	for f in owner_f.arena.fighters:
		if f.hero or f.health.hp<=0 or f.global_position.distance_to(at)>radius+f.radius:continue
		if f.get_parent().get("state")=="intro" or not f.get_parent().is_physics_processing():continue
		if require_sight and owner_f.blocked(at,f.global_position):continue
		targets.append(f)
	return targets

func resolve(at: Vector2, aim: Vector2, distance: float) -> Vector2:
	var end := at+aim*distance
	var ray := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(at,end,2))
	return end if ray.is_empty() else ray.position-aim*13

func ground(kind: String, at: Vector2, attack: Dictionary, radius: float, life: float, wait := 0.0) -> Dictionary:
	var entry := {"kind":kind,"at":at,"attack":attack.duplicate(),"radius":radius,"life":life,
		"total":life,"wait":wait,"art":rng.randi(),"dir":Vector2.ZERO,"speed":0.0,"hits":{},"repeat":false,"wall_turns":0}
	effects.append(entry)
	if effects.size()>90:effects.pop_front()
	return entry

func cast(attack: Dictionary) -> bool:
	var effect: String = Data.EFFECTS.get(attack.id,"")
	var origin := here()
	var aim: Vector2 = owner_f.aim
	match effect:
		"trail":
			trail = Data.STATUS.trail
			trail_attack = attack.duplicate()
			ground("cloud",origin,attack,28,2.7,.12)
		"bomb","ball","card":
			var distances := {"bomb":143.0,"ball":240.0,"card":260.0}
			var e := ground(effect,origin,attack,8,distances[effect]/330.0)
			e.dir = aim
			e.speed = 330.0
		"trap","decoy":
			ground(effect,resolve(origin,aim,47),attack,48 if effect=="trap" else 58,Data.STATUS[effect],.32)
		"balloon":
			var best
			var nearest := INF
			for f in opponents(origin,attack.reach):
				var side: Vector2 = f.global_position-origin
				if absf(aim.angle_to(side))>deg_to_rad(attack.arc) or side.length()>=nearest:continue
				best = f
				nearest = side.length()
			if best:
				var e := ground("balloon",best.global_position,attack,75,Data.STATUS.balloon)
				e.target = weakref(best)
		"eruption":
			ground("eruption",origin,attack,61,.52)
		"sink":
			ground("sink",resolve(origin,aim,72),attack,77,Data.STATUS.sink,.18)
		"fracture":
			for i in 5:
				var p := resolve(origin,aim,27.0+i*31)
				if i>0 and effects.back().at.distance_to(p)<13:break
				ground("eruption",p,attack,40,.63+i*.10,.10+i*.10)
		"summon","giant","swarm","army":
			var kind: String = {"summon":"bunny","giant":"giant","swarm":"rat","army":"bunny"}[effect]
			var count: int = {"summon":3,"giant":1,"swarm":Data.SUMMON.rat_cap,"army":Data.SUMMON.army_size}[effect]
			var life: float = {"summon":Data.SUMMON.bunny_life,"giant":Data.SUMMON.giant_life,
				"swarm":Data.SUMMON.swarm_life,"army":Data.SUMMON.army_life}[effect]
			for i in count:
				var dir := aim.rotated((i-.5*(count-1))*.67)
				add_ally(kind,resolve(origin,dir,20+9*(i%2)),attack,life,effect in ["summon","giant"])
			ground("smoke",origin,attack,47,.55)
		"rally":
			if not allies.is_empty():
				rally = Data.STATUS.rally
				ground("glitter",origin,attack,65,.55)
		"finale","uprising":
			for i in (9 if effect=="finale" else 7):
				var p := origin if i==0 else resolve(origin,Vector2.from_angle(i*2.399+aim.angle()),44+(i%4)*24)
				ground("confetti" if effect=="finale" else "eruption",p,attack,56,.79+i*.09,.23+i*.09)
		_:return false
	return true

func add_ally(kind: String, at: Vector2, attack: Dictionary, life: float, travels: bool, offspring := false):
	var count := 0
	var ordinary := 0
	for ally in allies:
		if ally.travel:ordinary += 1
		if kind=="rat" and ally.kind=="rat" or kind!="rat" and ally.kind!="rat":count += 1
		if kind=="giant" and ally.kind=="giant":return
	if count>=int(Data.SUMMON.rat_cap if kind=="rat" else Data.SUMMON.cap):return
	if travels and ordinary>=Data.SUMMON.persistent_cap:return
	serial += 1
	allies.append({"id":serial,"kind":kind,"at":at,"attack":attack.duplicate(),"life":life,
		"hp":Data.SUMMON[kind+"_hp"],"wait":.18,"act":0.0,"dir":Vector2.RIGHT,
		"travel":travels,"offspring":offspring,"grace":0.0})

func snapshot() -> Array:
	var data := []
	for a in allies:
		if not a.travel or a.life<=0 or a.hp<=0:continue
		data.append({"kind":a.kind,"move":a.attack.id,"damage":a.attack.damage,
			"life":a.life,"hp":a.hp,"wait":a.wait,"offspring":a.offspring})
	return data

func restore(data: Array):
	for a in data:
		var attack := Moves.get_move(a.move)
		if attack.is_empty():continue
		attack.damage = a.damage
		var previous := allies.size()
		add_ally(a.kind,owner_f.global_position+Vector2(14*(allies.size()%3-1),19),attack,a.life,true,a.offspring)
		if previous==allies.size():continue
		allies.back().hp = a.hp
		allies.back().wait = a.wait

func tactic(at: Vector2) -> Dictionary:
	var result := {}
	var best := INF
	for e in effects:
		if e.kind!="decoy" or e.wait>0 and e.total-e.life<.32:continue
		var d := at.distance_to(e.at)
		if d<150 and d<best and not owner_f.blocked(at,e.at):
			best = d
			result = e
	for a in allies:
		var d := at.distance_to(a.at)
		if d<81 and d+22<best and not owner_f.blocked(at,a.at):
			best = d+22
			result = a
	return result

func harm_allies(at: Vector2, reach: float, amount: int, source, arc := 180.0, seen := []) -> bool:
	for a in allies:
		var offset: Vector2 = a.at-at
		if a.id in seen or offset.length()>reach+11 or a.grace>0 or a.hp<=0:continue
		if absf(source.aim.angle_to(offset))>deg_to_rad(arc) or source.blocked(at,a.at):continue
		a.hp -= amount
		a.grace = .35
		seen.append(a.id)
		return true
	return false

func fx_hit(f, attack: Dictionary, at: Vector2, mode: String, tainted := false) -> bool:
	var rule := attack.duplicate()
	rule.source_kind = "echo" if attack.get("echo",false) else mode
	rule.at = at
	rule.poison = 1 if tainted else 0
	return owner_f.strike(f,rule,at.direction_to(f.global_position))

func splash(entry: Dictionary, mode: String, tainted := false):
	for f in opponents(entry.at,entry.radius):
		var key: int = f.get_instance_id()
		if entry.hits.has(key):continue
		if fx_hit(f,entry.attack,entry.at,mode,tainted):entry.hits[key] = true

func on_dodge():
	if owner_f.passive("comedy_errors"):critical = Data.STATUS.critical

func damage_for(target, attack: Dictionary) -> int:
	var amount: int = attack.damage
	if amount<=0 or attack.get("source_kind","") in ["echo","poison","ultimate"]:return amount
	var status: Dictionary = statuses.get(target.get_instance_id(),{})
	var passive = Data.PASSIVE
	if owner_f.passive("dirty_fighter") and (not status.is_empty() or target.slow>0 or target.scorch>0):
		amount += maxi(1,roundi(amount*passive.dirty_fighter))
		owner_f.progress_event("dirty")
	if ambush>0 and owner_f.passive("ambush_predator") and attack.get("source_kind","")!="summon":
		ambush = 0.0
		amount += maxi(2,roundi(amount*passive.ambush_predator))
		owner_f.progress_event("ambush")
		owner_f.gain_charge("ambush")
	if owner_f.passive("seismic_awareness") and target.get_parent().get("brain") in ["idle","return","wander"]:
		amount += maxi(1,roundi(amount*passive.seismic_awareness))
		owner_f.progress_event("seismic")
	if owner_f.passive("strength_numbers") and not allies.is_empty():
		amount += maxi(1,roundi(amount*minf(passive.numbers_cap,allies.size()*passive.numbers_step)))
		owner_f.progress_event("numbers")
	if critical>0 and rng.randf()<passive.comedy_errors:
		amount += maxi(1,roundi(amount*.52))
		owner_f.progress_event("critical")
	return amount

func apply_poison(target, stacks: int, credit := true):
	if target.health.hp<=0:return
	var key: int = target.get_instance_id()
	var s: Dictionary = statuses.get(key,{"target":weakref(target),"stacks":0,"poison":0.0,"tick":Data.STATUS.poison_tick,"mark":0.0})
	s.stacks = mini(s.stacks+stacks,Data.STATUS.poison_cap)
	s.poison = Data.STATUS.poison_duration
	statuses[key] = s
	if credit:
		owner_f.progress_event("poison")
		owner_f.gain_charge("poison")

func on_hit(target, attack: Dictionary):
	var mode: String = attack.get("source_kind","")
	var key: int = target.get_instance_id()
	var dead: bool = target.health.hp<=0
	var s: Dictionary = statuses.get(key,{})
	var is_echo := mode in ["echo","ultimate"]
	match mode:
		"poison":
			owner_f.progress_event("poison_tick")
			owner_f.gain_charge("poison")
		"trap","decoy","balloon":
			owner_f.progress_event("trick")
			owner_f.gain_charge("trick")
		"summon","offspring":
			owner_f.progress_event("summon_hit")
			if rally>0:owner_f.progress_event("rally_hit")
			if mode=="summon":owner_f.gain_charge("summon")
			if dead:
				owner_f.progress_event("summon_kill")
				if mode=="summon" and owner_f.passive("multiplying_rabbits") and attack.get("bunny",false) and rng.randf()<Data.PASSIVE.multiply:
					var previous := allies.size()
					add_ally("bunny",target.global_position,Moves.get_move("hat_trick"),8.0,false,true)
					if allies.size()>previous:owner_f.progress_event("multiply")
	if not dead and not is_echo:
		if attack.id in ["gnaw","rotten_bite"] or attack.get("poison",0)>0:
			apply_poison(target,3 if attack.id=="rotten_bite" else 1)
		if attack.id=="pick_a_card":
			if s.is_empty():s = {"target":weakref(target),"poison":0.0,"stacks":0,"tick":0.0,"mark":0.0}
			s.mark = Data.STATUS.mark
			statuses[key] = s
			owner_f.progress_event("mark")
		if attack.push>=160 and aftershock<=0 and owner_f.passive("aftershock"):
			aftershock = Data.PASSIVE.aftershock_gap
			ground("echo",target.global_position,{"id":"aftershock","damage":4,"push":95},50,.55,.18)
			owner_f.progress_event("aftershock")
	if not dead:return
	statuses.erase(key)
	if is_echo:return
	if owner_f.passive("contamination") and s.get("poison",0)>0:
		var nearby := opponents(target.global_position,82)
		for i in mini(nearby.size(),Data.PASSIVE.contamination_targets):
			apply_poison(nearby[i],2,false)
		if not nearby.is_empty():owner_f.progress_event("spread")
	if owner_f.passive("last_laugh") and rng.randf()<Data.PASSIVE.last_laugh:
		ground("echo",target.global_position,{"id":"last_laugh","damage":4,"push":90},55,.55,.16)
	if owner_f.passive("scavenger") and rng.randf()<Data.PASSIVE.scavenger:
		if owner_f.arena.dungeon and owner_f.arena.running():
			owner_f.arena.visit.unbanked += 1
			owner_f.progress_event("scavenge")
		elif not owner_f.arena.training and target.get_parent().get("reward_id"):
			if owner_f.progression.credit("scavenger/"+target.get_parent().reward_id,1):
				owner_f.progress_event("scavenge")

func _physics_process(dt: float):
	if owner_f.health.hp<=0:return
	if owner_f.arena.stopped or owner_f.arena.bubble.active:return
	clock += dt
	rally = maxf(0,rally-dt)
	critical = maxf(0,critical-dt)
	ambush = maxf(0,ambush-dt)
	aftershock = maxf(0,aftershock-dt)
	update_statuses(dt)
	if trail>0:
		var stride: Vector2 = owner_f.get_parent().velocity
		var previous := trail
		trail -= dt
		if stride.length()>30 and floori(previous*5)!=floori(trail*5):
			ground("cloud",owner_f.global_position,trail_attack,28,2.4,.12)
	for e in effects.duplicate():
		step_effect(e,dt)
	for a in allies.duplicate():
		step_ally(a,dt)
	queue_redraw()

func update_statuses(dt: float):
	for key in statuses.keys():
		var s: Dictionary = statuses[key]
		var target = s.target.get_ref()
		if not target or target.health.hp<=0:
			statuses.erase(key)
			continue
		s.mark = maxf(0,s.mark-dt)
		s.poison = maxf(0,s.poison-dt)
		if s.poison>0:
			s.tick -= dt
			if s.tick<=0:
				s.tick = Data.STATUS.poison_tick
				fx_hit(target,{"id":"poison","damage":s.stacks,"push":0},target.global_position,"poison")
		elif s.mark<=0:statuses.erase(key)

func step_effect(e: Dictionary,dt: float):
	e.life -= dt
	e.wait -= dt
	if e.kind in ["bomb","card","ball"]:
		var old: Vector2 = e.at
		e.at += e.dir*e.speed*dt
		var wall := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(old,e.at,2))
		if not wall.is_empty():
			if e.kind=="ball" and e.wall_turns<2:
				e.dir = e.dir.bounce(wall.normal)
				e.at = wall.position+wall.normal*2.0
				e.wall_turns += 1
			else:
				e.at = old
				e.life = 0.0
		if e.kind!="bomb" and e.life>0:
			for f in opponents(e.at,e.radius):
				var key: int = f.get_instance_id()
				if e.hits.has(key) or not fx_hit(f,e.attack,e.at,""):continue
				if e.kind=="card":
					e.life = 0.0
					break
				e.hits[key] = true
				if e.hits.size()>=3:
					e.life = 0.0
					break
				if e.hits.size()==2:owner_f.progress_event("ricochet")
				var next
				for other in opponents(e.at,158):
					if not e.hits.has(other.get_instance_id()):
						if not next or e.at.distance_to(other.global_position)<e.at.distance_to(next.global_position):next = other
				e.dir = e.at.direction_to(next.global_position) if next else e.dir.rotated(.82)
				e.life = maxf(e.life,.34)
				break
		if e.life<=0:
			if e.kind=="bomb":ground("cloud",e.at,e.attack,58,Data.STATUS.cloud,.08)
			effects.erase(e)
		return
	if e.kind=="balloon":
		var target = e.target.get_ref()
		if target and target.health.hp>0:e.at = target.global_position
		if e.life<=0:
			owner_f.progress_event("balloon")
			ground("confetti",e.at,{"id":"balloon_fx","damage":0,"push":0},e.radius,.36,1.0)
			splash(e,"balloon")
	elif e.kind=="decoy":
		for f in opponents(e.at,130):
			var key: int = f.get_instance_id()
			if e.total-e.life>.36 and not e.hits.has(key) and tactic(f.global_position)==e and not f.health.practice:
				e.hits[key] = true
				owner_f.progress_event("lure")
		if e.life<=0:
			e.hits.clear()
			splash(e,"decoy")
			ground("confetti",e.at,{"id":"decoy_fx","damage":0,"push":0},e.radius,.37,1.0)
	elif e.kind=="trap" and e.wait<=0 and not opponents(e.at,e.radius).is_empty():
		splash(e,"trap")
		if e.hits.is_empty():return
		ground("confetti",e.at,{"id":"trap_fx","damage":0,"push":0},e.radius,.30,1.0)
		if not e.repeat and owner_f.passive("practical_joke") and rng.randf()<Data.PASSIVE.practical_joke:
			e.repeat = true
			e.wait = .31
			e.hits.clear()
			e.life = maxf(e.life,.5)
			owner_f.progress_event("double_trap")
		else:e.life = 0.0
	elif e.kind=="cloud" and e.wait<=0:
		splash(e,"cloud",true)
		e.wait = .92
		e.hits.clear()
	elif e.kind=="sink":
		for f in opponents(e.at,e.radius):
			f.push += f.global_position.direction_to(e.at)*minf(125.0,dt*860)
			f.push = f.push.limit_length(134)
			f.slow = .15
		if e.wait<=0:splash(e,"terrain")
	elif e.kind in ["eruption","echo","confetti"] and e.wait<=0 and e.attack.damage>0:
		var ultimate: bool = e.attack.id in Data.ULTIMATES
		splash(e,"ultimate" if ultimate else ("echo" if e.kind=="echo" else "terrain"))
		e.wait = 9.0
	if e.life<=0:effects.erase(e)

func step_ally(a: Dictionary,dt: float):
	a.life -= dt
	a.wait -= dt
	a.act -= dt
	a.grace = maxf(0,a.grace-dt)
	if a.life<=0 or a.hp<=0:
		allies.erase(a)
		if a.hp<=0 and owner_f.passive("parting_gift") and a.kind!="rat":
			ground("echo",a.at,{"id":"parting_gift","damage":5,"push":90},Data.PASSIVE.gift_radius,.43,.12)
			owner_f.progress_event("gift")
		return
	var best
	var score := INF
	for target in opponents(a.at,Data.SUMMON.mark_radius):
		if target.health.practice:continue
		var priority: float = a.at.distance_to(target.global_position)
		var status: Dictionary = statuses.get(target.get_instance_id(),{})
		if status.get("mark",0)>0:priority -= 180
		if priority<score:
			best = target
			score = priority
	var goal: Vector2 = owner_f.global_position+Vector2.from_angle(a.id*2.4)*(28+9*(a.id%4))
	if best and a.at.distance_to(owner_f.global_position)<Data.SUMMON.follow_radius:goal = best.global_position
	else:best = null
	var offset: Vector2 = goal-a.at
	var reach := 48 if a.kind=="giant" else 24
	if best and offset.length()<reach+best.radius:
		if a.wait>0:return
		a.act = .27
		a.wait = Data.SUMMON[a.kind+"_gap"]*(Data.SUMMON.rally_gap if rally>0 else 1.0)
		var attack: Dictionary = a.attack.duplicate()
		attack.bunny = a.kind!="rat"
		if rally>0:attack.damage = roundi(attack.damage*Data.SUMMON.rally_damage)
		var mode := "offspring" if a.offspring or a.attack.id in Data.ULTIMATES else "summon"
		if a.kind=="giant":
			var impact := ground("eruption",a.at,{"id":"slam_fx","damage":0,"push":0},64,.45,1.0)
			impact.radius = 64
			for f in opponents(a.at,64):fx_hit(f,attack,a.at,mode)
		else:fx_hit(best,attack,a.at,mode)
		return
	if offset.length()<12:return
	var heading := offset.normalized()
	var speed: float = Data.SUMMON[a.kind+"_speed"]*(Data.SUMMON.rally_speed if rally>0 else 1.0)
	for turn in [0.0,.72,-.72,1.42,-1.42]:
		var step := heading.rotated(turn)*dt*speed
		if owner_f.blocked(a.at,a.at+step.normalized()*13):continue
		a.at += step
		a.dir = step.normalized()
		break

func ring_art(at: Vector2,radius: float,tint: Color):
	Earth.stamp(self,DUST_RINGS[int(radius)%3],at,Vector2(radius*2.35,radius*1.2),0.0,Color(tint.lerp(Color.WHITE,.5),tint.a))

# A ring on the floor is a loop of hand-inked dust puffs, never a drawn circle.
func draw_ring(at: Vector2,radius: float,tint: Color,filled := false):
	var shade := Color(tint.lerp(Color.WHITE,.55),clampf(tint.a+.15,0.0,1.0))
	var variant := int(radius)%3
	Earth.stamp(self,DUST_RINGS[variant],at,Vector2(radius*2.35,radius*1.2),0.0,shade)
	if filled:Earth.stamp(self,Earth.PATCHES[variant],at,Vector2(radius*1.5,radius*.76),0.0,Color(tint,tint.a*.5))

# Guests add their own effect art.
func draw_guest(_e: Dictionary,_at: Vector2,_tint: Color,_age: float) -> bool:
	return false

# Broken ground: heaved mounds and loose stones instead of spikes.
func draw_earth(e: Dictionary,at: Vector2,shade: Color,age: float):
	var fade := clampf(e.life/.38,0,1)
	var hue := shade.lerp(Color.WHITE,.72)
	var radius: float = e.radius
	if e.kind=="sink":
		Organic.pool(self,at,radius*.8,radius*.42,Color(.24,.16,.14,.55*fade),3)
		Organic.pool(self,at+Vector2(0,3),radius*.48,radius*.25,Color(.16,.10,.10,.7*fade),8)
		for i in 11:
			var orbit := i*TAU/11-age*1.9
			var depth := fposmod(1.0-age*.8-i*.13,1.0)*.55+.42
			var p := at+Vector2(cos(orbit),sin(orbit)*.53)*radius*depth
			Earth.stamp(self,Earth.CLODS[i%7],p,Vector2.ONE*(8+i%4*2),orbit*2,Color(hue,fade))
		for i in 3:
			var side := Vector2.from_angle(i*2.2+.5)*Vector2(1,.55)*radius*.86
			Earth.stamp(self,Earth.MOUNDS[i],at+side,Vector2(34,16),0.0,Color(hue,fade))
		return
	# A large wait means the eruption has already happened.
	if e.wait>0 and e.wait<5.0:
		Organic.ring(self,at,radius*.5,radius*.27,Color(shade,.55),1.6,int(radius))
		Earth.stamp(self,Earth.PATCHES[int(e.total*10)%3],at,Vector2(radius,radius*.46),0.0,Color(hue,.85))
		return
	var burst := clampf((.52-e.life)/.32,0,1)
	if burst<.8:Organic.ring(self,at,radius*(.45+.5*burst),radius*(.25+.22*burst),Color(shade,(1.0-burst)*.8),2.2,int(radius)+2,.8)
	Earth.stamp(self,Earth.MOUNDS[int(e.total*10)%3],at,Vector2(radius*1.15,radius*.6)*(.8+.2*burst),0.0,Color(hue,fade))
	for i in 9:
		var dir := Vector2.from_angle(i*2.399+radius)*Vector2(1,.6)
		var lift := sin(burst*PI)*(16+i%4*9)
		var p: Vector2 = at+dir*radius*(.25+.55*burst)*(.7+.15*(i%3))-Vector2(0,lift)
		Earth.stamp(self,Earth.CLODS[(i+int(radius))%7],p,Vector2.ONE*(8+i%3*4),i+burst*5,Color(hue,fade))

func draw_circus_prop(at: Vector2,age: float,fade: float):
	var p := at+Vector2(sin(at.x+clock)*6,-17-42*maxf(0,1-age*1.75))
	var tint := Color(CIRCUS,fade)
	var stroke := Color(INK,fade)
	var pick := int(at.x*3+at.y)
	var white := Color(1,1,1,fade)
	if pick%3==0:
		Earth.stamp(self,BALLOONS[posmod(pick,5)],p+Vector2(0,6),Vector2(22,30),sin(age*4+pick)*.15,white)
	else:
		Earth.stamp(self,PROPS[posmod(pick,PROPS.size())],p,Vector2(16,21),age*6.0*(1 if pick%2==0 else -1),white)

func _draw():
	for s in statuses.values():
		var target = s.target.get_ref()
		if not target:continue
		var at: Vector2 = target.global_position
		if s.poison>0:
			draw_ring(at,target.radius+3,POISON)
			for i in s.stacks:
				Organic.dot(self,at+Vector2(i*6-9,-47+2*sin(clock*7+i)),2.3,POISON)
		if s.mark>0:
			var p := at+Vector2(0,-65+3*sin(clock*6))
			Organic.dot(self,p,5.0,MAGIC,1)
	for e in effects:
		var at: Vector2 = e.at
		var c: Color = {"cloud":POISON,"bomb":POISON,"ball":CIRCUS,"decoy":CIRCUS,"trap":CIRCUS,
			"balloon":CIRCUS,"confetti":CIRCUS,"sink":EARTH,"eruption":EARTH,"echo":MAGIC}.get(e.kind,MAGIC)
		var accents := {"nobody":Color("c39c72"),"puddle":Color("75bcb0"),"rat":POISON,"clown":CIRCUS,"mole":EARTH,"magician":MAGIC}
		var card = owner_f.ProgressData.ABILITIES.get(e.attack.get("id",""),[])
		if not card.is_empty() and card[1]!=owner_f.hero_id:c = c.lerp(accents[owner_f.hero_id],.24)
		var age: float = e.total-e.life
		match e.kind:
			"ball","card","bomb":
				var p := at+Vector2(0,-23-(sin(PI*age/e.total)*21 if e.kind=="bomb" else 0))
				var art: int = e.art
				if e.kind=="card":
					# A card spins edge to edge as it flies, so its face flashes and turns away.
					var spin := cos(age*19.0+art%5)
					Earth.stamp(self,CARDS[art%CARDS.size()],p,Vector2(13,17.5)*Vector2(maxf(.28,absf(spin)),1.0),sin(age*7.0+art)*.45,Color.WHITE)
				elif e.kind=="ball":
					Earth.stamp(self,Earth.DUST[art%3],at+Vector2(0,-4),Vector2(14,6),0.0,Color(1,1,1,.5))
					Earth.stamp(self,PROPS[art%PROPS.size()],p,Vector2(15,19),age*(11.0+art%4)*(1 if art%2==0 else -1),Color.WHITE)
				else:
					Organic.dot(self,p,7,INK)
					Organic.dot(self,p,5,c)
					Organic.brush(self,PackedVector2Array([p+Vector2(-3,-2),(p+Vector2(-3,-2)).lerp(p+Vector2(1,-4),.5),p+Vector2(1,-4)]),MAGIC,2*1.25)
			"balloon":
				var lift := at+Vector2(sin(clock*8)*6,-60-age*6)
				Organic.brush(self,PackedVector2Array([at+Vector2(0,-29),lift+Vector2(4,13),lift]),MAGIC,1.3*1.25)
				var big := 1.0+age*.55
				Earth.stamp(self,BALLOONS[int(e.art)%BALLOONS.size()],lift+Vector2(0,16),Vector2(22,30)*big,sin(clock*5+e.art)*.12,Color.WHITE)
			"decoy","trap":
				draw_ring(at,e.radius,c)
				var bob := sin(clock*8.0+e.art)*1.6
				var pop := 1.0 if e.kind=="decoy" else .88+.12*sin(clock*6.0)
				Earth.stamp(self,BOX,at+Vector2(0,-17+bob),Vector2(37,67)*pop,sin(clock*3.0)*.04,Color.WHITE)
			"eruption","sink":draw_earth(e,at,c,age)
			_:
				if draw_guest(e,at,c,age):continue
				var peaceful_fade := clampf(e.life/.38,0,1)
				draw_ring(at,e.radius*(.91+.09*sin(age*12)),Color(c,.74*peaceful_fade),true)
				for i in 7:
					var v := Vector2.from_angle(i*2.399+e.radius)
					var p: Vector2 = at+v*Vector2(.63,.36)*e.radius+Vector2(0,-9)
					var height := (8+i%3*5)*minf(1,age*6)*peaceful_fade
					var hue: Color = [c,MAGIC,POISON][i%3] if e.kind=="confetti" else c
					var top := p+Vector2(2*sin(age*11+i),-height)
					var piece: Texture2D = CONFETTI[(i*2+int(e.art))%CONFETTI.size()]
					Earth.stamp(self,piece,top,Vector2(11,6.4),age*8+i,Color(1,1,1,.95*peaceful_fade))
				if e.attack.get("id")=="grand_finale":draw_circus_prop(at,age,peaceful_fade)
	for a in allies:
		if a.kind=="risen":continue
		var large := 1.9 if a.kind=="giant" else .83
		var rect := Rect2(a.at-Vector2(18,28)*large-Vector2(0,5*absf(sin(clock*9+a.id))+maxf(a.act,0)*29),Vector2(36,33)*large)
		var sheet := RAT if a.kind=="rat" else BUNNY
		var frame := int(clock*5+a.id)%4
		if a.dir.x<0:
			rect.position.x += rect.size.x
			rect.size.x *= -1
		draw_texture_rect_region(sheet,rect,Rect2(frame*192,0,192,168),Color(1,.8,.73) if a.grace>0 else Color.WHITE)
		if hitboxes:draw_ring(a.at,11,Color.GREEN_YELLOW)
	if owner_f.passive("seismic_awareness") or owner_f.is_burrowed():
		for target in opponents(owner_f.global_position,112,false):
			if target.get_parent().get("brain") not in ["idle","return","wander"]:continue
			draw_ring(target.global_position,target.radius+8,Color("dbbe80"))
	if hitboxes:
		for f in owner_f.arena.fighters:
			draw_ring(f.global_position,f.radius,Color.SALMON if not f.hero else Color.SKY_BLUE)
			if f.active():draw_ring(f.global_position,f.move.reach,Color("efd982"))
