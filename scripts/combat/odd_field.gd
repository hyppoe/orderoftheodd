extends "res://scripts/combat/spectral_field.gd"
# DJ's rhythm and loop, the Necromancer's souls and dead, Hyppoe's runes.
# Built on the shared field so every borrowed ability keeps working.
const Spells = preload("res://resources/characters/spells.gd")
const ART = "res://assets/illustrated/fx_%s.svg"
const FOES = ["grub","spore","stump"]
const BEAT := .6
const GROOVE_CAP := 5
const SOUL_CAP := 10
const LOOP_TIME := 4.0
const LOOP_STEPS := 4
const LOOP_POWER := .45
const RISEN_CAP := 4
const ARMY_CAP := 8
# Field effects the loop's booth can cast again; anything else becomes a sound pulse.
const REPLAY = ["ball","bomb","card","toast","pop","beat","vinyl","soul","spark","scrap","note","dust","bass","fracture"]
# Actions the recorder never keeps: no recursion, no summons, no defences.
const UNRECORDED = ["loop","summon","giant","swarm","army","rally","possess","cocoon","guard","rise","sacrifice","remember","weave","spellcraft","impossible"]
const UNDEAD = {
	"grub":{"hp":6,"speed":128.0,"gap":.9,"range":24,"damage":5},
	"spore":{"hp":5,"speed":82.0,"gap":1.35,"range":150,"damage":5},
	"stump":{"hp":12,"speed":76.0,"gap":1.8,"range":46,"damage":9}
}
var beat_clock := 0.0
var groove := 0
var groove_time := 0.0
var recording := 0.0
var recorded: Array[Dictionary] = []
var booth := {}
var souls := 0
var marks := {}
var corpses: Array[Dictionary] = []
var fallen: Array = []
var element := 0
var runes: Array = []
var impossible := 0.0
var last_spell := ""
var streak := 0
var shield := 0
var textures := {}

func art(name: String) -> Texture2D:
	if not textures.has(name):textures[name] = load(ART % name)
	return textures[name]

func enemy_texture(kind: String) -> Texture2D:
	if not textures.has(kind):textures[kind] = load("res://assets/combat/%s.png" % kind)
	return textures[kind]

# ------------------------------------------------------------------ Rhythm
func rhythmic() -> bool:
	if hero()=="dj":return true
	for id in owner_f.active_slots():
		if id in ["vinyl_shot","loop_station"]:return true
	return false

func window() -> float:
	return .16 if owner_f.passive("perfect_pitch") else .12

# Distance in seconds to the nearest beat.
func off_beat() -> float:
	var phase := fposmod(beat_clock,BEAT)
	return minf(phase,BEAT-phase)

func on_beat() -> bool:
	return off_beat()<=window()

# Called by the fighter for every action it starts.
func started(move: Dictionary):
	var id: String = move.id
	var effect: String = Data.EFFECTS.get(id,"")
	var attack_like: bool = move.damage>0 or id==owner_f.kit.evade
	if rhythmic() and attack_like:
		var timed := on_beat()
		if timed:
			move.beat = true
			ground("label",owner_f.global_position,{"id":"beat_fx","damage":0,"push":0},0,.45).text = "On beat"
		if hero()=="dj":
			if timed:
				groove = mini(GROOVE_CAP,groove+1)
				groove_time = 3.0
				note("beat")
				owner_f.gain_charge("beat")
				if groove==GROOVE_CAP and limited("groove",owner_f,3):note("groove_max")
			else:groove = 0
	if recording>0 and move.damage>0 and effect not in UNRECORDED and id!=owner_f.kit.evade \
			and not Data.ULTIMATES.has(id) and id!="surprise_excavation":
		recorded.append(move.duplicate())
		if recorded.size()>=LOOP_STEPS:finish_recording()

# A dodge on the beat buys a longer slip and half the cooldown.
func beat_skip(move: Dictionary):
	if not move.get("beat",false):return
	intangible = maxf(intangible,.55)
	owner_f.health.immunity = maxf(owner_f.health.immunity,.55)
	owner_f.cooldown[move.id] = move.cool*.45
	ground("ripple",owner_f.global_position,{},46,.4)
	note("skip")

func finish_recording():
	recording = 0.0
	if recorded.is_empty():return
	booth = {"at":owner_f.global_position,"queue":recorded.duplicate(true),"wait":.7,"life":10.0,"played":0.0}
	recorded.clear()
	note("loop")

func play_booth(dt: float):
	if booth.is_empty():return
	booth.wait -= dt
	booth.life -= dt
	booth.played = maxf(0.0,booth.played-dt)
	if booth.life<=0 or booth.queue.is_empty() and booth.wait<=0:
		ground("puffs",booth.at,{},30,.4)
		booth = {}
		return
	if booth.wait>0 or booth.queue.is_empty():return
	var prey = nearest(booth.at,250)
	if not prey:return
	var step: Dictionary = booth.queue.pop_front()
	booth.wait = .55
	booth.played = .25
	replay(step,booth.at,booth.at.direction_to(prey.global_position))

# The copy deals echo damage: no charge, no passives, no on-kill rewards.
func replay(step: Dictionary,at: Vector2,aim: Vector2):
	var attack := step.duplicate()
	attack.damage = maxi(1,roundi(attack.damage*LOOP_POWER))
	attack.echo = true
	attack.erase("beat")
	var effect: String = Data.EFFECTS.get(attack.id,"")
	var previous: Vector2 = owner_f.aim
	cast_from = at
	owner_f.aim = aim
	if effect not in REPLAY or not cast(attack):
		ground("sonic",at,attack,clampf(attack.reach,56,120),.4,.06)
	owner_f.aim = previous
	cast_from = null

