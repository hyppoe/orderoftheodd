extends SceneTree
# Writes scenes/world/proving_stations.tscn. After this the scene is edited in Godot;
# run again only to rebuild the layout from scratch.

const Mechanism = preload("res://scripts/environment/mechanism.gd")
const Passage = preload("res://scripts/environment/passage.gd")
const Movable = preload("res://scripts/environment/movable.gd")
const Terrain = preload("res://scripts/environment/terrain.gd")
const Spitter = preload("res://scripts/environment/spitter.gd")
const Station = preload("res://scripts/environment/station.gd")
const Data = preload("res://resources/progression/odd.gd")

const SESSION := 1
const TIMED := 2
var root_node: Node2D
var station: Node2D

func cell(i: int) -> Vector2:
	return Vector2(80+(i%6)*330,60+(i/6)*270)

func begin(name: String, at: Vector2, title: String, hero := ""):
	station = Station.new()
	station.name = name
	station.hero = hero
	station.title = title
	station.position = at
	station.y_sort_enabled = true
	root_node.add_child(station)
	station.owner = root_node

func put(script, name: String, at: Vector2, props := {}) -> Node2D:
	var node: Node2D = script.new()
	node.name = name
	node.position = at
	if script!=Terrain:node.id = str(station.name).to_lower()+"_"+name.to_lower()
	for key in props:node.set(key,props[key])
	station.add_child(node)
	node.owner = root_node
	return node

func mech(name,at,look,accepts: Array,props := {}):
	props.merge({"look":look,"accepts":PackedStringArray(accepts)})
	return put(Mechanism,name,at,props)

func chime(at := Vector2(165,88)):
	return mech("Bell",at,"chime",["any"],{"reward":3})

func terrain(name,kind,rect: Rect2,props := {}):
	props.merge({"kind":kind,"size":rect.size})
	return put(Terrain,name,rect.position,props)

# Fences on three sides; the front is whatever the station puts there.
func pen(x := 70.0, width := 190.0):
	terrain("Back","fence",Rect2(x,30,width,14))
	terrain("Left","fence",Rect2(x,44,14,96))
	terrain("Right","fence",Rect2(x+width-14,44,14,96))

func front(x := 70.0, width := 190.0, opening := 0.0):
	if opening<=0:
		terrain("Front","fence",Rect2(x+14,126,width-28,14))
		return
	var side := (width-28-opening)*.5
	terrain("FrontL","fence",Rect2(x+14,126,side,14))
	terrain("FrontR","fence",Rect2(x+14+side+opening,126,side,14))

func door(name: String, requires: Array, at := Vector2(165,140), props := {}):
	var paths: Array[NodePath] = []
	for other in requires:paths.append(NodePath("../"+other))
	props.merge({"follows":true,"requires":paths,"solid":Vector2(46,16)})
	return mech(name,at,"door",[],props)

func paths(names: Array) -> Array[NodePath]:
	var out: Array[NodePath] = []
	for name in names:out.append(NodePath("../"+name))
	return out

