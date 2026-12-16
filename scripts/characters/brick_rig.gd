extends Node2D
# Brick is loose masonry around a lit core. Every stone is its own sprite, so each
# one drifts and settles on its own schedule. Actions are drawn frames (brick_act.py).
const PARTS = {
	"s4":Vector2(0,-24),"s0":Vector2(-11,-17),"s1":Vector2(11,-18),"s2":Vector2(-12,-4),"s3":Vector2(12,-3),"s5":Vector2(0,6),
	"core":Vector2(0,-9),"flower":Vector2(-1,-31),
	"p0":Vector2(-23,-20),"p1":Vector2(22,-24),"p2":Vector2(19,8)
}
var pieces := {}
var clock := 0.0
var lag := {}

func _ready():
	for id in PARTS:
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/illustrated/brick_"+id+".svg")
		sprite.scale = Vector2.ONE*.25
		add_child(sprite)
		pieces[id] = sprite
		lag[id] = PARTS[id]

# Actions end with the stones home, so the rig resumes from there.
func rest():
	for id in PARTS:
		lag[id] = PARTS[id]
		pieces[id].position = PARTS[id]+Vector2(0,-6)
		pieces[id].rotation = 0.0

func animate(dt: float, facing: Vector2, state: int, fighter):
	clock += dt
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
		if id=="core":
			goal = Vector2(0,-9+sin(clock*3.1)*1.2)
			turn = 0.0
			sprite.scale = Vector2.ONE*.25*(1.0+.04*sin(clock*5))
		lag[id] = lag[id].lerp(goal,1.0-exp(-17.0*dt))
		sprite.position = lag[id]+Vector2(0,-6)
		sprite.rotation = turn
		sprite.z_index = 1 if pebble and sin(clock*1.6+i*2.1)>0 else 0
		sprite.modulate.a = .6 if fighter and fighter.health.immunity>0 and int(fighter.health.immunity*17)%2 else 1.0
		i += 1
