extends "res://tests/battle.gd"
var atlas
var w
var visit
var captured := {}
var hero
const U = Vector2.UP
const D = Vector2.DOWN
const L = Vector2.LEFT
const R = Vector2.RIGHT
func snap(label):
	if captured.has(label+str(hero)):return
	captured[label+str(hero)] = true
	if hero==0 or label in ["woods","town","nest","hall"]:await shot("roots/"+label+str(hero))

func enter():
	await place(322,-2002)
	await frames(43)
	await snap("mouth")
	await tap(KEY_E,26)
	await snap("descend")
	await frames(55)
	w = game.current
	visit = game.prefs.visit
	check(w.dungeon and visit.current=="hall","enter")
	check(visit.states.size()==1 and atlas.sheet.plotted==["hall"],"no map spoilers")
	await snap("hall")
	await tap(KEY_ESCAPE)
	await tap(KEY_E)
	check(w.confirm_exit and w.to_title,"title warning")
	await tap(KEY_ESCAPE)

func door(dir,id):
	w = game.current
	var pt = w.doors[dir]-dir*29
	await place(pt.x,pt.y)
	await tap(KEY_E,44)
	w = game.current
	check(visit.current==id and w.template==visit.rooms[id],"travel "+id)
	check(w.player.position.distance_to(w.doors[-dir]+dir*49)<4,"spawn "+id)
	check(atlas.sheet.plotted.has(id),"mapping "+id)
	await snap(id)
	if id=="tin" and w.state()=="available":
		await tap(KEY_M,15)
		await snap("reward-map")
		await tap(KEY_M,15)

func use(id):
	var pt = game.current.fixtures[id].position
	await place(pt.x,pt.y+42)
	await tap(KEY_E,7)

