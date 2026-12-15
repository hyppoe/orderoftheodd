extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
var profile: Resource
var facing := Vector2.DOWN
var phase = 0.0
var morph := 0.0
var current := preload("res://scripts/characters/current.gd").new()
var action_facing := Vector2.ZERO
var rapid := false
var spring := 0.0
var previous := Vector2.ZERO
var buried := false
var dirt := 0.0
var mastered := false
var fighter
var rig: Node2D
var recovering := 0.0
var struck := false
const Earth = preload("res://scripts/combat/earth.gd")

func setup(data):
	profile = data
	if not current.get_parent():add_child(current)
	current.visible = false
	$Body.texture = data.sheet
	$Body.scale = Vector2.ONE*.25
	$Body.position = data.pivot
	$Body.hframes = 4 if data.illustrated else 8
	$Body.vframes = data.rows if data.illustrated else (25 if data.liquid else 15)
	$Body.frame = 0
	$Body.visible = not data.rig
	if rig:
		rig.queue_free()
		rig = null
	if data.rig:
		rig = preload("res://scripts/characters/brick_rig.gd").new()
		add_child(rig)
	morph = 0.0
	queue_redraw()

func _draw():
	if buried:
		draw_mound()
		return
	if mastered:
		draw_polyline(PackedVector2Array([Vector2(-14,3),Vector2(-10,8),Vector2(2,10),Vector2(11,7),Vector2(15,3)]),Color("e7bb72"),1.6,true)
		draw_colored_polygon(PackedVector2Array([Vector2(0,7),Vector2(3,10),Vector2(0,13),Vector2(-3,10)]),Color("e7bb72"))
	draw_colored_polygon(PackedVector2Array([Vector2(-10,-2),Vector2(9,-2),Vector2(7,4),Vector2(-24,27),Vector2(-39,26),Vector2(-43,21)]),Color("552b3c42"))
	var spread := 14+6*morph+(5 if profile and profile.radius>12.5 else 0)
	draw_colored_polygon(Organic.contour(Vector2.ZERO,spread,spread*.29,7,.13),Color("271c266d"))

func animate(dt: float, velocity: Vector2, running: bool):
	var moving := velocity.length()>8
	if moving:
		facing = velocity.normalized()
	if action_facing!=Vector2.ZERO:facing = action_facing
	$Body.scale = Vector2.ONE*.25
	$Body.rotation = 0
	$Body.position = profile.pivot
	var side := absf(facing.x)>.3
	var view := (4 if facing.y<-.3 else (3 if facing.y>.3 else 1)) if side else (2 if facing.y<0 else 0)
	var state := (2 if running else 1) if moving else 0
	phase += dt*[4.2,13.0,19.0][state]
	var frame := int(phase)%8
	$Body.flip_h = facing.x<0
	if profile.illustrated:
		illustrated_pose(dt,state)
		return
	if profile.liquid:
		var old := morph
		morph = move_toward(morph,float(state==2 or (running and profile.liquid)),dt*(16 if rapid else (5.8 if running else 5.0)))
		if old != morph:
			queue_redraw()
		if morph>0 and morph<1:
			state = 3
			frame = roundi(morph*7)
		current.visible = morph==1
		$Body.visible = not current.visible
		current.swim(dt,facing,rapid)
	else:
		spring = lerpf(spring,(velocity.x-previous.x)*.006,minf(1,dt*15))
		$Body.rotation = spring
	previous = velocity
	$Body.frame = (state*5+view)*8+frame

