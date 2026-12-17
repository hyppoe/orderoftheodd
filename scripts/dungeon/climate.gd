extends Node2D
# What the air of a descent does while something in the room is still standing.
# Conservatory: poisonous growth keeps sprouting; a shutter wheel lets daylight in to burn it.
# Beneath the Mushrooms: drifting spores slow, goad the colony and darken the sight;
# a glowcap, struck, clears them.

const Organic = preload("res://scripts/art/organic.gd")

var room
var theme := ""
var tier_level := 0
var clock := 0.0
var next := 2.0
var rest := 0.0
var beam: Dictionary
var dark := 0.0
var lit := 0.0
var rng := RandomNumberGenerator.new()
var shade: GradientTexture2D

func setup(host,kind: String):
	room = host
	theme = kind
	z_index = 3
	rng.seed = hash(room.visit.current)^room.visit.seed_value
	tier_level = room.visit.Difficulty.ORDER.find(room.visit.tier)
	next = 2.2
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0,.13,.34,1.0])
	fade.colors = PackedColorArray([Color(0,0,0,0),Color(.02,.02,.05,0),Color(.03,.02,.07,.93),Color(.02,.01,.04,.98)])
	shade = GradientTexture2D.new()
	shade.gradient = fade
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(.5,.5)
	shade.fill_to = Vector2(1,.5)
	shade.width = 256
	shade.height = 256

func somewhere(near: Vector2) -> Vector2:
	var at := near+Vector2(rng.randf_range(-110,110),rng.randf_range(-70,70))
	return at.clamp(Vector2(90,130),Vector2(550,292))

func fighting() -> bool:
	return room.state()=="active" and room.fighters.size()+int(room.boss!=null)>1

# Opens the skylight: a shaft of day that follows the nearest monster for a while.
func sun():
	if rest>0:
		room.announce("The shutters are still settling",1.2)
		return
	rest = 12.0
	room.sound.cue("bloom")
	room.announce("Daylight floods in",1.4)
	beam = room.hazard("beam",Vector2(320,205),62,4.5,.25)

# A struck glowcap breathes in the spores around it and shines.
func glow(at: Vector2):
	if rest>0:
		room.announce("The cap is still drawing breath",1.2)
		return
	rest = 8.0
	lit = 7.0
	room.sound.cue("bloom")
	if room.hazards:
		for h in room.hazards.list.duplicate():
			if h.kind=="spore" and h.at.distance_to(at)<220:room.hazards.list.erase(h)
	for f in room.fighters:
		if not f.hero and f.global_position.distance_to(at)<120:f.stun = maxf(f.stun,.9)
	room.spark(at+Vector2(0,-30),Vector2.UP,true)

func _physics_process(dt):
	clock += dt
	rest = maxf(0,rest-dt)
	lit = maxf(0,lit-dt)
	if theme=="conservatory":daylight(dt)
	else:spores(dt)
	queue_redraw()

func daylight(dt):
	if beam and beam.life>0 and room.hazards and beam in room.hazards.list:
		var prey = null
		for f in room.fighters:
			if f.hero or f.health.hp<=0:continue
			if not prey or beam.at.distance_to(f.global_position)<beam.at.distance_to(prey.global_position):prey = f
		var quarry = prey.global_position if prey else (room.boss.global_position if room.boss else beam.at)
		beam.at = beam.at.move_toward(quarry,dt*46)
		beam.tick = maxf(0,beam.tick)
		if int(clock*2.0)!=int((clock-dt)*2.0):
			for f in room.fighters:
				if not f.hero and f.health.hp>0 and f.global_position.distance_to(beam.at)<beam.radius:
					f.health.damage(3,Vector2.ZERO,.02)
					f.stun = maxf(f.stun,.45)
			if room.boss and room.boss.global_position.distance_to(beam.at)<beam.radius+20:room.boss.sunlit()
		for h in room.hazards.list.duplicate():
			if h.kind=="poison" and h.at.distance_to(beam.at)<beam.radius+h.radius*.5:room.hazards.list.erase(h)
	if not fighting():return
	next -= dt
	if next<=0:
		next = 6.4-tier_level*.8
		for i in 1+int(tier_level>=3):
			room.hazard("poison",somewhere(room.player.position),30+tier_level*2,4.5+tier_level*.6,1.1)

func spores(dt):
	var inside: bool = room.hazards!=null and room.hazards.covers("spore",room.player.position)
	var deepest: bool = room.boss!=null and room.boss.phase>=2
	var target := .0
	if fighting():
		target = .9 if inside else (.55 if deepest else .0)
		if lit>0:target = 0.0
		next -= dt
		var clouds: int = 0 if not room.hazards else room.hazards.list.filter(func(h):return h.kind=="spore").size()
		if next<=0 and clouds<1+int(tier_level/2)+int(deepest):
			next = 3.6-tier_level*.3
			var at := somewhere(room.player.position)
			var drift := at.direction_to(room.player.position)*(6.0+tier_level*3.0)
			if tier_level<2:drift = Vector2.from_angle(rng.randf()*TAU)*7.0
			room.hazard("spore",at,52+tier_level*3,9.0,1.0,drift)
	if room.hazards:
		# The colony breathes deeper in its own cloud.
		for f in room.fighters:
			if f.hero or not room.hazards.covers("spore",f.global_position):continue
			for id in f.cooldown:f.cooldown[id] = maxf(0,f.cooldown[id]-dt*1.6)
	dark = move_toward(dark,target,dt*.9)

func _draw():
	if theme=="mushrooms" and dark>.01 and room.prefs!=null:
		var at: Vector2 = room.player.position+Vector2(0,-20)
		draw_texture_rect(shade,Rect2(at-Vector2(620,620),Vector2(1240,1240)),false,Color(1,1,1,dark))
		# Eyes of the colony still show in the dark.
		for f in room.fighters:
			if f.hero or f.health.hp<=0:continue
			var p: Vector2 = f.global_position+Vector2(0,-24)
			if p.distance_to(at)<90:continue
			for side in [-4,4]:Organic.dot(self,p+Vector2(side,0),1.8,Color(.55,1,.9,dark),side)
