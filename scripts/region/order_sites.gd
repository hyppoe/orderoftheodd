extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
const Data = preload("res://resources/characters/order.gd")
const Moves = preload("res://resources/combat/moves.gd")
const INK := Color("624939")
const PAPER := Color("d0af77")
const SITES = {
	"rat":{"at":Vector2(244,466),"exit":Vector2(403,480),"key":"order.drain"},
	"clown":{"at":Vector2(791,422),"key":"order.plate"},
	"mole":{"at":Vector2(492,412),"exit":Vector2(351,493),"key":"order.tunnel"},
	"magician":{"at":Vector2(738,525),"key":"order.relay"},
	"toaster":{"at":Vector2(330,505),"key":"order.stove"},
	"brick":{"at":Vector2(880,420),"key":"order.cairn"},
	"turtle":{"at":Vector2(640,300),"key":"order.lantern"},
	"zombie":{"at":Vector2(205,366),"key":"order.grave"},
	"pigeon":{"at":Vector2(745,312),"exit":Vector2(745,258),"key":"order.perch"},
	"moth":{"at":Vector2(618,474),"key":"order.markings"},
	"mermaid":{"at":Vector2(355,312),"key":"order.sluice"},
	"ghost":{"at":Vector2(472,378),"exit":Vector2(536,378),"key":"order.veil"},
	"dj":{"at":Vector2(566,522),"key":"order.pane"},
	"necromancer":{"at":Vector2(152,428),"key":"order.soul"},
	"hyppoe":{"at":Vector2(704,356),"key":"order.anomaly"}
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
	if id=="pigeon":
		var actor = player.get_node("Actor")
		var hop: Tween = actor.create_tween()
		hop.tween_property(actor,"position:y",-54.0,.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop.tween_property(actor,"position:y",0.0,.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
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

func rough(points: Array, at: Vector2, fill: Color):
	var shape := PackedVector2Array()
	for v in points:shape.append(at+v)
	draw_colored_polygon(shape,fill)
	shape.append(shape[0])
	draw_polyline(shape,INK,2.0,true)

func draw_keepsake(key: String, at: Vector2, found: bool):
	var glow := Color("f6c66a")
	draw_colored_polygon(Organic.contour(at+Vector2(0,4),19,7,3,.14),Color("32202c55"))
	match key:
		"toaster":
			rough([Vector2(-15,4),Vector2(-13,-17),Vector2(0,-21),Vector2(14,-16),Vector2(15,3),Vector2(2,6)],at,Color("75605a"))
			rough([Vector2(-8,-1),Vector2(-7,-10),Vector2(1,-12),Vector2(8,-9),Vector2(8,-1),Vector2(0,1)],at,Color("3d2b2d"))
			rough([Vector2(3,-20),Vector2(4,-32),Vector2(10,-31),Vector2(10,-18)],at,Color("5f4d4b"))
			if found:rough([Vector2(-4,0),Vector2(-2,-7),Vector2(1,-3),Vector2(3,-9),Vector2(5,0)],at,glow)
		"brick":
			var lean := 0.0 if found else 7.0
			rough([Vector2(-15,3),Vector2(-12,-7),Vector2(3,-9),Vector2(14,-4),Vector2(13,5),Vector2(-2,7)],at,Color("8d8174"))
			rough([Vector2(-9,-8),Vector2(-6,-17),Vector2(8,-18),Vector2(10,-9),Vector2(-1,-7)],at+Vector2(lean*.3,0),Color("9b7466"))
			rough([Vector2(-6,-17),Vector2(-2,-27),Vector2(7,-25),Vector2(5,-17)],at+Vector2(lean,lean*.8),Color("a98a74"))
		"turtle":
			rough([Vector2(-3,6),Vector2(-2,-22),Vector2(3,-23),Vector2(4,6)],at,Color("7a5742"))
			rough([Vector2(-9,-35),Vector2(0,-40),Vector2(10,-34),Vector2(5,-31),Vector2(-5,-31)],at,Color("8a5a3b"))
			rough([Vector2(-6,-31),Vector2(7,-31),Vector2(6,-20),Vector2(-1,-18),Vector2(-7,-21)],at,glow if found else Color("9a8d78"))
		"zombie":
			rough([Vector2(-12,4),Vector2(-13,-18),Vector2(-6,-27),Vector2(4,-28),Vector2(12,-20),Vector2(12,3),Vector2(0,6)],at,Color("968d82"))
			draw_polyline(PackedVector2Array([at+Vector2(-6,-16),at+Vector2(-1,-17),at+Vector2(5,-15)]),INK,2.0,true)
			draw_polyline(PackedVector2Array([at+Vector2(-5,-10),at+Vector2(4,-9)]),INK,2.0,true)
			if found:
				for k in [-1,0,1]:Organic.dot(self,at+Vector2(k*7,7-absf(k)*2),3.0,Color("d8938a"),k+2)
		"pigeon":
			rough([Vector2(-4,6),Vector2(-3,-20),Vector2(4,-21),Vector2(5,6)],at,Color("8a6a4c"))
			rough([Vector2(-17,-22),Vector2(-12,-28),Vector2(15,-27),Vector2(18,-21),Vector2(0,-18)],at,Color("a78a62"))
			if found:rough([Vector2(-6,-28),Vector2(-8,-37),Vector2(-2,-32),Vector2(1,-40),Vector2(5,-32),Vector2(10,-36),Vector2(8,-28)],at,glow)
		"moth":
			var ink := glow if found else Color("b9a7d8")
			for k in 3:
				var p: Vector2 = at+Vector2(-13+k*13,-4+(k%2)*4)
				draw_polyline(PackedVector2Array([p+Vector2(-4,3),p+Vector2(0,-6),p+Vector2(4,1),p+Vector2(-1,5),p+Vector2(-2,0)]),ink,2.2,true)
		"mermaid":
			rough([Vector2(-18,4),Vector2(-16,-12),Vector2(-9,-14),Vector2(-8,5)],at,Color("75827c"))
			rough([Vector2(9,5),Vector2(10,-14),Vector2(17,-11),Vector2(19,4)],at,Color("75827c"))
			var lift := -15 if found else 0
			rough([Vector2(-9,-3+lift),Vector2(10,-4+lift),Vector2(10,4+lift*.7),Vector2(-9,5+lift*.7)],at,Color("6f93a8"))
			if found:
				for k in [-1,0,1]:draw_polyline(PackedVector2Array([at+Vector2(k*5-2,-6),at+Vector2(k*5+2,0),at+Vector2(k*5-2,6)]),Color("a9d6dd"),2.0,true)
		"ghost":
			rough([Vector2(-14,5),Vector2(-15,-22),Vector2(-6,-34),Vector2(7,-34),Vector2(15,-23),Vector2(15,5),Vector2(8,5),Vector2(8,-20),Vector2(0,-27),Vector2(-7,-20),Vector2(-7,5)],at,Color("8d8595"))
			var veil := Color(.73,.84,.78,.25 if found else .72)
			draw_colored_polygon(PackedVector2Array([at+Vector2(-7,4),at+Vector2(-7,-19),at+Vector2(0,-26),at+Vector2(8,-19),at+Vector2(8,4),at+Vector2(3,0),at+Vector2(-2,5)]),veil)
		"dj":
			rough([Vector2(-17,5),Vector2(-17,-30),Vector2(-12,-34),Vector2(-11,6)],at,Color("7a5742"))
			rough([Vector2(12,6),Vector2(12,-33),Vector2(18,-29),Vector2(17,5)],at,Color("7a5742"))
			if found:
				for k in [-1,0,1]:rough([Vector2(-3,2),Vector2(1,-7),Vector2(5,3)],at+Vector2(k*7,2+absf(k)*2),Color("b9d9e2"))
			else:
				rough([Vector2(-11,3),Vector2(-11,-31),Vector2(12,-30),Vector2(12,4)],at,Color(.73,.86,.9,.72))
				draw_polyline(PackedVector2Array([at+Vector2(-4,-30),at+Vector2(1,-17),at+Vector2(-3,-9),at+Vector2(5,3)]),Color("f4fbfc"),1.6,true)
		"necromancer":
			rough([Vector2(-10,4),Vector2(-14,-10),Vector2(-7,-18),Vector2(7,-18),Vector2(13,-10),Vector2(10,5)],at,Color("8d7466"))
			rough([Vector2(-9,-18),Vector2(-11,-23),Vector2(10,-23),Vector2(9,-18)],at,Color("6f594f"))
			draw_polyline(PackedVector2Array([at+Vector2(-6,-9),at+Vector2(0,-6),at+Vector2(6,-10)]),INK,1.8,true)
			if not found:
				var drift := sin(Time.get_ticks_msec()*.004)*3
				draw_texture_rect(preload("res://assets/illustrated/fx_soul0.svg"),Rect2(at+Vector2(-10+drift,-50),Vector2(20,26)),false,Color(1,1,1,.9))
		"hyppoe":
			var spin := Time.get_ticks_msec()*.0015
			if found:
				for k in 3:Organic.dot(self,at+Vector2.from_angle(spin+k*2.1)*Vector2(13,6)+Vector2(0,-8),2.6,Color("d27bc4"),k)
			else:
				draw_texture_rect(preload("res://assets/illustrated/fx_rift.svg"),Rect2(at+Vector2(-17,-46+sin(spin*2)*2),Vector2(34,48)),false)

func _draw():
	if not room:return
	var id := hero()
	for key in SITES:
		var site: Dictionary = SITES[key]
		var at: Vector2 = site.at
		if room.player.position.distance_to(at)>380:continue
		var found: bool = room.memory.seen.has(site.key)
		if key=="mole" and not found and (id!="mole" or not room.player.fighter.is_burrowed()):continue
		# Hidden writing shows itself only to the lantern.
		if key=="moth" and not found and (id!="moth" or room.player.position.distance_to(at)>90):continue
		if key in ["toaster","brick","turtle","zombie","pigeon","moth","mermaid","ghost","dj","necromancer","hyppoe"]:
			draw_keepsake(key,at,found)
			continue
		var poly := PackedVector2Array([at+Vector2(-16,3),at+Vector2(-12,-8),at+Vector2(4,-10),at+Vector2(16,-4),at+Vector2(18,4),at+Vector2(4,9),at+Vector2(-12,8)])
		draw_colored_polygon(poly,Color("715643") if key in ["rat","mole"] else Color("8a7855"))
		poly.append(poly[0])
		draw_polyline(poly,INK,2.1,true)
		if key=="rat" or key=="mole":
			draw_polyline(PackedVector2Array([at+Vector2(-9,4),at+Vector2(-2,-4),at+Vector2(8,-4),at+Vector2(11,4)]),Color("483733"),4,true)
		else:
			draw_polyline(PackedVector2Array([at+Vector2(-8,-3),at+Vector2(8,-1),at+Vector2(6,4),at+Vector2(-8,3),at+Vector2(-8,-3)]),PAPER,1.8,true)
		if found:Organic.dot(self,at+Vector2(10,-5),2.5,Color("a4a067"))
	if effect>0 and used=="magician":
		var at: Vector2 = SITES.magician.at
		var t := 1.0-effect/.58
		var p := launch.lerp(at+Vector2(26,0),sin(t*PI))-Vector2(0,13*absf(sin(t*TAU))+26)
		draw_texture_rect_region(preload("res://assets/illustrated/order_bunny.svg"),Rect2(p,Vector2(35,29)),Rect2(0,0,192,168))
