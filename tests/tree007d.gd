extends "res://tests/kits007b.gd"
# The Odd tree: spacing, cursor-centred zoom, panning without selecting,
# selection states, and captures at several zoom levels.

func mouse(button: int,at: Vector2,down: bool):
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = down
	e.position = at
	game.journal._input(e)

func move(at: Vector2,relative: Vector2):
	var e := InputEventMouseMotion.new()
	e.position = at
	e.relative = relative
	game.journal._input(e)

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007d/tree"))
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007d-tree-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	var s = game.progression
	for id in ["rat","puddle","mole","clown","brick","zombie","magician"]:s.unlock(id,true)
	for id in ["nobody","rat","puddle","mole","clown"]:s.mp[id] = 450
	s.mp.nobody = 1000
	s.mp.brick = 100
	game.go("woods",0)
	await frames(50)
	await tap(KEY_P,30)
	var j = game.journal
	var view = j.view
	check(j.visible and view.visible,"tree opens")
	var nearest := INF
	for a in Data.ROSTER_TREE:
		for b in Data.ROSTER_TREE:
			if a!=b:nearest = minf(nearest,Data.ROSTER_TREE[a].at.distance_to(Data.ROSTER_TREE[b].at))
	check(nearest>view.RADIUS*3.5,"nodes are generously spaced")
	check(view.screen(view.point("nobody")).distance_to(view.size*.5)<3,"opens on the current guest")
	await shot("007d/tree/near")
	# Cursor-centred zoom keeps the point under the pointer still.
	var at: Vector2 = j.CHART.position+Vector2(120,70)
	var under: Vector2 = view.world(at-j.CHART.position)
	mouse(MOUSE_BUTTON_WHEEL_DOWN,at,true)
	mouse(MOUSE_BUTTON_WHEEL_DOWN,at,true)
	await frames(40)
	check(view.zoom<view.DEFAULT and view.world(at-j.CHART.position).distance_to(under)<2.0,"zoom holds the pointer's spot")
	await shot("007d/tree/middle")
	# A drag that starts on a node pans and does not select it.
	view.look_at_node("rat",true)
	var chosen: String = j.node_id
	var start: Vector2 = j.CHART.position+view.screen(view.point("rat"))
	var before: Vector2 = view.focus
	mouse(MOUSE_BUTTON_LEFT,start,true)
	move(start+Vector2(30,12),Vector2(30,12))
	move(start+Vector2(60,24),Vector2(30,12))
	mouse(MOUSE_BUTTON_LEFT,start+Vector2(60,24),false)
	await frames(5)
	check(view.focus.distance_to(before)>20 and j.node_id==chosen,"panning never selects")
	view.look_at_node("rat",true)
	start = j.CHART.position+view.screen(view.point("rat"))
	mouse(MOUSE_BUTTON_LEFT,start,true)
	mouse(MOUSE_BUTTON_LEFT,start,false)
	await frames(30)
	check(j.node_id=="rat","a still click selects")
	check(s.node_state("rat")=="Unlocked" and s.node_state("pigeon")=="Available" and s.node_state("dj")=="Locked","three states")
	view.zoom_goal = view.DEFAULT
	view.look_at_node("pigeon",true)
	j.node_id = "pigeon"
	await frames(20)
	await shot("007d/tree/available")
	await tap(KEY_V,45)
	for id in Data.ROSTER_TREE:
		check(Rect2(Vector2.ZERO,view.size).has_point(view.screen(view.point(id))),"overview holds "+id)
	await shot("007d/tree/overview")
	for i in 20:mouse(MOUSE_BUTTON_WHEEL_UP,at,true)
	await frames(30)
	check(absf(view.zoom-view.NEAR)<.02,"zoom is bounded near")
	await shot("007d/tree/closeup")
	await tap(KEY_DOWN,5)
	await tap(KEY_DOWN,30)
	check(view.screen(view.point(j.node_id)).distance_to(view.size*.5)<view.size.length()*.5,"keyboard selection is followed")
	j.hero_index = Data.HEROES.find("hyppoe")
	s.discover_spell("ff","Inferno")
	s.discover_spell("wa","Healing Rain")
	j.tab = 2
	j.spellbook = true
	await frames(5)
	await shot("007d/tree/spellbook")
	j.tab = 1
	j.hero_index = Data.HEROES.find("necromancer")
	j.list_page = 0
	await frames(5)
	await shot("007d/tree/mastery")
	await tap(KEY_ESCAPE,30)
	check(not j.visible,"journal closes")
	game.queue_free()
	await frames(10)
	print("TREE 007D FAIL" if failed else "TREE 007D PASS")
	quit(int(failed))
