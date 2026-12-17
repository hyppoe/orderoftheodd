extends "res://scripts/menus/ink.gd"
const Data = preload("res://resources/progression/odd.gd")
const Accomplishments = preload("res://resources/progression/accomplishments.gd")
const Moves = preload("res://resources/combat/moves.gd")
const GOLD = Color("ecd096")
const CREAM = Color("f2e6cc")
const FADED = Color("b3a28f")
const Motion = preload("res://scripts/transitions/motion.gd")
const CHART := Rect2(32,86,446,232)
const PANEL := Rect2(486,86,120,232)
const TreeView = preload("res://scripts/progression/tree_view.gd")
var stamps := {}
var portraits := {}
var view: Control
var spellbook := false
var node_id := "nobody"
var list_page := 0
var closing := false
var screen_motion: Tween
var star_icon: Texture2D
var scrap_icon: Texture2D
var game
var vendor := false
var tab := 0
var hero_index := 0
var cursor := 0
var choose_slot := -1
var choose_kind := ""
var buttons := []
var page_buttons := []
var recent := ""
var notice_seconds := 0.0
const BuildPanel = preload("res://scripts/progression/build_panel.gd")
var build
var glow := {}
var flash := {}
var focus_key := ""
var choose_key := ""
var filter_kind := "active"
var drag_id := ""
var drag_press := Vector2.ZERO
var dragging := false
var message := ""
var message_time := 0.0
var shake := 0.0
var shake_key := ""
var clock := 0.0
var mouse_at := Vector2.ZERO

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	for i in Data.HEROES.size():
		var id: String = Data.HEROES[i]
		if i<2:
			var actor_sheet: Texture2D = game.ROSTER[i].sheet
			var portrait := AtlasTexture.new()
			portrait.atlas = actor_sheet
			portrait.region = Rect2(0,0,float(actor_sheet.get_width())/8.0,float(actor_sheet.get_height())/(25.0 if i==1 else 15.0))
			portraits[id] = portrait
		else:portraits[id] = load("res://assets/illustrated/order_"+id+"_portrait.svg")
	star_icon = load("res://assets/illustrated/odd_star.svg")
	scrap_icon = load("res://assets/illustrated/odd_scrap.svg")
	for id in Accomplishments.ITEMS:
		stamps[id] = load("res://assets/illustrated/kept_"+id+".svg")
	build = BuildPanel.new(self)
	view = TreeView.new()
	view.journal = self
	view.position = CHART.position
	view.size = CHART.size
	view.hide()
	add_child(view)

func allowed() -> bool:
	var w = game.current
	if visible or game.get_node("Maps/Atlas").expanded or not is_instance_valid(w) or not w is Node2D or w.process_mode==Node.PROCESS_MODE_DISABLED:return false
	if game.get_node("Wipe").busy or w.stopped or w.departing or w.bubble.active or w.defeat>0 or w.get("sheet"):return false
	if not w.dungeon and (w.get("picking_tier") or w.get("tier_closing")):return false
	if w.dungeon and (w.confirm_exit or w.panel_closing>0 or not w.modal.is_empty() or w.opening>0 or w.state()=="active"):return false
	if not w.player.fighter:return true
	var fighter = w.player.fighter
	if not fighter.move.is_empty() or fighter.health.immunity>0:return false
	for foe in w.fighters:
		if not foe.hero and foe.health.hp>0 and not foe.health.practice and foe.global_position.distance_to(fighter.global_position)<200:return false
	return true

func open(shop: bool):
	if not allowed():return
	var w = game.current
	if shop and (not w.indoors or w.dungeon or w.inside not in ["workshop","odd_shop"] or not w.focus or w.focus.key not in ["brass","heel"]):return
	vendor = shop
	tab = 3 if shop else 0
	cursor = 0
	hero_index = game.index
	choose_slot = -1
	list_page = 0
	node_id = Data.HEROES[hero_index]
	view.zoom_goal = view.DEFAULT
	view.look_at_node(node_id,true)
	w.process_mode = Node.PROCESS_MODE_DISABLED
	show()
	closing = false
	screen_motion = Motion.panel(self,true,Vector2(0,12),Vector2.ZERO,not game.prefs.waves)
	queue_redraw()

func close():
	if closing or not visible:return
	closing = true
	if screen_motion:screen_motion.kill()
	var previous = game.current
	screen_motion = Motion.panel(self,false,Vector2(0,12),Vector2.ZERO,not game.prefs.waves)
	await screen_motion.finished
	hide()
	closing = false
	if is_instance_valid(previous) and previous==game.current:
		previous.process_mode = Node.PROCESS_MODE_INHERIT
		game.refresh_guest()