func build(i: int, hero: String):
	begin(hero.capitalize(),cell(i),"%d  %s" % [i+1,Data.NAMES[hero]],hero)
	match hero:
		"nobody":
			pen(); front(70,190,46)
			mech("Lever",Vector2(105,200),"lever",["handle"])
			door("Gate",["Lever"]); chime()
		"puddle":
			pen(); front()
			terrain("Stream","shallow",Rect2(95,158,140,34))
			put(Passage,"Slot",Vector2(165,140),{"look":"door","accepts":PackedStringArray(["seep"]),"exit":Vector2(0,-42),"style":"seep"})
			chime(Vector2(122,92))
		"rat":
			pen(); front()
			put(Passage,"Crack",Vector2(165,140),{"look":"crack","accepts":PackedStringArray(["squeeze"]),"exit":Vector2(0,-42),"style":"squeeze"})
			chime(Vector2(215,92))
		"clown":
			pen(40,160); front(40,160,46)
			terrain("Ditch","gap",Rect2(206,166,100,14))
			terrain("DitchL","fence",Rect2(206,180,14,60))
			terrain("DitchR","fence",Rect2(292,180,14,60))
			terrain("DitchB","fence",Rect2(206,232,100,14))
			mech("Plate",Vector2(256,214),"plate",["step","decoy"],{"keep":SESSION,"seconds":7.0})
			door("Gate",["Plate"],Vector2(120,140),{"keep":SESSION})
			chime(Vector2(120,88))
		"mole":
			pen(); front()
			put(Passage,"Burrow",Vector2(165,205),{"look":"mound","accepts":PackedStringArray(["dig"]),"opened_by":PackedStringArray(["dig"]),"exit":Vector2(0,-112),"style":"tunnel"})
			mech("Buried",Vector2(72,195),"cache",["dig"],{"concealed":true,"reward":4})
			chime(Vector2(215,90))
		"magician":
			pen(); front()
			mech("Lever",Vector2(165,96),"lever",["summon","handle"],{"reward":3})
		"toaster":
			pen(); front(70,190,46)
			mech("Bramble",Vector2(165,140),"bramble",["ignite"],{"solid":Vector2(46,16)})
			mech("Coil",Vector2(165,88),"coil",["power"],{"reward":3})
		"brick":
			pen(); front(70,190,46)
			mech("Wall",Vector2(165,140),"wall",["break"],{"solid":Vector2(46,16)})
			chime()
			mech("Plate",Vector2(190,206),"plate",["weight"])
			put(Movable,"Block",Vector2(94,206),{"look":"block","accepts":PackedStringArray(["push"]),"track":Vector2(96,0)})
			mech("Lamp",Vector2(270,206),"lamp",[],{"follows":true,"requires":paths(["Plate"])})
		"turtle":
			pen(); terrain("Pool","deep",Rect2(84,96,162,44))
			chime(Vector2(190,76))
			put(Passage,"Plank",Vector2(112,76),{"look":"plankway","accepts":PackedStringArray(),"exit":Vector2(0,92),"style":"drop"})
			mech("Eye",Vector2(36,210),"eye",[],{"reward":3})
			put(Spitter,"Spitter",Vector2(82,210),{"look":"spitter","target":NodePath("../Eye"),"lane":190.0})
		"zombie":
			pen(); front()
			mech("Lever",Vector2(165,96),"lever",["limb","handle"],{"reward":3})
		"pigeon":
			pen(); terrain("Chasm","gap",Rect2(84,96,162,44))
			chime(Vector2(190,76))
			put(Passage,"Plank",Vector2(112,76),{"look":"plankway","accepts":PackedStringArray(),"exit":Vector2(0,92),"style":"drop"})
		"moth":
			pen(); terrain("Chasm","gap",Rect2(84,96,162,44),{"cleared_by":paths(["Marks"])})
			mech("Marks",Vector2(165,196),"marks",["reveal"],{"concealed":true})
			mech("Lantern",Vector2(270,200),"lamp",["light"],{"reward":3})
			chime(Vector2(190,76))
			put(Passage,"Plank",Vector2(112,76),{"look":"plankway","accepts":PackedStringArray(),"exit":Vector2(0,92),"style":"drop"})
		"mermaid":
			pen(); front()
			terrain("Pool","deep",Rect2(96,166,138,52))
			put(Passage,"Depths",Vector2(165,192),{"look":"deep","accepts":PackedStringArray(["dive"]),"exit":Vector2(0,-102),"style":"dive"})
			mech("Conch",Vector2(58,200),"conch",["sing"],{"reward":3})
			chime(Vector2(215,88))
		"ghost":
			pen(); terrain("Veil","veil",Rect2(84,116,162,24))
			chime()
			mech("Plate",Vector2(190,206),"plate",["step"],{"keep":SESSION})
			put(Movable,"Pot",Vector2(94,206),{"look":"pot","accepts":PackedStringArray(["possess"]),"track":Vector2(96,0)})
			mech("Lamp",Vector2(270,206),"lamp",[],{"follows":true,"keep":SESSION,"requires":paths(["Plate"])})
		"dj":
			pen(); front(70,190,46)
			mech("Pane",Vector2(165,140),"pane",["shatter"],{"solid":Vector2(46,16)})
			mech("Drum",Vector2(90,204),"drum",["rhythm"],{"beats":3,"reward":3})
			chime()
		"necromancer":
			pen(); front(70,190,46)
			mech("Soul",Vector2(95,205),"grave",["commune"])
			mech("Barrow",Vector2(235,205),"grave",["commune"],{"requires":paths(["Soul"]),"reward":3})
			door("Gate",["Soul","Barrow"]); chime()
		"hyppoe":
			pen(); front(70,190,46)
			mech("Fire",Vector2(95,205),"basin",["element"],{"element":"f"})
			mech("Water",Vector2(235,205),"basin",["element"],{"element":"w"})
			door("Gate",["Fire","Water"]); chime()