func fight():
	w = game.current
	check(w.barrier>.95 and w.state()=="active","barrier")
	var id = visit.current
	await tap(KEY_E)
	check(visit.current==id,"locked")
	var before = w.time
	await tap(KEY_M,16)
	await snap("combat-map")
	check(w.time-before<.06 and atlas.expanded,"pause battle")
	await tap(KEY_ESCAPE,17)
	for i in 32:
		if w.fighters.size()==1:break
		var f = w.fighters[1]
		if f.health.hp<=0:
			await frames(24)
			continue
		var pt = f.global_position
		await place(pt.x+(46 if pt.x<320 else -46),pt.y)
		aim_at(f.global_position-Vector2(0,17))
		await click(MOUSE_BUTTON_LEFT)
		await frames(21)
	await frames(55)
	check(w.barrier==0 and w.state()=="cleared","won "+id)
	print("cleared ",id," HP ",w.player.fighter.health.hp)
	await snap(id+"-clear")

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.prefs.archive_roots = true
	capture = DisplayServer.get_name()!="headless"
	await frames(54)
	atlas = game.get_node("Maps/Atlas")
	game.go("settings",0)
	await frames(45)
	for j in 5:await tap(KEY_DOWN)
	await tap(KEY_RIGHT)
	await tap(KEY_DOWN)
	await tap(KEY_RIGHT)
	await tap(KEY_DOWN)
	await tap(KEY_RIGHT)
	await tap(KEY_DOWN)
	await tap(KEY_RIGHT)
	check(not game.prefs.mini and game.prefs.small==2 and game.prefs.paper==10 and game.prefs.still,"map settings")
	await shot("roots/settings")
	for i in 2:
		hero = i
		game.go("woods",i)
		await frames(50)
		w = game.current
		if not i:
			check(not atlas.visible,"hide minimap")
			game.prefs.mini = true
			await frames(3)
			check(atlas.visible and atlas.rect.size.x==164,"large")
			await tap(KEY_M)
			check(atlas.phase==1,"reduced")
			await tap(KEY_M)
			game.prefs.small = 1
			game.prefs.still = false
		check(atlas.marker==("puddle" if i else "nobody"),"marker")
		key(KEY_W,true)
		await frames(30)
		key(KEY_W,false)
		await frames(12)
		check(atlas.sheet.at.distance_to(w.player.position)<2,"tracking")
		await snap("woods")
		var mem = game.prefs.memory
		if not i:
			check(mem.fog.get_pixel(203,65).a==1 and not atlas.pins.has("Rotten Roots"),"unknown")
			await tap(KEY_M,16)
			await snap("fog")
			await tap(KEY_M,16)
		for path in preload("res://resources/region/roads.gd").ROUTES:
			for pt in path:await place(pt[0],pt[1])
		await place(2108,-1318)
		await frames(29)
		w.duration = 0
		await frames(3)
		await snap("town")
		check(atlas.pins.has("inn") and atlas.here=="Nowhere","town")
		check(not atlas.pins.has("rain.diary"),"hidden lore")
		await tap(KEY_M,17)
		await tap(KEY_MINUS)
		await tap(KEY_MINUS)
		await tap(KEY_MINUS)
		key(KEY_A,true)
		key(KEY_S,true)
		await frames(10)
		key(KEY_S,false)
		await frames(15)
		key(KEY_A,false)
		await frames(3)
		check(atlas.pan.x<0 and atlas.zoom<1,"pan zoom")
		check(atlas.pins.inn[0]==w.sites.inn.position and mem.fog.get_pixel(203,65).a<.1,"surveyed site")
		await snap("region")
		await tap(KEY_C)
		check(atlas.pan==Vector2.ZERO,"center")
		if capture and i==0:
			await tap(KEY_F11,18)
			check(root.mode==Window.MODE_FULLSCREEN and Vector2(root.get_texture().get_image().get_size()).is_equal_approx(Vector2(640,360)*root.get_final_transform().get_scale()) and root.get_visible_rect().size.is_equal_approx(Vector2(640,360)),"fullscreen")
			await tap(KEY_F11,18)
		await tap(KEY_M,19)
		await enter()
		w.player.fighter.health.hp = 9
		w.player.fighter.cooldown.test = 5
		await door(U,"nest")
		check(w.player.fighter.health.hp==9 and w.player.fighter.cooldown.test>3,"carry")
		await fight()
		await door(R,"lamp")
		await use("lampstand")
		await frames(14)
		await tap(KEY_ENTER,6)
		check(w.bubble.active and not atlas.visible and w.player.fighter.health.hp==10,"lamp")
		await snap("rest")
		await tap(KEY_ESCAPE,20)
		check(not visit.discovered.has("lost"),"hidden passage")
		await door(D,"lost")
		await use("jar")
		check(w.bubble.active,"jar")
		await tap(KEY_ESCAPE,20)
		await door(U,"lamp")
		await door(U,"spores")
		await fight()
		await door(R,"tin")
		w.player.fighter.health.hp = 4
		await use("box")
		await frames(42)
		check(w.state()=="collected" and w.player.fighter.health.hp==10,"heal")
		await snap("biscuits")
		await door(L,"spores")
		w.player.fighter.health.hp = 8
		await door(R,"tin")
		await use("box")
		check(w.player.fighter.health.hp==8 and w.state()=="collected","no duplicate")
		await door(L,"spores")
		await door(L,"chimes")
		await use("bell1")
		check(visit.notes.is_empty(),"reset")
		await place(320,119)
		await tap(KEY_E)
		check(w.action=="locked" and visit.current=="chimes","north locked")
		for id in ["bell0","bell2","bell1"]:await use(id)
		await frames(24)
		check(w.state()=="solved" and w.barrier==0,"puzzle")
		await snap("solved")
		await door(U,"mill")
		await fight()
		await door(R,"gate")
		await tap(KEY_M,16)
		check(atlas.fit,"fit dungeon")
		await frames(3)
		await snap("dungeon")
		check(atlas.sheet.plotted.size()==9,"all rooms")
		await tap(KEY_M,16)
		await use("rake")
		check(w.bubble.active,"seal")
		await tap(KEY_ESCAPE,17)
		await door(L,"mill")
		await door(D,"chimes")
		await door(D,"nest")
		check(w.fighters.size()==1 and w.state()=="cleared","loop")
		await door(D,"hall")
		await place(320,287)
		await tap(KEY_E)
		check(w.confirm_exit,"confirm")
		await snap("leave")
		await tap(KEY_ESCAPE)
		check(not w.confirm_exit,"cancel")
		await tap(KEY_E)
		await tap(KEY_ENTER,50)
		check(game.pending=="surface" and game.prefs.visit==null and atlas.pins.has("inn"),"leave")
		await enter()
		await door(U,"nest")
		check(w.fighters.size()==4,"fresh")
		w.player.fighter.health.damage(100,Vector2.ZERO,0)
		await frames(109)
		w = game.current
		check(game.pending=="surface" and w.player.position.distance_to(w.sites.roots.position)<70 and w.player.fighter.health.hp==10 and mem.seen.has("Nowhere") and game.prefs.visit==null,"defeat")
	game.queue_free()
	await frames(4)
	for j in 35:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "ROOTS PASS")
	quit(int(failed))