func _process(dt):
	view.visible = visible and tab==0 and not vendor
	clock += dt
	message_time = maxf(0.0,message_time-dt)
	shake = maxf(0.0,shake-dt)
	for key in glow:
		glow[key] = move_toward(glow[key],1.0 if key==focus_key else 0.0,dt*9.0)
	for key in flash.keys():
		flash[key] -= dt*2.4
		if flash[key]<=0:flash.erase(key)
	if not visible:
		var state = game.progression
		notice_seconds -= dt
		if notice_seconds<=0 and not state.notices.is_empty() and game.current is Node2D:
			notice_seconds = 3.2
			recent = state.notices.pop_front()
	queue_redraw()

func _input(e):
	if not visible or e.is_echo():return
	if e is InputEventMouse:mouse_at = e.position
	if closing:
		get_viewport().set_input_as_handled()
		return
	if browse(e):
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("back"):
		if choose_slot>=0:
			cursor = 0
			choose_slot = -1
			choose_key = ""
			list_page = 0
		else:close()
	elif e.is_action_pressed("progression"):close()
	elif grid_step(e):
		pass
	elif e.is_action_pressed("left") or e.is_action_pressed("right"):
		if choose_slot<0 and not vendor:
			tab = posmod(tab+(1 if e.is_action_pressed("right") else -1),5)
			cursor = 0
			list_page = 0
	elif e.is_action_pressed("up") or e.is_action_pressed("down"):
		if not buttons.is_empty():
			cursor = posmod(cursor+(1 if e.is_action_pressed("down") else -1),buttons.size())
			if tab==0 and not vendor and buttons[cursor][1][0]=="node":
				activate(buttons[cursor][1])
				view.look_at_node(node_id)
	elif e.is_action_pressed("confirm") and cursor<buttons.size():activate(buttons[cursor][1])
	elif e is InputEventKey and e.pressed and e.keycode==KEY_TAB and not vendor:
		hero_index = posmod(hero_index+1,Data.HEROES.size())
		node_id = Data.HEROES[hero_index]
		list_page = 0
		choose_slot = -1
		cursor = 0
		if tab==0:view.look_at_node(node_id)
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and not vendor and e.position.y<83 and e.position.y>50:
			tab = clampi(int((e.position.x-44)/111),0,4)
			choose_slot = -1
			list_page = 0
			cursor = 0
		elif e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT and drag_id!="":
			finish_drag(e.position)
		else:
			if e is InputEventMouseMotion and drag_id!="" and e.position.distance_to(drag_press)>5:dragging = true
			for i in buttons.size():
				if buttons[i][1][0]!="node" and buttons[i][0].has_point(e.position):
					if not (dragging and e is InputEventMouseMotion):cursor = i
					if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
						if tab==2 and buttons[i][1][0]=="equip":
							drag_id = buttons[i][1][1]
							drag_press = e.position
							dragging = false
						else:activate(buttons[i][1])
					break
	get_viewport().set_input_as_handled()

func activate(action: Array):
	var state = game.progression
	var hero: String = Data.HEROES[hero_index]
	match action[0]:
		"node":
			node_id = action[1]
			var i := Data.HEROES.find(node_id)
			if i>=0:hero_index = i
		"join":
			state.unlock(node_id)
		"play":
			if game.switch_guest(node_id):close()
		"page":
			list_page = maxi(0,list_page+action[1])
			cursor = 0
		"spellbook":
			spellbook = not spellbook
			cursor = 0
		"loadout":
			if state.unlocked_heroes.has(hero):state.select(hero,(state.selected[hero]+1)%3)
		"slot":
			if state.unlocked_heroes.has(hero) and action[2]>0 and action[2]<state.slot_count(hero,action[1]):
				list_page = 0
				choose_kind = action[1]
				choose_slot = action[2]
				choose_key = "slot_%s_%d" % [action[1],action[2]]
				filter_kind = action[1]
				cursor = build.library_first
		"equip":
			equip_from_library(hero,action[1])
		"build":
			if state.unlocked_heroes.has(hero):
				state.select(hero,action[1])
				flash["build%d" % action[1]] = 1.0
		"filter":
			filter_kind = action[1]
			choose_slot = -1
			choose_key = ""
			list_page = 0
		"locked":
			refuse(action[1],hero)
		"buy":
			state.purchase(action[1],vendor and game.current.inside in ["workshop","odd_shop"])
		"talk":
			var workshop = game.current
			await close()
			if game.current==workshop:workshop.speak(workshop.sites.heel if workshop.inside=="odd_shop" else workshop.sites.brass)

