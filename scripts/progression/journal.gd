extends "res://scripts/menus/ink.gd"
const Data = preload("res://resources/progression/odd.gd")
const Accomplishments = preload("res://resources/progression/accomplishments.gd")
const Moves = preload("res://resources/combat/moves.gd")
const GOLD = Color("ecd096")
const CREAM = Color("f2e6cc")
const FADED = Color("b3a28f")
const Motion = preload("res://scripts/transitions/motion.gd")
const CHART := Rect2(42,86,556,217)
var stamps := {}
var portraits := {}
var pan := Vector2.ZERO
var pan_goal := Vector2.ZERO
var zoom := 1.0
var zoom_goal := 1.0
var dragging := false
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

func allowed() -> bool:
	var w = game.current
	if visible or game.get_node("Maps/Atlas").expanded or not is_instance_valid(w) or not w is Node2D or w.process_mode==Node.PROCESS_MODE_DISABLED:return false
	if game.get_node("Wipe").busy or w.stopped or w.departing or w.bubble.active or w.defeat>0:return false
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
	if shop and (not w.indoors or w.dungeon or w.inside!="workshop" or not w.focus or w.focus.key!="brass"):return
	vendor = shop
	tab = 3 if shop else 0
	cursor = 0
	hero_index = game.index
	choose_slot = -1
	list_page = 0
	node_id = Data.HEROES[hero_index]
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
	pan = pan.lerp(pan_goal,1.0-exp(-15.0*dt))
	zoom = lerpf(zoom,zoom_goal,1.0-exp(-15.0*dt))
	if not visible:
		var state = game.progression
		notice_seconds -= dt
		if notice_seconds<=0 and not state.notices.is_empty() and game.current is Node2D:
			notice_seconds = 3.2
			recent = state.notices.pop_front()
	queue_redraw()

func _input(e):
	if not visible or e.is_echo():return
	if closing:
		get_viewport().set_input_as_handled()
		return
	if browse(e):
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("back"):
		if choose_slot>=0:
			cursor = choose_slot+(3 if choose_kind=="passive" else 0)+1
			choose_slot = -1
			list_page = 0
		else:close()
	elif e.is_action_pressed("progression"):close()
	elif e.is_action_pressed("left") or e.is_action_pressed("right"):
		if choose_slot<0 and not vendor:
			tab = posmod(tab+(1 if e.is_action_pressed("right") else -1),5)
			cursor = 0
			list_page = 0
	elif e.is_action_pressed("up") or e.is_action_pressed("down"):
		if not buttons.is_empty():cursor = posmod(cursor+(1 if e.is_action_pressed("down") else -1),buttons.size())
	elif e.is_action_pressed("confirm") and cursor<buttons.size():activate(buttons[cursor][1])
	elif e is InputEventKey and e.pressed and e.keycode==KEY_TAB and not vendor:
		hero_index = posmod(hero_index+1,Data.HEROES.size())
		node_id = Data.HEROES[hero_index]
		list_page = 0
		choose_slot = -1
		cursor = 0
	elif e is InputEventMouseMotion or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and not vendor and e.position.y<83 and e.position.y>50:
			tab = clampi(int((e.position.x-44)/111),0,4)
			choose_slot = -1
			list_page = 0
			cursor = 0
		else:
			for i in buttons.size():
				if buttons[i][0].has_point(e.position):
					cursor = i
					if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:activate(buttons[i][1])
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
		"loadout":
			if state.unlocked_heroes.has(hero):state.select(hero,(state.selected[hero]+1)%3)
		"slot":
			if state.unlocked_heroes.has(hero) and action[2]>0 and action[2]<state.slot_count(hero,action[1]):
				list_page = 0
				choose_kind = action[1]
				choose_slot = action[2]
				cursor = 0
		"equip":
			if state.equip(hero,choose_kind,choose_slot,action[1]):
				cursor = choose_slot+(3 if choose_kind=="passive" else 0)+1
				choose_slot = -1
				list_page = 0
		"buy":
			state.purchase(action[1],vendor and game.current.inside=="workshop")
		"talk":
			var workshop = game.current
			await close()
			if game.current==workshop:workshop.speak(workshop.sites.brass)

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
	fit(label,Vector2(r.position.x+r.size.x*.34,r.get_center().y),r.size.x*.63,.86,tint)
	if not detail.is_empty():fit(detail,Vector2(r.position.x+r.size.x*.81,r.get_center().y),r.size.x*.35,.76,tint)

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
		write("%d Stars" % s.stars.size(),Vector2(164,38),1.02,GOLD)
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
	fit("Right drag   Wheel zoom   C center   Enter select   Esc back" if tab==0 and not vendor else "Arrows select   Tab guest   Wheel or PgUp / PgDn pages   Esc back",Vector2(320,329),542,.73,GOLD)

