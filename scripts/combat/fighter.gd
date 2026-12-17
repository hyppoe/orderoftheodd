extends Node2D
const Moves = preload("res://resources/combat/moves.gd")
const Order = preload("res://resources/characters/order.gd")
const Field = preload("res://scripts/combat/odd_field.gd")
# Surprise Excavation: tumble in, travel below, bulge, erupt, shake off.
const DIG = {"enter":.50,"under":2.35,"bulge":.22}
var field
var charge := 0.0
var charge_gap := 0.0
var flow_gap := 0.0
var engaged_time := 0.0
var summon_hits := []
var health := preload("res://scripts/combat/health.gd").new()
var kit: Resource
var arena: Node
var hero: bool
var radius: float
var move := {}
var elapsed := 0.0
var aim := Vector2.RIGHT
var cooldown := {}
var hits := []
var combo := 0
var grace := 0.0
var push := Vector2.ZERO
var freeze := 0.0
var stun := 0.0
var blink := 0.0
var boost := 0.0
var fired := false
var curios: RefCounted
var slow := 0.0
# Control effects other guests can place on an enemy.
var confused := 0.0
var charmed := 0.0
var weak := 0.0
var scorch := 0.0
var scorch_tick := 0.0
var scorch_source: Node2D
var trail_tick := 0.0
const ProgressData = preload("res://resources/progression/odd.gd")
var progression: RefCounted
var hero_id := ""
var dodge_reported := false
var follow_time := 0.0
var link_time := 0.0
var last_special := ""
var last_special_target := 0
var chain_target := 0
var chain_hits := 0
var guard_time := 0.0
# Seconds since last hurt during which switching counts as combat.
var alarm := 0.0
# Wounds, ultimate charge and class resources each guest carries between forms.
var vigor := 1.0
var vigor_hp := -1
var stash := {}
var pose := preload("res://scripts/combat/gesture.gd").new()
# A monster's own shield or plating may soften a blow: (amount, direction) -> amount.
var defence := Callable()

func setup(room,stats,is_player: bool,size_px: float):
	arena = room
	kit = stats
	hero = is_player
	radius = size_px
	add_child(health)
	health.setup(kit)
	if hero:
		progression = arena.prefs.get("progression")
		hero_id = ProgressData.HEROES[arena.index]
		refresh_permanent(true)
		field = Field.new()
		field.owner_f = self
		arena.get_node("Depth").add_child(field)
		health.absorber = field.absorbs
		health.last_stand = field.refuses
		var actor = get_parent().get_node_or_null("Actor")
		if actor:actor.fighter = self
		var dev: Dictionary = arena.prefs.get("dev",{})
		health.god = dev.get("god",false)
		field.hitboxes = dev.get("hitboxes",false)
	arena.fighters.append(self)
	add_child(pose)
	pose.f = self
	health.hurt.connect(on_hit)

func leave_form():
	if health.hp!=vigor_hp:vigor = float(health.hp)/health.maximum
	if field.host!=null:field.unpossess()
	stash[hero_id] = {"charge":charge,"heat":field.heat,"souls":field.souls}

# Health is carried as a share of the maximum, so changing shape never mends.
func take_form(id: String,profile: Resource):
	hero_id = id
	kit = profile.kit
	radius = profile.radius
	move = {}
	combo = 0
	chain_hits = 0
	link_time = 0.0
	last_special = ""
	engaged_time = 0.0
	field.effects.clear()
	field.allies.clear()
	field.statuses.clear()
	var kept: Dictionary = stash.get(id,{})
	charge = kept.get("charge",0.0)
	field.heat = kept.get("heat",0.0)
	field.souls = kept.get("souls",0)
	refresh_permanent()
	health.resistance = base_resistance()
	vigor_hp = clampi(floori(vigor*health.maximum+.001),1,health.maximum)
	health.hp = vigor_hp

func on_hit(amount,impulse):
	if hero:alarm = 4.0
	push = impulse
	blink = .17
	if not hero and kit.resistance>.5 and not active():
		stun = .16
		move = {}
	arena.impact(self,amount,impulse)
	if health.hp<=0:move = {}