func paper(r: Rect2,tint: Color,edge: Color):
	var a := r.position
	var b := r.end
	var bevel := minf(7.0,minf(r.size.x,r.size.y)*.2)
	var points := PackedVector2Array([a+Vector2(bevel,0),Vector2(r.get_center().x,a.y+.5),
		Vector2(b.x-bevel,a.y-.5),Vector2(b.x,a.y+bevel),b+Vector2(-.5,-bevel),
		b+Vector2(-bevel,.5),Vector2(a.x+bevel,b.y),Vector2(a.x,b.y-bevel),a+Vector2(-.5,bevel)])
	draw_colored_polygon(points,tint)
	points.append(points[0])
	draw_polyline(points,edge,2.2,true)

func fit(line: String,p: Vector2,w: float,sz: float,tint := CREAM):
	write(line,p,minf(sz,w/maxf(1,measure(line))),tint)

func row(r: Rect2,action: Array,label: String,detail: String,dim := false):
	var focus := cursor==buttons.size()
	buttons.append([r,action])
	if focus:paper(r,Color("705643"),GOLD)
	var tint := FADED if dim else CREAM
	var size := 10 if r.size.y>=19 else 9
	body(label,Vector2(r.position.x+9+r.size.x*.32,r.get_center().y),r.size.x*.64,size,tint,HORIZONTAL_ALIGNMENT_LEFT)
	if not detail.is_empty():body(detail,Vector2(r.end.x-9-r.size.x*.17,r.get_center().y),r.size.x*.34,size-1,tint if not focus else GOLD,HORIZONTAL_ALIGNMENT_RIGHT)

func _draw():
	if not visible:
		if notice_seconds>0 and game.current is Node2D and not game.current.bubble.active:
			paper(Rect2(177,9,286,30),Color("544638"),Color("ad9171"))
			fit(recent,Vector2(320,24),268,.78)
		return
	buttons.clear()
	page_buttons.clear()
	draw_rect(Rect2(0,0,640,360),Color("2d2122ef"))
	paper(Rect2(24,13,592,326),Color("4d3d34"),Color("b09270"))
	var s = game.progression
	var hero: String = Data.HEROES[hero_index]
	if vendor:
		write("Brass's workbench",Vector2(320,39),1.45,GOLD,999,0,true)
		shop_rows(s)
	else:
		if star_icon:draw_texture_rect(star_icon,Rect2(76,26,25,25),false)
		if scrap_icon:draw_texture_rect(scrap_icon,Rect2(233,26,25,25),false)
		write("%d Stars" % s.star_count(),Vector2(164,38),1.02,GOLD)
		write("%d Scraps" % s.scraps,Vector2(336,38),1.02,GOLD)
		write("Power %d" % s.power(),Vector2(497,38),1.02,GOLD)
		for i in 5:
			var rect := Rect2(44+i*111,56,109,27)
			if i==tab:paper(rect,Color("69513d"),Color("b9956c"))
			fit(["The Odd","Mastery","Abilities","Milestones","Accomplishments"][i],rect.get_center(),101,.91,GOLD if i==tab else CREAM)
		match tab:
			0:tree(s)
			1:mastery(s,hero)
			2:ability_rows(s,hero)
			3:milestones(s)
			4:accomplishment_rows(s)
	body("Drag pan   Wheel zoom   C centre   V whole tree   Enter select   Esc back" if tab==0 and not vendor else "Click or drag to equip   Arrows move   Tab guest   Esc back" if tab==2 and not vendor else "Arrows select   Tab guest   Wheel or PgUp / PgDn pages   Esc back",Vector2(320,329),560,9,GOLD)

