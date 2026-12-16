@tool
extends Node2D
# One interactive thing. Configure it entirely from the inspector: what it looks like,
# which capabilities it accepts, what it waits for, what it remembers and pays out.

signal solved_changed(on: bool)

const Traits = preload("res://resources/environment/traits.gd")
const Organic = preload("res://scripts/art/organic.gd")

enum Keep {PERMANENT, SESSION, TIMED}

# Stable save key within its area. Never rename once shipped.
@export var id := ""
@export_enum("lever","plate","wall","block","bramble","coil","lamp","marks","basin","crack","door","mound","cache","eye","spitter","drum","pane","grave","conch","pot","chime","reset") var look := "lever":
	set(value):
		look = value
		queue_redraw()
# Capability tags that work here. "step" is anyone's weight, "weight" only something heavy.
@export var accepts := PackedStringArray()
# Other mechanisms that must be solved first.
@export var requires: Array[NodePath] = []
# Solves itself as soon as everything it requires is solved.
@export var follows := false
@export var keep := Keep.PERMANENT
@export var seconds := 8.0
@export var reward := 0
# Solid until solved (walls, brambles, doors).
@export var solid := Vector2.ZERO
# Stays unseen until a revealing capability, or whatever it requires, shows it.
@export var concealed := false
# Element letter for receptors (f, w, l, e, a); empty accepts any.
@export var element := ""
# Rhythm mechanisms want this many presses on the beat.
@export var beats := 0

const BEAT := .62

var circuit
var solved := false
var timer := 0.0
var shown := true
var shake := 0.0
var bounce := 0.0
var glint := 0.0
var clock := 0.0
var streak := 0
var decoy := 0.0
var body: StaticBody2D

static var art := {}

static func picture(name: String) -> Texture2D:
	if not art.has(name):art[name] = load("res://assets/illustrated/env_"+name+".svg")
	return art[name]

func _ready():
	add_to_group("env")
	shown = not concealed
	if Engine.is_editor_hint():return
	if solid!=Vector2.ZERO:
		body = StaticBody2D.new()
		body.collision_layer = 2
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = solid
		shape.position = Vector2(0,-solid.y*.5+2)
		body.add_child(shape)
		add_child(body)

func dependencies_met() -> bool:
	for path in requires:
		var other = get_node_or_null(path)
		if other==null or not other.solved:return false
	return true

# Seen and usable: concealed things wait until something shows them.
func present() -> bool:
	return not concealed or shown or solved

func wants(tags: Array) -> bool:
	if "any" in accepts:return true
	for t in tags:
		if t in accepts:return true
	return false

func reach_for(tags: Array) -> float:
	var best := Traits.ARM
	for t in tags:
		if t in accepts:best = maxf(best,Traits.REACH.get(t,Traits.ARM))
	return best

# A direct attempt by the current guest or one of their abilities. True if it took.
func attempt(tags: Array, how := "touch") -> bool:
	if follows:
		refuse()
		return false
	if look=="plate" and not "decoy" in tags:return false
	if look=="reset":
		circuit.reset()
		return true
	if solved and keep!=Keep.TIMED:return false
	if not wants(tags) or not dependencies_met() or not element_fits(tags):
		refuse()
		return false
	if look=="plate":
		decoy = seconds
		cheer()
		return true
	if beats>0 and how=="touch" and not on_beat():return true
	solve()
	return true

func element_fits(tags: Array) -> bool:
	if element=="" or not "element" in tags:return true
	return circuit!=null and circuit.element()==element

# Rhythm is kept by pressing as the drumskin pulses.
func on_beat() -> bool:
	var off := absf(fposmod(clock+BEAT*.5,BEAT)-BEAT*.5)
	if off>.17:
		streak = 0
		refuse()
		return false
	streak += 1
	bounce = 1.0
	if streak<beats:return false
	streak = 0
	return true

func solve(silent := false):
	if solved:
		timer = seconds
		return
	solved = true
	shown = true
	timer = seconds
	if body:body.get_child(0).set_deferred("disabled",true)
	if not silent:cheer()
	if circuit:circuit.settled(self,silent)
	solved_changed.emit(true)
	queue_redraw()

