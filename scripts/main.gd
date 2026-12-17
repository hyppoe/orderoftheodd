extends Node
const Run = preload("res://scripts/dungeon/run.gd")
const Slots = preload("res://scripts/save/slots.gd")
const Codec = preload("res://scripts/save/codec.gd")
const Regions = preload("res://resources/world/regions.gd")
const Memory = preload("res://scripts/region/memory.gd")
const ROSTER = [preload("res://resources/characters/nobody.tres"),preload("res://resources/characters/puddle.tres"),
	preload("res://resources/characters/rat.tres"),preload("res://resources/characters/clown.tres"),
	preload("res://resources/characters/mole.tres"),preload("res://resources/characters/magician.tres"),
	preload("res://resources/characters/toaster.tres"),preload("res://resources/characters/brick.tres"),
	preload("res://resources/characters/turtle.tres"),preload("res://resources/characters/zombie.tres"),
	preload("res://resources/characters/pigeon.tres"),preload("res://resources/characters/moth.tres"),
	preload("res://resources/characters/mermaid.tres"),preload("res://resources/characters/ghost.tres"),preload("res://resources/characters/dj.tres"),preload("res://resources/characters/necromancer.tres"),preload("res://resources/characters/hyppoe.tres")]
var underground = preload("res://scripts/dungeon/sound.gd").new()
var prefs := {"visit":null,"mini":true,"paper":9,"small":1,"still":false,"memory":preload("res://scripts/region/memory.gd").new(),"master":8,"voice":5,"speed":32,"waves":true,"pixelation":0}
var progression := preload("res://scripts/progression/state.gd").new()
const Settings = preload("res://scripts/menus/settings.gd")
const SETTINGS_PATH := "user://settings.cfg"
var settings_path := SETTINGS_PATH
const PIXELATION := [["Off",0.0],["Subtle",.75],["Classic",1.5]]
var pixel_rect: ColorRect
var journal
var console
var current: Node
var pending := ""
var index := 0
var store := Slots.new()
var active_slot := -1
var slot_started := false
var slot_rows := []
var playtime := 0.0
var dirty := false
var autosave := 20.0
var save_status := ""
var wheel
const SWITCH_COOLDOWN := 6.0
var switch_cooldown := 0.0
var world_scene := "region/nowhere/start"
var world_hero := "nobody"
var world_position: Variant = null
var should_restore_position := false
var saved_run := {}

func _ready():
	var look := CanvasLayer.new()
	look.layer = 5
	add_child(look)
	pixel_rect = ColorRect.new()
	pixel_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	pixel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pixel_rect.material = ShaderMaterial.new()
	pixel_rect.material.shader = preload("res://shaders/pixelate.gdshader")
	look.add_child(pixel_rect)
	# A redirected save store (tests) keeps its settings beside its slots.
	if store.directory!="user://keeps":settings_path = store.directory+"/settings.cfg"
	# Scripted runs that keep the default store must never read or write the player's settings.
	elif get_tree().get_script()!=null:settings_path = ""
	Settings.restore(self)
	get_viewport().size_changed.connect(func():apply_pixelation(prefs.pixelation))
	get_tree().auto_accept_quit = false
	progression.changed.connect(request_save)
	add_child(underground)
	prefs.progression = progression
	var journal_layer := CanvasLayer.new()
	journal_layer.layer = 11
	add_child(journal_layer)
	journal = preload("res://scripts/progression/journal.gd").new()
	journal.game = self
	journal_layer.add_child(journal)
	var notice = preload("res://scripts/progression/notice.gd").new()
	notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	notice.journal = journal
	journal_layer.add_child(notice)
	var wheel_layer := CanvasLayer.new()
	wheel_layer.layer = 12
	add_child(wheel_layer)
	if not InputMap.has_action("wheel"):
		InputMap.add_action("wheel")
		var tab := InputEventKey.new()
		tab.keycode = KEY_TAB
		InputMap.action_add_event("wheel",tab)
		var view := InputEventJoypadButton.new()
		view.button_index = JOY_BUTTON_BACK
		InputMap.action_add_event("wheel",view)
	wheel = preload("res://scripts/menus/wheel.gd").new()
	wheel.game = self
	wheel_layer.add_child(wheel)
	for action in {"third":KEY_F,"progression":KEY_P,"ultimate":KEY_X}:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.keycode = {"third":KEY_F,"progression":KEY_P,"ultimate":KEY_X}[action]
			InputMap.action_add_event(action,key)
	for action in ["rune","rune_back"]:
		if InputMap.has_action(action):continue
		InputMap.add_action(action)
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN if action=="rune" else MOUSE_BUTTON_WHEEL_UP
		InputMap.action_add_event(action,wheel)
		if action=="rune":
			var key := InputEventKey.new()
			key.keycode = KEY_C
			InputMap.action_add_event(action,key)
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var atlas = preload("res://scripts/map/atlas.gd").new()
	atlas.name = "Atlas"
	layer.name = "Maps"
	atlas.game = self
	layer.add_child(atlas)
	$Wipe.covered.connect(load_screen)
	$Wipe.revealed.connect(reveal_screen)
	# Keep bindings editable while adding controller defaults for unmapped axes.
	for i in 8:
		var action = ["left","right","up","down","aim_left","aim_right","aim_up","aim_down"][i]
		if not InputMap.has_action(action): InputMap.add_action(action,.28)
		var stick := InputEventJoypadMotion.new()
		stick.axis = int(i/2.0)
		stick.axis_value = -1 if i%2==0 else 1
		InputMap.action_add_event(action,stick)
	for action in {"basic":2,"primary":3,"secondary":10,"dodge":0,"sprint":9}:
		var button := InputEventJoypadButton.new()
		button.button_index = {"basic":2,"primary":3,"secondary":10,"dodge":0,"sprint":9}[action]
		InputMap.action_add_event(action,button)
	AudioServer.set_bus_volume_linear(0,prefs.master*.1)
	AudioServer.set_bus_mute(0,true)
	if OS.is_debug_build():
		var dev_layer := CanvasLayer.new()
		dev_layer.layer = 18
		add_child(dev_layer)
		console = preload("res://scripts/menus/developer_console.gd").new()
		console.game = self
		dev_layer.add_child(console)
	go("title",0)

