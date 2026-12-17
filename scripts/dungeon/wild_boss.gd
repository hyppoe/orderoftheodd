extends CharacterBody2D
# The shared body of a descent's ruler: a phase ladder, drawn warnings and four kinds of
# blow (marked ground, lashing lines, a close whirl, rings with a gap). Each boss adds its
# own rotation and its own trick.

const Organic = preload("res://scripts/art/organic.gd")
const Bestiary = preload("res://resources/world/bestiary.gd")
const BAND := Color("f0c478")
const FLARE := Color("e8735c")

var f := preload("res://scripts/combat/fighter.gd").new()
var room
var story := []
var pitch := 1.0
var state := "intro"
var time := 0.0
var left := 0.0
var span := 1.0
var phase := 0
var step := 0
var attack := 0
var anchor := Vector2.ZERO
var aim := Vector2.DOWN
var marks: Array[Vector2] = []
var lanes: Array = []
var rings: Array = []
var ended := false
var chained := false
var tier_level := 0
var tempo := 1.0
var art := {}
var struck := false

# Set by each boss.
var title := ""
var phases: Array = []
var NAMES: Array = []
var epitaph := ""
var prefix := ""
var hit_points := 160
var order: Array = []
var winds: Array = []
var kinds: Array = []

func setup(arena):
	room = arena
	if room.running():
		tier_level = room.visit.Difficulty.ORDER.find(room.visit.tier)
		tempo = room.visit.tuning().tempo
	position = Vector2(320,178)
	collision_layer = 4
	collision_mask = 2
	var feet := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 26
	feet.shape = shape
	add_child(feet)
	for pose in ["idle","idle2","wind","strike","recover","hurt","phase","defeat"]:
		art[pose] = load("res://assets/dens/%s_%s.svg" % [prefix,pose])
	add_child(f)
	f.setup(arena,preload("res://resources/combat/stump.tres"),false,31)
	f.health.maximum = hit_points+tier_level*14
	f.health.hp = f.health.maximum
	f.health.resistance = 0.0
	f.health.defeated.connect(die)

func begin():
	set_state("hunt",.8)

func set_state(next: String,seconds: float):
	state = next
	span = seconds
	left = seconds

func die():
	set_state("defeat",2.8)
	marks.clear()
	lanes.clear()
	rings.clear()
	collision_layer = 0
	room.player.peaceful = true
	room.sound.cue("bloom")
	if room.hazards:room.hazards.clear()
	for other in room.fighters.duplicate():
		if other!=f and not other.hero:other.health.damage(9999,Vector2.ZERO,0)

# Daylight, in the Conservatory.
func sunlit():
	pass

func confine(p: Vector2) -> Vector2:
	return p.clamp(Vector2(80,126),Vector2(560,292))

func summon(kind: String,at: Vector2) -> Node:
	var foe = Bestiary.spawn(room,kind,confine(at))
	foe.f.stun = .7
	return foe

func kin(kind: String) -> Array:
	return room.get_node("Depth").get_children().filter(func(n):return n.get("kind")==kind and n.f.health.hp>0)

# ------------------------------------------------------------------ the rotation
func plan():
	var row: Array = order[phase]
	attack = row[step%row.size()]
	step += 1
	var player: Vector2 = room.player.global_position
	aim = global_position.direction_to(player)
	if aim.length_squared()<.01:aim = Vector2.DOWN
	anchor = global_position
	marks.clear()
	lanes.clear()
	rings.clear()
	struck = false
	match kinds[attack]:
		"mortar":
			var spread := [Vector2.ZERO,Vector2(-72,36),Vector2(78,-30),Vector2(-60,-52),Vector2(66,48),Vector2(8,76),Vector2(-120,4)]
			for delta in spread.slice(0,3+phase+int(tier_level>=2)+int(tier_level>=4)):marks.append(confine(player+delta))
		"lash":
			var count := 3+phase+int(tier_level>=3)+extra_lanes()
			for i in count:
				var turn := (i-(count-1)*.5)*(.42 if phase<2 else .5)
				lanes.append(aim.rotated(turn))
		"ring":
			var count := 1+int(phase>=1)+int(tier_level>=3)
			for i in count:rings.append({"delay":i*.34,"gap":aim.angle()+PI*.5*(1 if i%2 else -1)+i,"hit":false})
		"special":special_plan()
	var wind: float = winds[attack]
	set_state("wind",(wind-phase*.1)*sqrt(tempo))
	room.sound.cue("wood")

func extra_lanes() -> int:
	return 0

func special_plan():
	pass

func special_act():
	pass

func landed():
	match kinds[attack]:
		"mortar":
			var cloud := "poison" if prefix=="bloom" else "spore"
			for mark in marks:room.hazard(cloud,mark,28,2.6+tier_level*.5,.05)
		"special":special_act()

func strike_time() -> float:
	return 1.25 if kinds[attack]=="ring" else .26

func update(_dt):
	pass