func active() -> bool:
	return not move.is_empty() and elapsed>=move.wind and elapsed<move.wind+move.live

func dodging() -> bool:
	return is_burrowed() or active() and move.id==kit.evade

func dig_phase() -> String:
	if move.is_empty() or move.id!="surprise_excavation":return ""
	if elapsed<DIG.enter:return "enter"
	if elapsed<DIG.enter+DIG.under:return "under"
	if elapsed<move.wind:return "bulge"
	return "rise" if elapsed<move.wind+move.live else "land"

# A confused enemy fights its own side.
func hostile(target) -> bool:
	if hero:return not target.hero and (not field or target!=field.host)
	if confused>0:return target!=self and not target.hero
	return target.hero

func start(id: String, direction: Vector2) -> bool:
	var wearing: bool = hero and field!=null and field.host!=null
	if wearing:
		if id=="possession" or id==kit.evade:
			field.unpossess()
			return true
		if id not in kit.combo:return false
		id = field.host.kit.combo[0]
	if is_burrowed() and (id=="surprise_excavation" or id==kit.evade):
		surface(true)
		return true
	var free: bool = hero and arena.prefs.get("dev",{}).get("nocooldown",false)
	if id.is_empty() or not move.is_empty() or stun>0 or (not free and cooldown.get(id,0)>0) or health.hp<=0:return false
	if id=="possession" and not field.possession_target():return false
	if hero and not field.can_start(id):return false
	if Order.ULTIMATES.has(id):
		if ultimate_id()!=id or charge<Order.CHARGE.maximum:return false
		charge = 0.0
		progress_event("cast."+id)
	move = Moves.get_move(id)
	if move.is_empty():return false
	if progression:move = adjust_permanent(move)
	if wearing:
		move.damage = field.HOSTED.get(id,move.damage*4)+progression.owned("force")
		move.wind *= .45
		move.rest *= .6
		move.cool = 0.0
		move.source_kind = "possessed"
	if not hero and weak>0:move.wind *= 1.3
	if curios:move = curios.adjust(move,self)
	if not hero and arena.dungeon and arena.running():
		var tempo: float = arena.visit.tuning().tempo
		for key in ["wind","rest","cool"]:move[key] *= tempo
	aim = direction.normalized() if direction.length_squared()>.001 else Vector2.DOWN
	cooldown[id] = move.cool
	elapsed = 0
	fired = false
	hits.clear()
	summon_hits.clear()
	trail_tick = 0.0
	if hero and not wearing and id in kit.combo:
		if id==kit.combo[0]:chain_hits = 0
		combo = (combo+1)%kit.combo.size()
		grace = move.wind+move.live+move.rest+.39
	if id==kit.evade or id=="flash_flood":
		dodge_reported = false
		health.immunity = maxf(health.immunity,move.live+move.wind)
		if id==kit.evade and field:field.stepped(id,aim)
	if hero and arena.circuit:arena.circuit.cast(move,global_position,aim)
	if hero and field:
		field.started(move)
		if id=="beat_skip":field.beat_skip(move)
	if id=="surprise_excavation":
		dodge_reported = false
		if field:field.soil().toss(global_position,6,50)
	# Airborne strikes leave the ground for their whole flight.
	if id in ["dive_bomb","delivery"]:health.immunity = maxf(health.immunity,move.wind+move.live)
	if id=="dive_bomb":
		var prey = field.nearest(global_position,175,aim,55)
		if prey:
			aim = global_position.direction_to(prey.global_position)
			move.drive = minf(move.drive,global_position.distance_to(prey.global_position)/move.live)
	return true

