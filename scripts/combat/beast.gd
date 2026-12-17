extends "res://scripts/combat/enemy.gd"
# A monster of the Discarded Woods: the shared fighter and moves, with its own way of closing in,
# drawn warnings, and behaviour that sharpens on higher difficulties.

const Bestiary = preload("res://resources/world/bestiary.gd")
const WARN := Color("e8a86a")
const HOT := Color("e56f52")

var elite := false
var fierce := 0
var face := 1.0
var dormant := false
var circling := 0.0
var spin := 1.0
var follow := 0
var dropped := false
var called := false
var foot := 30.0

func setup(arena,id,at):
	kind = id
	position = at
	home = at
	add_child(f)
	var r: Array = Bestiary.row(kind)
	var kit: Resource = Bestiary.kit(kind)
	var size: float = r[6]*(1.25 if elite else 1.0)
	if elite:
		kit.hp = roundi(kit.hp*2.4)
		kit.resistance *= .4
	f.setup(arena,kit,false,size)
	fierce = 0
	if arena.dungeon and arena.running():fierce = arena.visit.Difficulty.ORDER.find(arena.visit.tier)
	if elite:fierce = maxi(fierce,2)
	f.defence = guard
	$Feet.shape = CircleShape2D.new()
	$Feet.shape.radius = size*.8
	$Body.texture = load("res://assets/beasts/"+kind+".svg")
	$Body.hframes = 12
	foot = 62.0 if kind=="hollow" else 30.0
	$Body.position.y = -foot
	if elite:
		$Body.scale = Vector2.ONE*1.3
		$Body.position.y = -foot*1.3
	dormant = r[9]=="ambush"
	spin = 1.0 if int(at.x)%2==0 else -1.0
	face = spin
	time = absf(at.x)*.013
	queue_redraw()

func style() -> String:
	return Bestiary.row(kind)[9]

# Shields and harnesses turn blows from the front, except while their owner recovers.
func guard(amount: int,dir: Vector2) -> int:
	if style()!="guard" or f.stun>0 or amount<2:return amount
	if not f.move.is_empty() and f.elapsed>f.move.wind+f.move.live:return amount
	if dir.x*face>-.2:return amount
	f.arena.audio.play_cue("thump")
	return maxi(1,amount/3)

func engaged(d: float) -> bool:
	if f.arena.dungeon:return true
	if f.arena.player.peaceful:return false
	var leash: float = f.kit.notice+200
	if brain in ["pursue","position","anticipation","attack","recover"]:return f.arena.player.position.distance_to(home)<leash
	return d<f.kit.notice and f.arena.player.position.distance_to(home)<leash