# 0 Off (clean illustration), 1 Subtle, 2 Classic. Rendering only: no asset is altered.
func apply_pixelation(level: int):
	prefs.pixelation = level
	var size := get_viewport().get_visible_rect().size
	var window := Vector2(get_window().size)
	var scale := window.y/360.0
	pixel_rect.visible = level>0
	if level>0:pixel_rect.material.set_shader_parameter("block",maxf(2.0,roundf(PIXELATION[level][1]*scale)))

func set_pixelation(level: int):
	apply_pixelation(level)
	Settings.save(self)

func go(screen: String, selected: int):
	if $Wipe.busy:
		return
	if current:
		if screen=="title" and current is Node2D and not current.dungeon:
			update_safe_position()
			save_game()
		current.process_mode = Node.PROCESS_MODE_DISABLED
	if wheel:wheel.close()
	index = selected
	pending = screen
	$Wipe.change(current==null)

func load_screen():
	if current:
		current.queue_free()
	if pending in ["woods","grove","return","dungeon","surface","proving"] or pending.begins_with("room/") or pending.begins_with("door/") or pending.begins_with("region/"):
		current = preload("res://scenes/world/woods.tscn").instantiate()
		if pending=="dungeon":
			current.set_script(preload("res://scripts/dungeon/room.gd"))
		elif pending=="grove":
			current.set_script(preload("res://scripts/world/grove.gd"))
		elif pending.begins_with("region/"):
			current.set_script(load(Regions.host(pending.get_slice("/",1))))
		elif pending=="proving":
			current.set_script(preload("res://scripts/environment/proving.gd"))
		else:
			current.set_script(preload("res://scripts/region/region.gd"))
	else:
		current = preload("res://scenes/menus/menu.tscn").instantiate()
	current.navigate.connect(go)
	add_child(current)
	if pending=="dungeon" and prefs.visit is Run:
		if prefs.visit.progression_id==0:prefs.visit.progression_id = progression.begin_run()
	current.setup(pending,ROSTER,index,prefs)
	current.process_mode = PROCESS_MODE_DISABLED
	if console and console.visible and not console.closing and current is Node2D:
		console.resume_scene = current
	refresh_guest()
	if pending=="dungeon":
		if prefs.visit is Run:
			saved_run = prefs.visit.checkpoint
			save_game()
	elif current is Node2D:
		slot_started = true
		if should_restore_position and world_position is Vector2:
			current.player.position = world_position
			current.player.get_node("Camera").reset_smoothing()
			current.player.get_node("Camera").force_update_scroll()
		should_restore_position = false
		world_scene = pending
		world_hero = Codec.Progress.Data.HEROES[index]
		world_position = current.player.position
		prefs.visit = null
		save_game()
	else:
		prefs.visit = null
	move_child(current,0)

