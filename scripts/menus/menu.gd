extends "res://scripts/menus/ink.gd"
signal navigate(screen,index)
const GOLD = Color("ffbf62")
var screen: String
var roster: Array
var prefs: Dictionary
var actors := []
var guests := []
var index := 0
var focus := 0
var time := 0.0
var hovered := -1
const Codec = preload("res://scripts/save/codec.gd")
var suspended_playable := false
const SEAL = preload("res://assets/illustrated/kept_sprout.svg")

func setup(mode,profiles,selected,settings):
	screen = mode
	roster = profiles
	index = selected
	prefs = settings
	if screen=="slots":get_parent().list_slots()
	if screen=="suspended":suspended_playable = Codec.playable_run(get_parent().saved_run)
	guests = [0,1] if screen=="title" or get_parent().active_slot<0 else []
	if guests.is_empty():
		for i in roster.size():
			if prefs.progression.unlocked_heroes.has(Codec.Progress.Data.HEROES[i]):guests.append(i)
	if index not in guests and screen=="pick":index = guests.front()
	for i in guests:
		var actor := preload("res://scenes/characters/actor.tscn").instantiate()
		add_child(actor)
		actor.setup(roster[i])
		actor.phase = i*3
		actors.append(actor)
	for layer in [$Bough,$Key,$Front,$Lettering,$Choices]:layer.visible = screen=="title"
	$Leaves.visible = prefs.waves
	for j in 3:
		var button = $Choices.get_child(j)
		button.label = ["Play","Settings","Quit"][j]
		button.position = Vector2(178,option_y(j))

func _process(dt):
	time += dt
	if screen=="title":
		$Key.rotation = .085*sin(time*1.9) if prefs.waves else 0.0
		for j in 3:$Choices.get_child(j).active = focus==j
	for i in actors.size():
		var a = actors[i]
		var pick := screen=="pick"
		a.visible = screen in ["title","pick"]
		var guest: int = guests[i]
		var slot := (i+.5)/guests.size()
		var target: float = ([3.5,2.92][i%2] if not pick else (minf(3.0,12.0/guests.size()) if index==guest else minf(2.0,9.0/guests.size())))
		a.scale = a.scale.lerp(Vector2.ONE*target,minf(1,dt*13))
		a.modulate = Color.WHITE if not pick or index==guest else Color("b6ada2")
		a.position = Vector2(640*slot if pick else 411+i*108,(215 if pick else 269+i*14)+maxf(0,.51-time)*-115)
		a.animate(dt,Vector2(22,23) if pick and index==guest and fmod(time,4)<1.35 else Vector2.ZERO,false)
		if i==1:
			a.get_node("Body").flip_h = true
	queue_redraw()

func options() -> Array:
	if screen=="settings":
		return ["Master  %d"%prefs.master,"Voice  %d"%prefs.voice,"Text speed  %d"%prefs.speed,"Motion FX  "+("On" if prefs.waves else "Off"),"Fullscreen  "+("On" if DisplayServer.window_get_mode()==3 else "Off"),
			"Minimap  "+("On" if prefs.mini else "Off"),"Map size  "+["Small","Medium","Large"][prefs.small],
			"Map opacity  %d"%[prefs.paper*10],"Map motion  "+("Reduced" if prefs.still else "Full"),"Pixelation  "+["Off","Subtle","Classic"][prefs.pixelation],"Back"]
	return ["Play","Settings","Quit"]

func option_y(i: int) -> int:
	return 72+i*25 if screen=="settings" else 228+i*39

