extends "res://scripts/dungeon/run_panel.gd"
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Dungeons = preload("res://resources/world/dungeons.gd")

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE

func _process(dt):
	phase = Motion.sample(phase,room.picking_tier,dt,not room.prefs.waves)
	modulate.a = Motion.eased(phase)
	position.y = 12*(1-modulate.a)
	if not room.picking_tier and phase<=0:
		if room.tier_closing:
			room.tier_closing = false
			room.get_node("Depth").process_mode = PROCESS_MODE_INHERIT
		queue_free()
		return
	queue_redraw()

# Ladder of difficulties on the left, the chosen rung described on the right.
static func row(i: int) -> Rect2:
	return Rect2(70,90+i*37,218,33)

func _draw():
	if not is_instance_valid(room) or phase<=0:return
	draw_rect(Rect2(0,0,640,360),Color("2b211fe9"))
	board(Rect2(54,20,532,320),Color("4e4035"))
	var dungeon: String = room.get("dungeon_id") if room.get("dungeon_id") else "rotten_roots"
	write(Dungeons.NAMES[dungeon],Vector2(320,44),minf(1.75,460.0/measure(Dungeons.NAMES[dungeon])),GOLD,999,0,true)
	write("Choose a difficulty",Vector2(320,69),.83,CREAM)
	var progression = room.prefs.progression
	for i in Difficulty.ORDER.size():
		var id: String = Difficulty.ORDER[i]
		var unlocked: bool = progression.tier_open(id,dungeon)
		var picked: bool = i==room.tier_choice
		var r := row(i)
		board(r,Color("6b5543") if picked else Color("504037"),picked)
		fit(Difficulty.TIERS[id].name,Vector2(r.position.x+86,r.get_center().y),128,.9,CREAM if unlocked else Color("b2a192"))
		# One drawn bead per rung of the climb; hollow until cleared.
		for k in i+1:
			var at := Vector2(r.end.x-14-k*11,r.get_center().y+(k%2)*2-1)
			Organic.dot(self,at,4.0,Color("2f2022"),k)
			Organic.dot(self,at,2.8,GOLD if progression.tier_clears.has(progression.tier_key(id,dungeon)) else Color("8d7a6c"),k)
	var id: String = Difficulty.ORDER[room.tier_choice]
	var details: Dictionary = Difficulty.TIERS[id]
	var open: bool = progression.tier_open(id,dungeon)
	board(Rect2(304,90,266,181),Color("5a473b"))
	fit(details.name,Vector2(437,112),230,1.35,GOLD)
	body(Dungeons.STYLE[dungeon].hints.get(id,details.hint),Vector2(437,138),240,10,CREAM)
	body("Scraps earned",Vector2(437,166),240,9,Color("cbb89d"))
	write("%.2fx" % details.scraps,Vector2(437,184),1.25,CREAM)
	var status := "Cleared" if progression.tier_clears.has(progression.tier_key(id,dungeon)) else "First clear +%d Scraps, %d Stars" % [details.first,progression.Stars.TIERS[id]]
	if not open:status = "Locked"
	fit(status,Vector2(437,216),236,.9,GOLD if open else Color("b2a192"))
	body("Seedbeds %d    Extra waves %d" % [details.beds,details.waves],Vector2(437,246),240,9,Color("cbb89d"))
	var prompt := "Enter  Descend     Esc  Back"
	if not open:
		var prior: String = Difficulty.TIERS[Difficulty.ORDER[room.tier_choice-1]].name
		prompt = "Clear %s to unlock     Esc  Back" % prior
	fit(prompt,Vector2(320,307),440,.80,GOLD)