func tick(dt: float):
	pose.queue_redraw()
	freeze = maxf(0,freeze-dt)
	if freeze>0:return
	health.immunity = maxf(0,health.immunity-dt)
	charge_gap = maxf(0,charge_gap-dt)
	flow_gap = maxf(0,flow_gap-dt)
	engaged_time = maxf(0,engaged_time-dt)
	slow = maxf(0,slow-dt)
	if curios:
		curios.tick(dt)
		if dodging() and curios.count("soap")>0:
			trail_tick -= dt
			if trail_tick<=0:
				curios.spawn(self,"soap",global_position)
				trail_tick = .065
	if scorch>0 and health.hp>0:
		scorch -= dt
		scorch_tick -= dt
		if scorch_tick<=0:
			scorch_tick = .59
			if health.damage(1,Vector2.ZERO,.06) and health.hp==0 and is_instance_valid(scorch_source):
				scorch_source.curios.burst(scorch_source,self)
	alarm = maxf(0,alarm-dt)
	stun = maxf(0,stun-dt)
	confused = maxf(0,confused-dt)
	charmed = maxf(0,charmed-dt)
	weak = maxf(0,weak-dt)
	blink = maxf(0,blink-dt)
	boost = maxf(0,boost-dt)
	push = push.move_toward(Vector2.ZERO,dt*935)
	var haste: float = 1.5 if field and field.lit() else 1.0
	for id in cooldown:cooldown[id] = maxf(0,cooldown[id]-dt*haste)
	follow_time = maxf(0,follow_time-dt)
	link_time = maxf(0,link_time-dt)
	guard_time = maxf(0,guard_time-dt)
	grace -= dt
	if grace<=0:
		combo = 0
		chain_hits = 0
	if move.is_empty():return
	elapsed += dt
	if move.id=="surprise_excavation":
		dig(dt)
	if elapsed>=move.wind+move.live+move.rest:
		move = {}
		return
	if not active():return
	if not fired:
		fired = true
		arena.audio.play_cue(move.id)
		if hero and move.id=="blink":
			var from := global_position
			get_parent().move_and_collide(aim*move.reach)
			field.blinked(from)
		elif hero and move.id=="vanishing_act":
			var body = get_parent()
			field.ground("smoke",global_position,{},29,.38)
			body.move_and_collide(aim*move.reach)
			field.ground("smoke",global_position,{},37,.44)
		elif hero:field.cast(move)
		if move.id in ["glob","spit"]:
			var glob := preload("res://scripts/combat/glob.gd").new()
			arena.get_node("Depth").add_child(glob)
			glob.setup(self,move)
	if move.damage==0 or move.id in ["glob","spit"]:return
	if hero and Order.EFFECTS.get(move.id,"poison") not in ["poison","gust"]:return
	if not hero and confused<=0:
		var defence = arena.player.fighter.field
		if defence:defence.harm_allies(global_position,move.reach,move.damage,self,move.arc,summon_hits)
	for target in arena.fighters:
		if not hostile(target) or target in hits or target.health.hp<=0:continue
		var v: Vector2 = target.global_position-global_position
		if v.length()>move.reach+target.radius:continue
		if v.length()>target.radius and absf(aim.angle_to(v))>deg_to_rad(move.arc):continue
		if blocked(global_position,target.global_position):continue
		hits.append(target)
		var attack := move
		if move.id=="flash_flood":
			attack = move.duplicate()
			attack.source_kind = "ultimate"
		if not hero and confused>0:
			arena.player.fighter.field.turned_hit(self,target,attack)
			continue
		strike(target,attack,v.normalized() if move.id in ["burst","flash_flood"] else aim)

func dig(dt: float):
	var phase := dig_phase()
	var before := elapsed-dt
	if phase in ["enter","under","bulge"]:health.immunity = maxf(health.immunity,.08)
	if phase=="under" and before<DIG.enter:
		field.soil().toss(global_position,14,85)
	if phase=="under":
		if Engine.get_physics_frames()%4==0:
			var stride: Vector2 = get_parent().velocity
			field.soil().disturb(global_position,stride if stride.length()>8 else aim)
			if stride.length()>8 and Engine.get_physics_frames()%8==0:field.soil().toss(global_position,2,38,-stride.normalized())
	if phase=="bulge" and before<DIG.enter+DIG.under:
		# Reaching the time limit surfaces on its own.
		field.soil().toss(global_position,7,45)
	if phase=="rise" and before<move.wind:
		field.soil().toss(global_position,26,150)
		field.jolt(3.4)
	if phase=="land" and before<move.wind+move.live+.08 and elapsed>=move.wind+move.live+.08:
		field.ambush = Order.STATUS.ambush
		field.soil().toss(global_position,6,46)

