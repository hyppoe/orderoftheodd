extends "res://scripts/menus/ink.gd"

const Data = preload("res://resources/progression/odd.gd")
const Run = preload("res://scripts/dungeon/run.gd")
const Motion = preload("res://scripts/transitions/motion.gd")
const COMMANDS = {
	"help":"List commands","god":"Toggle invincibility","unlock":"Unlock an implemented guest or all",
	"character":"Switch to an implemented guest","rank":"Set guest mastery F to S","scraps":"Grant Scraps",
	"stars":"Grant Stars","abilities":"Use all to unlock interchangeable abilities","ultimate":"Fill the ultimate meter",
	"nocooldown":"Toggle cooldown restrictions","heal":"Restore full health","spawn":"Spawn grub, spore, stump or dummy",
	"killall":"Defeat enemies","boss":"Start the Gardener test encounter","difficulty":"Set a Rotten Roots difficulty",
	"teleport":"Go to nowhere, woods, camp, stair, conservatory, deep, yard, grove, proving, landing, or the old clearing, inn, workshop and roots","speed":"Set movement multiplier",
	"hitboxes":"Show collision and attack range","reset":"Reset temporary modifiers"
}
const QUICK = [["All guests","/unlock all"],["Abilities","/abilities all"],["Invincible","/god"],["Heal","/heal"],
	["Ultimate","/ultimate"],["Add a Grub","/spawn grub"],["Gardener","/boss gardener"],["Show hits","/hitboxes"]]
const LOCATIONS = {"nowhere":"region/nowhere/start","yard":"region/nowhere/training","woods":"region/discarded_woods/start","camp":"region/discarded_woods/camp","stair":"region/discarded_woods/roots","conservatory":"region/discarded_woods/conservatory","deep":"region/discarded_woods/deep","clearing":"woods","grove":"grove","inn":"room/inn","workshop":"room/workshop","roots":"surface","landing":"dungeon","proving":"proving","forgotten":"woods"}
var game
var entry: LineEdit
var history: Array[String] = []
var log_lines: Array[String] = []
var history_cursor := 0
var panel_tween: Tween
var closing := false
var resume_scene: Node
var log_offset := 0

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	entry = LineEdit.new()
	entry.position = Vector2(55,273)
	entry.size = Vector2(530,32)
	entry.placeholder_text = "/help"
	entry.add_theme_font_size_override("font_size",14)
	var ink := StyleBoxFlat.new()
	ink.bg_color = Color("322728")
	ink.border_color = Color("aa8970")
	ink.set_border_width_all(1)
	ink.content_margin_left = 12
	entry.add_theme_stylebox_override("normal",ink)
	entry.add_theme_stylebox_override("focus",ink)
	add_child(entry)
	entry.text_submitted.connect(submit)
	hide()

func toggle():
	if closing or game.get_node("Wipe").busy:return
	if visible:
		close()
		return
	if not game.begin_development():return
	if game.current is Node2D and game.current.process_mode!=PROCESS_MODE_DISABLED:
		resume_scene = game.current
		resume_scene.process_mode = PROCESS_MODE_DISABLED
	show()
	panel_tween = Motion.panel(self,true)
	entry.grab_focus()
	if log_lines.is_empty():report("Development sandbox  |  type /help")
	queue_redraw()

func close():
	if closing or not visible:return
	closing = true
	entry.release_focus()
	if panel_tween:panel_tween.kill()
	panel_tween = Motion.panel(self,false)
	await panel_tween.finished
	hide()
	closing = false
	if is_instance_valid(resume_scene) and resume_scene==game.current and not game.get_node("Wipe").busy:
		resume_scene.process_mode = PROCESS_MODE_INHERIT
	resume_scene = null

func report(line: String):
	log_lines.append(line)
	if log_lines.size()>90:log_lines.pop_front()
	log_offset = 0
	queue_redraw()

