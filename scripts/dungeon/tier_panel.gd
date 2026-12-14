extends "res://scripts/dungeon/run_panel.gd"
const Difficulty = preload("res://resources/dungeon/difficulty.gd")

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

func _draw():
	if not is_instance_valid(room) or phase<=0:return
	draw_rect(Rect2(0,0,640,360),Color("2b211fe9"))
	board(Rect2(100,21,440,316),Color("4e4035"))
	write("Rotten Roots",Vector2(320,44),1.75,GOLD,999,0,true)
	write("Choose a difficulty",Vector2(320,69),.83,CREAM)
	for i in Difficulty.ORDER.size():
		var id: String = Difficulty.ORDER[i]
		var tune: Dictionary = Difficulty.TIERS[id]
		var unlocked: bool = room.prefs.progression.tier_open(id)
		var done: bool = room.prefs.progression.tier_clears.has(id)
		var picked: bool = i==room.tier_choice
		var r := Rect2(116,83+i*35,408,32)
		board(r,Color("6b5543") if picked else Color("504037"),picked)
		write(tune.name,Vector2(214,r.get_center().y),.93,CREAM if unlocked else Color("b2a192"))
		var status := "Locked"
		if unlocked:status = "%.2fx Scraps   %s" % [tune.scraps,"Cleared" if done else "First clear +%d" % tune.first]
		fit(status,Vector2(398,r.get_center().y),225,.81,GOLD if unlocked else Color("b2a192"))
	var id: String = Difficulty.ORDER[room.tier_choice]
	var details: Dictionary = Difficulty.TIERS[id]
	fit(details.hint,Vector2(320,273),394,.83,CREAM)
	var prompt := "Enter  Descend     Esc  Back"
	if not room.prefs.progression.tier_open(id):
		var prior: String = Difficulty.TIERS[Difficulty.ORDER[room.tier_choice-1]].name
		prompt = "Clear %s to unlock     Esc  Back" % prior
	fit(prompt,Vector2(320,307),383,.80,GOLD)