func think() -> Vector2:
	var stats = f.kit
	var delta: Vector2 = f.arena.player.position-position
	var d := delta.length()
	if style()=="inert":return Vector2.ZERO
	if f.stun>0:
		brain = "stagger"
		return Vector2.ZERO
	if not f.move.is_empty():
		brain = "anticipation" if f.elapsed<f.move.wind else ("attack" if f.active() else "recover")
		return Vector2.ZERO
	if follow>0 and d<stats.approach*1.3:
		follow -= 1
		if f.start(stats.combo[0],delta):
			f.elapsed = f.move.wind*.45
			return Vector2.ZERO
	follow = 0
	if not engaged(d):
		if position.distance_to(home)>30:
			brain = "return"
			return position.direction_to(home)*stats.speed*.8
		if fmod(time,4.0)<2.2 or dormant:
			brain = "idle"
			return Vector2.ZERO
		brain = "wander"
		wander = Vector2.from_angle(floorf(time/4.0)*2.4)
		return wander*14
	if dormant:
		if d>stats.notice*.8 and f.health.hp==f.health.maximum:
			brain = "idle"
			return Vector2.ZERO
		dormant = false
		f.arena.spark(position+Vector2(0,-14),Vector2.UP,false)
	var target_at: Vector2 = f.arena.player.position
	var field = f.arena.player.fighter.field
	if f.charmed>0:
		brain = "charmed"
		return delta.normalized()*stats.speed*.8 if d>36 else Vector2.ZERO
	var prey = null
	if f.confused>0:
		for other in f.arena.fighters:
			if other==f or other.hero or other.health.hp<=0:continue
			if field and other==field.host:continue
			if not prey or position.distance_to(other.global_position)<position.distance_to(prey.global_position):prey = other
		if not prey:
			brain = "confused"
			return Vector2.from_angle(time*4)*20
		target_at = prey.global_position
	if field and not prey:
		var alternative: Dictionary = field.tactic(position)
		if not alternative.is_empty():target_at = alternative.at
	delta = target_at-position
	d = delta.length()
	var ready: bool = f.cooldown.get(stats.combo[0],0.0)<=0
	var clear: bool = not f.blocked(position,target_at)
	if style()=="orbit":
		circling += get_physics_process_delta_time()
		if ready and clear and circling>1.1 and d<stats.approach*1.25:
			circling = 0.0
			return attack(stats.combo[0],delta)
		brain = "position"
		var ring := delta.orthogonal().normalized()*spin
		var pull := delta.normalized()*clampf((d-stats.approach)/40.0,-1,1)
		var way := (ring+pull).normalized()
		if f.blocked(position,position+way*30):spin = -spin
		return way*stats.speed
	if ready and clear and d<stats.approach:return attack(stats.combo[0],delta)
	brain = "pursue"
	if style() in ["spit","float","lash"]:
		brain = "position"
		if d<stats.approach*.62:return -delta.normalized()*stats.speed
		if d<stats.approach*.9:return delta.orthogonal().normalized()*spin*stats.speed*.55
	if not clear:
		for angle in [1.0,-1.0,1.58,-1.58,2.45,-2.45]:
			var detour := delta.normalized().rotated(angle)
			if not f.blocked(position,position+detour*46):return detour*stats.speed
	if d<30:return Vector2.ZERO
	var rush := 1.25 if fierce>=4 and f.health.hp<f.health.maximum*.4 else 1.0
	return delta.normalized()*stats.speed*rush

func attack(id: String,delta: Vector2) -> Vector2:
	# The stag alternates its charge with a great sweep of horn.
	if style()=="stag" and delta.length()<80:id = "rake"
	if f.start(id,delta):
		dropped = false
		if fierce>=2 and style() in ["melee","lunge","swarm","orbit","charge"]:follow = 1
		if absf(delta.x)>2:face = signf(delta.x)
	return Vector2.ZERO

# Things a move does beyond its reach.
func deeds():
	if f.move.is_empty() or not f.active():return
	var arena = f.arena
	match f.move.id:
		"drift":
			if dropped:return
			dropped = true
			var at: Vector2 = arena.player.position
			arena.hazard("poison",at,34,4.0+fierce,.7)
			if fierce>=2:arena.hazard("poison",at+Vector2.from_angle(time)*62,28,4.0,1.0)
		"spit":
			if dropped or fierce<2:return
			dropped = true
			for turn in [-.34,.34]:
				var glob := preload("res://scripts/combat/glob.gd").new()
				arena.get_node("Depth").add_child(glob)
				glob.setup(f,f.move)
				glob.dir = f.aim.rotated(turn)
		"vine":
			if arena.player.fighter in f.hits:
				arena.player.fighter.slow = maxf(arena.player.fighter.slow,1.4+fierce*.2)
		"burst_spore":
			if dropped:return
			dropped = true
			arena.spark(position+Vector2(0,-20),Vector2.UP,false)
			arena.hazard("spore",position,56,3.0+fierce,.1)
			f.health.hp = 0
			f.health.defeated.emit()

func call_kin():
	if called or style()!="stag" or f.health.hp>f.health.maximum*.55:return
	called = true
	f.arena.audio.play_cue("burst")
	for side in [-1,1]:
		var kin = Bestiary.spawn(f.arena,"stalker",position+Vector2(side*84,20))
		kin.brain = "pursue"

