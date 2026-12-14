extends "res://scripts/world/combat_field.gd"
const SPAWNS = [["dummy",325,346],["grub",656,338],["spore",1090,357],["stump",1520,363],
	["grub",1870,330],["spore",2056,337],["stump",1982,428]]

func setup(_screen,roster,selected,settings):
	index = selected
	prefs = settings
	training = true
	gate = Vector2(121,374)
	add_child(audio)
	rng.seed = 567
	var east := Sprite2D.new()
	east.texture = $Ground.texture
	east.centered = false
	east.flip_h = true
	east.position.x = 2240
	$Ground.add_child(east)
	for x in [41,2200]:obstacle(Vector2(x,360),Vector2(100,720))
	for y in [88,635]:obstacle(Vector2(1120,y),Vector2(2240,100))
	for x in range(0,2320,83):
		for y in [74,185,658,760]:
			plant("oak"+str(rng.randi()%4),Vector2(x,y+rng.randi_range(-23,16)))
		for y in [202,571]:
			plant("patch"+str([0,1,3][rng.randi()%3]),Vector2(x,y+rng.randi_range(-23,16)))
	for x in [20,2220]:
		for y in range(236,705,91):plant("oak3",Vector2(x,y))
	for x in [425,866,1304,1732]:
		plant("oak1",Vector2(x,253),Vector2(46,23))
		plant("patch2",Vector2(x+27,480),Vector2(62,21))
		plant("patch0",Vector2(x-35,257))
		plant("oak0",Vector2(x-46,585),Vector2(42,20))
		var mug := Sprite2D.new()
		mug.texture = preload("res://assets/combat/cup.png")
		mug.offset.y = -28
		mug.position = Vector2(x-24,486)
		$Depth.add_child(mug)
		obstacle(mug.position,Vector2(34,16))
		shadow(mug.position,24)
	player.position = Vector2(208,375)
	player.collision_mask = 6
	player.setup(roster[index])
	player.fighter = preload("res://scripts/combat/fighter.gd").new()
	player.add_child(player.fighter)
	player.fighter.setup(self,player.profile.kit,true,player.profile.radius)
	player.fighter.health.defeated.connect(fall)
	$Depth/Player/Camera.limit_right = 2240
	$Depth/Player/Camera.reset_smoothing()
	for spawn in SPAWNS:
		var enemy = preload("res://scenes/combat/enemy.tscn").instantiate()
		$Depth.add_child(enemy)
		enemy.setup(self,spawn[0],Vector2(spawn[1],spawn[2]))
	trail()