func browse(e: InputEvent) -> bool:
	if e is InputEventMouseButton:
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			for button in page_buttons:
				if button[0].has_point(e.position):
					activate(button[1])
					return true
		if not vendor and tab==0 and e.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_MIDDLE]:
			dragging = e.pressed and CHART.has_point(e.position)
			return true
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var dir := 1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1
			if tab==0 and not vendor:
				var new_zoom := clampf(zoom_goal+dir*.16,.78,2.25)
				if CHART.has_point(e.position):
					pan_goal = (pan_goal+CHART.get_center()-e.position)*new_zoom/zoom_goal-CHART.get_center()+e.position
				zoom_goal = new_zoom
			else:
				list_page = maxi(0,list_page-dir)
				cursor = 0
			return true
	if dragging and e is InputEventMouseMotion:
		pan_goal = (pan_goal+e.relative).clamp(Vector2(-370,-180),Vector2(370,180))
		return true
	if e is InputEventKey and e.pressed and e.keycode in [KEY_PAGEUP,KEY_PAGEDOWN]:
		list_page = maxi(0,list_page+(1 if e.keycode==KEY_PAGEDOWN else -1))
		cursor = 0
		return true
	if tab==0 and e is InputEventKey and e.pressed and e.keycode==KEY_C:
		pan_goal = Vector2.ZERO
		zoom_goal = 1.0
		return true
	return false

func chart_point(id: String) -> Vector2:
	var point: Vector2 = Data.ROSTER_TREE[id].at
	point.y = 99+(point.y-106)*.89
	return CHART.get_center()+(point-CHART.get_center())*zoom+pan

func tree(s):
	var clip := PackedVector2Array([CHART.position,Vector2(CHART.end.x,CHART.position.y),CHART.end,Vector2(CHART.position.x,CHART.end.y)])
	for id in Data.ROSTER_TREE:
		if id=="hyppoe":continue
		for parent in Data.ROSTER_TREE[id].ranks:
			var a := chart_point(parent)
			var b := chart_point(id)
			var path := PackedVector2Array([a,a.lerp(b,.46)+Vector2(4,-3),b])
			for fragment in Geometry2D.intersect_polyline_with_polygon(path,clip):
				draw_polyline(fragment,Color("a58264"),1.8,true)
	var convergence := chart_point("hyppoe")
	for key in ["necromancer","dj","toaster"]:
		var path := PackedVector2Array([chart_point(key),convergence])
		for fragment in Geometry2D.intersect_polyline_with_polygon(path,clip):
			draw_polyline(fragment,Color("867773"),1.4,true)
	for id in Data.ROSTER_TREE:
		var at := chart_point(id)
		var r := Rect2(at-Vector2(44,13)*zoom,Vector2(88,27)*zoom)
		if not CHART.encloses(r):continue
		var status: String = s.node_state(id)
		var selected: bool = node_id==id or cursor==buttons.size()
		var border := GOLD if selected or s.rank(id)==5 else Color("99836d")
		var color: Color = {"Unlocked":Color("684f3e"),"Available":Color("716145"),
			"Locked":Color("4f453e"),"Not Implemented":Color("4d4847")}[status]
		paper(r,color,border)
		buttons.append([r,["node",id]])
		var artwork = portraits.get(id)
		if artwork:
			draw_texture_rect(artwork,Rect2(at+Vector2(-43,-13)*zoom,Vector2(31,26)*zoom),false,Color.WHITE if status!="Locked" else Color("ac9e8e"))
		var shift := 11.0 if artwork else 0.0
		fit(Data.NAMES[id].trim_prefix("The "),at+Vector2(shift,-4)*zoom,(62 if artwork else 83)*zoom,.74*zoom)
		if s.rank(id)==5 and id in Data.HEROES:
			draw_texture_rect(star_icon,Rect2(at+Vector2(35,-12)*zoom,Vector2(8,8)*zoom),false,GOLD)
		var note: String = Data.RANKS[s.rank(id)]+"  "+status if id in Data.HEROES else "Not Implemented"
		fit(note,at+Vector2(shift,6)*zoom,(65 if artwork else 83)*zoom,.56*zoom,GOLD if selected else FADED)
	var requirements := PackedStringArray()
	var needed: Dictionary = Data.needs(node_id) if node_id!="hyppoe" else {}
	for id in needed:requirements.append(Data.NAMES[id].trim_prefix("The ")+" "+Data.RANKS[needed[id]])
	var description := "Requires "+", ".join(requirements) if not requirements.is_empty() else "Starting guest"
	if node_id=="hyppoe":description = "Requires S rank on all sixteen other guests"
	var status: String = s.node_state(node_id)
	var actionable: bool = status=="Available" or (status=="Unlocked" and not game.current.dungeon)
	fit(Data.NAMES[node_id]+"   "+description,Vector2(258 if actionable else 320,312),420 if actionable else 545,.73,GOLD)
	if actionable:
		var button := Rect2(485,299,104,23)
		paper(button,Color("6a5141"),GOLD)
		buttons.append([button,["join" if status=="Available" else "play"]])
		fit("Invite" if status=="Available" else "Switch guest",button.get_center(),98,.74)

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
	fit(Data.NAMES[hero]+"   "+Data.RANKS[rank]+"   "+str(s.mp[hero])+" MP"+("   MASTER" if rank==5 else ""),Vector2(260,101),365,1.0,GOLD)
	var progress: float = minf(1.0,float(s.mp[hero])/1000)
	draw_rect(Rect2(54,117,410,3),Color("766254"))
	draw_rect(Rect2(54,117,410*progress,3),GOLD)
	page_controls(items.size(),9)
	for i in mini(9,items.size()-list_page*9):
		var item = items[i+list_page*9]
		var waiting: bool = item.size()>6 and not s.completed.has(item[6])
		var detail: String = "Done" if s.completed.has(item[0]) else ("Rank "+Data.RANKS[item[3]] if rank<item[3] else ("After earlier" if waiting else "%d / %d" % [s.counters.get(item[0],0),item[2]]))
		row(Rect2(48,126+17*i,544,17),["detail"],item[4],"%s    +%d MP" % [detail,item[5]],rank<item[3] or waiting)
	var reward: String = "Next "+Data.RANKS[rank+1]+"   "+Data.rank_reward(hero,rank+1) if rank<5 else Data.rank_reward(hero,5)
	fit(reward,Vector2(320,303),540,.76,GOLD)