func _draw():
	if screen=="pick":
		write("Who are you?",Vector2(320,41),2.1)
		for i in guests.size():
			var guest: int = guests[i]
			var x := 640*(i+.5)/guests.size()
			fit_line(roster[guest].title,Vector2(x,243),590.0/guests.size(),1.35,GOLD if guest==index else Color.WHITE)
			if guest==index:
				write(">",Vector2(x-minf(78.0,260.0/guests.size())+sin(time*5)*3,157),1.5,GOLD)
		write(roster[index].description,Vector2(320,278),.95)
		write("Back",Vector2(107,323),1.3,GOLD if hovered==-2 else Color.WHITE)
		write("Enter woods",Vector2(483,323),1.45,GOLD if hovered==-3 else Color.WHITE)
		return
	if screen=="title":
		if not get_parent().save_status.is_empty():
			write(get_parent().save_status,Vector2(180,337),.72,GOLD)
		return
	if screen=="slots":
		draw_slots()
		return
	if screen=="suspended":
		draw_suspended()
		return
	board(Rect2(156,12,328,338),Color("4a3a31ee"))
	write("Settings",Vector2(320,38),1.75,GOLD)
	var labels := options()
	for i in labels.size():
		var active := focus==i
		var y := option_y(i)+maxf(.41+i*.045-time,0)*80
		var tint := GOLD if active else Color("f4e7cf")
		if active:board(Rect2(172,y-11,296,22),Color("6b503d"),true)
		# The label sits on the left, its current value on the right.
		var parts: PackedStringArray = labels[i].split("  ",false)
		if parts.size()<2:
			body(parts[0],Vector2(320,y),260,13,tint)
			continue
		body(parts[0],Vector2(268,y),148,12,tint,HORIZONTAL_ALIGNMENT_LEFT)
		body("<  "+parts[1]+"  >" if active else parts[1],Vector2(396,y),120,12,tint,HORIZONTAL_ALIGNMENT_RIGHT)

func slot_card(i: int) -> Rect2:
	return Rect2(37+192*i,94,182,178)

func fit_line(line: String,at: Vector2,width: float,size_factor: float,tint := Color.WHITE):
	write(line,at,minf(size_factor,width/maxf(1,measure(line))),tint)

func draw_slots():
	draw_rect(Rect2(0,0,640,360),Color("2a211cc9"))
	write("The Things We Keep",Vector2(320,48),1.85,GOLD,999,0,true)
	for i in 3:
		var entry: Dictionary = get_parent().slot_rows[i]
		var card := slot_card(i)
		var x := card.get_center().x
		board(card,Color("654d3f") if focus==i else Color("4d4036"),focus==i)
		write("Slot %d" % (i+1),Vector2(x,118),1.06,GOLD if focus==i else Color.WHITE)
		if entry.status not in ["ready","recovered"]:
			var line: String = {"empty":"New journey","damaged":"Save damaged","newer":"Newer game version"}[entry.status]
			fit_line(line,Vector2(x,174),158,.89)
			continue
		var data: Dictionary = entry.data
		var elapsed := int(data.playtime)
		write("%d:%02d:%02d" % [elapsed/3600,(elapsed/60)%60,elapsed%60],Vector2(x,143),.79)
		var stars: int = data.progress.stars.size()
		fit_line("%d %s   %d Scraps" % [stars,"Star" if stars==1 else "Stars",data.progress.scraps],Vector2(x,163),155,.77)
		var heroes: Dictionary = data.progress.get("unlocked_heroes",{"nobody":true,"puddle":true})
		var guests := PackedStringArray()
		for id in Codec.Progress.Data.HEROES:
			if heroes.has(id):guests.append(Codec.Progress.Data.NAMES[id])
		if heroes.size()>guests.size():guests.append("+%d" % (heroes.size()-guests.size()))
		fit_line(" / ".join(guests),Vector2(x,190),146,.75)
		if data.progress.get("keepsakes",{}).has("cosmetic.sprout_seal"):
			draw_texture_rect(SEAL,Rect2(x+53,105,23,23),false)
		var progress := "%d tiers   %d accomplished" % [data.progress.get("tier_clears",{}).size(),accomplished_count(data.progress)]
		fit_line(progress,Vector2(x,217),158,.74)
		var status := "Suspended run" if not data.get("run",{}).is_empty() else "Continue journey"
		if entry.status=="recovered":status = "Backup recovered"
		fit_line(status,Vector2(x,243),158,.82,GOLD)
	write("Arrows  Select     Enter  Open     Esc  Back",Vector2(320,315),.85,GOLD)

func accomplished_count(progress: Dictionary) -> int:
	var count := 0
	var items := Codec.Progress.Accomplishments.ITEMS
	for id in items:
		if progress.get("accomplishments",{}).get(id,0)>=items[id][3]:count += 1
	return count