func browse(e: InputEvent) -> bool:
	if e is InputEventMouseButton:
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			for button in page_buttons:
				if button[0].has_point(e.position):
					activate(button[1])
					return true
	var charting := tab==0 and not vendor
	if charting and e is InputEventMouseButton:
		var local: Vector2 = e.position-CHART.position
		var inside := CHART.has_point(e.position)
		if e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
			if e.pressed and inside:
				view.pressed = true
				view.dragging = e.button_index!=MOUSE_BUTTON_LEFT
				view.press_at = e.position
				return true
			if not e.pressed and view.pressed:
				# Only a still left click selects: dragging never does.
				var id: String = view.node_at(local) if inside else ""
				if e.button_index==MOUSE_BUTTON_LEFT and not view.dragging and not id.is_empty():
					activate(["node",id])
					view.look_at_node(id)
				view.pressed = false
				view.dragging = false
				return true
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			view.zoom_by(1.16 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.16,local if inside else CHART.size*.5)
			return true
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		list_page = maxi(0,list_page-(1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1))
		cursor = 0
		return true
	if charting and e is InputEventMouseMotion:
		view.hover = view.node_at(e.position-CHART.position) if CHART.has_point(e.position) else ""
		if view.pressed:
			if not view.dragging and e.position.distance_to(view.press_at)>4.0:
				view.dragging = true
				view.drag(e.position-view.press_at)
			elif view.dragging:view.drag(e.relative)
			return true
	if e is InputEventKey and e.pressed and e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
		list_page = maxi(0,list_page+(1 if e.keycode==KEY_PAGEDOWN else -1))
		cursor = 0
		return true
	if charting and e is InputEventKey and e.pressed and e.keycode==KEY_C:
		view.zoom_goal = view.DEFAULT
		view.look_at_node(node_id)
		return true
	if charting and e is InputEventKey and e.pressed and e.keycode==KEY_V:
		view.overview()
		return true
	return false

func tree(s):
	paper(CHART.grow(4),Color("6a5141"),Color("b9956c"))
	# Nodes come first so the keyboard can walk them; the view draws them.
	for id in Data.ROSTER_TREE:
		var r: Rect2 = view.node_rect(id)
		r.position += CHART.position
		buttons.append([r,["node",id]])
	paper(PANEL,Color("5b463a"),Color("b9956c"))
	var mid := PANEL.get_center().x
	var status: String = s.node_state(node_id)
	var portrait = portraits.get(node_id)
	draw_colored_polygon(preload("res://scripts/art/organic.gd").contour(Vector2(mid,124),33,33,7,.04,32),Color("e6cf94") if status!="Locked" else Color("52454a"))
	if portrait:
		var box: Vector2 = portrait.get_size()
		box *= 72.0/maxf(box.x,box.y)
		draw_texture_rect(portrait,Rect2(Vector2(mid,124)-Vector2(box.x*.5,box.y*.55),box),false,Color.WHITE if status!="Locked" else Color(.3,.25,.3))
	fit(Data.NAMES[node_id],Vector2(mid,168),110,.92,GOLD)
	fit(status+("   "+Data.RANKS[s.rank(node_id)] if status=="Unlocked" else ""),Vector2(mid,183),110,.74)
	var y := 200.0
	if node_id=="hyppoe":
		var mastered := 0
		for id in Data.HEROES:
			if id!="hyppoe" and s.rank(id)==5:mastered += 1
		fit("Needs S rank on",Vector2(mid,y),108,.68,FADED)
		fit("all sixteen others",Vector2(mid,y+13),108,.68,FADED)
		fit("%d / 16 mastered" % mastered,Vector2(mid,y+31),108,.8,GOLD if mastered==16 else CREAM)
	else:
		var needed: Dictionary = Data.needs(node_id)
		fit("Starting guest" if needed.is_empty() else "Needs",Vector2(mid,y),108,.68,FADED)
		for id in needed:
			y += 15
			var met: bool = s.rank(id)>=needed[id]
			fit(Data.NAMES[id].trim_prefix("The ")+" "+Data.RANKS[needed[id]]+(" *" if met else ""),Vector2(mid,y),108,.74,Color("bcd88a") if met else CREAM)
	if status=="Unlocked":
		fit("%d MP" % s.mp[node_id],Vector2(mid,268),108,.74,FADED)
	var actionable: bool = status=="Available" or (status=="Unlocked" and not game.current.dungeon)
	if actionable:
		var button := Rect2(PANEL.position.x+8,284,PANEL.size.x-16,26)
		var focus := cursor==buttons.size()
		paper(button,Color("82634c") if focus else Color("6a5141"),GOLD)
		buttons.append([button,["join" if status=="Available" else "play"]])
		fit("Invite" if status=="Available" else "Switch guest",button.get_center(),96,.78)

