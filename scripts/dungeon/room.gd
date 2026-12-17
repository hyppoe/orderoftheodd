extends "res://scripts/world/combat_field.gd"
const Run = preload("res://scripts/dungeon/run.gd")
const Bestiary = preload("res://resources/world/bestiary.gd")
var visit
var template
var fixtures := {}
var doors := {}
var action := ""
var direction := Vector2.ZERO
var message := ""
var duration := 0.0
var confirm_exit := false
var to_title := false
var barrier := 0.0
var opening := 0.0
var sound
var boss
var modal := ""
var panel_closing := 0.0
var modal_input_time := 0.0
var panel
var choices := []
var selected_choice := 0
var intro_time := 0.0
var wave_wait := 0.0
var root_clock := 0.0
var room_damage := false
var root_mark := Vector2.ZERO
var dungeon_id := "rotten_roots"
var theme := ""
var style: Dictionary
var climate
const ROOT_WARNING := .95
const ROOT_RADIUS := 29.0

func running() -> bool:
	return visit is Run

func plain(kind: String) -> bool:
	return kind in ["grub","spore","stump"]

func setup(_screen,roster,selected,settings):
	dungeon = true
	wild = true
	indoors = true
	index = selected
	prefs = settings
	sound = get_parent().underground
	visit = prefs.visit
	template = visit.enter()
	if running():dungeon_id = visit.dungeon
	theme = Run.Wilds.THEMES.get(dungeon_id,"")
	style = Run.Dungeons.STYLE[dungeon_id]
	barrier = 1.0 if state() in ["active","incomplete"] else 0.0
	if theme!="":
		$Ground.scale = Vector2.ONE
		$Ground.texture = load("res://assets/dens/"+template.art+".svg")
	else:
		$Ground.scale = Vector2.ONE*.5
		var folder = "res://assets/illustrated/roots_" if template.art in ["garden","box","accountant"] else "res://assets/roots/"
		$Ground.texture = load(folder+template.art+".svg")
		if folder.ends_with("roots_"):$Ground.scale = Vector2.ONE/3
	$Overlay/Leaves.hide()
	add_child(audio)
	var bounds: Rect2 = template.bounds
	for dir in template.ports:
		var offset: Vector2 = dir*(bounds.size*.5+Vector2.ONE*20)
		obstacle(bounds.get_center()+offset,Vector2(40,template.size.y) if dir.x else Vector2(template.size.x,40))
		if visit.edges[visit.current].has(dir):
			doors[dir] = template.ports[dir]
	player.position = template.ports[-visit.direction]+visit.direction*49
	player.setup(roster[index])
	player.get_node("Actor").facing = visit.direction
	player.fighter = preload("res://scripts/combat/fighter.gd").new()
	player.add_child(player.fighter)
	player.fighter.setup(self,player.profile.kit,true,player.profile.radius)
	player.fighter.health.defeated.connect(fall)
	visit.restore(player.fighter)
	if running():
		player.fighter.health.hurt.connect(func(amount,_impulse):
			if amount>0:
				visit.damage_taken = true
				room_damage = true)
		root_clock = visit.tuning().pulse
		visit.capture_entry(player.fighter)
		visit.commit(prefs.progression,prefs.memory)
		if visit.current=="lost" and theme=="":visit.stage("achievement","secret.roots")
	var camera = player.get_node("Camera")
	camera.limit_right = template.size.x
	camera.limit_bottom = template.size.y
	camera.reset_smoothing()
	for row in template.props:
		var item = preload("res://scripts/dungeon/fixture.gd").new()
		$Depth.add_child(item)
		item.setup(row)
		if item.key not in ["shelfroot","planter","capstool"]:fixtures[item.key] = item
		obstacle(item.position-Vector2(0,10),Vector2(52,20))
		if item.key=="box" and state()=="collected":item.texture = preload("res://assets/roots/open.svg")
	if template.type=="boss":
		var ruler: String = {"":"gardener","conservatory":"mother_bloom","mushrooms":"spore_king"}[theme]
		boss = load("res://scripts/dungeon/%s.gd" % ruler).new()
		$Depth.add_child(boss)
		boss.setup(self)
		if not prefs.memory.seen.has(style.met):
			boss.story = style.story.duplicate()
			bubble.open(boss,prefs,preload("res://resources/dungeon/gardener_voice.tres"))
			open_modal("intro")
			intro_time = 4.6
		elif state()=="cleared":
			boss.queue_free()
			boss = null
		else:boss.begin()
	elif state()=="active":
		spawn_wave(template.wave)
	elif state()=="incomplete":
		barrier = 1
		if theme!="":announce(Run.Wilds.HINTS[dungeon_id],4.0)
	elif template.type=="entrance" and visit.states.size()==1:
		announce(Run.Dungeons.NAMES[dungeon_id],2.6)
	elif running():
		announce(template.title,1.65)
	var scenery = preload("res://scripts/dungeon/air.gd").new()
	scenery.room = self
	add_child(scenery)
	hud = preload("res://scripts/menus/field.gd").new()
	hud.room = self
	$Overlay.add_child(hud)
	var caption = preload("res://scripts/dungeon/caption.gd").new()
	caption.room = self
	$Overlay.add_child(caption)
	if theme!="" and template.type in ["combat","hard","boss"]:
		climate = preload("res://scripts/dungeon/climate.gd").new()
		$Depth.add_child(climate)
		climate.setup(self,theme)
	if running():
		panel = preload("res://scripts/dungeon/run_panel.gd").new()
		panel.room = self
		$Overlay.add_child(panel)
		$Overlay.move_child(bubble,-1)
	pause = preload("res://scripts/menus/pause.gd").new()
	pause.room = self
	$Overlay.add_child(pause)

