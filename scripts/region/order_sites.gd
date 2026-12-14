extends Node2D
const Data = preload("res://resources/characters/order.gd")
const Moves = preload("res://resources/combat/moves.gd")
const INK := Color("624939")
const PAPER := Color("d0af77")
const SITES = {
	"rat":{"at":Vector2(244,466),"exit":Vector2(403,480),"key":"order.drain"},
	"clown":{"at":Vector2(791,422),"key":"order.plate"},
	"mole":{"at":Vector2(492,412),"exit":Vector2(351,493),"key":"order.tunnel"},
	"magician":{"at":Vector2(738,525),"key":"order.relay"}
}
var room
var effect := 0.0
var used := ""
var launch := Vector2.ZERO

func _process(dt: float):
	effect = maxf(0.0,effect-dt)
	queue_redraw()

func hero() -> String:
	return room.prefs.progression.Data.HEROES[room.index]

func nearby() -> bool:
	var id := hero()
	if not SITES.has(id) or room.bubble.active or room.stopped:return false
	var site: Dictionary = SITES[id]
	var player = room.player
	if player.position.distance_to(site.at)>39:return false
	return id!="mole" or room.memory.seen.has(site.key) or player.fighter.is_burrowed()

func inspect() -> bool:
	if not nearby():return false
	var id := hero()
	var site: Dictionary = SITES[id]
	var player = room.player
	if room.wild or player.fighter.health.hp<=0:return false
	used = id
	effect = .58
	launch = player.position
	if id=="mole" and player.fighter.is_burrowed():player.fighter.surface(true)
	if site.has("exit"):
		player.position = site.exit
		player.stride = Vector2.ZERO
		player.velocity = Vector2.ZERO
		var actor = player.get_node("Actor")
		actor.modulate.a = .25
		actor.create_tween().tween_property(actor,"modulate:a",1.0,.30)
	elif id=="clown":
		player.fighter.field.ground("decoy",site.at+Vector2(11,5),Moves.get_move("punchline"),34,.74,.18)
	if not room.memory.seen.has(site.key):
		room.mark(site.key,Data.EXPEDITIONS[id].name)
		room.prefs.progression.event(id,Data.EXPEDITIONS[id].event)
		room.prefs.progression.credit("expedition/"+site.key,4)
	return true

func _draw():
	if not room:return
	var id := hero()
	for key in SITES:
		var site: Dictionary = SITES[key]
		var at: Vector2 = site.at
		if room.player.position.distance_to(at)>380:continue
		var found: bool = room.memory.seen.has(site.key)
		if key=="mole" and not found and (id!="mole" or not room.player.fighter.is_burrowed()):continue
		var poly := PackedVector2Array([at+Vector2(-16,3),at+Vector2(-12,-8),at+Vector2(4,-10),at+Vector2(16,-4),at+Vector2(18,4),at+Vector2(4,9),at+Vector2(-12,8)])
		draw_colored_polygon(poly,Color("715643") if key in ["rat","mole"] else Color("8a7855"))
		poly.append(poly[0])
		draw_polyline(poly,INK,2.1,true)
		if key=="rat" or key=="mole":
			draw_polyline(PackedVector2Array([at+Vector2(-9,4),at+Vector2(-2,-4),at+Vector2(8,-4),at+Vector2(11,4)]),Color("483733"),4,true)
		else:
			draw_polyline(PackedVector2Array([at+Vector2(-8,-3),at+Vector2(8,-1),at+Vector2(6,4),at+Vector2(-8,3),at+Vector2(-8,-3)]),PAPER,1.8,true)
		if found:draw_circle(at+Vector2(10,-5),2.5,Color("a4a067"))
	if effect>0 and used=="magician":
		var at: Vector2 = SITES.magician.at
		var t := 1.0-effect/.58
		var p := launch.lerp(at+Vector2(26,0),sin(t*PI))-Vector2(0,13*absf(sin(t*TAU))+26)
		draw_texture_rect_region(preload("res://assets/illustrated/order_bunny.svg"),Rect2(p,Vector2(35,29)),Rect2(0,0,192,168))