# ------------------------------------------------------------------ Souls
func souls_bonus() -> float:
	return 1.0+.05*souls if owner_f.passive("soul_collector") else 1.0

func gain_soul(at: Vector2):
	souls = mini(SOUL_CAP,souls+1)
	note("soul")
	owner_f.gain_charge("soul")
	ground("soul_rise",at,{},0,.9)
	if owner_f.passive("wisp_release"):
		var e := ground("wisp_bolt",at,{"id":"wisp_release","damage":4,"push":20},12,2.0,.15)
		e.dir = Vector2.UP
		e.speed = 190.0

# Only ordinary residents leave a body: never bosses, targets or the already raised.
func remember_fallen(target):
	var kind = target.get_parent().get("kind")
	if kind not in FOES or boss(target) or target.health.practice:return
	corpses.append({"kind":kind,"at":target.global_position,"time":14.0})
	if corpses.size()>8:corpses.pop_front()
	fallen.append(kind)
	if fallen.size()>12:fallen.pop_front()

func corpse_near(reach := 210.0) -> int:
	var best := -1
	var at: Vector2 = owner_f.global_position
	for i in corpses.size():
		if at.distance_to(corpses[i].at)>reach:continue
		if best<0 or at.distance_to(corpses[i].at)<at.distance_to(corpses[best].at):best = i
	return best

func raised(army := false) -> Array:
	return allies.filter(func(a):return a.kind=="risen" and a.get("army",false)==army)

func raise_dead(kind: String,at: Vector2,attack: Dictionary,life: float,army := false) -> bool:
	if raised(army).size()>=(ARMY_CAP if army else RISEN_CAP):return false
	var rule: Dictionary = UNDEAD[kind]
	serial += 1
	allies.append({"id":serial,"kind":"risen","foe":kind,"army":army,"at":at,"attack":attack.duplicate(),"life":life,
		"hp":ceili(rule.hp*souls_bonus()),"wait":.4,"act":0.0,"dir":Vector2.RIGHT,"travel":false,"offspring":army,"grace":0.0})
	ground("grave",at,{},22,.7)
	return true

# What a sacrifice may consume: the Necromancer's dead, or anyone's own summons.
func offerings() -> Array:
	if hero()=="necromancer":return allies.filter(func(a):return a.kind=="risen")
	return allies.duplicate()

func sacrifice(attack: Dictionary):
	var spent := 0
	for a in offerings():
		var rule := attack.duplicate()
		rule.damage = roundi(rule.damage*souls_bonus())
		ground("soul_blast",a.at,rule,attack.reach,.5,.05)
		allies.erase(a)
		spent += 1
		note("sacrifice")
	if spent>0 and owner_f.passive("grave_hunger") and mend(mini(2,(spent+1)/2))>0:note("hunger")

# ------------------------------------------------------------------ Runes
func element_id() -> String:
	return Spells.ORDER[element]

func rune_limit() -> int:
	return 3 if impossible>0 else 2

func cycle(step := 1):
	element = posmod(element+step,Spells.ORDER.size())
	var e := ground("label",owner_f.global_position,{},0,.6)
	e.text = Spells.ELEMENTS[element_id()].name
	e.tint = Spells.ELEMENTS[element_id()].color

func store_rune():
	if runes.size()>=rune_limit():runes.pop_front()
	runes.append(element_id())
	note("rune")
	ground("rune_ring",owner_f.global_position,{},24,.4).tint = Spells.ELEMENTS[element_id()].color

func craft(attack: Dictionary):
	var use := runes.slice(0,rune_limit())
	# Borrowed without any runes of its own, the spell conjures a pair at random.
	while use.size()<2:use.append(Spells.ORDER[rng.randi_range(0,4)])
	runes.clear()
	var spell: Dictionary = Spells.combine(use)
	if owner_f.passive("rune_memory") and rng.randf()<.3:runes.append(use.back())
	var strength := 1.0
	if owner_f.passive("curiosity"):
		if spell.key!=last_spell:
			streak = mini(3,maxi(0,streak)+1) if last_spell!="" else 0
			if streak>0:note("variety")
		else:streak = maxi(-3,mini(0,streak)-1)
		strength = 1.0+.12*streak if streak>0 else 1.0+.15*streak
	last_spell = spell.key
	note("spell")
	if use.size()>2:note("triple")
	owner_f.gain_charge("spell")
	if owner_f.progression.discover_spell(spell.key,spell.name):note("discover")
	var rule := attack.duplicate()
	rule.damage = maxi(1,roundi(attack.damage*spell.power*strength))
	rule.push = spell.status.get("push",0)
	release(spell,rule,owner_f.global_position,owner_f.aim)
	var label := ground("label",owner_f.global_position,{},0,1.3)
	label.text = spell.name
	label.tint = Spells.ELEMENTS[use[0]].color
	if spell.get("echo",false):
		var echo := rule.duplicate()
		echo.damage = maxi(1,roundi(rule.damage*.5))
		echo.echo = true
		var again := ground("recast",owner_f.global_position,echo,0,.8,.55)
		again.spell = spell
		again.dir = owner_f.aim