func state():
	return visit.states[visit.current]

func announce(s,seconds=2.0):
	message = s
	duration = seconds

func respawn():
	if running():
		visit.finish("defeat")
		open_modal("summary")
		return
	prefs.visit = null
	navigate.emit("surface",index)

func _process(dt):
	modal_input_time = maxf(0,modal_input_time-dt)
	if panel_closing>0:
		panel_closing = maxf(0,panel_closing-dt)
		if panel_closing<=0 and modal.is_empty():$Depth.process_mode = PROCESS_MODE_INHERIT
		return
	if confirm_exit or departing:return
	if modal=="intro":
		intro_time -= dt
		if intro_time<=0 or not bubble.active:skip_intro()
		return
	if not modal.is_empty():return
	super(dt)
	if stopped or defeat>0 or not modal.is_empty():return
	if running():
		visit.seconds += dt
		visit.health_now = player.fighter.health.hp
		pressure(dt)
	duration -= dt
	if state()=="active" and not boss and fighters.size()==1:
		if running() and visit.wave_index+1<template.waves.size():
			wave_wait += dt
			if wave_wait<.8*visit.tuning().tempo:return
			visit.wave_index += 1
			wave_wait = 0
			announce(style.more)
			spawn_wave(template.waves[visit.wave_index])
			return
		visit.states[visit.current] = "cleared"
		if running():
			visit.stage("event","room")
			if not room_damage:visit.stage("event","clean_room")
			if template.type=="hard":visit.stage("event","hard_room")
		sound.cue("clear")
		announce(style.cleared)
		if hazards:hazards.clear()
		for p in doors.values():spark(p,p.direction_to(Vector2(320,200)),false)
		if running():
			draft("battle")
			return
	barrier = move_toward(barrier,1 if state() in ["active","incomplete"] else 0,dt*2.7)
	action = ""
	direction = Vector2.ZERO
	if opening>0:
		player.locked = true
		opening -= dt
		fixtures.box.rotation = .075*sin(time*42) if prefs.waves else 0.0
		if opening<=0:
			fixtures.box.rotation = 0
			fixtures.box.texture = preload("res://assets/roots/open.svg")
			announce(visit.collect(player.fighter),3)
			sound.cue("prize")
			for dir in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:spark(fixtures.box.position-Vector2(0,66),dir,false)
		return
	for id in fixtures:
		var item = fixtures[id]
		var behind = player.position-item.position
		item.self_modulate.a = .45 if behind.y<0 and behind.y>-86 and absf(behind.x)<52 else 1.0
		if id in visit.notes:item.modulate = Color(1.6,1.44,.95)
		else:item.modulate = Color.WHITE
		if player.position.distance_to(item.position)<75 and state() not in ["collected","solved"]:
			action = id
	if bubble.active or state()=="active":return
	for dir in doors:
		if player.position.distance_to(doors[dir])>66:continue
		if fixtures.has(action) and player.position.distance_to(fixtures[action].position)<player.position.distance_to(doors[dir]):continue
		var edge = visit.edges[visit.current][dir]
		if not visit.known(edge) and player.position.distance_to(doors[dir])>36:continue
		direction = dir
		action = "exit"
		if visit.locked(edge):action = "locked"
		elif not visit.known(edge):action = "crack"
		elif edge.id=="outside":action = "surface"