func _physics_process(dt):
	if f.health.hp<=0:
		dead += dt
		brain = "dead"
		$Feet.disabled = true
		$Body.frame = 6
		modulate.a = clampf(2.2-dead*2.0,0,1)
		queue_redraw()
		if dead>1.1:
			f.arena.fighters.erase(f)
			queue_free()
		return
	f.tick(dt)
	if f.freeze>0:return
	time += dt
	var desired := think()
	if style() not in ["inert","root"] or not f.move.is_empty():
		for other in f.arena.fighters:
			var away: Vector2 = position-other.global_position
			if other!=f and away.length()<f.radius+other.radius+6:desired += away.normalized()*58
	velocity = f.motion(desired) if style()!="inert" else Vector2.ZERO
	move_and_slide()
	deeds()
	call_kin()
	var moving := velocity.length()>5
	if f.move.is_empty() and absf(velocity.x)>8:face = signf(velocity.x)
	elif f.move.is_empty() and brain in ["pursue","position"]:face = signf(f.arena.player.position.x-position.x)
	var frame: int = [1,8,2,9][int(time*(7.0 if style()!="swarm" else 11.0))%4] if moving else (7 if fmod(time,1.1)>.55 else 0)
	if dormant:frame = 0
	if not f.move.is_empty():
		if f.elapsed<f.move.wind:frame = 10 if f.elapsed>f.move.wind*.55 else 3
		elif f.active():frame = 4
		else:frame = 11
	if f.blink>0:frame = 5
	$Body.frame = frame
	$Body.flip_h = face<0
	$Body.modulate = Color(2.4,1.6,1.5) if f.blink>.07 else (Color(1.14,.9,.86) if elite else Color.WHITE)
	queue_redraw()

# A warning is drawn on the ground: scratches that close in on where the blow will land.
func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(1,.34))
	Organic.dot(self,Vector2.ZERO,f.radius+6,Color("1a101c80"))
	draw_set_transform(Vector2.ZERO)
	if elite and f.health.hp>0:
		for i in 5:
			var at := Vector2(-16+i*8,-foot*2.0-12-(i%2)*4)
			Organic.brush(self,PackedVector2Array([at+Vector2(-3,6),at+Vector2(0,-4),at+Vector2(3,6)]),Color("e8c66a"),2.6)
	if style() in ["stag"] or elite:
		if f.health.hp>0 and f.health.hp<f.health.maximum:
			var w := 46.0
			var y := -foot*2.0-4
			Organic.brush(self,PackedVector2Array([Vector2(-w*.5,y),Vector2(0,y-1),Vector2(w*.5,y)]),Color("2a1a24"),5.0)
			var part := float(f.health.hp)/f.health.maximum
			Organic.brush(self,PackedVector2Array([Vector2(-w*.5,y),Vector2(-w*.5+w*part*.5,y-1),Vector2(-w*.5+w*part,y)]),Color("c66858"),3.0)
	if f.move.is_empty() or f.elapsed>=f.move.wind or f.health.hp<=0:return
	var move: Dictionary = f.move
	var t: float = clampf(f.elapsed/move.wind,0,1)
	var ink := WARN.lerp(HOT,t)
	var aim: Vector2 = f.aim
	var lane: float = move.drive*move.live
	if move.id in ["spit","drift"]:return
	if move.arc>=180:
		var r: float = move.reach+f.radius*.5
		Organic.ring(self,Vector2.ZERO,r,r*.7,ink,2.4,3)
		Organic.ring(self,Vector2.ZERO,r*t,r*.7*t,ink,2.0,1)
	elif lane>60 or move.arc<20:
		var length: float = maxf(move.reach,lane+f.radius)
		var side := aim.orthogonal()*(f.radius+3)
		for s in [-1,1]:
			Organic.brush(self,PackedVector2Array([side*s,side*s*.9+aim*length*.5,side*s*.6+aim*length]),ink,2.4)
		for k in int(length/26.0):
			var at := aim*(16+k*26.0)
			if at.length()>length*t+14:break
			Organic.brush(self,PackedVector2Array([at-aim*7+side*.5,at+aim*3,at-aim*7-side*.5]),ink,2.6)
	else:
		var half := deg_to_rad(move.arc)
		var r: float = move.reach+lane*.5+6
		for k in 3:
			var from := aim.angle()-half+k*half*.72
			var pts := PackedVector2Array()
			for i in 5:pts.append(Vector2.from_angle(from+i*half*.13)*r*(.55+.45*t))
			Organic.brush(self,pts,ink,2.8)
		for s in [-1,1]:
			var edge := Vector2.from_angle(aim.angle()+s*half)
			Organic.brush(self,PackedVector2Array([edge*f.radius,edge*r*.6,edge*r]),Color(ink,.75),1.8)