func draw_suspended():
	draw_rect(Rect2(0,0,640,360),Color("2a211ce0"))
	board(Rect2(102,37,436,284),Color("524034"),true)
	var entry: Dictionary = get_parent().saved_run
	write("A Run on Hold",Vector2(320,77),1.7,GOLD,999,0,true)
	if suspended_playable:
		var room: Dictionary = entry.layout.rooms[entry.room]
		fit_line(room.title,Vector2(320,130),370,1.29)
		write("%s   %s" % [Codec.Progress.Data.NAMES[entry.hero],Codec.Run.Difficulty.TIERS[entry.tier].name],Vector2(320,162),.94)
		write("%d HP   %d unbanked Scraps" % [entry.stats.hp,entry.unbanked],Vector2(320,194),.88,GOLD)
		write("Resume at the room entrance",Vector2(320,225),.87)
		write("Enter  Resume     Esc  Save slots",Vector2(320,276),.87,GOLD)
	else:
		write("This room is unavailable.",Vector2(320,156),1.0)
		fit_line("Enter  Return to the woods     Esc  Save slots",Vector2(320,276),388,.87,GOLD)

func adjust(step: int):
	match focus:
		0,1:
			var key := "master" if focus==0 else "voice"
			prefs[key] = clampi(prefs[key]+step,0,10)
			AudioServer.set_bus_volume_linear(0,prefs.master*.1)
		2: prefs.speed = clampi(prefs.speed+step*8,8,80)
		3: prefs.waves = not prefs.waves
		4: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==3 else DisplayServer.WINDOW_MODE_FULLSCREEN)
		5: prefs.mini = not prefs.mini
		6: prefs.small = posmod(prefs.small+step,3)
		7: prefs.paper = clampi(prefs.paper+step,7,10)
		8: prefs.still = not prefs.still
		9: get_parent().set_pixelation(posmod(prefs.pixelation+step,3))
		10: navigate.emit("title",index)

func _input(e):
	if get_parent().get_node("Wipe").busy:return
	if e.is_action_pressed("back"):
		if screen in ["pick","suspended"]:navigate.emit("slots",index)
		elif screen!="title":navigate.emit("title",index)
		return
	var step := int(e.is_action_pressed("right"))-int(e.is_action_pressed("left"))
	var vertical := int(e.is_action_pressed("down"))-int(e.is_action_pressed("up"))
	var click = e is InputEventMouseButton and e.pressed and e.button_index==1
	if e is InputEventMouseMotion and (time<.35 or e.relative.is_zero_approx()):return
	if screen=="slots":
		focus = posmod(focus+step+vertical,3)
		var clicked := false
		if click or e is InputEventMouseMotion:
			for i in 3:
				if slot_card(i).has_point(e.position):
					focus = i
					clicked = click
					break
		if clicked or e.is_action_pressed("confirm"):get_parent().open_slot(focus)
		return
	if screen=="suspended":
		if e.is_action_pressed("confirm") or (click and Rect2(132,250,376,56).has_point(e.position)):
			if suspended_playable:get_parent().resume_run()
			else:get_parent().continue_world()
		return
	if click or e is InputEventMouseMotion:
		hovered = -1
		var p: Vector2 = e.position
		if screen=="pick":
			if p.y>300:
				if absf(p.x-107)<66: hovered = -2
				if absf(p.x-483)<130: hovered = -3
			elif p.y>67 and p.y<263:
				hovered = guests[clampi(int(p.x/640*guests.size()),0,guests.size()-1)]
				index = hovered
		else:
			for i in options().size():
				if absf(p.y-option_y(i))<(12 if screen=="settings" else 19) and absf(p.x-(320 if screen=="settings" else 178))<(148.0 if screen=="settings" else measure(options()[i])*.73+21):
					hovered = i
					focus = i
		if not click or hovered==-1:return
	if screen=="pick":
		index = guests[posmod(guests.find(index)+step+vertical,guests.size())]
		if click and hovered==-2: navigate.emit("slots",index)
		elif e.is_action_pressed("confirm") or click: navigate.emit("woods",index)
		return
	focus = posmod(focus+vertical,options().size())
	if screen=="settings":
		if step or click or e.is_action_pressed("confirm"):
			adjust(step if step else (-1 if click and e.position.x<320 else 1))
	elif click or e.is_action_pressed("confirm"):
		match focus:
			0: navigate.emit("slots",index)
			1: navigate.emit("settings",index)
			2: get_parent().quit_game()
