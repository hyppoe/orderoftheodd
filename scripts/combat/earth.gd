extends Node2D
# Displaced soil: a settling trail on the floor and tumbling clods, all from
# individually drawn pieces tinted to suit the ground underfoot.
const CLODS = [preload("res://assets/illustrated/dirt_clod0.svg"),preload("res://assets/illustrated/dirt_clod1.svg"),
	preload("res://assets/illustrated/dirt_clod2.svg"),preload("res://assets/illustrated/dirt_clod3.svg"),
	preload("res://assets/illustrated/dirt_stone0.svg"),preload("res://assets/illustrated/dirt_stone1.svg"),
	preload("res://assets/illustrated/dirt_stone2.svg")]
const MOUNDS = [preload("res://assets/illustrated/dirt_mound0.svg"),preload("res://assets/illustrated/dirt_mound1.svg"),
	preload("res://assets/illustrated/dirt_mound2.svg")]
const PATCHES = [preload("res://assets/illustrated/dirt_patch0.svg"),preload("res://assets/illustrated/dirt_patch1.svg"),
	preload("res://assets/illustrated/dirt_patch2.svg")]
const DUST = [preload("res://assets/illustrated/dirt_dust0.svg"),preload("res://assets/illustrated/dirt_dust1.svg"),
	preload("res://assets/illustrated/dirt_dust2.svg")]

var tint := Color.WHITE
var patches: Array[Dictionary] = []
var bits: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

# Ground colour follows the place: rust in the Roots, boards indoors, ochre outside.
static func terrain(arena) -> Color:
	if arena.dungeon:return Color(1.06,.82,.76)
	if arena.indoors:return Color(1.12,.94,.72)
	return Color(1.04,1.0,.86) if not arena.wild else Color(.92,.94,.82)

static func stamp(canvas: CanvasItem, texture: Texture2D, at: Vector2, size: Vector2, turn := 0.0, color := Color.WHITE):
	canvas.draw_set_transform(at,turn)
	canvas.draw_texture_rect(texture,Rect2(-size*.5,size),false,color)
	canvas.draw_set_transform(Vector2.ZERO)

func disturb(at: Vector2, heading: Vector2, life := 2.4):
	var side := heading.orthogonal()*rng.randf_range(-4,4)
	patches.append({"at":to_local(at)+side,"art":rng.randi()%3,"turn":heading.angle()+rng.randf_range(-.3,.3),
		"size":rng.randf_range(.82,1.12),"life":life,"total":life})
	if patches.size()>110:patches.pop_front()

func toss(at: Vector2, count: int, spread := 70.0, heading := Vector2.ZERO):
	for i in count:
		var dir := Vector2.from_angle(rng.randf()*TAU)*Vector2(1,.6)
		bits.append({"at":to_local(at)+dir*rng.randf_range(2,9),"speed":dir*rng.randf_range(spread*.4,spread)+heading*spread*.5,
			"height":rng.randf_range(2,8),"rise":rng.randf_range(48,145),"art":rng.randi()%CLODS.size(),
			"turn":rng.randf()*TAU,"spin":rng.randf_range(-11,11),"size":rng.randf_range(6,12),
			"life":rng.randf_range(.7,1.25),"dust":false})
	for i in mini(4,1+count/4):
		var dir := Vector2.from_angle(rng.randf()*TAU)*Vector2(1,.5)
		bits.append({"at":to_local(at)+dir*8,"speed":dir*28,"height":3.0,"rise":0.0,"art":rng.randi()%3,
			"turn":0.0,"spin":0.0,"size":rng.randf_range(15,26),"life":rng.randf_range(.35,.6),"dust":true})
	while bits.size()>150:bits.pop_front()

func _process(dt):
	if patches.is_empty() and bits.is_empty():return
	for patch in patches.duplicate():
		patch.life -= dt
		if patch.life<=0:patches.erase(patch)
	for bit in bits.duplicate():
		bit.life -= dt
		bit.at += bit.speed*dt
		if bit.dust:
			bit.size += dt*22
		else:
			bit.rise -= 340*dt
			bit.height += bit.rise*dt
			bit.turn += bit.spin*dt
			if bit.height<=0:
				# Fragments bounce once, then roll to rest.
				bit.height = 0.0
				bit.rise = absf(bit.rise)*.32 if absf(bit.rise)>50 else 0.0
				bit.speed *= .62
				bit.spin *= .5
		if bit.life<=0:bits.erase(bit)
	queue_redraw()

func _draw():
	for patch in patches:
		var age: float = 1.0-patch.life/patch.total
		var size: Vector2 = Vector2(30,15)*patch.size*(1.0-.28*age)
		stamp(self,PATCHES[patch.art],patch.at,size,patch.turn*.35,Color(tint,minf(1.0,patch.life/.9)))
	for bit in bits:
		var fade := minf(1.0,bit.life/.3)
		var at: Vector2 = bit.at-Vector2(0,bit.height)
		if bit.dust:
			stamp(self,DUST[bit.art],at,Vector2(bit.size,bit.size*.8),0.0,Color(tint,fade*.9))
		else:
			stamp(self,CLODS[bit.art],at,Vector2.ONE*bit.size,bit.turn,Color(tint,fade))
