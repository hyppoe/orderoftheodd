extends RefCounted
const DESTINATIONS = {
	"kettle":Vector2(-310,-514),"inn":Vector2(2170,-1036),
	"library":Vector2(2260,-1836),"shop":Vector2(2500,-1410),"workshop":Vector2(1926,-1550)
}
const TITLES = {"kettle":"Teapot Hollow","shop":"The Odd Shop","library":"Library","inn":"The Inn","workshop":"Workshop"}
const ROOMS = {
	"kettle":[["cham",207,196],["thimble",436,215],["blanket","bed",135,250],["stool","seat",477,265],["lamp","lamp",524,190]],
	"library":[["folio",352,198],["book1","journal",166,220],["book2","journal",277,176],["book3","journal",463,249],["shelf","shelf",505,174],["shelf","shelf",117,174]],
	"inn":[["switch","bed",178,213],["ledger","journal",450,207],["seat","seat",494,264],["lamp","lamp",122,253]],
	"shop":[["heel",320,201],["jam","jar",171,227],["flask","flask",446,217],["shelf","shelf",499,179],["bottle","bottle",101,175]],
	"workshop":[["brass",252,190],["machine","junk",421,206],["plan","map",151,214],["junk","junk",529,253],["lamp","lamp",92,189]]
}
const LANDMARKS = {
	"Overgrown Trail":Vector2(550,-330),"Crooked Crossroads":Vector2(610,-1050),
	"Mushroom Grove":Vector2(-390,-1100),"Forgotten Pond":Vector2(1305,-565),
	"Teapot Hollow":Vector2(-310,-480),"Nowhere":Vector2(1750,-1220),
	"Rotten Roots":Vector2(322,-2010)
}
const HOSTILES = [["grub",722,-706,"trail_grub"],["spore",-515,-800,"grove_spore"],["grub",-412,-1424,"north_grub"],
	["stump",466,-1605,"ridge_stump"],["spore",295,-1646,"ridge_spore"],["grub",1240,-836,"pond_grub"],["spore",1325,-871,"pond_spore"]]