func pressure(dt: float):
	var interval: float = visit.tuning().pulse
	if interval<=0 or boss or state()!="active" or fighters.size()<2:return
	root_clock -= dt
	if root_clock<=0:
		var foe = fighters[1]
		if root_mark.distance_to(player.position)<ROOT_RADIUS and foe.health.hp>0:
			foe.strike(player.fighter,{"id":"rising_root","damage":1,"push":90},root_mark.direction_to(player.position))
		spark(root_mark,Vector2.UP,false)
		root_clock = interval
	elif root_clock<=ROOT_WARNING and root_clock+dt>ROOT_WARNING:
		root_mark = player.position
		sound.cue("root_rise")

func _input(e):
	if departing or e.is_echo() or get_parent().get_node("Wipe").busy:return
	if running() and get_parent().active_slot>=0 and visit.outcome.is_empty():
		if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F5:
			if get_parent().suspend_run():
				departing = true
				navigate.emit("title",index)
			else:announce("Could not save. Try again.")
			get_viewport().set_input_as_handled()
			return
		if panel_closing<=0 and e.is_action_pressed("back") and modal.is_empty() and not confirm_exit and not bubble.active and defeat<=0 and opening<=0:
			open_modal("pause")
			get_viewport().set_input_as_handled()
			return
	if panel_closing>0 or defeat>0 or opening>0:return
	if not modal.is_empty():
		modal_input(e)
		return
	if running() and not stopped and not confirm_exit and not bubble.active and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_I:
		open_modal("inventory")
		return
	if confirm_exit:
		if e.is_action_pressed("back"):
			confirm_exit = false
			to_title = false
			$Depth.process_mode = PROCESS_MODE_INHERIT
		elif e.is_action_pressed("confirm"):
			if running():
				visit.finish("abandoned")
				confirm_exit = false
				open_modal("summary")
				return
			visit.remember(player.fighter)
			navigate.emit("title" if to_title else "surface",index)
		return
	if stopped and e.is_action_pressed("inspect"):
		stopped = false
		confirm_exit = true
		to_title = not running()
		return
	if stopped or bubble.active or not e.is_action_pressed("inspect"):
		super(e)
		return
	match action:
		"surface":
			confirm_exit = true
			$Depth.process_mode = PROCESS_MODE_DISABLED
		"locked":announce("From the smallest bell to the tallest")
		"exit","crack":
			if action=="crack":
				sound.cue("find")
				visit.secret = true
			else:sound.cue("wood")
			departing = true
			visit.remember(player.fighter)
			visit.current = visit.edges[visit.current][direction].id
			visit.direction = direction
			navigate.emit("dungeon",index)
		"box":
			if running() and template.type=="strange":
				if not visit.events.has(visit.current):open_modal("box")
				else:talk(["The Unhelpful Box","I have already been helpful. By accident."])
				return
			opening = .56
			sound.cue("wood")
		"sunvalve":
			if climate:climate.sun()
		"glowcap","glowcap2":
			if climate:climate.glow(fixtures[action].position)
		"bell0","bell1","bell2","valve0","valve1","valve2","cap0","cap1","cap2":
			if action!=template.order[visit.notes.size()]:
				visit.notes.clear()
				sound.cue("wood")
				announce({"":"A sour note. Start again.","conservatory":"The shutters snap shut. Start again.","mushrooms":"The chorus falls out of tune."}[theme])
			else:
				visit.notes.append(action)
				duration = 0
				if visit.notes.size()==template.order.size():
					visit.states[visit.current] = "solved"
					announce({"":"The north roots unwind","conservatory":"Daylight reaches the seed beds","mushrooms":"The colony takes up the tune"}[theme])
					sound.cue("bloom")
					if running():
						visit.stage("discovery",{"":"roots.choir","conservatory":"conservatory.shutters","mushrooms":"mushrooms.chorus"}[theme])
						draft("bells")
					elif doors.has(Vector2.UP):spark(doors[Vector2.UP],Vector2.DOWN,false)
				else:sound.cue(["low","mid"][mini(1,visit.notes.size()-1)])
		"lampstand":
			if running():
				if visit.recovery.has(visit.current):
					talk(["Night Light","That was the last warm spot."])
					return
				visit.recovery[visit.current] = true
				visit.heal(player.fighter,template.get("recovery",4))
			else:player.fighter.health.hp = player.fighter.health.maximum
			talk(["Night Light","I promised to stay on until they came home.","Dry your corners here." if index==0 else "Mind the plug, little lake."])
		"jar":
			if running():
				visit.stage("discovery","roots.pickled_pea")
				if not visit.rewards.has("pea"):
					visit.rewards.pea = "health"
					visit.heal(player.fighter,2)
			talk(["Pickled Pea","Someone has written a name on the lid. The pea has crossed it out."])
		"accountant":
			if not visit.events.has(visit.current):
				visit.events[visit.current] = true
				visit.heal(player.fighter,2)
				talk(["The Root Accountant","Forty-seven, forty-eight, forty-eight again.","That makes forty-nine. Take two. I can balance anything."])
			else:talk(["The Root Accountant","Please walk carefully. I am carrying the one."])
		"seedjar":once(["Saved Seed","A single seed, sealed away from everything else in here. The label gives a child's name, and a date to plant it."])
		"sleeper":once(["Sleeper","A small stone figure, curled as if for the night. The caps around it have grown to keep the drip off."])
		"potting_table":once(["Botanist's Notes","Day forty. It eats the weeds now. Day forty-one. It does not stop at weeds.","A tonic is still corked beside the page."])
		"elder_cap":once(["Old Cap","It hums a tune you almost know, then loses it halfway.","A warm drop falls from the gills. You feel better."])
		"rake":talk(["Rake","Every scratch is exactly one tooth apart. Behind the roots, it starts again."])

