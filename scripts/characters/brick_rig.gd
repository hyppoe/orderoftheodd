extends Node2D
# Brick is loose masonry around a lit core. Every stone is its own sprite, so each
# one drifts, braces, lunges, scatters and settles on its own schedule.
const PARTS = {
	"s4":Vector2(0,-24),"s0":Vector2(-11,-17),"s1":Vector2(11,-18),"s2":Vector2(-12,-4),"s3":Vector2(12,-3),"s5":Vector2(0,6),
	"core":Vector2(0,-9),"flower":Vector2(-1,-31),
	"p0":Vector2(-23,-20),"p1":Vector2(22,-24),"p2":Vector2(19,8)
}
var pieces := {}
var clock := 0.0
var lag := {}
var last_blink := 0.0
var settle := 0.0

func _ready():
	for id in PARTS:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/illustrated/brick_"+id+".svg")
		sprite.scale = Vector2.ONE*.25
		add_child(sprite)
		pieces[id] = sprite
		lag[id] = PARTS[id]

func animate(dt: float, facing: Vector2, state: int, fighter):
	clock += dt
	var move: Dictionary = fighter.move if fighter else {}
	var progress := 0.0
	var winding := 0.0
	var striking := false
	var after := 0.0
	if not move.is_empty():
		var t: float = fighter.elapsed
		progress = clampf(t/(move.wind+move.live+move.rest),0,1)
		winding = clampf(t/maxf(.001,move.wind),0,1) if t<move.wind else 0.0
		striking = fighter.active()
		after = clampf((t-move.wind-move.live)/maxf(.001,move.rest),0,1)
	if fighter:
		if fighter.blink>last_blink:settle = .38
		last_blink = fighter.blink
	settle = maxf(0.0,settle-dt)
	var i := 0
	for id in PARTS:
		var sprite: Sprite2D = pieces[id]
		var home: Vector2 = PARTS[id]
		var out := home-Vector2(0,-9)
		var goal := home+Vector2(sin(clock*2.1+i*1.7)*.9,sin(clock*2.7+i*2.3)*1.6-2)
		var turn := sin(clock*1.8+i)*.05
		var pebble: bool = id.begins_with("p")
		if pebble:
			var angle := clock*(1.6+state*.9)+i*2.1
			goal = Vector2(0,-9)+Vector2(cos(angle)*26,sin(angle)*14)
			turn = angle
		if state>0:
			# Walking rolls the stack; sprinting streams it behind the core.
			goal.y += sin(clock*(9 if state==1 else 15)+i*1.1)*(1.2+state)
			if id!="core":goal -= facing*(state*state*(1.0+absf(out.y)*.06))
		if not move.is_empty():
			var id_move: String = move.id
			if id_move=="scatter":
				goal = home+out*sin(progress*PI)*1.25+Vector2(0,sin(progress*PI)*4)
				turn = progress*TAU*(1 if i%2 else -1)
			elif id_move in ["brick_jab","brick_cross","keystone"]:
				var fist: String = "s3" if id_move=="brick_jab" else ("s2" if id_move=="brick_cross" else "s4")
				if winding>0:
					goal -= facing*winding*6
					if id==fist:goal = home-facing*13*winding+Vector2(0,-9*winding)
				elif striking:
					goal += facing*4
					if id==fist:
						goal = Vector2(0,-9)+facing*float(move.reach)*.72
						turn = facing.x*1.1
				elif id==fist:goal = (Vector2(0,-9)+facing*float(move.reach)*.72).lerp(home,ease(after,.5))
			elif id_move in ["demolition","cathedral_fall"]:
				if winding>0:
					goal = home+Vector2(out.x*.3,-22*winding)+Vector2(sin(clock*40+i),0)
				elif striking:
					goal = Vector2(out.x*2.1,3+absf(out.y)*.2)
					turn = out.x*.06
				else:goal = Vector2(out.x*2.1,3+absf(out.y)*.2).lerp(home,ease(after,.4))
			else:
				# Other abilities open the stack into a turning ring around the core.
				var angle := i*TAU/PARTS.size()+progress*TAU
				var open := sin(progress*PI)
				goal = home.lerp(Vector2(0,-9)+Vector2(cos(angle)*26,sin(angle)*19),open)
		elif settle>0:
			goal = home+out*settle*1.5
			turn += settle*(2.0 if i%2 else -2.0)
		if id=="core":
			goal = Vector2(0,-9+sin(clock*3.1)*1.2)+(facing*3 if striking else Vector2.ZERO)
			turn = 0.0
			sprite.scale = Vector2.ONE*.25*(1.0+.04*sin(clock*5)+(.18*winding))
		var speed := 34.0 if striking else 17.0
		lag[id] = lag[id].lerp(goal,1.0-exp(-speed*dt))
		sprite.position = lag[id]+Vector2(0,-6)
		sprite.rotation = turn
		sprite.z_index = 1 if pebble and sin(clock*1.6+i*2.1)>0 else 0
		sprite.modulate = Color(2.2,1.6,1.2) if fighter and fighter.blink>.09 else Color.WHITE
		if fighter and fighter.health.immunity>0 and int(fighter.health.immunity*17)%2:sprite.modulate.a = .6
		i += 1