# The heap of travelling soil: it leans into the direction of travel and churns.
func draw_mound():
	var tint := Color.WHITE
	var bulge := 0.0
	if fighter:
		tint = Earth.terrain(fighter.arena)
		if fighter.dig_phase()=="bulge":bulge = clampf((fighter.elapsed-fighter.DIG.enter-fighter.DIG.under)/fighter.DIG.bulge,0,1)
	var churn := sin(dirt*19)
	var turn := clampf(facing.y*facing.x*.4,-.3,.3)
	var size := Vector2(46+churn*3+bulge*14,24-churn*2+bulge*12)
	Earth.stamp(self,Earth.PATCHES[int(dirt*7)%3],Vector2(0,2),Vector2(size.x*1.35,size.y),turn,tint)
	Earth.stamp(self,Earth.MOUNDS[int(dirt*9)%3],Vector2(facing.x*4,-5-bulge*5),size,turn,tint)
	for i in 6:
		var angle := dirt*7.5+i*TAU/6
		var at := Vector2(cos(angle)*(size.x*.5+bulge*6),sin(angle)*size.y*.34-4-maxf(0,sin(angle*2))*5)
		Earth.stamp(self,Earth.CLODS[i%7],at-facing*4,Vector2.ONE*(7+i%3*3),angle*1.7,tint)

# Rows: idle, walk, sprint, dodge, attack, ability, ultimate, hurt, recover.
# Mole adds its excavation in rows nine and ten.
func action_frame() -> int:
	if not fighter:return -1
	if fighter.blink>0:
		struck = true
		return 28+clampi(int((.17-fighter.blink)*22),0,3)
	var move: Dictionary = fighter.move
	if move.is_empty():return -1
	var id: String = move.id
	var t: float = fighter.elapsed
	match fighter.dig_phase():
		"enter":
			if t>=.40:return 40
			return 36+(0 if t<.11 else (1 if t<.21 else (2 if t<.31 else 3)))
		"under":return 40
		"bulge":return 41
		"rise":return 42
		"land":
			return 43 if t<move.wind+move.live+.18 else 32+clampi(int((t-move.wind-move.live-.18)*24),0,3)
	if id==profile.kit.evade:
		if id=="scramble":return 12+int(dirt*17)%4
		return 12+clampi(int(t/(move.live+move.rest*.5)*4),0,3)
	var row := 5
	if id in ["dive_bomb","delivery","possession"] and profile.rows>9:row = 9
	elif id in profile.kit.combo:row = 4
	elif fighter.Order.ULTIMATES.has(id):row = 6
	var step := 0
	if t>=move.wind+move.live:step = 3
	elif t>=move.wind:step = 1 if t-move.wind<move.live*.5 else 2
	elif row==6 and t>move.wind*.55:step = 1
	return row*4+step

func illustrated_pose(dt: float,state: int):
	dirt += dt
	$Body.visible = not buried and not rig and not (fighter and fighter.field and fighter.field.host!=null)
	var pose := 3 if fmod(dirt,4.6)>4.43 else int(dirt*3.7)%3
	if state>0:pose = int(phase)%4
	if rig:
		rig.animate(dt,facing,state,fighter)
		queue_redraw()
		return
	var step := sin(phase*1.33)
	if profile.rows>3:
		var frame := action_frame()
		if frame<0 and struck:
			recovering = .30
			struck = false
		recovering = maxf(0.0,recovering-dt)
		if frame<0 and recovering>0 and state==0:frame = 32+clampi(int((.30-recovering)*13),0,3)
		$Body.frame = frame if frame>=0 else state*4+pose
		if frame>=0:
			queue_redraw()
			return
	else:$Body.frame = state*4+pose
	var energy: float = [0.025,.084,.13][state]
	# Dedicated frames already carry squash and lean, so only a little is added.
	if profile.rows>3:energy *= .4
	$Body.scale = Vector2(.25*(1.0+step*energy),.25*(1.0-step*energy*.83))
	$Body.position.y += step*(.45+state*.99)
	$Body.rotation = step*(.018+state*.041)*(.4 if profile.rows>3 else 1.0)
	if rapid and profile.rows<=3:
		$Body.rotation += .21*(1 if facing.x>=0 else -1)
		$Body.scale *= Vector2(1.22,.72)
	queue_redraw()
