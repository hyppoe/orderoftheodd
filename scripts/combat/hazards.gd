extends Node2D
# Lingering ground dangers: poison pollen, spore clouds, rising roots. Each gives a drawn
# warning before it bites, and every one ends on its own.

const Organic = preload("res://scripts/art/organic.gd")
const ART = {"poison":preload("res://assets/dens/cloud_poison.svg"),"spore":preload("res://assets/dens/cloud_spore.svg"),
	"root":preload("res://assets/dens/root_burst.svg"),"beam":preload("res://assets/dens/sunbeam.svg")}

var arena
var list: Array = []
var clock := 0.0

func add(kind: String,at: Vector2,radius: float,life: float,delay := .6,drift := Vector2.ZERO) -> Dictionary:
	var item := {"kind":kind,"at":at,"radius":radius,"life":life,"delay":delay,"span":life,"drift":drift,"tick":0.0,"seed":list.size()}
	list.append(item)
	if list.size()>40:list.pop_front()
	return item

func clear():
	list.clear()
	queue_redraw()

# True while the guest stands inside a live hazard of this kind.
func covers(kind: String,at: Vector2) -> bool:
	for h in list:
		if h.kind==kind and h.delay<=0 and at.distance_to(h.at)<h.radius:return true
	return false

func _physics_process(dt: float):
	if not arena or arena.stopped or arena.bubble.active:return
	clock += dt
	var player = arena.player
	var f = player.fighter
	for h in list.duplicate():
		h.tick = maxf(0.0,h.tick-dt)
		if h.delay>0:
			h.delay -= dt
			continue
		h.life -= dt
		h.at += h.drift*dt
		if h.life<=0:
			list.erase(h)
			continue
		var reach: float = h.radius
		var inside: bool = (player.position-h.at).length()<reach and not player.peaceful and f.health.hp>0 and not f.dodging()
		if h.kind=="beam" or not inside:continue
		if h.kind=="spore":
			# Spores clog the limbs; only a long stay draws blood.
			f.slow = maxf(f.slow,.35)
			h.tick = h.tick if h.tick>0 else 1.4
			if h.tick<=dt:f.health.damage(1,Vector2.ZERO,.5)
		elif h.tick<=0:
			h.tick = .9
			f.health.damage(1 if h.kind=="poison" else 2,Vector2.ZERO,.6)
	queue_redraw()

func _draw():
	for h in list:
		var at: Vector2 = h.at
		var r: float = h.radius
		if h.delay>0:
			Organic.ring(self,at,r,r*.66,Color("e8a86a") if h.kind!="spore" else Color("8ce8d8"),2.0,h.seed)
			for k in 5:
				var spot := at+Vector2.from_angle(k*1.3+clock*3)*r*.6*Vector2(1,.66)
				Organic.dot(self,spot,2.2,Color("f3cd91"),k)
			continue
		var art: Texture2D = ART[h.kind]
		var fade := minf(1.0,minf(h.life*2.0,(h.span-h.life)*5.0+.2))
		if h.kind=="root":
			for k in 3:
				var spot := at+Vector2((k-1)*r*.55,(k%2)*r*.25)
				draw_texture_rect(art,Rect2(spot-Vector2(r*.5,r*1.1),Vector2(r,r*1.25)),false,Color(1,1,1,fade))
			continue
		var breathe := 1.0+.05*sin(clock*3+h.seed)
		var size := Vector2(r*2.3,r*1.7)*breathe
		if h.kind=="beam":size = Vector2(r*2.2,r*3.4)
		var corner := at-size*.5-Vector2(0,r*.9 if h.kind=="beam" else 0.0)
		draw_texture_rect(art,Rect2(corner,size),false,Color(1,1,1,fade*(.8 if h.kind=="beam" else .72)))
