extends "res://tests/tree007d.gd"
# The Abilities build screen: slots, library, equipping by click, refusal, drag and drop, and captures.

func find(kind: String,pred: Callable) -> Vector2:
	for b in game.journal.buttons:
		if b[1][0]==kind and pred.call(b[1]):return b[0].get_center()
	return Vector2(-1,-1)

func click(at: Vector2):
	move(at,Vector2.ZERO)
	await frames(2)
	mouse(MOUSE_BUTTON_LEFT,at,true)
	await frames(1)
	mouse(MOUSE_BUTTON_LEFT,at,false)
	await frames(3)

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/007e/build"))
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/007e-build-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	var s = game.progression
	for id in ["rat","puddle","mole","clown","brick","zombie","magician","pigeon","moth"]:s.unlock(id,true)
	for id in ["nobody","rat","puddle","mole","clown"]:s.mp[id] = 450
	s.mp.nobody = 1000
	s.mp.brick = 100
	game.go("woods",0)
	await frames(50)
	await tap(KEY_P,30)
	var j = game.journal
	j.tab = 2
	j.hero_index = Data.HEROES.find("rat")
	await frames(20)
	await shot("007e/build/overview")
	# Selecting a slot highlights what can go there.
	var q := find("slot",func(a): return a[1]=="active" and a[2]==1)
	check(q.x>0,"specials slot is offered")
	await click(q)
	check(j.choose_slot==1,"clicking a slot selects it")
	await shot("007e/build/slot-selected")
	var item := find("equip",func(a): return Data.ABILITIES[a[1]][1]=="nobody" or true)
	check(item.x>0,"library offers abilities")
	await click(item)
	var after: Dictionary = s.loadout("rat")
	check(after.active[1]!="" and j.choose_slot<0,"clicking an ability equips it")
	await shot("007e/build/equipped")
	# A locked ability explains itself.
	var lock := find("locked",func(a): return Data.ABILITIES[a[1]][2]>0 and not s.eligible("rat",a[1]))
	if lock.x>0:
		await click(lock)
		check(j.message_time>0,"locked abilities explain why")
		await shot("007e/build/locked")
	# Drag from the library onto a slot.
	var f := find("slot",func(a): return a[1]=="active" and a[2]==2)
	var ready := find("equip",func(a): return not (a[1] in s.loadout("rat").active))
	if f.x>0 and ready.x>0:
		var id: String = ""
		for b in j.buttons:
			if b[0].has_point(ready):id = b[1][1]
		move(ready,Vector2.ZERO)
		await frames(2)
		mouse(MOUSE_BUTTON_LEFT,ready,true)
		move(ready+Vector2(20,0),Vector2(20,0))
		move(f,Vector2(20,0))
		await frames(2)
		await shot("007e/build/dragging")
		mouse(MOUSE_BUTTON_LEFT,f,false)
		await frames(4)
		check(s.loadout("rat").active[2]==id,"dragging onto a slot equips")
	# Switching builds keeps its own loadout.
	var before: Array = s.loadout("rat").active.duplicate()
	await click(find("build",func(a): return a[1]==1))
	check(s.selected.rat==1,"build tab switches the loadout")
	await shot("007e/build/build2")
	await click(find("build",func(a): return a[1]==0))
	check(s.loadout("rat").active==before,"first build is unchanged")
	j.filter_kind = "passive"
	j.list_page = 0
	await frames(10)
	await shot("007e/build/passives")
	j.hero_index = Data.HEROES.find("hyppoe")
	j.filter_kind = "active"
	await frames(10)
	await shot("007e/build/hyppoe")
	print("BUILD 007E ","FAIL" if failed else "PASS")
	quit(int(failed))