func _physics_process(dt):
	queue_redraw()
	if state=="intro" or ended:return
	time += dt
	if state=="defeat":
		left -= dt
		if left<=0:
			ended = true
			room.complete_boss()
		return
	f.tick(dt)
	if state=="defeat" or f.freeze>0:return
	update(dt)
	left -= dt
	var share := float(f.health.hp)/f.health.maximum
	var next_phase := 2 if share<=.34 else (1 if share<=.67 else 0)
	if next_phase>phase and state in ["recover","hunt"]:
		phase = next_phase
		step = 0
		chained = false
		marks.clear()
		lanes.clear()
		rings.clear()
		set_state("phase",1.3)
		room.sound.cue("find")
		return
	match state:
		"phase":
			if left<=0:begin()
		"hunt":
			move(dt)
			if left<=0:plan()
		"wind":
			if left<=0:
				set_state("strike",strike_time())
				room.sound.cue("glove_hit" if kinds[attack]=="whirl" else "root_rise")
				landed()
		"strike":
			blows(span-left)
			if left<=0:
				var again := (phase>0 and tier_level>=2 or tier_level>=4) and step%2==1 and not chained
				chained = again
				set_state("recover",(.34 if again else 1.25-phase*.14)*tempo)
		"recover":
			if left<=0:
				if chained:plan()
				else:set_state("hunt",.45-phase*.08)

func move(_dt):
	pass

func blows(elapsed: float):
	var p: Vector2 = room.player.position
	match kinds[attack]:
		"mortar":
			if struck:return
			for mark in marks:
				if p.distance_to(mark)<28:
					hurt(2,mark.direction_to(p))
					struck = true
		"lash":
			if struck:return
			for lane in lanes:
				var end: Vector2 = anchor+lane*330.0
				if Geometry2D.get_closest_point_to_segment(p,anchor,end).distance_to(p)<15:
					hurt(2,lane)
					struck = true
					return
		"whirl":
			if not struck and p.distance_to(anchor)<98:
				hurt(3,anchor.direction_to(p))
				struck = true
		"ring":
			for ring in rings:
				var r: float = (elapsed-ring.delay)*300.0
				if r<0 or ring.hit:continue
				var out := p-anchor
				if absf(out.length()-r)<14 and absf(angle_difference(ring.gap,out.angle()))>.62:
					ring.hit = true
					hurt(2,out.normalized())

func hurt(amount: int,dir: Vector2):
	f.strike(room.player.fighter,{"id":prefix,"damage":amount,"push":160},dir)

# ------------------------------------------------------------------ drawing
func patch(at: Vector2,radius: float,fill: Color,ink: Color):
	var n := int(absf(at.x+at.y))
	Organic.pool(self,at,radius,radius*.78,fill,n)
	Organic.ring(self,at,radius,radius*.78,ink,2.6,n)

func draw_warnings():
	if state not in ["wind","strike"]:return
	var warn := state=="wind"
	var fill := Color(.76,.35,.3,.30) if warn else Color(.95,.62,.42,.55)
	var at := anchor-position
	var grow := clampf(1.0-left/span,0,1) if warn else 1.0
	match kinds[attack]:
		"mortar":
			for mark in marks:
				patch(mark-position,28,fill,BAND)
				Organic.ring(self,mark-position,28*grow,22*grow,FLARE,2.0,2)
		"lash":
			for lane in lanes:
				var side: Vector2 = lane.orthogonal()*14
				var length := 330.0*(grow if warn else 1.0)
				for s in [-1,1]:
					Organic.brush(self,PackedVector2Array([at+side*s*.4+lane*34,at+side*s+lane*(34+length*.5),at+side*s*.7+lane*maxf(36,length)]),BAND,2.6)
				if not warn:
					var wave := PackedVector2Array()
					for i in 12:wave.append(at+lane*(30+i*27)+lane.orthogonal()*sin(i*1.4+time*24)*6)
					Organic.brush(self,wave,Color("3a2430"),13)
					Organic.brush(self,wave,Color("7a9a44") if prefix=="bloom" else Color("c4b4b0"),8)
		"whirl":
			patch(at,98,fill,BAND)
			Organic.ring(self,at,98*grow,76*grow,FLARE,2.4,4)
		"ring":
			var elapsed := 0.0 if warn else span-left
			for ring in rings:
				var r: float = maxf(0,(elapsed-ring.delay)*300.0)
				if warn:r = 36+10*sin(time*14)
				elif r<=0 or r>380:continue
				var points := PackedVector2Array()
				for i in 40:
					var a: float = ring.gap+.62+(TAU-1.24)*i/39.0
					points.append(at+Vector2.from_angle(a)*r*(1.0+.02*sin(i*2.2+time*9)))
				Organic.brush(self,points,Color("3a2430"),11)
				Organic.brush(self,points,FLARE if prefix=="bloom" else Color("7ce8d4"),6)

func pose_name() -> String:
	if state=="defeat":return "defeat"
	if f.blink>.04:return "hurt"
	return {"wind":"wind","strike":"strike","recover":"recover","phase":"phase"}.get(state,"idle2" if int(time*2.4)%2 else "idle")

func size_factor() -> float:
	return 1.0

func _draw():
	draw_warnings()
	if art.is_empty():return
	var k := .8*size_factor()
	draw_set_transform(Vector2(0,6),0,Vector2(1,.3))
	Organic.dot(self,Vector2.ZERO,92*k,Color("12081860"))
	var still: bool = room.prefs.still or not room.prefs.waves
	var breathe := 0.0 if still else sin(time*3.2)*.014
	draw_set_transform(Vector2.ZERO,0,Vector2(k*(1-breathe),k*(1+breathe)))
	var alpha := 1.0
	if state=="defeat":alpha = clampf(left/1.2,0,1)
	draw_texture_rect(art[pose_name()],Rect2(-132,-210,264,236),false,Color(1.9,1.5,1.5,alpha) if f.blink>.07 else Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