func _input(e: InputEvent):
	if not visible:return
	if e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_ESCAPE:
				close()
				get_viewport().set_input_as_handled()
			KEY_UP,KEY_DOWN:
				history_cursor = clampi(history_cursor+(1 if e.keycode==KEY_DOWN else -1),0,history.size())
				entry.text = history[history_cursor] if history_cursor<history.size() else ""
				entry.caret_column = entry.text.length()
				get_viewport().set_input_as_handled()
			KEY_TAB:
				complete()
				get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			log_offset = clampi(log_offset+(1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1),0,maxi(0,log_lines.size()-8))
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif e.button_index==MOUSE_BUTTON_LEFT:
			for i in QUICK.size():
				if quick_box(i).has_point(e.position):
					submit(QUICK[i][1])
					get_viewport().set_input_as_handled()
					break

func complete():
	var words := entry.text.strip_edges().trim_prefix("/").split(" ",false)
	var options: Array = COMMANDS.keys()
	var pattern := ""
	if words.size()==1 and not entry.text.ends_with(" "):pattern = words[0]
	elif words.size()>0:
		match words[0]:
			"unlock","character","rank":options = Data.HEROES
			"boss":options = ["gardener"]
			"difficulty":options = Run.Difficulty.ORDER
			"teleport":options = LOCATIONS.keys()
			"spawn":options = ["grub","spore","stump","dummy"]
			"abilities":options = ["all"]
			_:options = []
		pattern = words[1] if words.size()>1 else ""
	var candidates := PackedStringArray()
	for option in options:
		if option.begins_with(pattern):candidates.append(option)
	if candidates.size()==1:
		entry.text = ("/"+words[0]+" " if options!=COMMANDS.keys() else "/")+candidates[0]+" "
		entry.caret_column = entry.text.length()
	elif not candidates.is_empty():report("   ".join(candidates))

func submit(value: String):
	if closing or value.strip_edges().is_empty() or not game.prefs.has("dev"):return
	entry.clear()
	history.append(value)
	if history.size()>80:history.pop_front()
	history_cursor = history.size()
	report("> "+value)
	report(execute(value))