func blocked(a: Vector2,b: Vector2) -> bool:
	return not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(a,b,2)).is_empty()

func strike(target,attack,dir: Vector2) -> bool:
	if target.hero and (target.get_parent().peaceful or arena.bubble.active):return false
	if target.dodging():
		if target.kit.evade=="surge":target.boost = 1.35
		if target.progression and not target.dodge_reported:
			target.dodge_reported = true
			target.follow_time = 2.0
			target.progress_event("dodge")
			target.field.on_dodge()
			target.gain_charge("dodge")
		return false
	if target.hero and target.field and target.health.hp>0:target.field.struck_by(self)
	if target.health.immunity>0 or target.health.hp<=0:return false
	var mode: String = attack.get("source_kind","")
	var primary := mode not in ["echo","poison","cloud","offspring","ultimate","summon","turned","curse"]
	var tuned: Dictionary = curios.prepare(self,target,attack) if curios and primary else attack
	var amount: int = target.curios.incoming(tuned.damage) if target.curios else tuned.damage
	if not hero and weak>0 and amount>1:amount -= 1
	if target.defence.is_valid():amount = target.defence.call(amount,dir)
	if hero and not target.health.practice:amount = field.damage_for(target,{"damage":amount,"source_kind":mode,"id":attack.id,"beat":attack.get("beat",false)})
	if target.progression and target.progression.owned("guard")>=2 and amount>=2 and target.guard_time<=0:
		amount -= 1
		target.guard_time = 3.0
	if target.health.damage(amount,dir*tuned.push,.72 if target.hero else .06):
		if progression and not target.health.practice:
			engaged_time = 3.0
			if mode not in ["echo","poison","ultimate","turned","curse","possessed"]:record_hit(target,attack.id)
			field.on_hit(target,attack)
			if primary:gain_charge("hit")
			if target.health.hp==0:
				progress_event("kill")
				if primary:gain_charge("kill")
				record_overworld_reward(target)
		if curios and primary:curios.hit(self,target,attack)
		if primary:
			freeze = .065 if attack.push>200 else .034
			target.freeze = freeze
		if attack.id=="surprise_excavation" and not target.hero and target.health.hp>0:
			target.stun = .34
			var body = target.get_parent()
			if body is CharacterBody2D and body.has_node("Body"):
				var art = body.get_node("Body")
				var tw = art.create_tween()
				tw.tween_property(art,"offset:y",-17,.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(art,"offset:y",0.0,.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		return true
	return false

func motion(desired: Vector2) -> Vector2:
	if freeze>0:return Vector2.ZERO
	if stun>0:return push
	if slow>0:desired *= .68
	if move.is_empty():return desired+push
	match dig_phase():
		"enter":return desired*.25+aim*46
		"under":return desired*1.29
		"bulge":return Vector2.ZERO
		"rise","land":return push
	if move.id=="flash_flood" and active():return desired*1.27
	if move.id=="dive_bomb":return aim*move.drive if active() else Vector2.ZERO
	var drive := Vector2.ZERO
	if active() and move.id not in ["glob","spit"]:drive = aim*move.drive
	var control := .79 if hero else 0.0
	if hero and passive("lightweight"):control = .97
	if dodging() or move.id=="bash":control = .12
	if move.id in ["vanishing_act","blink"]:control = .55
	return desired*control+drive+push

func active_slots() -> Array:
	return progression.loadout(hero_id).active if progression else [kit.primary,kit.secondary,""]

func ability(slot: int) -> String:
	return active_slots()[slot]

func passive(id: String) -> bool:
	return progression!=null and id in progression.loadout(hero_id).passive

func base_resistance() -> float:
	if not progression:return kit.resistance
	return kit.resistance*(1.0-.2*progression.owned("guard"))*(.8 if passive("seam") else 1.0)

func refresh_permanent(initial := false):
	if not progression:return
	var bonus: int = 2*progression.owned("heart")+ (2 if passive("lining") else 0)
	if curios:bonus += 2*curios.count("bandage")
	health.maximum = kit.hp+bonus
	health.hp = health.maximum if initial else mini(health.hp,health.maximum)
	health.resistance = base_resistance()*(1.0-.18*curios.count("pebble") if curios else 1.0)

func speed_modifier() -> float:
	return progression.speed_for(hero_id) if progression else 1.0

func adjust_permanent(attack: Dictionary) -> Dictionary:
	if attack.id in kit.combo:
		attack.damage += progression.owned("force")
		if passive("stitch"):attack.reach += 5
		if passive("stillwater"):attack.rest *= .9
	elif attack.id in active_slots():
		var level: int = progression.owned(attack.id)
		attack.damage += level
		attack.reach *= 1.0+.05*level
		attack.live *= 1.0+.04*level
		attack.cool *= (1.0-.06*level)*(.92 if passive("eddy") else 1.0)
	return attack

func progress_event(tag: String):
	if arena.dungeon and arena.running():arena.visit.stage("event",tag)
	else:progression.event(hero_id,tag)

func record_hit(target,id: String):
	progress_event("hit."+id)
	if follow_time>0:
		follow_time = 0.0
		progress_event("follow")
	var key: int = target.get_instance_id()
	if id in kit.combo:
		progress_event("basic")
		var step: int = kit.combo.find(id)
		if step==0:
			chain_target = key
			chain_hits = 1
		elif key==chain_target and step==chain_hits:
			chain_hits += 1
			if chain_hits==3:
				progress_event("combo")
				chain_hits = 0
	elif ProgressData.ABILITIES.has(id):
		if id==Order.KITS[hero_id].specials[0]:progress_event("signature")
		if ProgressData.ABILITIES[id][1]!=hero_id:progress_event("shared")
		if link_time>0 and last_special_target==key and last_special!=id:progress_event("mix")
		link_time = 4.2
		last_special = id
		last_special_target = key

func record_overworld_reward(target):
	if not arena.dungeon and not arena.training:
		var reward_id = target.get_parent().get("reward_id")
		if reward_id:progression.credit("woods/"+reward_id,3)

func ultimate_id() -> String:
	return Order.KITS[hero_id].ultimate if hero and progression and progression.rank(hero_id)>=2 else ""

func gain_charge(source: String):
	if ultimate_id().is_empty() or (not move.is_empty() and Order.ULTIMATES.has(move.id)):return
	var signature := {"rat":["poison"],"clown":["trick"],"mole":["ambush"],
		"magician":["summon"],"puddle":["fluid","dodge"],
		"toaster":["heat"],"brick":["stagger"],"turtle":["absorb"],"zombie":["drain"],
		"pigeon":["aerial"],"moth":["light"],"mermaid":["charm"],"ghost":["phase"],
		"dj":["beat"],"necromancer":["soul"],"hyppoe":["spell"]}
	var value := 0.0
	if hero_id=="toaster" and source=="hit" and field.heat>=Order.HEAT.hot:source = "heat"
	if source in ["hit","kill"]:value = Order.CHARGE[source]
	elif source in signature.get(hero_id,[]) and charge_gap<=0:
		charge_gap = Order.CHARGE.special_gap
		value = Order.CHARGE.signature
	charge = minf(Order.CHARGE.maximum,charge+value)

func fluid(_dt: float,speed: float,flowing: bool):
	if hero_id!="puddle" or flow_gap>0 or engaged_time<=0.0 or not flowing or speed<90:return
	if field.opponents(global_position,155).is_empty():return
	flow_gap = Order.CHARGE.fluid_gap
	progress_event("fluid")
	gain_charge("fluid")

func is_burrowed() -> bool:
	return dig_phase()=="under"

func surface(deliberate: bool):
	if not is_burrowed():return
	elapsed = DIG.enter+DIG.under
	health.immunity = DIG.bulge
	field.soil().toss(global_position,7,45)
	if deliberate:progress_event("surface")