# Every pair is listed; unknown ones show only their two runes.
func spell_rows(s):
	var Spells = preload("res://resources/characters/spells.gd")
	var keys: Array = Spells.PAIRS.keys()
	var found := 0
	for i in keys.size():
		var key: String = keys[i]
		var known: bool = s.spellbook.has(key)
		if known:found += 1
		var at := Vector2(52+270*(i/8),124+21*(i%8))
		for k in 2:
			var element: Dictionary = Spells.ELEMENTS[key[k]]
			fit(element.name.left(2),at+Vector2(9+k*22,9),18,.66,element.color.lerp(Color.WHITE,.35))
		fit(Spells.PAIRS[key].name if known else "Undiscovered",at+Vector2(128,9),150,.76,CREAM if known else FADED)
	var triples: int = s.spellbook.keys().filter(func(k):return k.length()==3).size()
	fit("%d of 15 pairs     %d three-rune spells" % [found,triples],Vector2(320,305),535,.77,GOLD)

func page_controls(total: int, amount: int):

	var last := maxi(0,ceili(float(total)/amount)-1)
	list_page = mini(list_page,last)
	var at := Vector2(545,103)
	fit("%d / %d" % [list_page+1,last+1],at,55,.68,GOLD)
	for dir in [-1,1]:
		if list_page+dir<0 or list_page+dir>last:continue
		var r := Rect2(at+Vector2(dir*36-8,-10),Vector2(16,20))
		page_buttons.append([r,["page",dir]])
		write("<" if dir<0 else ">",r.get_center(),.85,GOLD)

func mastery(s,hero: String):
	var rank: int = s.rank(hero)
	var items: Array = Data.CHALLENGES[hero]
	build.portrait(hero,Rect2(50,92,28,28))
	fit(Data.NAMES[hero],Vector2(158,101),132,.9,GOLD)
	body("Rank %s%s   %d MP" % [Data.RANKS[rank],"  Master" if rank==5 else "",s.mp[hero]],Vector2(158,115),132,9,CREAM)
	var progress: float = minf(1.0,float(s.mp[hero])/1000)
	var bar := Rect2(262,100,210,9)
	draw_rect(bar.grow(1.5),Color("2d2122"))
	draw_rect(bar,Color("6a5646"))
	draw_rect(Rect2(bar.position,Vector2(bar.size.x*progress,bar.size.y)),GOLD)
	for i in range(1,6):
		var x := bar.position.x+bar.size.x*float(Data.POINTS[i])/1000.0
		draw_line(Vector2(x,bar.position.y-2),Vector2(x,bar.end.y+2),Color("2d2122"),1.4)
		body(Data.RANKS[i],Vector2(x,bar.end.y+9),16,8,GOLD if rank>=i else FADED)
	page_controls(items.size(),9)
	for i in mini(9,items.size()-list_page*9):
		var item = items[i+list_page*9]
		var waiting: bool = item.size()>6 and not s.completed.has(item[6])
		var detail: String = "Done" if s.completed.has(item[0]) else ("Rank "+Data.RANKS[item[3]] if rank<item[3] else ("After earlier" if waiting else "%d / %d" % [s.counters.get(item[0],0),item[2]]))
		row(Rect2(68,126+17*i,524,17),["detail"],item[4],"%s    +%d MP" % [detail,item[5]],rank<item[3] or waiting)
		var picture: Texture2D = build.icon(challenge_ability(s,hero,item[1]))
		if picture:draw_texture_rect(picture,Rect2(49,126+17*i,17,17),false,Color(.65,.62,.6) if rank<item[3] or waiting else Color.WHITE)
		else:draw_texture_rect(star_icon,Rect2(52,129+17*i,11,11),false,Color(.6,.55,.5))
		# A thin running tally under each open lesson.
		if not s.completed.has(item[0]) and rank>=item[3] and not waiting:
			progress_bar(Rect2(438,139+17*i,62,4),clampf(float(s.counters.get(item[0],0))/item[2],0,1),GOLD)
	var reward: String = "Next "+Data.RANKS[rank+1]+"   "+Data.rank_reward(hero,rank+1) if rank<5 else Data.rank_reward(hero,5)
	body(reward,Vector2(320,305),540,10,GOLD)

# The ability a lesson is about, so its icon can stand beside the row.
func challenge_ability(s,hero: String,event: String) -> String:
	if event.begins_with("hit.") or event.begins_with("cast."):return event.get_slice(".",1)
	var kit = load("res://resources/combat/%s.tres" % hero)
	match event:
		"basic","combo":return kit.combo[0] if kit and not kit.combo.is_empty() else ""
		"dodge","follow":return build.dodge_of(hero)
		"signature":return s.loadout(hero).active[0]
	return ""

