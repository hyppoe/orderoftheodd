extends RefCounted
# The Abilities screen: equipped build on the left, the ability library in the middle and the details on the right.
# Drawn onto the journal while it is painting, so every control registers in the journal's button list.
const Data = preload("res://resources/progression/odd.gd")
const Moves = preload("res://resources/combat/moves.gd")
const GOLD = Color("ecd096")
const CREAM = Color("f2e6cc")
const FADED = Color("b3a28f")
const EDGE = Color("b09270")
const GRID := Vector2i(6,4)
const PER_PAGE := 24
const LEFT := Rect2(36,92,164,226)
const MIDDLE := Rect2(206,92,270,226)
const RIGHT := Rect2(482,92,126,226)
const CELL := 44.0
const TILE := 38.0
const SMALL := 28.0
var j
var icons := {}
var library_first := 0
var library_count := 0
var last_id := ""

func _init(journal):
	j = journal

func icon(id: String) -> Texture2D:
	if not icons.has(id):
		var path := "res://assets/illustrated/icons/%s.svg" % id
		icons[id] = load(path) if ResourceLoader.exists(path) else null
	return icons[id]

func wrapped_body(text: String,width: float,size: int) -> Array:
	var lines := []
	var current := ""
	var font := ThemeDB.fallback_font
	for word in text.split(" "):
		var trial: String = current+(" " if current!="" else "")+word
		if font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and current!="":
			lines.append(current)
			current = word
		else:current = trial
	if current!="":lines.append(current)
	return lines

func wrapped(text: String,width: float,size: float) -> Array:
	var lines := []
	var current := ""
	for word in text.split(" "):
		var trial: String = current+(" " if current!="" else "")+word
		if j.measure(trial)*size>width and current!="":
			lines.append(current)
			current = word
		else:current = trial
	if current!="":lines.append(current)
	return lines

# The id of the dodge this guest rolls with; its icon is shared with the library.
func dodge_of(hero: String) -> String:
	var kit = load("res://resources/combat/%s.tres" % hero)
	return kit.evade if kit and "evade" in kit else ""

func portrait(hero: String,r: Rect2):
	j.draw_circle(r.get_center(),r.size.x*.5+1.5,Color("2d2122"))
	j.draw_circle(r.get_center(),r.size.x*.5,Color("8d7455"))
	var picture = j.portraits.get(hero)
	if picture:j.draw_texture_rect(picture,r.grow(1),false)
	j.draw_arc(r.get_center(),r.size.x*.5+.5,0,TAU,24,EDGE,1.2,true)

func tile(r: Rect2,id: String,key: String,style: String,level := 0,owner := "",dim := false,fallback := ""):
	var glow: float = j.glow.get(key,0.0)
	j.glow[key] = glow
	var fill := Color("5e4b3c")
	var edge := EDGE
	match style:
		"fixed":
			fill = Color("4e3f38")
			edge = Color("cdbb90")
		"slot":
			fill = Color("6b5443")
			edge = GOLD
		"empty":
			fill = Color("3f322d")
			edge = Color("8c7a62")
		"locked":
			fill = Color("4a3b34")
			edge = Color("6d5c50")
		"equipped":
			fill = Color("77593d")
			edge = GOLD
		"ready":
			fill = Color("66503d")
	var shake := 0.0
	if j.shake_key==key:shake = sin(j.shake*52.0)*clampf(j.shake*18.0,0.0,3.0)
	var body := r.grow(glow*2.2)
	body.position.x += shake
	if j.choose_key==key:edge = Color.WHITE.lerp(GOLD,.5+.5*sin(j.clock*7.0))
	j.paper(body,fill.lightened(glow*.18),edge.lerp(Color.WHITE,glow*.35))
	var flash: float = j.flash.get(key,0.0)
	if flash>0:j.draw_rect(body,Color(1,.93,.66,flash*.55))
	var texture := icon(id)
	var inner := body.grow(-2.5)
	var tint := Color(.55,.5,.5,.9) if dim else Color.WHITE
	if texture:j.draw_texture_rect(texture,inner,false,tint)
	elif style=="empty":
		j.write("+",body.get_center(),.9,Color(.82,.73,.55,.7))
	elif fallback!="":
		j.write(fallback,body.get_center(),.7,tint)
	if style=="locked":
		var c := Vector2(body.end.x-6,body.end.y-7)
		j.draw_circle(c+Vector2(0,1),6.0,Color("2d2122"))
		j.draw_rect(Rect2(c+Vector2(-3.6,-.5),Vector2(7.2,5.6)),Color("d8c9a6"))
		j.draw_arc(c+Vector2(0,-.5),2.6,PI,TAU,10,Color("d8c9a6"),1.4,true)
	if level>0:
		var at := Vector2(body.end.x-5,body.end.y-5)
		j.draw_circle(at,5.6,Color("2d2122"))
		j.draw_circle(at,4.6,GOLD)
		j.write(str(level),at+Vector2(0,.4),.46,Color("2d2122"))
	if owner!="" and portrait_ok(owner):
		portrait(owner,Rect2(body.position+Vector2(-2,-2),Vector2(11,11)))

