extends CharacterBody2D
const Organic = preload("res://scripts/art/organic.gd")
const LOOK = ["idle","walk","wind","strike","recover","hurt","phase","defeat"]
const NAMES = ["Root Sweep","Unwanted Growth","Gardening Slam","Seed Scatter","Pulling Weeds"]
const ORDER = [[0,1,2,0,3],[3,1,4,0,2],[4,2,0,3,1,0]]
const BAND = Color("e8bd76")
const FLARE = Color("da8060")
var f := preload("res://scripts/combat/fighter.gd").new()
var room
var story := []
var state := "intro"
var time := 0.0
var left := 0.0
var span := 1.0
var phase := 0
var step := 0
var attack := 0
var aim := Vector2.DOWN
var anchor := Vector2.ZERO
var marks: Array[Vector2] = []
var seedbeds: Array = []
var art: Array[Texture2D] = []
var ended := false
var chained := false
var tier_level := 0
var tempo := 1.0
var beds := 0
var plant := Vector2(42,6)

func setup(arena):
	room = arena
	if room.running():
		tier_level = room.visit.Difficulty.ORDER.find(room.visit.tier)
		tempo = room.visit.tuning().tempo
		beds = room.visit.tuning().beds
	position = Vector2(324,175)
	collision_layer = 4
	collision_mask = 2
	var feet := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 21
	feet.shape = shape
	add_child(feet)
	for pose in LOOK:art.append(load("res://assets/illustrated/gardener_"+pose+".svg"))
	add_child(f)
	f.setup(arena,preload("res://resources/combat/stump.tres"),false,29)
	f.health.maximum = 136
	f.health.hp = f.health.maximum
	f.health.defeated.connect(die)

func begin():
	set_state("hunt",.65)

func set_state(next: String,seconds: float):
	state = next
	span = seconds
	left = seconds

func die():
	set_state("defeat",3.05)
	seedbeds.clear()
	marks.clear()
	collision_layer = 0
	room.player.peaceful = true
	room.sound.cue("bloom")

func plan():
	attack = ORDER[phase][step%ORDER[phase].size()]
	if tier_level>=2 and step%4==2:attack = 3
	if tier_level>=4 and step%5==4:attack = 4
	step += 1
	aim = global_position.direction_to(room.player.global_position)
	if aim.length_squared()<.01:aim = Vector2.DOWN
	anchor = global_position
	var target: Vector2 = room.player.global_position
	marks.clear()
	match attack:
		1:
			for delta in [Vector2.ZERO,Vector2(-55,34),Vector2(64,-22),Vector2(-78,-43),Vector2(66,39)].slice(0,3+phase):
				marks.append(confine(target+delta))
		3:
			for i in 4+phase+beds:
				var angle := aim.angle()+i*TAU/(4+phase+beds)
				marks.append(confine(target+Vector2.from_angle(angle)*(45+14*(i%2))))
		4:
			for i in 5+phase:
				marks.append(confine(anchor+Vector2.from_angle(aim.angle()+TAU*i/(5+phase))*142))
	var wind: float = [.89,.75,.97,.87,1.03][attack]
	set_state("wind",(wind-phase*.12)*sqrt(tempo))
	room.sound.cue("wood")

func confine(p: Vector2) -> Vector2:
	return p.clamp(Vector2(75,119),Vector2(565,292))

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
	for bed in seedbeds.duplicate():
		bed.life -= dt
		if bed.life<=0:
			seedbeds.erase(bed)
		elif bed.life<bed.duration-.42:
			if bed.at.distance_to(room.player.position)<22:hurt(room.player.position.direction_to(bed.at)*-1)
			room.player.fighter.field.harm_allies(bed.at,16,1,f)
	left -= dt
	var next_phase := 2 if f.health.hp<=43 else (1 if f.health.hp<=90 else 0)
	if next_phase>phase and state in ["recover","hunt"]:
		phase = next_phase
		step = 0
		chained = false
		marks.clear()
		seedbeds.clear()
		set_state("phase",1.25)
		room.sound.cue("find")
		return
	match state:
		"phase":
			if left<=0:begin()
		"hunt":
			var delta: Vector2 = room.player.position-position
			velocity = delta.normalized()*(65+phase*17) if delta.length()>75 else Vector2.ZERO
			move_and_slide()
			if left<=0 and (delta.length()<150 or left<-.7):plan()
		"wind":
			if left<=0:
				set_state("strike",.68 if attack==4 else .22)
				room.sound.cue("glove_hit" if attack in [0,2] else "root_rise")
				if attack==3:
					var lifetime := 2.75+beds*.38
					for p in marks:seedbeds.append({"at":p,"life":lifetime,"duration":lifetime})
		"strike":
			var p: Vector2 = room.player.position
			if danger(p,1.0-left/span):hurt(anchor.direction_to(p))
			for ally in room.player.fighter.field.allies:
				if danger(ally.at,1.0-left/span) and ally.grace<=0:
					ally.hp -= 2
					ally.grace = .55
			if left<=0:
				var combo := (phase>0 or tier_level>=3) and (step%2==1 or tier_level==4) and not chained
				chained = combo
				set_state("recover",(.29 if combo else 1.17-phase*.14)*tempo)
		"recover":
			if left<=0:
				if chained:plan()
				else:set_state("hunt",.38-phase*.07)

