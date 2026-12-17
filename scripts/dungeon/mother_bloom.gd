extends "res://scripts/dungeon/wild_boss.gd"
# Mother Bloom: rooted at the heart of the glasshouse. She sows seed pods and eats whatever
# is left standing, growing and mending each time. Daylight scorches her.

var pods: Array = []
var ripen := 0.0
var grown := 0
var scorched := 0.0

func _init():
	title = "Mother Bloom"
	phases = ["Root and Petal","She Eats","Full Flower"]
	NAMES = ["Vine Lash","Pollen Mortar","Petal Whirl","Root Rings","Seed Feast"]
	kinds = ["lash","mortar","whirl","ring","special"]
	winds = [.9,.8,.85,.95,.7]
	order = [[4,0,1,2,0],[4,1,3,0,2],[4,3,0,2,1]]
	epitaph = "Something lets go of the glass."
	prefix = "bloom"
	hit_points = 176

func extra_lanes() -> int:
	return mini(grown,2)

func size_factor() -> float:
	return 1.0+mini(grown,4)*.07

func special_plan():
	marks.clear()
	for at in [Vector2(120,148),Vector2(522,150),Vector2(132,282),Vector2(510,282)].slice(0,2+int(phase>0)+int(tier_level>=3)):
		marks.append(at)

func special_act():
	for at in marks:
		if pods.size()<4:
			var pod := summon("seedpod",at)
			pods.append(pod)
	ripen = 6.5*tempo+1.0

func update(dt):
	scorched = maxf(0,scorched-dt)
	pods = pods.filter(func(p):return is_instance_valid(p) and p.f.health.hp>0)
	if pods.is_empty():return
	ripen -= dt
	if ripen>0:return
	# Whatever was not cut down goes into her.
	for pod in pods:
		room.spark(pod.position+Vector2(0,-16),pod.position.direction_to(position),false)
		pod.f.health.damage(9999,Vector2.ZERO,0)
		grown += 1
		f.health.hp = mini(f.health.maximum,f.health.hp+9+tier_level*2)
	pods.clear()
	room.announce("She feeds, and grows",1.6)
	room.sound.cue("root_rise")

func sunlit():
	if scorched>0 or state=="defeat":return
	scorched = 2.4
	f.health.damage(6,Vector2.ZERO,.02)
	if state in ["wind","hunt","recover"]:
		marks.clear()
		lanes.clear()
		rings.clear()
		chained = false
		set_state("recover",1.5)
		room.announce("The light makes her flinch",1.4)

func _draw():
	super()
	# Threads run from each pod back to her while it ripens.
	for pod in pods:
		if not is_instance_valid(pod):continue
		var from: Vector2 = pod.position-position+Vector2(0,-12)
		var thread := PackedVector2Array()
		for i in 8:thread.append(from.lerp(Vector2(0,-30),i/7.0)+Vector2(0,sin(i*1.3+time*7)*5))
		Organic.brush(self,thread,Color(.9,.95,.5,.5),2.0)
		var left_share := clampf(ripen/(6.5*tempo+1.0),0,1)
		Organic.ring(self,from,18*left_share+6,18*left_share+6,FLARE,2.0,3)