# Equips an ability into the chosen slot, or the first open one of its kind.
func equip_from_library(hero: String,id: String,slot := -1):
	var state = game.progression
	var kind: String = Data.ABILITIES[id][3] if id!="" else choose_kind
	var target := slot if slot>0 else choose_slot
	var loadout: Dictionary = state.loadout(hero)
	if target<0 and id!="":
		for i in range(1,state.slot_count(hero,kind)):
			if loadout[kind][i]=="":
				target = i
				break
		if target<0:
			notice("Choose a slot to replace first.",kind+"")
			return
	if state.equip(hero,kind,target,id):
		var key := "slot_%s_%d" % [kind,target]
		flash[key] = 1.0
		choose_slot = -1
		choose_key = ""
		cursor = 0
	else:refuse(id,hero)

func refuse(id: String,hero: String):
	var state = game.progression
	var card = Data.ABILITIES.get(id)
	if card==null:return
	if card[2]==0:notice("A signature stays with its guest.",id)
	elif state.eligible(hero,id) and id in state.loadout(hero)[card[3]]:notice("Already in your build.",id)
	elif state.eligible(hero,id):notice("Pick a matching slot.",id)
	else:notice("Needs %s rank %s." % [Data.NAMES[card[1]],Data.RANKS[card[2]]],id)

func notice(text: String,key: String):
	message = text
	message_time = 1.8
	shake = .35
	shake_key = "lib_"+key

func finish_drag(at: Vector2):
	var id := drag_id
	var moved := dragging
	drag_id = ""
	dragging = false
	var hero: String = Data.HEROES[hero_index]
	if not moved:
		for i in buttons.size():
			if buttons[i][0].has_point(at):
				activate(buttons[i][1])
				return
		return
	for button in buttons:
		if button[1][0]=="slot" and button[0].has_point(at):
			if Data.ABILITIES[id][3]==button[1][1]:equip_from_library(hero,id,button[1][2])
			else:
				notice("That slot holds %ss." % button[1][1],id)
			return
	notice("Drop it on a slot.",id)

func grid_step(e: InputEvent) -> bool:
	if tab!=2 or vendor or buttons.is_empty() or cursor<build.library_first or cursor>=build.library_first+mini(24,build.library_count-list_page*24):return false
	var step := Vector2i.ZERO
	if e.is_action_pressed("left"):step.x = -1
	elif e.is_action_pressed("right"):step.x = 1
	elif e.is_action_pressed("up"):step.y = -1
	elif e.is_action_pressed("down"):step.y = 1
	else:return false
	var n: int = cursor-build.library_first
	var count: int = mini(24,build.library_count-list_page*24)
	var next: int = n+step.x+step.y*6
	if step.y!=0 and (next<0 or next>=count):
		# Past the top or bottom: step out to the slot column or wrap.
		next = posmod(next,count) if step.y>0 else clampi(next,0,count-1)
	elif step.x!=0 and (next<0 or next>=count):
		list_page = maxi(0,list_page+step.x) if (list_page+step.x)*24<build.library_count else list_page
		cursor = build.library_first
		return true
	cursor = build.library_first+clampi(next,0,count-1)
	return true

func ability_rows(s,hero: String):
	focus_key = ""
	build.draw(s,hero)
	if drag_id!="" and dragging:
		var texture = build.icon(drag_id)
		var at := mouse_at
		if texture:draw_texture_rect(texture,Rect2(at-Vector2(19,19),Vector2(38,38)),false,Color(1,1,1,.92))