func ability_rows(s,hero: String):
	var loadout: Dictionary = s.loadout(hero)
	var kit: Dictionary = Data.Order.KITS[hero]
	fit(Data.NAMES[hero],Vector2(258,99),350,1.0,GOLD)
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

func milestones(s):
	var titles := {"patched":"Helped Tack","rain":"Solved the rain caps","puddle.key":"Found the island key",
		"rain.diary":"Found the rain diary","lookout":"The lost lookout","nook":"The dry nook","well":"The well",
		"roots.pickled_pea":"The Pickled Pea","roots.choir":"Brass Choir","roots.gardener":"Defeated The Gardener","odd.two_c":"Kindred Oddities"}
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
			fit("Undiscovered",Vector2(r.position.x+95,r.get_center().y),135,.75,FADED)
			continue
		var entry: Array = Accomplishments.ITEMS[id]
		var count: int = s.accomplishments.get(id,0)
		var complete: bool = count>=entry[3]
		var mysterious: bool = entry[5]=="mysterious" and not complete
		var tint: Color = Accomplishments.COLORS[entry[4]]
		if not mysterious:draw_texture_rect(stamps[id],Rect2(r.position.x+1,r.position.y+1,20,20),false,Color.WHITE if complete else Color(.82,.80,.75))
		fit("A mystery" if mysterious else entry[0],Vector2(r.position.x+90,r.get_center().y),130,.72,CREAM if complete else FADED)
		if not mysterious:
			fit(Accomplishments.RARITY[entry[4]],Vector2(r.position.x+192,r.get_center().y),52,.58,tint)
			var start := r.position+Vector2(222,11)
			draw_line(start,start+Vector2(40,0),Color("382a27"),5,true)
			if count>0:draw_line(start,start+Vector2(40.0*count/entry[3],0),tint,4,true)
	if cursor<items.size():
		var id: String = items[cursor]
		if not id.is_empty():
			var entry: Array = Accomplishments.ITEMS[id]
			var count: int = s.accomplishments.get(id,0)
			if entry[5]=="mysterious" and count<entry[3]:
				fit(entry[8],Vector2(320,294),530,.82,GOLD)
			else:
				var extra := ""
				if entry.size()>7:
					extra = {"star":" + Star","cosmetic.sprout_seal":" + Sprout seal","lore.pea_label":" + Lore clue"}.get(entry[7],"")
				fit("%s   %d / %d   %d Scraps%s" % [entry[1],count,entry[3],entry[6],extra],
					Vector2(320,294),530,.80,GOLD)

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