func reveal_screen():
	if not current:return
	if console and console.visible and not console.closing and current is Node2D:return
	current.process_mode = PROCESS_MODE_INHERIT

func refresh_guest():
	if not current is Node2D:return
	current.player.get_node("Actor").mastered = progression.rank(Codec.Progress.Data.HEROES[index])==5
	current.player.get_node("Actor").queue_redraw()
	var fighter = current.player.fighter
	if fighter:
		fighter.refresh_permanent()
		if current.dungeon and prefs.visit is Run and not prefs.visit.checkpoint.is_empty():
			var stats: Dictionary = prefs.visit.checkpoint.stats
			stats.hp = mini(stats.hp,fighter.health.maximum)
	else:current.player.peaceful_speed = progression.speed_for(progression.Data.HEROES[index])

func in_combat() -> bool:
	if not current is Node2D or not current.player.fighter:return false
	var f = current.player.fighter
	if f.engaged_time>0 or f.alarm>0:return true
	for foe in current.fighters:
		if not foe.hero and foe.health.hp>0 and not foe.health.practice and foe.get_parent().visible and foe.global_position.distance_to(f.global_position)<220:return true
	return false

# Why the guest cannot become `id` right now; empty when they may.
func switch_block(id: String) -> String:
	var next := Codec.Progress.Data.HEROES.find(id)
	if next<0 or not progression.unlocked_heroes.has(id):return "Not yet met"
	if not current is Node2D or $Wipe.busy or pending=="title" or (console and console.closing):return "Not now"
	if current.dungeon:return "The roots hold your shape"
	if next==index:return ""
	var player = current.player
	if player.shallow:return "Not in this water"
	if current.get("circuit") and not current.circuit.can_take(id):return "That shape cannot stand here"
	var f = player.fighter
	if f:
		if f.health.hp<=0 or f.stun>0 or f.is_burrowed() or not f.move.is_empty():return "Mid-action"
		if switch_cooldown>0 and in_combat():return "Catching breath"
	return ""

func switch_guest(id: String,force := false) -> bool:
	var next := Codec.Progress.Data.HEROES.find(id)
	var why := switch_block(id)
	# Developer commands may cut short an action or a cooldown, never strand the guest.
	if force and why in ["Mid-action","Catching breath"]:why = ""
	if why!="":return false
	if not force and not journal.visible and not (wheel.open or journal.allowed()):return false
	if next==index:return true
	var player = current.player
	var actor: Node2D = player.get_node("Actor")
	var fighter = player.fighter
	var fighting := in_combat()
	if fighter:fighter.leave_form()
	index = next
	current.index = next
	world_hero = id
	player.setup(ROSTER[next])
	if fighter:fighter.take_form(id,player.profile)
	refresh_guest()
	for child in player.get_children():
		if child.name.begins_with("Change"):child.free()
	var change := preload("res://scripts/characters/transform.gd").new()
	change.name = "Change"
	player.add_child(change)
	change.setup(id,actor)
	if fighting:switch_cooldown = SWITCH_COOLDOWN
	request_save()
	return true

func request_save():
	dirty = true

func update_safe_position():
	if not current is Node2D or current.dungeon or current.departing or current.defeat>0:return
	if current.indoors or current.training or (not current.wild and not current.player.shallow):
		world_position = current.player.position

func save_game() -> bool:
	if prefs.has("dev") or active_slot<0 or not slot_started:return true
	var data := {"hero":world_hero,"scene":world_scene,"playtime":playtime,
		"progress":Codec.snapshot(progression),"memory":Codec.memory_data(prefs.memory),"run":saved_run}
	if world_position is Vector2:data.position = world_position
	var result := store.write(active_slot,data)
	if result!=OK:
		if save_status.is_empty():
			push_warning("Save slot %d: %s" % [active_slot+1,error_string(result)])
			progression.toast("Could not save. Try again.")
		save_status = "Could not save. Try again."
		return false
	dirty = false
	autosave = 20.0
	save_status = ""
	return true

func list_slots():
	slot_rows.clear()
	for slot in Slots.COUNT:slot_rows.append(store.read(slot))