func release(spell: Dictionary,attack: Dictionary,origin: Vector2,aim: Vector2):
	var radius: float = spell.radius
	match spell.form:
		"zone","burst","fortress","rift":
			var reach := {"burst":54.0,"fortress":0.0,"rift":105.0,"zone":92.0}
			var at := resolve(origin,aim,reach[spell.form])
			var e := ground("spell_"+spell.form,at,attack,radius,spell.life,.18)
			e.spell = spell
			if spell.form=="fortress":
				e.follow = true
				shield = spell.shield
		"wave","phoenix":
			var e := ground("spell_"+spell.form,origin+aim*16,attack,radius,spell.life)
			e.spell = spell
			e.dir = aim
			e.speed = 260.0 if spell.form=="wave" else 310.0
		"seekers":
			for i in spell.count:
				var e := ground("spell_seeker",origin+Vector2.from_angle(i*TAU/spell.count)*24,attack,radius,spell.life,.2+i*.12)
				e.spell = spell
				e.dir = Vector2.from_angle(i*TAU/spell.count)
		"chain":
			var path := [origin]
			var seen := []
			var at := origin+aim*30
			for i in spell.count:
				var f = null
				for other in opponents(at,radius if i==0 else 120.0,false):
					if other in seen:continue
					if not f or at.distance_to(other.global_position)<at.distance_to(f.global_position):f = other
				if not f:break
				seen.append(f)
				at = f.global_position
				path.append(at)
				spell_hit(f,attack,path[path.size()-2],spell)
			ground("zap",origin,{},0,.3).path = path
		"beam":
			var end := resolve(origin,aim,240)
			for f in opponents(origin,240):
				if Geometry2D.get_closest_point_to_segment(f.global_position,origin,end).distance_to(f.global_position)<=radius+f.radius:
					spell_hit(f,attack,origin,spell)
			ground("zap",origin,{},0,.35).path = [origin,end]
		"ring":
			for i in spell.count:
				var at := origin if i==0 else resolve(origin,Vector2.from_angle(i*TAU/(spell.count-1)),64)
				var e := ground("spell_quake",at,attack,radius,.55+i*.05,.1+i*.05)
				e.spell = spell
			jolt(3.0)

# One place turns a spell's statuses into combat effects.
func spell_hit(f,attack: Dictionary,from: Vector2,spell: Dictionary,mode := "terrain") -> bool:
	if not fx_hit(f,attack,from,mode):return false
	var status: Dictionary = spell.status
	note("spell_hit")
	if f.health.hp<=0:return true
	if status.has("scorch"):
		f.scorch = maxf(f.scorch,status.scorch)
		f.scorch_source = null
	if status.has("slow"):f.slow = maxf(f.slow,status.slow)
	if status.has("root"):
		var held := control_time(f,status.root)
		if held>0:f.stun = maxf(f.stun,held)
		f.slow = maxf(f.slow,status.root+.6)
	if status.has("stun"):
		var held := control_time(f,status.stun)
		if held>0:f.stun = maxf(f.stun,held)
	if status.has("confuse"):confuse(f,status.confuse)
	if status.has("weaken"):weaken(f,status.weaken)
	if status.has("arc"):
		var left: int = status.arc
		for other in opponents(f.global_position,90):
			if other==f or left<=0:continue
			var jump := attack.duplicate()
			jump.damage = maxi(1,roundi(attack.damage*.4))
			fx_hit(other,jump,f.global_position,mode)
			ground("zap",f.global_position,{},0,.2).path = [f.global_position,other.global_position]
			left -= 1
	return true

func pull_in(e: Dictionary,dt: float,strength: float):
	for f in opponents(e.at,e.radius):
		if control_time(f,1.0)<=0:continue
		f.push += f.global_position.direction_to(e.at)*minf(strength,dt*strength*7)
		f.push = f.push.limit_length(strength)

func reflecting(at: Vector2) -> bool:
	for e in effects:
		if e.kind=="spell_zone" and e.spell.get("reflect",false) and at.distance_to(e.at)<e.radius:return true
	return super.reflecting(at)

# ------------------------------------------------------------------ Casting
func can_start(id: String) -> bool:
	match Data.EFFECTS.get(id,""):
		"rise":return corpse_near()>=0 and raised().size()<RISEN_CAP
		"sacrifice":return not offerings().is_empty()
		"remember":return not fallen.is_empty()
		"spellcraft":return hero()!="hyppoe" or runes.size()>=2
		"loop":return recording<=0 and booth.is_empty()
	return true

func cast(attack: Dictionary) -> bool:
	var effect: String = Data.EFFECTS.get(attack.id,"")
	var origin := here()
	var aim: Vector2 = owner_f.aim
	var timed: bool = attack.get("beat",false)
	match effect:
		"beat","vinyl","soul","spark":
			var speeds := {"beat":300.0,"vinyl":270.0,"soul":260.0,"spark":310.0}
			var count := 2 if effect=="vinyl" and timed else 1
			for i in count:
				var dir := aim if count==1 else aim.rotated((i-.5)*.24)
				var e := ground("shot",origin+dir*12,attack,14 if effect=="vinyl" else 11,attack.reach/speeds[effect])
				e.style = effect
				e.dir = dir
				e.speed = speeds[effect]
				e.element = element_id()
				serial += 1
				e.index = serial
				e.bounce = 2 if effect=="vinyl" else 0
				e.pierce = effect=="vinyl" or effect=="spark" and element_id()=="a"
		"bass":
			ground("sonic",origin,attack,attack.reach,.45,.08)
			if timed:
				var after := attack.duplicate()
				after.damage = roundi(attack.damage*.6)
				ground("sonic",origin,after,attack.reach*1.3,.75,.4)
			jolt(3.0)
		"loop":
			recording = LOOP_TIME
			recorded.clear()
		"banger":
			for i in 8:
				var e := ground("sonic",origin,attack,60.0+(i%4)*24,.5+i*.3,.15+i*.3)
				e.follow = true
		"rise":
			var count := 3 if souls>=4 else 2
			var life := 14.0+souls*.6
			while count>0:
				var i := corpse_near()
				if i<0 or not raise_dead(corpses[i].kind,corpses[i].at,attack,life):break
				corpses.remove_at(i)
				note("raise")
				count -= 1
		"sacrifice":sacrifice(attack)
		"miasma":
			var e := ground("miasma",resolve(origin,aim,88),attack,58,3.6,.2)
			e.dir = aim
		"remember":
			for i in mini(ARMY_CAP,maxi(5,fallen.size()+2)):
				var at := resolve(origin,Vector2.from_angle(i*2.399),44+(i%3)*22)
				if raise_dead(fallen[fallen.size()-1-i%fallen.size()],at,attack,12.0,true):note("raise")
		"weave":store_rune()
		"spellcraft":craft(attack)
		"cloudburst":
			var spell := {"status":Spells.ELEMENTS[element_id()].status.duplicate()}
			spell.status.push = 320
			var e := ground("sonic",origin,attack,attack.reach,.45,.05)
			e.spell = spell
			e.style = "cloud"
		"impossible":
			impossible = 10.0
			runes.clear()
			ground("rune_ring",origin,{},80,.9).tint = Spells.ELEMENTS.a.color
		_:return super.cast(attack)
	return true

