extends "res://tests/play.gd"
var w
func at(point):
	w = game.current
	w.player.position = point
	w.player.stride = Vector2.ZERO
	w.player.velocity = Vector2.ZERO
	w.player.get_node("Camera").reset_smoothing()
	await frames(6)
func snap(id):
	if id in ["kettle","hollow","roots","fork","square","entrance","inn","shop","workshop","library"]:await frames(43)
	await shot("region/"+id)
func inspect_site(id,photo=false):
	var site = w.sites[id]
	await at(site.position+Vector2(0,35))
	check(w.focus==site,"focus "+id)
	await tap(KEY_E,9)
	check(w.bubble.active,"bubble "+id)
	if w.bubble.active:
		await tap(KEY_ENTER,5)
		if photo:await snap(id+"-talk")
		await tap(KEY_ESCAPE,12)
func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	capture = DisplayServer.get_name()!="headless"
	await frames(40)
	game.go("woods",0)
	await frames(55)
	w = game.current
	await at(Vector2(621,104))
	await snap("arrival")
	for row in [["trail",547,-374],["fork",611,-1045],["combat",1209,-820],["caps",-367,-1084],["hollow",-291,-456],["pond",1272,-556],["entrance",1701,-1148],["square",2108,-1318],["well",2542,-1060],["roots",326,-1998]]:
		await at(Vector2(row[1],row[2]))
		if row[0]=="combat":w.duration = 0
		await snap(row[0])
	check(w.focus and w.focus.key=="roots","Roots entrance reachable")
	await inspect_site("pip",true)
	await inspect_site("wick",true)
	await inspect_site("moth")
	await inspect_site("stopper")
	await at(Vector2(10,-753))
	await tap(KEY_E)
	check(w.memory.flags.has("cut"),"shortcut")
	check(game.get_node("Maps/Atlas").pins.has("cut"),"charted cut")
	for id in ["large","small","medium","large"]:
		await at(w.sites[id].position+Vector2(0,31))
		await tap(KEY_E)
	check(w.memory.flags.has("rain"),"song")
	await inspect_site("hidden")
	await inspect_site("cave")
	await inspect_site("vista")
	await inspect_site("well")
	await at(Vector2(1240,-559))
	key(KEY_D,true)
	await frames(108)
	key(KEY_D,false)
	check(w.player.position.x<1280,"paper blocked")
	var buildings = w.Places.DESTINATIONS
	for id in buildings:
		var here = buildings[id]+Vector2(0,42)
		await at(here)
		w.duration = 0
		await snap(id)
		await tap(KEY_E,51)
		w = game.current
		check(w.inside==id,"door "+id)
		await snap(id+"-inside")
		match id:
			"kettle":
				await inspect_site("cham",true)
				await inspect_site("thimble",true)
				check(w.memory.flags.has("patched"),"repair")
			"shop":
				await inspect_site("heel",true)
				await inspect_site("jam")
			"workshop":
				await inspect_site("brass",true)
				await inspect_site("machine")
			"inn":
				await at(w.sites.switch.position+Vector2(0,35))
				await tap(KEY_E,50)
				w = game.current
				check(w.index==1,"switch")
				check(game.get_node("Maps/Atlas").marker=="puddle","inn marker")
			"library":
				await inspect_site("folio",true)
				for k in ["book1","book2","book3"]:await inspect_site(k)
		await at(Vector2(0,1706))
		await tap(KEY_E,50)
		w = game.current
		check(not w.indoors and w.player.position.distance_to(here)<4,"exit "+id)
	check(w.memory.flags.size()>=4,"memory")
	await inspect_site("wick")
	check(w.sites.wick.story.has(w.Lives.CAST.wick[4]),"specific dialogue")
	await at(Vector2(1240,-559))
	key(KEY_D,true)
	await frames(76)
	check(w.player.shallow and w.player.get_node("Actor").current.visible,"liquid")
	await snap("shallows")
	await frames(77)
	key(KEY_D,false)
	await frames(8)
	check(w.player.position.x>1458,"island")
	await snap("island")
	await inspect_site("rim",true)
	print("NODES ",get_node_count()," objects ",Performance.get_monitor(Performance.OBJECT_COUNT))
	game.queue_free()
	await frames(5)
	var until := Time.get_ticks_msec()+360
	while Time.get_ticks_msec()<until:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "EXPLORE PASS")
	quit(int(failed))