func old_ability_rows(s,hero: String):
	var loadout: Dictionary = s.loadout(hero)
	var kit: Dictionary = Data.Order.KITS[hero]
	fit(Data.NAMES[hero],Vector2(258,99),350,1.0,GOLD)
	if hero=="hyppoe" and choose_slot<0:
		var r := Rect2(470,89,116,20)
		var focus := cursor==buttons.size()
		paper(r,Color("82634c") if focus else Color("6a5141"),GOLD)
		buttons.append([r,["spellbook"]])
		fit("Back" if spellbook else "Spellbook",r.get_center(),108,.74)
		if spellbook:
			spell_rows(s)
			return
	if choose_slot>=0:
		var items := [""]
		for id in Data.ABILITIES:
			if Data.ABILITIES[id][3]==choose_kind and Data.ABILITIES[id][2]>0:items.append(id)
		page_controls(items.size(),7)
		for i in mini(7,items.size()-list_page*7):
			var id: String = items[i+list_page*7]
			var r := Rect2(53,120+23*i,534,22)
			if id.is_empty():
				row(r,["equip",""],"Empty slot","")
				continue
			var item = Data.ABILITIES[id]
			var other: bool = id in loadout[choose_kind] and loadout[choose_kind][choose_slot]!=id
			var ready: bool = s.eligible(hero,id) and not other
			var detail: String = "Already slotted" if other else (("Lv "+str(s.owned(id)) if choose_kind=="active" else "Ready") if ready else Data.NAMES[item[1]]+" "+Data.RANKS[item[2]])
			row(r,["equip",id] if ready else ["locked",id],item[0],detail,not ready)
	else:
		fit(kit.style,Vector2(320,117),540,.74)
		row(Rect2(53,129,534,22),["loadout"],"Loadout "+str(s.selected[hero]+1),"Enter to change")
		for j in 6:
			var kind := "active" if j<3 else "passive"
			var slot := j%3
			var id: String = loadout[kind][slot]
			var label: String = Data.ABILITIES[id][0] if Data.ABILITIES.has(id) else ("Reserved" if slot==0 else "Empty")
			var ready: bool = slot<s.slot_count(hero,kind)
			var detail: String = ["RMB   Signature","Q","F","Innate","Passive","Passive"][j] if ready else "Rank "+Data.RANKS[[0,1,3,0,2,4][j]]
			row(Rect2(53,151+j*20,534,19),["slot",kind,slot],label,detail,not ready)
		var ult: String = kit.ultimate
		if not ult.is_empty():
			fit(Data.Order.ULTIMATES[ult][0]+("   X" if s.rank(hero)>=2 else "   Rank C"),Vector2(320,283),535,.72,GOLD)
	if cursor<buttons.size():
		var action = buttons[cursor][1]
		var id: String = loadout[action[1]][action[2]] if action[0]=="slot" else action[1] if action[0] in ["equip","locked"] else ""
		if Data.ABILITIES.has(id):
			var detail: String = Data.ABILITIES[id][4]
			if Data.ABILITIES[id][3]=="active":
				var level: int = s.owned(id)
				var m := Moves.get_move(id)
				detail += "   Lv %d  %d power  %.2fs" % [level,m.damage+level,m.cool*(1-.06*level)*(.92 if "eddy" in loadout.passive else 1.0)]
			fit(detail,Vector2(320,305),535,.77,GOLD)

func progress_bar(r: Rect2,amount: float,tint: Color):
	board(r,Color("382a27"))
	if amount<=0:return
	var fill := Rect2(r.position+Vector2(1,1),Vector2(maxf(3.0,(r.size.x-2)*amount),r.size.y-2))
	draw_colored_polygon(panel_outline(fill),tint)

func milestones(s):
	var titles := {"patched":"Helped Tack","rain":"Solved the rain caps","puddle.key":"Found the island key",
		"rain.diary":"Found the rain diary","lookout":"The lost lookout","nook":"The dry nook","well":"The well",
		"roots.pickled_pea":"The Pickled Pea","roots.choir":"Brass Choir","roots.gardener":"Defeated The Gardener","conservatory.shutters":"Three Shutters","conservatory.mother_bloom":"Defeated Mother Bloom","mushrooms.chorus":"The Chorus","mushrooms.spore_king":"Defeated the Spore King","odd.two_c":"Kindred Oddities"}
	var i := 0
	for id in Data.MILESTONES:
		var reward = Data.MILESTONES[id]
		var found: bool = s.facts.has(id)
		var col := i/7
		var label: String = titles.get(id,id) if found else "Undiscovered"
		row(Rect2(46+col*277,110+(i%7)*24,271,22),["detail"],label,
			("%s%d Scraps" % ["Star + " if reward[0] else "",reward[1]]) if found else ("Star" if reward[0] else "Scraps"),not found)
		i += 1