func stepped(id: String,aim: Vector2):
	super.stepped(id,aim)
	var at: Vector2 = owner_f.global_position
	match id:
		"beat_skip":ground("notes",at,{},24,.55)
		"grave_mist":
			intangible = maxf(intangible,.34)
			ground("puffs",at,{},30,.7).tint = Color(.72,.55,.82)

# Blink leaves the chosen element where Hyppoe stood and where they land.
func blinked(from: Vector2):
	var tint: Color = Spells.ELEMENTS[element_id()].color
	ground("puffs",from,{},24,.45).tint = tint.lerp(Color.WHITE,.6)
	ground("rune_ring",owner_f.global_position,{},30,.4).tint = tint
	if owner_f.passive("soft_landing"):
		var e := ground("cushion",from,{},40,2.6)
		e.tint = tint

# ------------------------------------------------------------------ Defence and damage
func absorbs(amount: int) -> bool:
	if shield>0 and not owner_f.health.god and intangible<=0:
		shield -= 1
		owner_f.health.immunity = maxf(owner_f.health.immunity,.5)
		ground("rune_ring",owner_f.global_position,{},34,.3).tint = Spells.ELEMENTS.a.color
		note("shield")
		return true
	return super.absorbs(amount)

func damage_for(target,attack: Dictionary) -> int:
	var amount := super.damage_for(target,attack)
	if amount<=0 or attack.get("source_kind","") in ["echo","poison","ultimate","turned","curse","summon","offspring"]:return amount
	var extra := 0.0
	if attack.get("beat",false) and hero()=="dj":
		extra += .25
		if owner_f.passive("in_the_groove"):extra += .06*groove
	return amount+roundi(amount*extra)

func on_hit(target,attack: Dictionary):
	super.on_hit(target,attack)
	var mode: String = attack.get("source_kind","")
	var id: String = attack.get("id","")
	var key: int = target.get_instance_id()
	var dead: bool = target.health.hp<=0
	# The killing bolt marks too, so its soul is never lost.
	if id in ["soul_a","soul_b","soul_c","miasma_cloud"]:
		marks[key] = {"target":weakref(target),"time":6.0}
	if mode=="echo" and limited("replay",target,8):note("replay_hit")
	if id=="wisp_release":note("wisp_hit")
	if id=="necessary_sacrifice" and limited("blast",target,12):note("sacrifice_hit")
	if attack.get("beat",false) and owner_f.passive("feedback") and groove>=3:target.slow = maxf(target.slow,1.0)
	if not dead:return
	if marks.has(key):
		marks.erase(key)
		if hero()=="necromancer":gain_soul(target.global_position)
	# Every resident that falls can be remembered, however it fell.
	remember_fallen(target)

# ------------------------------------------------------------------ Time
func _physics_process(dt: float):
	if owner_f.health.hp>0 and not owner_f.arena.stopped and not owner_f.arena.bubble.active:
		beat_clock += dt
		groove_time = maxf(0.0,groove_time-dt)
		if groove_time<=0:groove = 0
		if recording>0:
			recording -= dt
			if recording<=0:finish_recording()
		play_booth(dt)
		impossible = maxf(0.0,impossible-dt)
		if impossible<=0 and runes.size()>2:runes.resize(2)
		for key in marks.keys():
			marks[key].time -= dt
			var target = marks[key].target.get_ref()
			if marks[key].time<=0 or not target or target.health.hp<=0:marks.erase(key)
		for c in corpses.duplicate():
			c.time -= dt
			if c.time<=0:corpses.erase(c)
	super._physics_process(dt)

