extends "res://scripts/menus/ink.gd"
const Catalog = preload("res://resources/dungeon/curios.gd")
const GOLD = Color("f3cd91")
const CREAM = Color("f7e5bf")
const RARITY = [Color("d8c69e"),Color("afc695"),Color("bfc0de"),Color("ebaa80")]
const PHASES = ["The Arrangement","Something Is Growing Wrong","Everything Must Go"]
const Motion = preload("res://scripts/transitions/motion.gd")
const Organic = preload("res://scripts/art/organic.gd")
var room
var displayed := ""
var phase := 0.0
var lifts := [0.0,0.0,0.0]

func present(kind: String):
	displayed = kind
	phase = .24 if phase>0.0 else 0.0
var icons := {}

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	for id in Catalog.ITEMS:icons[id] = load("res://assets/illustrated/curio_"+id+".svg")

static func card(i: int,amount: int) -> Rect2:
	return Rect2(320-92*amount+184*i+4,104,176,169)

func _process(dt):
	if not room.modal.is_empty() and displayed.is_empty():present(room.modal)
	phase = Motion.sample(phase,not room.modal.is_empty(),dt,not room.prefs.waves)
	if phase<=0:displayed = ""
	modulate.a = Motion.eased(phase) if not displayed.is_empty() else 1.0
	for i in 3:lifts[i] = move_toward(lifts[i],float(i==room.selected_choice),dt*8)
	queue_redraw()

# Rarity is told by how many drawn beads sit together, as well as by colour.
const BEADS := [[Vector2.ZERO],[Vector2(-5,1),Vector2(5,-1)],[Vector2(-7,3),Vector2(0,-4),Vector2(7,2)],[Vector2(-8,0),Vector2(-1,-5),Vector2(2,5),Vector2(8,-1)]]

func rarity(at: Vector2,kind: int):
	for j in BEADS[kind].size():
		var spot: Vector2 = at+BEADS[kind][j]
		Organic.dot(self,spot+Vector2(.8,1.2),3.9,Color("2f2022"),j)
		Organic.dot(self,spot,3.0,RARITY[kind],j)

func fit(line: String,p: Vector2,w: float,s := 1.0,tint := Color.WHITE):
	write(line,p,minf(s,w/maxf(1,measure(line))),tint)

func _draw():
	var modal := displayed
	if modal=="pause":return
	if modal.is_empty():
		if room.boss and not room.stopped and room.defeat<=0:boss_bar()
		if not room.bubble.active and not room.stopped and not room.confirm_exit and room.defeat<=0:
			write("I  Curios",Vector2(584,339),.71,GOLD)
			var run = room.visit
			fit("%s   %d unbanked Scraps" % [run.tuning().name,run.unbanked],Vector2(320,339),250,.74,GOLD)
		return
	draw_rect(Rect2(0,0,640,360),Color("281c20ba") if modal=="intro" else Color("2b211fe9"))
	match modal:
		"intro":
			board(Rect2(149,38,342,85),Color("554032"),true)
			write(room.style.boss,Vector2(320,78),2.1,GOLD,999,0,true)
			write("Enter  Skip",Vector2(320,327),.96,CREAM)
		"draft":draft()
		"inventory":inventory()
		"box":box()
		"summary":summary()
		"pause":
			board(Rect2(154,76,332,226),Color("514034"),true)
			write("Rest a moment",Vector2(320,117),1.64,GOLD)
			write("Esc  Resume",Vector2(320,169),1.03)
			write("F5  Suspend to title",Vector2(320,210),1.03)
			write("E  Abandon run",Vector2(320,251),1.03)
			if not room.get_parent().save_status.is_empty():
				write(room.get_parent().save_status,Vector2(320,281),.72,GOLD)
		"abandon":
			board(Rect2(135,99,370,165),Color("514034"),true)
			write(room.style.leave,Vector2(320,135),1.54,GOLD)
			fit("Keep %d%% of earned Scraps" % roundi(room.Run.Difficulty.RETENTION.abandoned*100),Vector2(320,184),322,.90)
			write("Enter  Abandon     Esc  Back",Vector2(320,228),.86)

func draft():
	write("Take one curio",Vector2(320,56+(1-phase)*12),1.95,GOLD,ceili(14*minf(1,phase*1.65)),0,true)
	var amount: int = room.choices.size()-1
	for i in amount:
		var id: String = room.choices[i]
		var item = Catalog.ITEMS[id]
		var reveal := Motion.eased((phase-.14*i)/.72)
		if reveal<=0:continue
		var lift := 24*(1-reveal)-6*Motion.eased(lifts[i])
		var r = card(i,amount)
		r.position.y += lift
		var c := r.get_center().x
		var picked: bool = room.selected_choice==i
		board(r,Color("685348") if picked else Color("50423a"),picked)
		draw_texture_rect(icons[id],Rect2(c-35,111+lift,70,70),false)
		fit(item[0],Vector2(c,191+lift),158,1.15)
		fit(item[1],Vector2(c,219+lift),157,.83)
		rarity(Vector2(c-50,246+lift),item[2])
		write(Catalog.RARITIES[item[2]],Vector2(c+8,246+lift),.88,RARITY[item[2]])
	write("Arrows  Select     Enter or click  Take",Vector2(320,315),.95,CREAM)