func portrait_ok(owner: String) -> bool:
	return j.portraits.has(owner)

func chip(r: Rect2,action: Array,label: String,active: bool,key := ""):
	var focus: bool = j.cursor==j.buttons.size()
	j.buttons.append([r,action])
	var glow: float = j.glow.get(key,0.0)
	if key!="":j.glow[key] = glow
	if focus:j.focus_key = key
	j.paper(r.grow(glow*1.2),Color("82634c") if active else Color("5a4637"),GOLD if active or focus else Color("8c7a62"))
	j.fit(label,r.get_center(),r.size.x-6,.7,GOLD if active else CREAM)

func slot_tile(r: Rect2,action: Array,key: String,id: String,style: String,caption: String,hero: String,s):
	var focus: bool = j.cursor==j.buttons.size()
	j.buttons.append([r,action])
	if focus:j.focus_key = key
	var level: int = s.owned(id) if id!="" and Data.ABILITIES.has(id) and Data.ABILITIES[id][3]=="active" else 0
	var owner: String = Data.ABILITIES[id][1] if Data.ABILITIES.has(id) and Data.ABILITIES[id][1]!=hero else ""
	tile(r,id,key,style,level,owner,style=="locked",("-" if style!="empty" else ""))
	j.body(caption,Vector2(r.get_center().x,r.end.y+7),r.size.x+16,7,FADED if style in ["locked","empty"] else CREAM)

func draw(s,hero: String):
	var loadout: Dictionary = s.loadout(hero)
	var kit: Dictionary = Data.Order.KITS[hero]
	var spell_page: bool = hero=="hyppoe" and j.spellbook
	j.paper(LEFT,Color("43342d"),Color("8c7a62"))
	j.paper(MIDDLE,Color("43342d"),Color("8c7a62"))
	j.paper(RIGHT,Color("43342d"),Color("8c7a62"))
	# Guest header.
	portrait(hero,Rect2(46,98,30,30))
	j.fit(Data.NAMES[hero],Vector2(138,106),104,.86,GOLD)
	j.fit("Rank %s   %d MP" % [Data.RANKS[s.rank(hero)],s.mp[hero]],Vector2(138,120),104,.66,CREAM)
	for i in 3:
		chip(Rect2(44+i*50,134,46,15),["build",i],"Build %d" % (i+1),s.selected[hero]==i,"build%d" % i)
	# Permanent attacks: main attack, dodge and ultimate.
	j.write("Attacks",Vector2(80,158),.6,GOLD)
	var ult: String = kit.ultimate
	slot_tile(Rect2(48,166,SMALL,SMALL),["info","main_"+hero],"main","main_"+hero,"fixed","LMB",hero,s)
	var dodge := dodge_of(hero)
	slot_tile(Rect2(94,166,SMALL,SMALL),["info",dodge],"dodge",dodge,"fixed","Space",hero,s)
	var ult_ready: bool = s.rank(hero)>=2 and ult!=""
	slot_tile(Rect2(140,166,SMALL,SMALL),["info",ult],"ult",ult,"fixed" if ult_ready else "locked","X" if ult_ready else "Rank C",hero,s)
	# Equipped specials.
	j.write("Specials",Vector2(80,213),.6,GOLD)
	for slot in 3:
		var id: String = loadout.active[slot]
		slot_style(s,hero,"active",slot,id,Rect2(48+slot*46,221,SMALL,SMALL),["RMB","Q","F"][slot],loadout)
	j.write("Passives",Vector2(80,268),.6,GOLD)
	for slot in 3:
		var id: String = loadout.passive[slot]
		slot_style(s,hero,"passive",slot,id,Rect2(48+slot*46,276,SMALL,SMALL),["Innate","P1","P2"][slot],loadout)
	# Library.
	var kind: String = j.filter_kind
	if j.choose_slot>=0:kind = j.choose_kind
	chip(Rect2(212,96,64,15),["filter","active"],"Specials",kind=="active","filter_active")
	chip(Rect2(280,96,64,15),["filter","passive"],"Passives",kind=="passive","filter_passive")
	if hero=="hyppoe":
		chip(Rect2(396,96,74,15),["spellbook"],"Back" if spell_page else "Spellbook",spell_page,"spellbook")
	if spell_page:
		j.spell_rows(s)
		return
	library(s,hero,kind,loadout)
	details(s,hero,kind,loadout,kit)