func step_ally(a: Dictionary,dt: float):
	if a.kind!="risen":
		super.step_ally(a,dt)
		return
	a.life -= dt
	a.wait -= dt
	a.act -= dt
	a.grace = maxf(0,a.grace-dt)
	if a.life<=0 or a.hp<=0:
		allies.erase(a)
		ground("puffs",a.at,{},22,.5).tint = Color(.72,.55,.82)
		return
	var rule: Dictionary = UNDEAD[a.foe]
	var best = nearest(a.at,230)
	if best and best.health.practice:best = null
	var goal: Vector2 = owner_f.global_position+Vector2.from_angle(a.id*2.4)*(34+9*(a.id%4))
	if best and a.at.distance_to(owner_f.global_position)<300:goal = best.global_position
	else:best = null
	var offset: Vector2 = goal-a.at
	if best and offset.length()<rule.range+best.radius and not owner_f.blocked(a.at,best.global_position):
		a.dir = offset.normalized()
		if a.wait>0:return
		a.act = .3
		a.wait = rule.gap
		var attack: Dictionary = a.attack.duplicate()
		attack.damage = roundi(rule.damage*souls_bonus()*(1.0+.1*owner_f.progression.owned("rise_again")))
		attack.push = 60
		var mode := "offspring" if a.army else "summon"
		if a.foe=="spore":
			var e := ground("spit",a.at,attack,10,1.0)
			e.dir = a.dir
			e.speed = 190.0
			e.mode = mode
		elif a.foe=="stump":
			ground("grave",best.global_position,{},44,.4)
			for f in opponents(a.at,62):fx_hit(f,attack,a.at,mode)
			note("risen_hit")
		else:
			if fx_hit(best,attack,a.at,mode):note("risen_hit")
		return
	if offset.length()<12:return
	var heading := offset.normalized()
	for turn in [0.0,.72,-.72,1.42,-1.42]:
		var step: Vector2 = heading.rotated(turn)*dt*rule.speed
		if owner_f.blocked(a.at,a.at+step.normalized()*13):continue
		a.at += step
		a.dir = step.normalized()
		break

func step_effect(e: Dictionary,dt: float):
	var mine: bool = e.kind.begins_with("spell_") or e.kind in ["shot","sonic","miasma","soul_blast","wisp_bolt","spit",
		"ripple","notes","label","grave","soul_rise","puffs","rune_ring","cushion","zap","recast"]
	if not mine:
		super.step_effect(e,dt)
		return
	e.life -= dt
	e.wait -= dt
	if e.get("follow",false):e.at = owner_f.global_position
	match e.kind:
		"shot":
			var old: Vector2 = e.at
			e.at += e.dir*e.speed*dt
			var wall := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(old,e.at,2))
			if not wall.is_empty():
				if e.bounce>0:
					e.bounce -= 1
					e.dir = e.dir.bounce(wall.normal)
					e.at = wall.position+wall.normal*2.0
				else:
					e.at = old
					e.life = 0.0
			for f in opponents(e.at,e.radius):
				if e.life<=0:break
				var key: int = f.get_instance_id()
				if e.hits.has(key):continue
				var hit := false
				if e.style=="spark":
					var status: Dictionary = Spells.ELEMENTS[e.element].status.duplicate()
					if status.has("scorch"):status.scorch = 1.2
					hit = spell_hit(f,e.attack,e.at,{"status":status},"echo" if e.attack.get("echo",false) else "")
				else:hit = fx_hit(f,e.attack,e.at,"")
				if not hit:continue
				e.hits[key] = true
				if not e.pierce or e.hits.size()>=3:e.life = 0.0
		"spit":
			var old: Vector2 = e.at
			e.at += e.dir*e.speed*dt
			if not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(old,e.at,2)).is_empty():e.life = 0.0
			for f in opponents(e.at,e.radius):
				if e.life>0 and fx_hit(f,e.attack,e.at,e.mode):
					note("risen_hit")
					e.life = 0.0
		"sonic":
			if e.wait<=0 and not e.get("struck",false):
				e.struck = true
				var ultimate: bool = e.attack.id in Data.ULTIMATES
				for f in opponents(e.at,e.radius):
					if e.has("spell"):spell_hit(f,e.attack,e.at,e.spell)
					elif fx_hit(f,e.attack,e.at,"ultimate" if ultimate else "terrain") and ultimate:note("banger_hit")
		"soul_blast":
			if e.wait<=0 and not e.get("struck",false):
				e.struck = true
				jolt(2.0)
				splash(e,"terrain")
		"miasma":
			e.at += e.dir*dt*14
			if e.wait<=0:
				e.wait = .8
				for f in opponents(e.at,e.radius):
					if fx_hit(f,e.attack,e.at,"cloud"):
						weaken(f,2.0)
		"wisp_bolt":
			var prey = nearest(e.at,220)
			if prey:e.dir = e.dir.lerp(e.at.direction_to(prey.global_position),minf(1,dt*8)).normalized()
			e.at += e.dir*e.speed*dt
			if prey and e.wait<=0 and e.at.distance_to(prey.global_position)<e.radius+prey.radius:
				if fx_hit(prey,e.attack,e.at,"terrain"):e.life = 0.0
		"spell_zone":
			if e.spell.status.has("pull"):pull_in(e,dt,e.spell.status.pull)
			if e.wait<=0:
				e.wait = e.spell.tick
				for f in opponents(e.at,e.radius):spell_hit(f,e.attack,e.at,e.spell)
				if e.spell.has("heal") and owner_f.global_position.distance_to(e.at)<e.radius and e.get("healed",0)<3:
					var gained: int = mend(e.spell.heal)
					e.healed = e.get("healed",0)+gained
		"spell_burst":
			if e.wait<=0 and not e.get("struck",false):
				e.struck = true
				for f in opponents(e.at,e.radius):spell_hit(f,e.attack,e.at,e.spell)
		"spell_quake":
			if e.wait<=0 and not e.get("struck",false):
				e.struck = true
				soil().toss(e.at,6,70)
				for f in opponents(e.at,e.radius):spell_hit(f,e.attack,e.at,e.spell)
		"spell_fortress":
			if e.wait<=0:
				e.wait = e.spell.tick
				for f in opponents(e.at,e.radius):spell_hit(f,e.attack,e.at,e.spell)
			if e.life<=0 or shield<=0:
				shield = 0
				e.life = 0.0
		"spell_wave","spell_phoenix":
			var old: Vector2 = e.at
			e.at += e.dir*e.speed*dt
			if not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(old,e.at,2)).is_empty():e.life = 0.0
			for f in opponents(e.at,e.radius):
				var key: int = f.get_instance_id()
				if e.hits.has(key) or not spell_hit(f,e.attack,e.at-e.dir*20,e.spell):continue
				e.hits[key] = true
				if e.spell.has("heal") and f.health.hp<=0 and not e.get("healed",false):
					e.healed = true
					mend(e.spell.heal)
		"spell_seeker":
			var prey = nearest(e.at,230)
			var goal: Vector2 = prey.global_position if prey and e.wait<=0 else owner_f.global_position+Vector2.from_angle(clock*3+e.radius)*40
			e.dir = e.dir.lerp(e.at.direction_to(goal),minf(1,dt*7)).normalized()
			e.at += e.dir*dt*200
			if prey and e.wait<=0 and e.at.distance_to(prey.global_position)<e.radius+prey.radius:
				if spell_hit(prey,e.attack,e.at,e.spell):e.wait = .9
		"spell_rift":
			if e.life>.2:pull_in(e,dt,200)
			elif not e.get("struck",false):
				e.struck = true
				jolt(3.5)
				for f in opponents(e.at,e.radius*.8):spell_hit(f,e.attack,e.at,e.spell)
		"recast":
			if e.wait<=0 and not e.get("struck",false):
				e.struck = true
				release(e.spell,e.attack,e.at,e.dir)
		"cushion":
			for f in opponents(e.at,e.radius):f.slow = maxf(f.slow,.4)
	if e.life<=0:effects.erase(e)