func accomplishment_rows(s):
	var done := 0
	var items := []
	var concealed := false
	for id in Accomplishments.ITEMS:
		var entry: Array = Accomplishments.ITEMS[id]
		var complete: bool = s.accomplishments.get(id,0)>=entry[3]
		if complete:done += 1
		if not complete and entry[5]=="hidden":concealed = true
		else:items.append(id)
	if concealed:items.append("")
	fit("%d / %d completed" % [done,Accomplishments.ITEMS.size()],Vector2(320,97),350,.86,GOLD)
	if s.keepsakes.has("cosmetic.sprout_seal"):
		draw_texture_rect(stamps.sprout,Rect2(553,25,30,28),false)
	page_controls(items.size(),7)
	for i in mini(7,items.size()-list_page*7):
		var id: String = items[i+list_page*7]
		var r := Rect2(45+278*(i/8),108+21*(i%8),272,21)
		if cursor==i:paper(r,Color("705643"),GOLD)
		buttons.append([r,["detail",id]])
		if id.is_empty():
			body("Undiscovered",Vector2(r.position.x+92,r.get_center().y),130,10,FADED,HORIZONTAL_ALIGNMENT_LEFT)
			continue
		var entry: Array = Accomplishments.ITEMS[id]
		var count: int = s.accomplishments.get(id,0)
		var complete: bool = count>=entry[3]
		var mysterious: bool = entry[5]=="mysterious" and not complete
		var tint: Color = Accomplishments.COLORS[entry[4]]
		if not mysterious:draw_texture_rect(stamps[id],Rect2(r.position.x+1,r.position.y+1,20,20),false,Color.WHITE if complete else Color(.82,.80,.75))
		body("A mystery" if mysterious else entry[0],Vector2(r.position.x+92,r.get_center().y),130,10,CREAM if complete else FADED,HORIZONTAL_ALIGNMENT_LEFT)
		if not mysterious:
			body(Accomplishments.RARITY[entry[4]],Vector2(r.position.x+190,r.get_center().y),58,8,tint)
			var start := r.position+Vector2(222,11)
			progress_bar(Rect2(start+Vector2(0,-3),Vector2(42,6)),clampf(float(count)/entry[3],0,1),tint)
	if cursor<items.size():
		var id: String = items[cursor]
		if not id.is_empty():
			var entry: Array = Accomplishments.ITEMS[id]
			var count: int = s.accomplishments.get(id,0)
			if entry[5]=="mysterious" and count<entry[3]:
				body(entry[8],Vector2(320,294),540,11,GOLD)
			else:
				var extra := ""
				if entry.size()>7:
					extra = {"star":" + Star","cosmetic.sprout_seal":" + Sprout seal","lore.pea_label":" + Lore clue"}.get(entry[7],"")
				body("%s   %d / %d   %d Scraps%s" % [entry[1],count,entry[3],entry[6],extra],Vector2(320,294),540,11,GOLD)

func shop_rows(s):
	if scrap_icon:draw_texture_rect(scrap_icon,Rect2(224,60,24,24),false)
	fit("Scraps  "+str(s.scraps),Vector2(333,72),500,1.04,GOLD)
	var items = Data.GLOBALS.keys()
	for id in Data.ABILITIES:
		if Data.ABILITIES[id][3]=="active":items.append(id)
	page_controls(items.size(),7)
	for i in mini(7,items.size()-list_page*7):
		var id: String = items[i+list_page*7]
		var level: int = s.owned(id)
		var costs: Array = s.costs(id)
		var name: String = Data.GLOBALS[id][0] if Data.GLOBALS.has(id) else Data.ABILITIES[id][0]
		var cost := "Max" if level>=costs.size() else str(costs[level])+" Scraps"
		row(Rect2(60,96+i*26,520,24),["buy",id],name,"Lv %d / %d   %s" % [level,costs.size(),cost])
	if cursor<buttons.size() and buttons[cursor][1][0]=="buy":
		var id: String = buttons[cursor][1][1]
		var level: int = s.owned(id)
		var next: int = mini(level+1,s.costs(id).size())
		var values := "Lv %d -> Lv %d" % [level,next] if level!=next else "Fully upgraded"
		if not Data.GLOBALS.has(id):
			var move = Moves.get_move(id)
			values = "%d -> %d damage   %.2fs -> %.2fs cooldown" % [move.damage+level,move.damage+next,move.cool*(1-.06*level),move.cool*(1-.06*next)]
			var reach := "%d -> %d reach   %.2fs -> %.2fs active" % [roundi(move.reach*(1+.05*level)),roundi(move.reach*(1+.05*next)),move.live*(1+.04*level),move.live*(1+.04*next)]
			fit(reach,Vector2(320,288),525,.79,GOLD)
		else:
			fit(Data.GLOBALS[id][1],Vector2(320,288),525,.79,GOLD)
			var per := {"heart":2,"force":1,"guard":20,"pace":4}
			var unit: String = {"heart":"max HP","force":"basic damage","guard":"% push reduction","pace":"% speed"}[id]
			values = "+%s -> +%s %s" % [level*per[id],next*per[id],unit]
		fit(values,Vector2(320,306),525,.73,CREAM)
	var talk := Rect2(484,56,104,28)
	if cursor==buttons.size():paper(talk,Color("705643"),GOLD)
	buttons.append([talk,["talk"]])
	write("Talk",talk.get_center(),.84)