# A discovery that also offers two hearts, once.
func once(lines: Array):
	if running() and not visit.events.has(visit.current):
		visit.events[visit.current] = true
		visit.heal(player.fighter,2)
	talk(lines)

func talk(lines):
	var anchor = fixtures[action]
	anchor.story = lines
	bubble.open(anchor,prefs,anchor if running() and action in ["box","accountant"] else player.profile)

func spawn_wave(entries: Array):
	sound.cue("wood")
	for spawn in entries:
		var at := Vector2(spawn[1],spawn[2])
		var enemy
		if plain(spawn[0]):
			enemy = preload("res://scenes/combat/enemy.tscn").instantiate()
			$Depth.add_child(enemy)
			enemy.setup(self,spawn[0],at)
		else:enemy = Bestiary.spawn(self,spawn[0],at)
		enemy.f.stun = .82 if running() else .62
		if running():enemy.f.health.defeated.connect(visit.record_foe)

func open_modal(kind: String):
	if kind=="summary" and running():
		var reward_key := "run/"+str(visit.progression_id)
		if not prefs.progression.claims.has(reward_key):
			if visit.outcome=="victory":
				var cleared_key: String = prefs.progression.tier_key(visit.tier,visit.dungeon)
				visit.first_bonus = visit.tuning().first if not prefs.progression.tier_clears.has(cleared_key) else 0
				visit.commit(prefs.progression,prefs.memory)
			visit.payout = Run.Difficulty.payout(visit.unbanked,visit.outcome,visit.tier)
			prefs.progression.finish_run(visit.progression_id,player.fighter.hero_id,visit.outcome,
				visit.unbanked,visit.tier,visit.damage_taken,visit.dungeon)
			get_parent().settled_run()
	modal = kind
	panel_closing = 0.0
	modal_input_time = .12 if kind in ["draft","box"] and prefs.waves else 0.0
	if panel:panel.present(kind)
	selected_choice = 0
	$Depth.process_mode = PROCESS_MODE_DISABLED

