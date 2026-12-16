extends "res://scripts/menus/ink.gd"
# Nowhere's screen marks: passing messages, door names and drifting lights.
const Organic = preload("res://scripts/art/organic.gd")
const GOLD = Color("ffdc88")
var room

func _process(_dt):
	queue_redraw()

func _draw():
	if room.stopped or room.picking_tier:return
	var t: float = room.time if room.prefs.waves else 0.0
	# A few slow lights, more of them in the overgrown outskirts.
	if not room.indoors and room.prefs.waves:
		var at: Vector2 = room.player.position
		var wild: float = clampf((at.length()-900.0)/900.0,0.0,1.0)
		for i in 5+int(wild*14):
			var p := Vector2(fposmod(i*137.0+t*(6+i%5)-at.x,680.0)-20,fposmod(i*83.0-at.y+sin(t*.7+i)*22-t*4,400.0)-20)
			var glow := .4+.4*sin(t*2.0+i*1.7)
			Organic.dot(self,p,3.6,Color(1,.86,.5,.14*glow))
			Organic.dot(self,p,1.3,Color(1,.93,.68,glow))
	if room.bubble.active:return
	if room.duration>0:
		write(room.message,Vector2(320,331),minf(1.03,570.0/measure(room.message)),GOLD)
	elif room.focus and room.focus.label!="":
		write(room.focus.label,Vector2(320,331),.95,GOLD)