func slot_style(s,hero: String,kind: String,slot: int,id: String,r: Rect2,caption: String,loadout: Dictionary):
	var key := "slot_%s_%d" % [kind,slot]
	var open: bool = slot<s.slot_count(hero,kind)
	var style := "fixed" if slot==0 else "slot"
	if not open:
		style = "locked"
		var need := 0
		for rank in Data.RANKS.size():
			if Data.SLOTS[kind][rank]>slot:
				need = rank
				break
		caption = "Rank "+Data.RANKS[need]
	elif id=="" and slot>0:style = "empty"
	var action: Array = ["slot",kind,slot] if slot>0 and open else ["info",id]
	slot_tile(r,action,key,id,style,caption,hero,s)

func ability_list(s,hero: String,kind: String,loadout: Dictionary) -> Array:
	var ready := []
	var equipped := []
	var locked := []
	var signature := []
	for id in Data.ABILITIES:
		var card = Data.ABILITIES[id]
		if card[3]!=kind:continue
		if card[2]==0:signature.append(id)
		elif id in loadout[kind]:equipped.append(id)
		elif s.eligible(hero,id):ready.append(id)
		else:locked.append(id)
	return ready+equipped+locked+signature

func library(s,hero: String,kind: String,loadout: Dictionary):
	var items := ability_list(s,hero,kind,loadout)
	library_first = j.buttons.size()
	library_count = items.size()
	var last := maxi(0,ceili(float(items.size())/PER_PAGE)-1)
	j.list_page = mini(j.list_page,last)
	var first := Vector2(MIDDLE.position.x+8,MIDDLE.position.y+30)
	for n in mini(PER_PAGE,items.size()-j.list_page*PER_PAGE):
		var id: String = items[n+j.list_page*PER_PAGE]
		var card = Data.ABILITIES[id]
		var r := Rect2(first+Vector2(n%GRID.x*CELL,floorf(n/float(GRID.x))*CELL),Vector2(TILE,TILE))
		var here: bool = id in loadout[kind]
		var open: bool = s.eligible(hero,id) and card[2]>0
		var style := "equipped" if here else ("ready" if open else "locked")
		var compatible: bool = open and not here
		var dim: bool = not open or (j.choose_slot>=0 and not compatible and not here)
		var action := ["equip",id] if open and not here else ["locked",id]
		var focus: bool = j.cursor==j.buttons.size()
		j.buttons.append([r,action])
		if focus:j.focus_key = "lib_"+id
		var level: int = s.owned(id) if kind=="active" and open else 0
		tile(r,id,"lib_"+id,style,level,card[1] if card[1]!=hero else "",dim)
		if here:
			j.draw_circle(r.position+Vector2(TILE-4,5),4.0,Color("2d2122"))
			j.draw_circle(r.position+Vector2(TILE-4,5),3.2,Color("a9c46f"))
	# Page dots.
	var dots := last+1
	for d in dots:
		var at := Vector2(MIDDLE.get_center().x+(d-(dots-1)*.5)*12,MIDDLE.end.y-10)
		j.draw_circle(at,3.0 if d==j.list_page else 2.0,GOLD if d==j.list_page else Color("8c7a62"))
	for dir in [-1,1]:
		if j.list_page+dir<0 or j.list_page+dir>last:continue
		var r := Rect2(Vector2(MIDDLE.get_center().x+dir*(dots*6+20)-9,MIDDLE.end.y-20),Vector2(18,20))
		j.page_buttons.append([r,["page",dir]])
		j.write("<" if dir<0 else ">",r.get_center(),.85,GOLD)