func sequences():
	# A: dig in, slip under the sealed door, power the way out.
	begin("SequenceA",cell(18),"A  Mole, Puddle, Toaster")
	terrain("Back","fence",Rect2(180,30,340,14))
	terrain("Left","fence",Rect2(180,44,14,96))
	terrain("Middle","fence",Rect2(343,44,14,96))
	terrain("Right","fence",Rect2(506,44,14,96))
	terrain("Front","fence",Rect2(194,126,149,14))
	terrain("FrontB","fence",Rect2(357,126,51,14))
	terrain("FrontC","fence",Rect2(454,126,52,14))
	put(Passage,"Buried",Vector2(130,205),{"look":"mound","accepts":PackedStringArray(["dig"]),"opened_by":PackedStringArray(["dig"]),"exit":Vector2(130,-118),"style":"tunnel","concealed":true})
	put(Passage,"Sealed",Vector2(328,92),{"look":"door","accepts":PackedStringArray(["seep"]),"exit":Vector2(44,0),"style":"seep"})
	mech("Coil",Vector2(470,88),"coil",["power"])
	door("Out",["Coil"],Vector2(431,140))
	mech("Bell",Vector2(400,82),"chime",["any"],{"reward":5})
	# B: show the marks, wake both receptors, walk the veil.
	begin("SequenceB",cell(20),"B  Moth, Hyppoe, Ghost")
	pen(230,200)
	terrain("Veil","veil",Rect2(244,116,172,24),{"revealed_by":paths(["Storm","Weave"])})
	mech("Marks",Vector2(110,200),"marks",["reveal"],{"concealed":true})
	mech("Storm",Vector2(210,205),"basin",["element"],{"element":"l","requires":paths(["Marks"])})
	mech("Weave",Vector2(450,205),"basin",["element"],{"element":"a","requires":paths(["Marks"])})
	mech("Bell",Vector2(330,88),"chime",["any"],{"reward":5})
	# C: shift the block, send the rabbit, fly the gap.
	begin("SequenceC",cell(22),"C  Brick, Magician, Pigeon")
	terrain("Cage","fence",Rect2(40,30,150,14))
	terrain("CageL","fence",Rect2(40,44,14,96))
	terrain("CageR","fence",Rect2(176,44,14,96))
	terrain("CageF","fence",Rect2(54,126,122,14))
	put(Movable,"Block",Vector2(115,172),{"look":"block","accepts":PackedStringArray(["push"]),"track":Vector2(90,0)})
	mech("Lever",Vector2(115,96),"lever",["summon"],{"requires":paths(["Block"])})
	pen(300,200)
	front(300,200,46)
	door("Gate",["Lever"],Vector2(400,140))
	terrain("Chasm","gap",Rect2(314,92,172,34))
	mech("Bell",Vector2(440,72),"chime",["any"],{"reward":5})
	put(Passage,"Plank",Vector2(350,76),{"look":"plankway","accepts":PackedStringArray(),"exit":Vector2(0,92),"style":"drop"})

func _initialize():
	root_node = Node2D.new()
	root_node.name = "Stations"
	root_node.y_sort_enabled = true
	for i in Data.HEROES.size():build(i,Data.HEROES[i])
	begin("Post",cell(17),"R  Reset post")
	mech("Reset",Vector2(150,130),"reset",["any"])
	sequences()
	var scene := PackedScene.new()
	print("pack ",scene.pack(root_node))
	print("save ",ResourceSaver.save(scene,"res://scenes/world/proving_stations.tscn"))
	root_node.free()
	quit()
