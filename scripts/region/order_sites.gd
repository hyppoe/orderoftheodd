extends Node2D
const Organic = preload("res://scripts/art/organic.gd")
const Data = preload("res://resources/characters/order.gd")
const Moves = preload("res://resources/combat/moves.gd")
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
# Where the expeditions stand. A region may set its own places; the keys never change.
var sites: Dictionary = SITES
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
	if not sites.has(id) or room.bubble.active or room.stopped:return false
	var site: Dictionary = sites[id]
	var player = room.player
	if player.position.distance_to(site.at)>39:return false
	return id!="mole" or room.memory.seen.has(site.key) or player.fighter.is_burrowed()

func inspect() -> bool:
	if not nearby():return false
	var id := hero()
	var site: Dictionary = sites[id]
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

# Each keepsake is a drawn object; its second picture shows what discovering it changed.
var art := {}

func picture(key: String, found: bool) -> Texture2D:
	var name := "res://assets/illustrated/site_"+key+("_found" if found else "")+".svg"
	if not art.has(name):art[name] = load(name)
	return art[name]

func draw_keepsake(key: String, at: Vector2, found: bool):
	if key!="hyppoe":
		if key!="moth":Organic.pool(self,at+Vector2(-1,5),20,7,Color("32202c44"),3)
		draw_texture_rect(picture(key,found),Rect2(at-Vector2(32,48),Vector2(64,64)),false)
	if key=="necromancer" and not found:
		var drift := sin(Time.get_ticks_msec()*.004)*3
		draw_texture_rect(preload("res://assets/illustrated/fx_soul0.svg"),Rect2(at+Vector2(-10+drift,-52),Vector2(20,26)),false,Color(1,1,1,.9))
	if key=="hyppoe":
		var spin := Time.get_ticks_msec()*.0015
		if found:
			for k in 3:Organic.dot(self,at+Vector2.from_angle(spin+k*2.1)*Vector2(13,6)+Vector2(0,-8),2.6,Color("d27bc4"),k)
		else:
			draw_texture_rect(preload("res://assets/illustrated/fx_rift.svg"),Rect2(at+Vector2(-17,-46+sin(spin*2)*2),Vector2(34,48)),false)

func _draw():
	if not room:return
	var id := hero()
	for key in sites:
		var site: Dictionary = sites[key]
		var at: Vector2 = site.at
		if room.player.position.distance_to(at)>380:continue
		var found: bool = room.memory.seen.has(site.key)
		if key=="mole" and not found and (id!="mole" or not room.player.fighter.is_burrowed()):continue
		# Hidden writing shows itself only to the lantern.
		if key=="moth" and not found and (id!="moth" or room.player.position.distance_to(at)>90):continue
		draw_keepsake(key,at,found)
	if effect>0 and used=="magician":
		var at: Vector2 = sites.magician.at
		var t := 1.0-effect/.58
		var p := launch.lerp(at+Vector2(26,0),sin(t*PI))-Vector2(0,13*absf(sin(t*TAU))+26)
		draw_texture_rect_region(preload("res://assets/illustrated/order_bunny.svg"),Rect2(p,Vector2(35,29)),Rect2(0,0,192,168))