# A live run is suspended at this room's entrance, the same as F5.
func leave_for_title():
	if running():
		if not get_parent().suspend_run():
			announce("Could not save. Try again.")
			return
	else:visit.remember(player.fighter)
	departing = true
	navigate.emit("title",index)

func resume_room():
	var previous := modal
	modal = ""
	player.hold_actions()
	if panel and previous!="intro" and prefs.waves:
		panel_closing = Motion.EXIT
	else:$Depth.process_mode = PROCESS_MODE_INHERIT

func skip_intro():
	prefs.memory.discover(style.met)
	get_parent().request_save()
	if bubble.active:bubble.advance(true)
	resume_room()
	boss.begin()

func complete_boss():
	if not visit.outcome.is_empty():return
	visit.record_foe()
	visit.states[visit.current] = "cleared"
	visit.finish("victory")
	prefs.memory.seen[Run.Dungeons.boss_fact(dungeon_id)] = true
	open_modal("summary")

func draft(reward: String):
	var key: String = visit.current+"/"+reward
	if visit.rewards.has(key):return
	choices = visit.effects.roll(visit.loot,visit.tuning().rare)
	visit.rewards[key] = "offered"
	if choices.is_empty():
		visit.heal(player.fighter,1)
		visit.rewards[key] = "health"
		return
	choices.append(key)
	open_modal("draft")
	sound.cue("prize")

func modal_input(e):
	if e.is_echo() or (modal_input_time>0 and e is InputEventMouseButton):return
	if modal=="pause":
		match pause.handle(e):
			"resume":resume_room()
			"abandon":open_modal("abandon")
			"title":leave_for_title()
		get_viewport().set_input_as_handled()
		return
	if modal=="abandon":
		if e.is_action_pressed("back"):open_modal("pause")
		elif e.is_action_pressed("confirm"):
			visit.finish("abandoned")
			open_modal("summary")
		return
	if modal=="intro":
		if e.is_action_pressed("back") or e.is_action_pressed("confirm"):skip_intro()
		elif e.is_action_pressed("inspect"):bubble.advance()
		return
	if modal=="inventory":
		if e.is_action_pressed("back") or e.is_action_pressed("confirm") or (e is InputEventKey and e.pressed and e.keycode==KEY_I):resume_room()
		return
	if modal=="summary":
		if e.is_action_pressed("confirm") or e.is_action_pressed("inspect"):
			departing = true
			navigate.emit(get_parent().home_screen(),index)
		return
	var amount := choices.size()-1 if modal=="draft" else 2
	if e.is_action_pressed("left"):selected_choice = posmod(selected_choice-1,amount)
	elif e.is_action_pressed("right"):selected_choice = posmod(selected_choice+1,amount)
	elif e.is_action_pressed("back") and modal=="box":resume_room()
	elif e.is_action_pressed("confirm"):choose()
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		for i in amount:
			var rect = preload("res://scripts/dungeon/run_panel.gd").card(i,amount)
			if rect.has_point(e.position):
				selected_choice = i
				if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:choose()
				break
	get_viewport().set_input_as_handled()

func choose():
	if modal=="draft":
		var id: String = choices[selected_choice]
		if visit.effects.add(id,player.fighter):
			visit.rewards[choices.back()] = id
		resume_room()
		return
	visit.events[visit.current] = true
	resume_room()
	if selected_choice==0:
		visit.stage("achievement","box.sure")
		visit.heal(player.fighter,2)
		talk(["The Unhelpful Box","Two scraps of good health. Please pretend to be surprised."])
	elif visit.loot.randf()<.64:
		draft("mystery")
	else:
		if player.fighter.health.hp>1:visit.damage_taken = true
		player.fighter.health.hp = maxi(1,player.fighter.health.hp-2)
		talk(["The Unhelpful Box","Teeth. I forgot I was keeping those."])