func unsolve():
	if not solved:return
	# Never close on someone standing in the way.
	if body and circuit and circuit.occupies(Rect2(global_position+Vector2(-solid.x*.5,-solid.y+2),solid)):
		timer = .4
		return
	solved = false
	streak = 0
	if body:body.get_child(0).set_deferred("disabled",false)
	solved_changed.emit(false)
	queue_redraw()

func restore():
	decoy = 0.0
	shown = not concealed
	if solved:
		solved = false
		if body:body.get_child(0).set_deferred("disabled",false)
		solved_changed.emit(false)
	queue_redraw()

func cheer():
	bounce = 1.0
	glint = .7

func refuse():
	shake = .28

func _process(dt: float):
	clock += dt
	if Engine.is_editor_hint():return
	shake = maxf(0,shake-dt)
	bounce = maxf(0,bounce-dt*3.0)
	glint = maxf(0,glint-dt)
	if decoy>0:decoy -= dt
	if solved and keep==Keep.TIMED:
		timer -= dt
		if timer<=0:unsolve()
	if follows:
		var ready := dependencies_met()
		if ready and not solved:solve()
		elif not ready and solved and keep==Keep.SESSION:unsolve()
	queue_redraw()

# Where an inked picture sits: its anchor (32, 48) on the node.
func stamp(texture: Texture2D, at := Vector2.ZERO, squash := 0.0, alpha := 1.0):
	var size := Vector2(64,64)*Vector2(1.0+squash*.12,1.0-squash*.1)
	draw_texture_rect(texture,Rect2(at-Vector2(size.x*.5,size.y*.75),size),false,Color(1,1,1,alpha))

func _draw():
	if Engine.is_editor_hint():
		stamp(picture(look))
		return
	var seen := present()
	var lantern: bool = circuit!=null and not seen and circuit.glimpses(self)
	if not seen and not lantern:return
	var at := Vector2(sin(clock*70)*shake*9,0)
	var texture := picture(look+("_on" if solved or decoy>0 and look=="plate" else ""))
	var pulse := 0.0
	if beats>0 and not solved:
		pulse = maxf(0,1.0-fposmod(clock,BEAT)/.2)
		for k in streak:Organic.dot(self,Vector2(-12+k*12,-48),3.4,Color("ffdd8a"),k)
	stamp(texture,at,sin(bounce*PI)+pulse*.55,.45+.1*sin(clock*3) if lantern else 1.0)
	if decoy>0:
		draw_texture_rect(preload("res://assets/illustrated/fx_box.svg"),Rect2(-11,-26-absf(sin(clock*6))*3,22,24),false,Color(1,1,1,minf(1,decoy)))
	if look=="lever" or look=="coil" or look=="basin":
		if element!="":
			var style: Dictionary = preload("res://resources/characters/spells.gd").ELEMENTS[element]
			Organic.dot(self,Vector2(0,-9),4.2,style.color,2)
	# A slow glint marks things that can be worked.
	if not solved and seen and fposmod(clock+position.x*.01,3.2)<.45:
		var s := sin(fposmod(clock+position.x*.01,3.2)/.45*PI)
		draw_texture_rect(preload("res://assets/illustrated/fx_star0.svg"),Rect2(Vector2(9,-38)-Vector2(5,5)*s,Vector2(10,10)*s),false,Color(1,1,1,.8))
	if glint>0:
		var t := 1.0-glint/.7
		for k in 5:
			var spot := Vector2.from_angle(-PI*.95+k*.62)*(12+t*26)+Vector2(0,-16)
			var size := 11.0*(1.0-t)*(1.0 if k%2 else .7)
			draw_texture_rect(preload("res://assets/illustrated/fx_star1.svg"),Rect2(spot-Vector2(size,size)*.5,Vector2(size,size)),false)
	if shake>0:
		draw_texture_rect(preload("res://assets/illustrated/fx_puff0.svg"),Rect2(-9,-14-(.28-shake)*30,18,14),false,Color(1,1,1,shake*3))
