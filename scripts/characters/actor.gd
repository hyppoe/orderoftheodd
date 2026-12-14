extends Node2D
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

func setup(data):
	profile = data
	if not current.get_parent():add_child(current)
	current.visible = false
	$Body.texture = data.sheet
	$Body.scale = Vector2.ONE*.25
	$Body.position = data.pivot
	$Body.hframes = 4 if data.illustrated else 8
	$Body.vframes = 3 if data.illustrated else (25 if data.liquid else 15)
	$Body.visible = true
	morph = 0.0
	queue_redraw()

func _draw():
	if buried:
		var at := Vector2(sin(dirt*16)*2,-3)
		draw_colored_polygon(PackedVector2Array([at+Vector2(-18,3),at+Vector2(-12,-3),at+Vector2(-5,-3),at+Vector2(-1,-9),at+Vector2(7,-7),at+Vector2(10,-3),at+Vector2(19,1),at+Vector2(6,6)]),Color("62483e"))
		for i in 5:
			var p := at+Vector2(14-i*6,sin(i*2+dirt*12)*4)
			draw_line(p,p+Vector2(4,-3),Color("c49670"),1.8,true)
		return
	if mastered:
		draw_polyline(PackedVector2Array([Vector2(-14,3),Vector2(-10,8),Vector2(2,10),Vector2(11,7),Vector2(15,3)]),Color("e7bb72"),1.6,true)
		draw_colored_polygon(PackedVector2Array([Vector2(0,7),Vector2(3,10),Vector2(0,13),Vector2(-3,10)]),Color("e7bb72"))
	draw_colored_polygon(PackedVector2Array([Vector2(-10,-2),Vector2(9,-2),Vector2(7,4),Vector2(-24,27),Vector2(-39,26),Vector2(-43,21)]),Color("552b3c42"))
	draw_set_transform(Vector2.ZERO,0,Vector2(1,.29))
	draw_circle(Vector2.ZERO,14+6*morph,Color("271c266d"))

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

func illustrated_pose(dt: float,state: int):
	dirt += dt
	$Body.visible = not buried
	var pose := 3 if fmod(dirt,4.6)>4.43 else int(dirt*3.7)%3
	if state>0:pose = int(phase)%4
	$Body.frame = state*4+pose
	var step := sin(phase*1.33)
	var energy: float = [0.025,.084,.13][state]
	$Body.scale = Vector2(.25*(1.0+step*energy),.25*(1.0-step*energy*.83))
	$Body.position.y += step*(.45+state*.99)
	$Body.rotation = step*(.018+state*.041)
	if rapid:
		$Body.rotation += .21*(1 if facing.x>=0 else -1)
		$Body.scale *= Vector2(1.22,.72)
	queue_redraw()