func danger(p: Vector2,progress: float) -> bool:
	var diff := p-anchor
	match attack:
		0:return diff.length()<117 and absf(aim.angle_to(diff))<1.05
		1:
			for mark in marks:
				if p.distance_to(mark)<30:return true
		2:return diff.length()<79
		4:
			for mark in marks:
				if p.distance_to(mark.lerp(anchor,progress))<24:return true
	return false

func hurt(dir: Vector2):
	f.strike(room.player.fighter,{"id":"gardener","damage":3 if attack==2 else (1 if attack==3 else 2),"push":155},dir)

func mark(p: Vector2,radius: float,fill: Color,line_ink: Color):
	var path := PackedVector2Array()
	for i in 24:
		var a := i*TAU/24.0
		path.append(p+Vector2.from_angle(a)*radius*(1+.035*sin(i*TAU/8)))
	draw_colored_polygon(path,fill)
	path.append(path[0])
	draw_polyline(path,line_ink,2.0,true)

func _draw():
	for bed in seedbeds:
		mark(bed.at-position,20,Color("9c68476b"),BAND if bed.life>bed.duration-.42 else FLARE)
	if state in ["wind","strike"]:
		var fill := Color("a85b415e") if state=="wind" else Color("de996a91")
		var at := anchor-position
		match attack:
			0:
				var edge := PackedVector2Array([at])
				for i in 19:
					edge.append(at+aim.rotated(lerpf(-1.05,1.05,i/18.0))*(116+sin(i*.71)*2))
				draw_colored_polygon(edge,fill)
				edge.append(at)
				draw_polyline(edge,BAND,2,true)
			1:
				for p in marks:
					mark(p-position,30,fill,BAND)
					if state=="strike":root_ink(p-position,26)
			2:mark(at,79,fill,BAND)
			3:
				for p in marks:mark(p-position,20,fill,BAND)
			4:
				for p in marks:
					if state=="wind":draw_dashed_line(p-position,at,BAND,2,7,true)
					var at_root := p-position if state=="wind" else p.lerp(anchor,1-left/span)-position
					mark(at_root,22,fill,BAND)
					root_ink(at_root,17)
	if art.is_empty():return
	draw_set_transform(Vector2(-16,7),0,Vector2(1,.26))
	Organic.dot(self,Vector2.ZERO,47,Color("36282765"))
	var pose = {"wind":2,"strike":3,"recover":4,"phase":6,"defeat":7}.get(state,0)
	if state=="hunt" and velocity.length()>0:pose = 1 if int(time*7)%2 else 0
	if f.blink>.04 and state!="defeat":pose = 5
	var reduced: bool = room.prefs.still or not room.prefs.waves
	var breathe := 0.0 if reduced else sin(time*4)*2.0
	var lean := 0.0 if reduced else (aim.x*.13 if state in ["wind","strike"] else breathe*.012)
	var reach := 0.0
	if state=="defeat" and not reduced:reach = sin(clampf((span-left-.25)/1.35,0,1)*PI)
	draw_set_transform(Vector2(17*reach,breathe+4*reach),lean+.16*reach)
	draw_texture_rect(art[pose],Rect2(-64,-120,128,128),false)
	draw_set_transform(Vector2.ZERO)
	if state=="defeat":
		var grown := clampf((span-left-.45)*.74,.05,1)
		draw_line(plant,plant+Vector2(7,-26)*grown,Color("6c7545"),3,true)
		draw_colored_polygon(PackedVector2Array([plant+Vector2(5,-16)*grown,plant+Vector2(19,-23)*grown,plant+Vector2(13,-10)*grown]),Color("92975d"))
		draw_colored_polygon(PackedVector2Array([plant+Vector2(4,-12)*grown,plant+Vector2(-5,-20)*grown,plant+Vector2(-7,-13)*grown]),Color("a5a065"))

func root_ink(at: Vector2,height: float):
	var points := PackedVector2Array([at+Vector2(-8,3),at+Vector2(5,-7),at+Vector2(-1,-height*.62),at+Vector2(8,-height),at+Vector2(3,-height*.6),at+Vector2(13,-6),at+Vector2(11,4)])
	draw_colored_polygon(points,Color("8e6341"))
	points.append(points[0])
	draw_polyline(points,Color("493129"),2.5,true)