func execute(value: String) -> String:
	if not OS.is_debug_build() or not game.prefs.has("dev") or game.active_slot!=-1:return "Sandbox is inactive."
	var words := value.to_lower().strip_edges().trim_prefix("/").split(" ",false)
	if words.is_empty():return "Use /help for command names."
	var command := words[0]
	if not COMMANDS.has(command):return "Unknown command. Use /help."
	var arg := words[1] if words.size()>1 else ""
	var state = game.progression
	var world = game.current
	var is_world: bool = world is Node2D and not game.get_node("Wipe").busy
	var f = world.player.fighter if is_world else null
	var dev: Dictionary = game.prefs.dev
	match command:
		"help":
			for key in COMMANDS:report("/"+key+"   "+COMMANDS[key])
			return "Scroll to read the full command list."
		"god","nocooldown","hitboxes":
			dev[command] = not dev.get(command,false)
			if f:
				f.health.god = dev.get("god",false)
				f.field.hitboxes = dev.get("hitboxes",false)
			return command.capitalize()+(" on." if dev[command] else " off.")
		"unlock":
			if arg=="all":
				for id in Data.HEROES:state.unlock(id,true)
				return "All %d implemented guests unlocked." % Data.HEROES.size()
			return "%s unlocked." % Data.NAMES[arg] if state.unlock(arg,true) else "Choose an implemented guest or all."
		"character":
			if not state.unlock(arg,true):return "Choose an implemented guest."
			if not game.switch_guest(arg,true):
				if game.get_node("Wipe").busy:return "Wait for the current transition."
				game.go("grove",Data.HEROES.find(arg))
			close()
			return "Playing "+Data.NAMES[arg]+"."
		"rank":
			if arg not in Data.HEROES or words.size()!=3 or words[2].to_upper() not in Data.RANKS:return "Use /rank <guest> <F/D/C/B/A/S>."
			state.mp[arg] = Data.POINTS[Data.RANKS.find(words[2].to_upper())]
			game.refresh_guest()
			return "%s is rank %s." % [Data.NAMES[arg],words[2].to_upper()]
		"abilities":
			if arg!="all":return "Use /abilities all."
			for id in Data.HEROES:
				state.unlock(id,true)
				state.mp[id] = Data.POINTS.back()
			game.refresh_guest()
			return "All interchangeable abilities and loadout slots available."
		"scraps","stars":
			if not arg.is_valid_int() or arg.to_int()<1 or arg.to_int()>10000:return "Enter a whole amount from 1 to 10000."
			var amount := arg.to_int()
			if command=="scraps":state.scraps += amount
			else:
				for i in amount:state.stars["dev/"+str(state.stars.size())] = true
			return "Granted %d %s." % [amount,command]
		"ultimate":
			if not f or f.ultimate_id().is_empty():return "This guest needs an applicable ultimate and rank C."
			f.charge = f.Order.CHARGE.maximum
			return "Ultimate ready."
		"heal":
			if not f:return "Enter a gameplay area."
			f.health.hp = f.health.maximum
			return "Health restored."
		"spawn":
			if arg not in ["grub","spore","stump","dummy"]:return "Supported enemies: grub, spore, stump, dummy."
			if not f or not (world.training or world.dungeon or world.wild):return "Spawn in a combat area."
			var at: Vector2 = f.field.resolve(f.global_position,Vector2.RIGHT,83)
			var enemy = preload("res://scenes/combat/enemy.tscn").instantiate()
			world.get_node("Depth").add_child(enemy)
			enemy.setup(world,arg,at)
			if arg!="dummy" and world.dungeon and world.running():enemy.f.health.defeated.connect(world.visit.record_foe)
			return "Spawned "+arg+"."
		"killall":
			if not f:return "Enter a gameplay area."
			var count := 0
			for enemy in world.fighters:
				if enemy.hero or enemy.health.practice or enemy.health.hp<=0:continue
				enemy.health.immunity = 0.0
				enemy.health.damage(enemy.health.hp,Vector2.ZERO,0.0)
				count += 1
			return "Defeated %d enemies." % count
		"boss","teleport":
			if game.get_node("Wipe").busy:return "Wait for the current transition."
			if command=="boss" and arg!="gardener":return "Available boss: gardener."
			if command=="teleport" and not LOCATIONS.has(arg):return "Locations: "+", ".join(LOCATIONS.keys())
			var scene: String = "dungeon" if command=="boss" else LOCATIONS[arg]
			if scene=="dungeon":
				game.prefs.visit = Run.create(game.index,70007,dev.get("tier","standard"))
				if command=="boss":
					game.prefs.visit.current = "garden"
					game.prefs.memory.discover("gardener.met")
			else:game.prefs.visit = null
			game.saved_run = {}
			game.go(scene,game.index)
			close()
			return "Traveling to "+arg+"."
		"difficulty":
			if not Run.Difficulty.TIERS.has(arg):return "Tiers: "+", ".join(Run.Difficulty.ORDER)
			dev.tier = arg
			for id in Run.Difficulty.ORDER:
				if id==arg:break
				state.tier_clears[id] = true
			if is_world and world.dungeon and world.running():world.visit.tier = arg
			return "Difficulty set to "+Run.Difficulty.TIERS[arg].name+"."
		"speed":
			if not arg.is_valid_float() or arg.to_float()<.3 or arg.to_float()>5:return "Use a multiplier from 0.3 to 5."
			dev.speed = arg.to_float()
			return "Movement speed x%s." % arg
		"reset":
			if dev.has("tier") and is_world and world.dungeon and world.running():world.visit.tier = "standard"
			dev.clear()
			if f:
				f.health.god = false
				f.field.hitboxes = false
			return "Temporary modifiers reset."
	return "Use /help."

func quick_box(i: int) -> Rect2:
	return Rect2(49+(i%4)*137,54+(i/4)*32,131,27)

func _draw():
	draw_rect(Rect2(0,0,640,360),Color("271e21e1"))
	board(Rect2(31,19,578,318),Color("533f37"),true)
	write("Development sandbox",Vector2(320,36),1.2,Color("edc98e"))
	for i in QUICK.size():
		var rect := quick_box(i)
		board(rect,Color("624b40"),rect.has_point(get_local_mouse_position()))
		write(QUICK[i][0],rect.get_center(),.76)
	var last := log_lines.size()-log_offset
	for i in range(maxi(0,last-8),last):
		var at := Vector2(320,255-(last-i-1)*15)
		var line := log_lines[i]
		write(line,at,minf(.78,511.0/maxi(1,measure(line))),Color("e4d2ae"))
	write("Tab complete   Up / Down history   Wheel scroll   Esc close",Vector2(320,319),.72,Color("edc98e"))