func focus_id(s,hero: String,loadout: Dictionary) -> String:
	if j.cursor>=j.buttons.size():return ""
	var action: Array = j.buttons[j.cursor][1]
	match action[0]:
		"slot":return loadout[action[1]][action[2]]
		"info","equip","locked":return action[1]
	return ""

func details(s,hero: String,kind: String,loadout: Dictionary,kit: Dictionary):
	var id := focus_id(s,hero,loadout)
	var c := Vector2(RIGHT.get_center().x,0)
	if id!="":last_id = id
	elif last_id!="" and (Data.ABILITIES.has(last_id) or last_id.begins_with("main_")):id = last_id
	if id=="":
		j.body("Point at an ability to read about it.",Vector2(c.x,RIGHT.position.y+110),104,8,FADED)
		return
	var texture := icon(id)
	var plate := Rect2(c.x-27,RIGHT.position.y+8,54,54)
	j.paper(plate,Color("5e4b3c"),GOLD)
	if texture:j.draw_texture_rect(texture,plate.grow(-3),false)
	var name := ""
	var text := ""
	var origin := ""
	var rows := []
	var tag := ""
	if Data.ABILITIES.has(id):
		var card = Data.ABILITIES[id]
		name = card[0]
		text = card[4]
		origin = Data.NAMES[card[1]]+("  Rank "+Data.RANKS[card[2]] if card[2]>0 else "  Signature")
		if card[3]=="active":
			var level: int = s.owned(id)
			var move = Moves.get_move(id)
			if move:
				rows.append(["Level","%d / 3" % level])
				rows.append(["Power",str(move.damage+level)])
				rows.append(["Cooldown","%.2fs" % (move.cool*(1-.06*level)*(.92 if "eddy" in loadout.passive else 1.0))])
		if id in loadout[card[3]]:tag = "In your build"
		elif card[2]==0:tag = "Signature"
		elif s.eligible(hero,id):tag = "Ready to equip"
		else:tag = "Needs %s rank %s" % [Data.NAMES[card[1]],Data.RANKS[card[2]]]
	elif id=="main_"+hero:
		name = "Main attack"
		text = kit.style
		origin = Data.NAMES[hero]
		rows.append(["Input","Left click"])
		tag = "Always equipped"
	elif Data.Order.ULTIMATES.has(id):
		name = Data.Order.ULTIMATES[id][0]
		text = Data.Order.ULTIMATES[id][1]
		origin = Data.NAMES[hero]
		rows.append(["Input","X"])
		tag = "Ready" if s.rank(hero)>=2 else "Needs rank C"
	else:
		name = id.capitalize()
		text = "A quick evasive move."
		origin = Data.NAMES[hero]
		rows.append(["Input","Space"])
		tag = "Always equipped"
	j.fit(name,Vector2(c.x,RIGHT.position.y+76),112,.84,GOLD)
	j.body(origin,Vector2(c.x,RIGHT.position.y+89),116,7,FADED)
	var y := RIGHT.position.y+103.0
	for line in wrapped_body(text,114.0,8):
		j.body(line,Vector2(c.x,y),116,8,CREAM)
		y += 10.5
	y = maxf(y+4,RIGHT.position.y+150)
	for item in rows:
		j.body(item[0],Vector2(RIGHT.position.x+8+28,y),56,8,FADED,HORIZONTAL_ALIGNMENT_LEFT)
		j.body(item[1],Vector2(RIGHT.end.x-8-28,y),56,8,CREAM,HORIZONTAL_ALIGNMENT_RIGHT)
		y += 12.0
	var warn: bool = tag.begins_with("Needs")
	j.body(j.message if j.message_time>0 else tag,Vector2(c.x,RIGHT.end.y-14),116,8,Color("f0a384") if (warn or j.message_time>0) else Color("b9d58a"))
