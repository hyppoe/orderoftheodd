extends "res://scripts/menus/ink.gd"
const Motion = preload("res://scripts/transitions/motion.gd")
var room
var confirm_phase := 0.0
var callout_phase := 0.0
var previous_message := ""
var retained_to_title := false

func _process(dt: float):
	confirm_phase = Motion.sample(confirm_phase,room.confirm_exit,dt,not room.prefs.waves)
	if room.confirm_exit:retained_to_title = room.to_title
	if previous_message!=room.message:
		previous_message = room.message
		callout_phase = 0.0
	callout_phase = Motion.sample(callout_phase,room.duration>0,dt,not room.prefs.waves)
	queue_redraw()
func _draw():
	if room.bubble.active or room.stopped or room.defeat>0 or not room.modal.is_empty():return
	modulate.a = 1
	if confirm_phase>0:
		var blend := Motion.eased(confirm_phase)
		modulate.a = blend
		position.y = 13*(1-blend)
		draw_rect(Rect2(-15,-15,670,390),Color("221521dc"))
		write("Return to title?" if retained_to_title else "Leave Rotten Roots?",Vector2(320,124),1.7,Color("ffca77"))
		var detail := "Rooms and rewards will reset."
		if room.running():
			var retention: float = room.Run.Difficulty.RETENTION.abandoned
			detail = "Keep %d%% of earned Scraps. Curios expire." % roundi(retention*100)
		write(detail,Vector2(320,177),.92)
		write("Enter  Leave      Esc  Stay",Vector2(320,225),1.1)
	elif callout_phase>0:
		var big = room.message=="Rotten Roots"
		modulate.a = Motion.eased(callout_phase)*clampf(room.duration*5,0,1)
		position.y = 6*(1.0-callout_phase)
		write(room.message,Vector2(320,97 if big else 333),1.92 if big else 1.01,Color("ffca77"),999,0,big)
	else:
		modulate.a = 1
		position.y = 0
		if room.action!="":
			var label = {"exit":"Through","surface":"Return to woods","locked":"Inspect roots","crack":"Listen","lampstand":"Rest","box":"Open","rake":"Inspect","jar":"Inspect","accountant":"Talk","sunvalve":"Turn","glowcap":"Strike","glowcap2":"Strike","valve0":"Turn","valve1":"Turn","valve2":"Turn","cap0":"Tap","cap1":"Tap","cap2":"Tap","seedjar":"Inspect","sleeper":"Inspect","potting_table":"Read","elder_cap":"Listen"}.get(room.action,"Ring")
			write("E  "+label,Vector2(320,318 if room.running() else 335),1.04)