func open_slot(slot: int):
	var entry: Dictionary = store.read(slot)
	if entry.status in ["damaged","newer"]:return
	prefs.erase("dev")
	progression = Codec.Progress.new()
	progression.changed.connect(request_save)
	prefs.progression = progression
	prefs.memory = Memory.new()
	prefs.visit = null
	var atlas = get_node("Maps/Atlas")
	atlas.fog = null
	atlas.expanded = false
	atlas.phase = 0.0
	journal.recent = ""
	journal.notice_seconds = 0.0
	active_slot = slot
	slot_started = entry.status!="empty"
	world_scene = "region/nowhere/start"
	world_hero = "nobody"
	world_position = null
	should_restore_position = false
	playtime = 0.0
	saved_run = {}
	dirty = false
	autosave = 20.0
	save_status = ""
	if entry.status=="empty":
		go("pick",0)
		return
	var data: Dictionary = entry.data
	Codec.apply_progress(progression,data.progress)
	Codec.apply_memory(prefs.memory,data.memory)
	playtime = data.playtime
	world_hero = data.hero if data.hero in Codec.Progress.Data.HEROES and progression.unlocked_heroes.has(data.hero) else "nobody"
	world_scene = resume_scene(data.scene)
	world_position = data.get("position") if world_scene==data.scene else null
	if world_hero!=data.hero:world_position = null
	saved_run = data.get("run",{})
	if entry.status=="recovered":progression.toast("Recovered the previous save")
	if saved_run.is_empty():continue_world()
	else:go("suspended",Codec.Progress.Data.HEROES.find(world_hero))

# Saves made in the old overworld wake in Nowhere; everything earned stays earned.
func resume_scene(saved: String) -> String:
	if saved=="grove":return "region/nowhere/training"
	if saved.begins_with("region/") and Codec.scene_known(saved):return saved
	return "region/nowhere/start"

# Where a run sets the guest down afterwards: beside the descent it began from.
func home_screen() -> String:
	if not progression.facts.has("region.nowhere"):return "door/inn"
	var dungeon: String = saved_run.get("dungeon","") if saved_run else ""
	if dungeon=="" and prefs.visit is Run:dungeon = prefs.visit.dungeon
	return "region/discarded_woods/"+{"overgrown_conservatory":"conservatory","beneath_mushrooms":"deep"}.get(dungeon,"roots")

func continue_world():
	should_restore_position = true
	go(world_scene,Codec.Progress.Data.HEROES.find(world_hero))

func resume_run():
	if not Codec.playable_run(saved_run):return
	prefs.visit = Run.from_checkpoint(saved_run)
	go("dungeon",prefs.visit.character)

func suspend_run() -> bool:
	return not saved_run.is_empty() and save_game()

func settled_run():
	saved_run = {}
	world_scene = home_screen()
	world_hero = Codec.Progress.Data.HEROES[index]
	world_position = null
	save_game()

func quit_game():
	update_safe_position()
	if not save_game():
		progression.toast(save_status)
		return
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:quit_game()

func _process(dt):
	if current is Node2D and current.process_mode!=Node.PROCESS_MODE_DISABLED and not current.stopped:
		switch_cooldown = maxf(0,switch_cooldown-dt)
	if active_slot>=0 and current is Node2D and not $Wipe.busy and current.process_mode!=Node.PROCESS_MODE_DISABLED:
		playtime += dt
		autosave -= dt
		if dirty or autosave<=0:
			update_safe_position()
			if not save_game():
				dirty = false
				autosave = 5.0
	var visiting = pending=="dungeon" and prefs.visit!=null
	underground.mix(visiting and prefs.visit.states.get(prefs.visit.current)=="active",visiting and prefs.visit.current=="gate",dt,visiting and prefs.visit.current=="garden" and prefs.visit.outcome=="")

func begin_development() -> bool:
	if not OS.is_debug_build():return false
	if prefs.has("dev"):return true
	if journal.visible or get_node("Maps/Atlas").expanded:return false
	update_safe_position()
	if not save_game():return false
	active_slot = -1
	slot_started = false
	progression = Codec.Progress.new()
	progression.changed.connect(request_save)
	prefs.progression = progression
	prefs.memory = Memory.new()
	prefs.visit = null
	prefs.dev = {}
	saved_run = {}
	world_position = null
	should_restore_position = false
	playtime = 0
	go("grove",0)
	return true

func _input(event):
	if console and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_QUOTELEFT:
		console.toggle()
		get_viewport().set_input_as_handled()
		return
	if console and console.visible:return
	if event.is_action_pressed("progression") and journal.allowed():
		journal.open(false)
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("fullscreen"):
		var full := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
		Settings.save(self)

