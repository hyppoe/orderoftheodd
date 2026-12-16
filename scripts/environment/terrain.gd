@tool
extends Node2D
# Ground that only some bodies may cross: shallow and deep water, a gap, a spectral
# veil, or plain fencing. The node sits at the top-left of its rectangle.

const LAYERS := {"veil":8,"deep":16,"shallow":32,"gap":64,"fence":2}
const PASSES := {"veil":["phase"],"deep":["swim"],"shallow":["wade","seep"],"gap":["fly"],"fence":[]}

@export_enum("fence","shallow","deep","gap","veil") var kind := "fence":
	set(value):
		kind = value
		queue_redraw()
@export var size := Vector2(96,24):
	set(value):
		size = value
		queue_redraw()
# Solving all of these removes the obstacle (a bridge falls, a veil parts).
@export var cleared_by: Array[NodePath] = []
# A veil or path that is not drawn until revealed by these.
@export var revealed_by: Array[NodePath] = []

var body: StaticBody2D
var cleared := false
var clock := 0.0

func _ready():
	add_to_group("env_terrain")
	if Engine.is_editor_hint():return
	body = StaticBody2D.new()
	body.collision_layer = LAYERS[kind]
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	shape.position = size*.5
	body.add_child(shape)
	add_child(body)

func rect() -> Rect2:
	return Rect2(global_position,size)

func allows(tags: Array) -> bool:
	if cleared:return true
	if not revealed_by.is_empty() and not met(revealed_by):return false
	for t in PASSES[kind]:
		if t in tags:return true
	return false

func met(paths: Array) -> bool:
	if paths.is_empty():return false
	for path in paths:
		var other = get_node_or_null(path)
		if other==null or not other.solved:return false
	return true

func _process(dt: float):
	clock += dt
	if Engine.is_editor_hint():return
	var now := met(cleared_by)
	if now!=cleared:
		cleared = now
		body.get_child(0).set_deferred("disabled",cleared)
	# Until it has been shown, a veil is solid to everyone.
	body.collision_layer = 2 if not revealed_by.is_empty() and not met(revealed_by) else LAYERS[kind]
	queue_redraw()

# Held here: a texture loaded and dropped inside _draw paints as a white block.
static var art := {}
static func picture(name: String) -> Texture2D:
	if not art.has(name):art[name] = load("res://assets/illustrated/env_"+name+".svg")
	return art[name]

func _draw():
	if not Engine.is_editor_hint() and not revealed_by.is_empty() and not met(revealed_by) and not cleared:return
	match kind:
		"fence":
			if size.x>=size.y:
				var count := maxi(1,roundi(size.x/40.0))
				var step := size.x/count
				for i in count:draw_texture_rect(picture("fence"),Rect2(i*step,size.y-25,step+.5,25),false)
			else:
				var count := maxi(1,roundi(size.y/13.0))
				for i in count:
					draw_texture_rect_region(picture("fence"),Rect2(size.x*.5-6,i*size.y/count-13,12,25),Rect2(0,0,45,120))
		"veil":
			if not cleared:draw_texture_rect(picture("veil"),Rect2(0,size.y-42+sin(clock*2)*1.5,size.x,44),false,Color(1,1,1,.8+.2*sin(clock*3)))
		_:
			draw_texture_rect(picture({"shallow":"shallow","deep":"deep","gap":"gap"}[kind]),Rect2(Vector2(-4,-4),size+Vector2(8,8)),false)
			# A bridge laid across once its mechanism is worked.
			if cleared:draw_texture_rect(picture("plankway"),Rect2(size.x*.5-22,-8,44,size.y+16),false)