const OBJECTS = [
	["fork","cross",609,-1104,42],["spoon","spoon",227,-563,22],
	["stopper","stopper",190,-480,0],["cave","cave",-717,-859,88],
	["vista","map",1070,-1490,46],["closed","cave",-252,-1822,94],
	["roots","roots",322,-2059,230],["rim","key",1520,-570,26],
	["shore","notice",1220,-590,44],["hint","journal",-529,-1132,41],
	["small","smallcap",-426,-1140,32],["medium","bellcap",-244,-1119,35],["large","toad",-334,-1197,39],
	["hidden","journal",-337,-1320,32],["notice","notice",1980,-1355,73],
	["bell","bell",2110,-1395,106],["well","well",2594,-1100,100],
	["empty","empty",2478,-1775,159],["shut","empty",1886,-1004,152],
	["portrait","map",2467,-1695,39],["arch","arch",1724,-1194,0],
	["bench","bench",2270,-1323,97],["seat","seat",2290,-1193,46],
	["bench","bench",2040,-1148,88]
]
static func outdoors(w):
	var ground := Sprite2D.new()
	ground.texture = preload("res://assets/illustrated/region.png")
	ground.centered = false
	ground.position = Vector2(-900,-2400)
	ground.z_index = -2
	w.add_child(ground)
	for row in preload("res://resources/region/terrain.gd").TREES:
		var pt := Vector2(row[0],row[1])
		if absi(row[0]-612)<118 and row[1]>-130:continue
		w.plant("oak"+str(row[2]),pt,Vector2(68,39))
		if row[0]%3==0:w.plant("patch0",pt+Vector2(28,12))
	for wall in [[-834,-1200,108,2400],[3120,-1200,214,2400],[1150,-2340,4100,170],[-201,0,1480,55],[1950,0,2480,55]]:
		w.obstacle(Vector2(wall[0],wall[1]),Vector2(wall[2],wall[3]))
	for id in DESTINATIONS:
		w.add_site(id,id,DESTINATIONS[id],179 if id!="kettle" else 210,1.0,72)
	for row in OBJECTS:
		w.add_site(row[0],row[1],Vector2(row[2],row[3]),row[4])
	for at in [Vector2(1682,-1198),Vector2(1767,-1198)]:w.obstacle(at,Vector2(13,16))
	for row in [["pip",-539,-1020],["wick",2041,-1267],["moth",2166,-1254]]:
		w.add_site(row[0],row[0],Vector2(row[1],row[2]))
	for row in [["branch",545,-298],["branch",652,-736],["bush",869,-466],["bush",105,-844],["bush",-596,-816],["bush",1056,-1328],["spoon",-163,-451],["key",661,-206],["branch",378,-1860],["bush",1837,-988],["branch",1261,-728]]:
		w.add_site("",row[0],Vector2(row[1],row[2]),45 if row[0]=="branch" else 0)
	for row in [[-638,-1098,1.2],[-581,-1260,1.4],[-185,-1205,1.2],[-124,-1004,.84],[-366,-978,.75],[-551,-953,.67],[-600,-784,.68],[-300,-716,1.2]]:
		w.add_site("","cap",Vector2(row[0],row[1]),30,row[2])
	for i in 19:
		var turn := i*TAU/19
		var pt := Vector2(1520+cos(turn)*266,-565+sin(turn)*170)
		if absf(pt.y+565)>52:w.add_site("","reed",pt,0,w.rng.randf_range(.6,1.4))
	for at in [Vector2(-429,-490),Vector2(-122,-535),Vector2(1830,-1330),Vector2(1920,-1161),Vector2(2460,-1194),Vector2(2200,-1635),Vector2(2360,-1600),Vector2(2646,-1441),Vector2(2050,-1823)]:
		w.add_site("","lamp",at,15)
	for i in 65:
		var pt := Vector2(w.rng.randi_range(1780,2670),w.rng.randi_range(-1850,-965))
		if pt.distance_to(Vector2(2110,-1300))<146 or DESTINATIONS.values().any(func(door):return door.distance_to(pt)<100):continue
		w.plant("patch1" if i%3 else "patch3",pt)
	for i in 35:
		var pt := Vector2(w.rng.randi_range(-591,-138),w.rng.randi_range(-1245,-939))
		if pt.distance_to(Vector2(-342,-1137))>123 and pt.distance_to(Vector2(-529,-1132))>56 and pt.distance_to(Vector2(-539,-1020))>60:w.plant("patch0",pt)
	for i in 24:
		var pt := Vector2(w.rng.randi_range(390,818),w.rng.randi_range(-865,-125))
		w.plant("patch3",pt)
	w.add_site("barrier","bush",Vector2(-337,-1246),0)
	w.add_site("cut","bush",Vector2(10,-783),0)
	w.add_site("window","bush",Vector2(1071,-1360),0)
	for i in [-1,1]:
		w.obstacle(Vector2(-337+i*97,-1295),Vector2(66,109))
		w.add_site("","bush",Vector2(-337+i*99,-1270))
		w.add_site("","bush",Vector2(-337+i*97,-1325))
	w.add_site("","bush",Vector2(-337,-1379))
	w.obstacle(Vector2(-337,-1388),Vector2(205,34))
	water(w)
	for row in HOSTILES:
		var enemy = preload("res://scenes/combat/enemy.tscn").instantiate()
		w.get_node("Depth").add_child(enemy)
		enemy.setup(w,row[0],Vector2(row[1],row[2]))
		enemy.reward_id = row[3]
		w.enemies.append(enemy)

static func water(w):
	# Deep water always blocks. The shallow western notch opens for Puddle.
	for i in 16:
		var y := -150+i*20
		var x := 250*sqrt(1-pow(y/165.0,2))
		var reach := 0.0
		if w.index==1 and abs(y)<64:
			reach = x+66 if abs(y)<40 else 128
		if reach==128:
			w.obstacle(Vector2(1520-(x+64)*.5,-565+y),Vector2(x-64,20))
			reach = x+64
		w.obstacle(Vector2(1520+reach*.5,-565+y),Vector2(2*x-reach,20))

static func interior(w,id):
	var center := Vector2(0,1600)
	var room := Sprite2D.new()
	room.scale = Vector2.ONE*.5
	room.texture = load("res://assets/illustrated/room_"+id+".png")
	room.position = center
	room.z_index = -1
	w.add_child(room)
	# Hand-drawn window and rug laid over the older rounded ones; floorboards remain.
	var redraw := Sprite2D.new()
	redraw.scale = room.scale
	redraw.texture = load("res://assets/illustrated/over_"+id+".svg")
	redraw.position = center
	redraw.z_index = -1
	w.add_child(redraw)
	for wall in [[0,-52,540,22],[0,156,540,24],[-273,54,27,224],[273,54,27,224]]:
		w.obstacle(center+Vector2(wall[0],wall[1]),Vector2(wall[2],wall[3]))
	for row in ROOMS[id]:
		var npc: bool = row.size()==3
		var point := Vector2(row[-2]-320,row[-1]+1420)
		w.add_site(row[0],row[0] if npc else row[1],point,0 if npc else 47)
	w.add_site("leave","",Vector2(0,1729))