# A satchel: every curio has its own hollow, and the one pointed at is described.
static func pocket(i: int) -> Rect2:
	return Rect2(58+(i%5)*67,82+floori(i/5.0)*70,58,60)

func inventory():
	board(Rect2(40,30,560,296),Color("493a32"),true)
	write("Curios",Vector2(320,55),1.5,GOLD,999,0,true)
	var contents: Dictionary = room.visit.effects.stacks
	var held: Array = contents.keys()
	var mouse := get_local_mouse_position()
	var shown := 0
	for i in 15:
		var r := pocket(i)
		if i>=held.size():
			Organic.pool(self,r.get_center()+Vector2(0,6),22,13,Color(.18,.12,.11,.55),i)
			continue
		var over := r.has_point(mouse)
		if over:shown = i
		board(r,Color("685348") if over else Color("50423a"),over)
		draw_texture_rect(icons[held[i]],Rect2(r.position+Vector2(8,7),Vector2(42,42)),false)
		write("x"+str(contents[held[i]]),r.position+Vector2(43,50),.66,CREAM)
		rarity(r.position+Vector2(13,50),Catalog.ITEMS[held[i]][2])
	board(Rect2(400,82,182,200),Color("5a473b"))
	if held.is_empty():
		fit("Your pockets are empty.",Vector2(491,182),160,.9)
	else:
		var id: String = held[shown]
		var item = Catalog.ITEMS[id]
		draw_texture_rect(icons[id],Rect2(455,94,72,72),false)
		fit(item[0],Vector2(491,184),166,1.0,GOLD)
		body(item[1],Vector2(491,212),158,10,CREAM)
		rarity(Vector2(491,238),item[2])
		write(Catalog.RARITIES[item[2]],Vector2(491,253),.74,RARITY[item[2]])
		write("%d of %d held" % [contents[id],item[3]],Vector2(491,270),.72,CREAM)
	write("I or Esc  Close",Vector2(320,306),.79,CREAM)

func box():
	write("The Unhelpful Box",Vector2(320,56),1.75,GOLD,999,0,true)
	for i in 2:
		var r = card(i,2)
		var c := r.get_center().x
		board(r,Color("685348") if room.selected_choice==i else Color("50423a"),room.selected_choice==i)
		draw_texture_rect(icons["bandage" if i==0 else "marble"],Rect2(c-30,122,60,60),false)
		write("Sure thing" if i==0 else "Mystery",Vector2(c,196),1.07)
		fit("Recover 2 HP." if i==0 else "A curio, or lose 2 HP.",Vector2(c,230),158,.86,CREAM)
	write("Arrows  Select     Enter or click  Choose     Esc  Leave",Vector2(320,315),.85,CREAM)

func summary():
	board(Rect2(126,43,388,269),Color("534035"),true)
	var visit = room.visit
	var won: bool = visit.outcome=="victory"
	var title: String = {"victory":room.style.won,"defeat":room.style.lost,"abandoned":"Back to the surface"}[visit.outcome]
	write(title,Vector2(320,85),minf(1.72,341.0/measure(title)),GOLD,999,0,true)
	if won:write(room.style.trophy,Vector2(320,122),1.06,CREAM)
	var seconds := int(visit.seconds)
	var stamp := "%d:%02d" % [seconds/60,seconds%60]
	write("%s     %s" % [room.player.profile.title,stamp],Vector2(320,154),1.03)
	fit("%s rooms     %s foes     %s curios" % [visit.states.size(),visit.defeated,visit.effects.stacks.size()],Vector2(320,184),342,.99)
	fit("%s   +%d Scraps%s" % [visit.tuning().name,visit.payout,
		"   First clear +%d, %d Stars" % [visit.first_bonus,room.prefs.progression.Stars.TIERS[visit.tier]] if visit.first_bonus else ""],Vector2(320,216),343,.88,GOLD)
	write("Seed "+str(visit.seed_value),Vector2(320,240),.70,CREAM)
	write("Enter  Return to the Woods",Vector2(320,271),1.1,GOLD)

func boss_bar():
	var boss = room.boss
	var upper := Rect2(206,23,228,17)
	board(upper,Color("44332f"),true)
	var fraction: float = float(boss.f.health.hp)/boss.f.health.maximum
	if fraction>0:
		Organic.brush(self,PackedVector2Array([Vector2(213,32),Vector2(213+107*fraction,30),Vector2(213+214*fraction,32)]),Color("bd7961"),6.5)
	for i in 3:
		rarity(Vector2(294+26*i,43),2 if boss.phase==i else 0)
	write(room.style.boss,Vector2(320,11),.85,GOLD)
	if boss.state in ["wind","phase"]:
		var names: Array = boss.get("phases") if boss.get("phases")!=null else PHASES
		write(names[boss.phase] if boss.state=="phase" else boss.NAMES[boss.attack],Vector2(320,318 if boss.get("title")!=null else 60),.83,CREAM)
	elif boss.state=="defeat":
		write(boss.get("epitaph") if boss.get("epitaph")!=null else "Let it grow.",Vector2(320,325),1.1,GOLD)