# ------------------------------------------------------------------ Drawing
func draw_guest(e: Dictionary,at: Vector2,tint: Color,age: float) -> bool:
	var fade := clampf(e.life/.3,0,1)
	var grow := minf(1.0,age*4+.2)
	match e.kind:
		"shot":
			var p := at+Vector2(0,-19)
			match e.style:
				"beat":stamp_at(art("beat%d" % (e.index%2)),p+Vector2(0,4*sin(age*24)),19,sin(age*16)*.3,fade)
				"vinyl":stamp_at(art("vinyl"),p,23,age*16,fade)
				"soul":stamp_at(art("soul%d" % (int(clock*10)%2)),p,26,e.dir.angle()+PI*.5,fade)
				"spark":
					var style: Dictionary = Spells.ELEMENTS[e.element]
					draw_line(p-e.dir*18,p-e.dir*7,Color(style.color,fade*.8),3.0,true)
					stamp_at(art(style.art),p,19,e.dir.angle()+PI*.5 if e.element in ["f","w"] else age*9,fade)
		"spit":
			Organic.dot(self,at+Vector2(0,-18),6,INK)
			Organic.dot(self,at+Vector2(0,-18),4.4,Color("c58fd0"))
		"sonic":
			if e.wait<=0:
				var reach: float = e.radius*(.4+.6*minf(1.0,-e.wait/.2))
				if e.get("style","")=="cloud":
					for i in 9:stamp_at(art("puff%d" % (i%2)),at+Vector2.from_angle(i*TAU/9)*Vector2(1,.55)*reach+Vector2(0,-10),26,sin(i+clock*4)*.3,fade)
				else:
					for i in 3:Organic.ring(self,at,reach*(1-i*.18),reach*(.55-i*.1),Color(["7a5590","c58fd0","e9b54d"][i],fade),3.4-i,int(e.radius)+i,.04)
					for i in 6:stamp_at(art("beat%d" % (i%2)),at+Vector2.from_angle(i*TAU/6+e.radius)*Vector2(1,.55)*reach+Vector2(0,-14-age*18),14,sin(i+clock*5)*.4,fade)
		"ripple":
			for side in [-1,1]:
				draw_set_transform(at+Vector2(side*(14+age*60),-20),0.0,Vector2(side,1))
				draw_texture_rect(art("ripple"),Rect2(-8,-16,20,32),false,Color(1,1,1,fade))
				draw_set_transform(Vector2.ZERO)
		"notes":
			for i in 3:stamp_at(art("beat%d" % (i%2)),at+Vector2(-18+i*18,-24-age*30+3*sin(i*2)),13,sin(clock*6+i)*.4,fade)
		"label":
			var p := at+Vector2(0,(-86 if hero()=="hyppoe" else -58)-age*14)
			var font := ThemeDB.fallback_font
			var size := 10
			var half := font.get_string_size(e.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
			draw_string_outline(font,p-Vector2(half,0),e.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,Color(INK,fade))
			draw_string(font,p-Vector2(half,0),e.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(e.get("tint",Color("ffe6a8")),fade))
		"grave":
			var rise := minf(1.0,age*3)
			stamp_at(art("grave_hand"),at+Vector2(0,-14*rise),34,sin(age*9)*.1,fade)
		"soul_rise":
			var goal: Vector2 = owner_f.global_position+Vector2(0,-30)
			stamp_at(art("soul%d" % (int(clock*10)%2)),at.lerp(goal,ease(minf(1,age/.9),2.0))+Vector2(0,-20),18,0.0,fade)
		"puffs":
			for i in 6:
				var p: Vector2 = at+Vector2.from_angle(i*2.1)*Vector2(1,.55)*e.radius*minf(1,age*3+.3)+Vector2(0,-10-age*14)
				stamp_tint(art("puff%d" % (i%2)),p,24-age*8,sin(i)*.4,Color(e.get("tint",Color.WHITE),fade))
		"rune_ring":
			var colour: Color = e.get("tint",MOON)
			Organic.ring(self,at,e.radius*grow,e.radius*.55*grow,Color(colour,fade),2.6,int(e.radius))
			for i in 6:stamp_tint(art("arcane"),at+Vector2.from_angle(i*TAU/6+age*5)*Vector2(1,.55)*e.radius*grow+Vector2(0,-12),10,age*4,Color(colour.lerp(Color.WHITE,.5),fade))
		"cushion":
			for i in 5:stamp_tint(art("puff%d" % (i%2)),at+Vector2.from_angle(i*TAU/5+clock)*Vector2(20,9),24,0.0,Color(e.tint.lerp(Color.WHITE,.65),fade*.9))
		"miasma":
			for i in 8:
				var angle := i*TAU/8+clock*.9
				var p: Vector2 = at+Vector2(cos(angle),sin(angle)*.55)*e.radius*(.35+.3*(i%3))*grow+Vector2(0,-10)
				stamp_at(art("miasma"),p,34,sin(clock*2+i)*.3,fade*.9)
		"soul_blast":
			if e.wait<=0:
				var reach: float = e.radius*minf(1,-e.wait*5+.3)
				Organic.ring(self,at,reach,reach*.55,Color(Color("b97fd0"),fade),4.0,int(at.x))
				for i in 8:stamp_at(art("soul%d" % (i%2)),at+Vector2.from_angle(i*TAU/8)*Vector2(1,.55)*reach+Vector2(0,-16),24,(i-4)*.2,fade)
			else:stamp_at(art("mark"),at+Vector2(0,-30),20,sin(clock*30)*.2)
		"wisp_bolt":stamp_at(art("soul%d" % (int(clock*10)%2)),at+Vector2(0,-20),20,e.dir.angle()+PI*.5,fade)
		"zap":
			var path: Array = e.path
			for i in path.size()-1:
				var a: Vector2 = path[i]+Vector2(0,-18)
				var b: Vector2 = path[i+1]+Vector2(0,-18)
				var line := PackedVector2Array([a])
				var side := (b-a).orthogonal().normalized()
				for j in range(1,6):line.append(a.lerp(b,j/6.0)+side*sin(j*2.4+clock*40+i)*6)
				line.append(b)
				draw_polyline(line,Color(INK,fade),5.6,true)
				draw_polyline(line,Color(Color("f4cc4f"),fade),2.8,true)
				stamp_at(art("spark"),b,16,sin(clock*20)*.4,fade)
		"spell_zone","spell_burst","spell_quake","spell_fortress","spell_wave","spell_phoenix","spell_seeker","spell_rift":
			draw_spell(e,at,age,fade,grow)
		_:return super.draw_guest(e,at,tint,age)
	return true

func stamp_tint(texture: Texture2D,at: Vector2,size: float,turn: float,colour: Color):
	var box := Vector2(texture.get_width(),texture.get_height())
	box *= size/maxf(box.x,box.y)
	draw_set_transform(at,turn)
	draw_texture_rect(texture,Rect2(-box*.5,box),false,colour)
	draw_set_transform(Vector2.ZERO)

func draw_spell(e: Dictionary,at: Vector2,age: float,fade: float,grow: float):
	var spell: Dictionary = e.spell
	var picture: Texture2D = art(spell.art)
	var colour: Color = Spells.ELEMENTS[spell.key[0]].color
	var second: Color = Spells.ELEMENTS[spell.key[1]].color
	match e.kind:
		"spell_wave":
			for i in 7:
				var side: Vector2 = e.dir.orthogonal()*(i-3)*e.radius*.28
				stamp_at(picture,at+side-e.dir*absf(i-3)*5+Vector2(0,-14-4*sin(clock*12+i)),30-absf(i-3)*3,e.dir.angle()+PI*.5,fade)
			crest(at,e.radius,colour,fade,3)
		"spell_phoenix":
			stamp_at(picture,at+Vector2(0,-24),58,e.dir.y*.3,fade,e.dir.x<0)
			for i in 4:stamp_at(art("fire"),at-e.dir*(20+i*13)+Vector2(0,-18+3*sin(clock*14+i)),18-i*3,-.3,fade*(1-i*.18))
		"spell_seeker":stamp_at(picture,at+Vector2(0,-22),20,clock*11,fade)
		"spell_rift":
			var pulse := grow*(1.0+.08*sin(clock*20))
			Organic.ring(self,at,e.radius*e.life/e.total,e.radius*.55*e.life/e.total,Color(second,fade),2.4,5)
			stamp_at(picture,at+Vector2(0,-30),66*pulse if e.life>.2 else 90,sin(clock*3)*.1,fade)
			for i in 8:
				var r: float = e.radius*fposmod(1.0-age*.9-i*.125,1.0)
				stamp_at(art("arcane"),at+Vector2.from_angle(i*2.4+age*3)*Vector2(1,.55)*r+Vector2(0,-14),11,age*6,fade)
		"spell_fortress":
			for i in 6:
				var angle := i*TAU/6+clock*.8
				var p: Vector2 = at+Vector2(cos(angle)*e.radius*.8,sin(angle)*e.radius*.45-20)
				if i<shield*2:stamp_at(picture,p,30,cos(angle)*.3,fade)
		_:
			# Lasting ground and bursts: a tinted pool ringed by the element's own shapes.
			var waiting: bool = e.wait>0 and age<.18
			draw_colored_polygon(Organic.contour(at,e.radius*.92*grow,e.radius*.5*grow,int(e.radius),.12,36),Color(colour,.2*fade))
			Organic.ring(self,at,e.radius*grow,e.radius*.55*grow,Color(second,.85*fade),2.4,int(e.radius)+1)
			if waiting:return
			var count := 11 if e.kind!="spell_quake" else 6
			for i in count:
				var v: Vector2 = Vector2.from_angle(i*2.399+e.radius)*Vector2(1,.55)*e.radius*(.25+.68*fposmod(i*.37,1.0))
				var lift := -10.0
				var turn := sin(clock*3+i)*.2
				match spell.art:
					"rain":lift = -44+fposmod(age*70+i*13,40.0)
					"fire":lift = -8-3*absf(sin(clock*9+i))
					"vine":lift = -14*grow
					"spark":
						lift = -16
						if int(clock*9+i)%3==0:continue
					"puff0":lift = -10-age*26
					"rock":lift = -6-(14*maxf(0,sin(age*8)) if e.kind=="spell_quake" else 0.0)
				stamp_at(picture,at+v+Vector2(0,lift),21 if spell.art!="rain" else 13,turn,fade)

func _draw():
	super._draw()
	var here_at: Vector2 = owner_f.global_position
	for c in corpses:
		if hero()=="necromancer":stamp_at(art("mark"),c.at+Vector2(0,-12+2*sin(clock*3+c.at.x)),13,0.0,minf(.85,c.time/3.0))
	for key in marks:
		var target = marks[key].target.get_ref()
		if target:stamp_at(art("mark"),target.global_position+Vector2(0,-58+2*sin(clock*5)),15)
	for a in allies:
		if a.kind=="risen":draw_risen(a)
	if not booth.is_empty():
		var at: Vector2 = booth.at
		var bounce: float = 1.0+.06*sin(clock*TAU/BEAT)+booth.played*.5
		draw_colored_polygon(Organic.contour(at+Vector2(0,2),20,7,2,.1),Color(.15,.1,.13,.35))
		stamp_at(art("booth"),at+Vector2(0,-24),50*bounce,sin(clock*5)*.03,minf(1,booth.life))
	if recording>0:
		var head: Vector2 = here_at+Vector2(0,-62)
		Organic.dot(self,head,5.5,INK)
		if fmod(clock,.4)<.26:Organic.dot(self,head,3.8,Color("d8505a"))
		for i in LOOP_STEPS:Organic.dot(self,head+Vector2(10+i*7,0),2.6,Color("e9b54d") if i<recorded.size() else Color(INK,.7),i)
	if rhythmic():draw_beat(here_at)
	if hero()=="dj" and groove>0:
		for i in groove:stamp_at(art("beat%d" % (i%2)),here_at+Vector2(-20+i*10,10),9)
	if hero()=="necromancer" and souls>0:
		for i in souls:
			var angle := clock*1.6+i*TAU/souls
			stamp_at(art("soul%d" % (i%2)),here_at+Vector2(cos(angle)*22,sin(angle)*9-30),11,0.0,.95)
	if hero()=="hyppoe":draw_runes(here_at)

# The beat cue: a ring closes on the guest and flashes while a press would count.
func draw_beat(at: Vector2):
	var phase := fposmod(beat_clock,BEAT)/BEAT
	var live := on_beat()
	var radius := 17.0+26.0*(1.0-phase)
	Organic.ring(self,at,radius,radius*.45,Color(Color("e9b54d"),.35+.6*phase),2.4,3,.02)
	Organic.ring(self,at,17,7.6,Color("fff1c2") if live else Color(INK,.45),3.0 if live else 1.6,3,.02)

# Stored runes over the hat, the selected element beside the hand.
func draw_runes(at: Vector2):
	var slots := rune_limit()
	for i in slots:
		var p := at+Vector2((i-(slots-1)*.5)*17,-70)
		Organic.dot(self,p,8,INK)
		Organic.dot(self,p,6.6,Color("e9ddc4") if i>=runes.size() else Spells.ELEMENTS[runes[i]].color.lerp(Color.WHITE,.55))
		if i<runes.size():stamp_at(art(Spells.ELEMENTS[runes[i]].art),p,12)
	var picked := at+Vector2(27,-26+2*sin(clock*4))
	Organic.dot(self,picked,9,Color(INK,.75))
	stamp_at(art(Spells.ELEMENTS[element_id()].art),picked,14)
	if impossible>0:
		Organic.ring(self,at,24,11,Color(Spells.ELEMENTS.a.color,.9),2.2,int(clock*8),.14)

# The raised keep their own shape, washed in grave light.
func draw_risen(a: Dictionary):
	var frame := 4 if a.act>0 else 1+int(clock*7+a.id)%2
	var at: Vector2 = a.at
	draw_colored_polygon(Organic.contour(at,15,6,a.id,.12),Color(.45,.25,.55,.45))
	var colour := Color(1.0,.6,.62) if a.grace>0 else Color(.78,.66,1.0,.93 if a.life>2.0 or fmod(clock,.3)<.2 else .45)
	draw_set_transform(at+Vector2(0,-21),0.0,Vector2(-1 if a.dir.x<0 else 1,1))
	draw_texture_rect_region(enemy_texture(a.foe),Rect2(-31,-31,62,62),Rect2(frame*80,0,80,80),colour)
	draw_set_transform(Vector2.ZERO)
	stamp_at(art("soul%d" % (int(clock*8+a.id)%2)),at+Vector2(0,-52),13)
	if hitboxes:draw_ring(at,11,Color.GREEN_YELLOW)
