extends "res://scripts/menus/ink.gd"
# The forest's screen marks: drifting spores, a gathering dark, passing words and names.
const Organic = preload("res://scripts/art/organic.gd")
const GOLD = Color("ffdc88")
const SHADE = preload("res://assets/wilds/glow.svg")
var room

func _process(_dt):
	queue_redraw()

func _draw():
	if room.stopped or room.picking_tier:return
	var t: float = room.time if room.prefs.waves else 0.0
	var at: Vector2 = room.player.position
	if room.prefs.waves:
		var deep: bool = at.x<-900 and at.y>500
		for i in 16:
			var p := Vector2(fposmod(i*137.0+t*(4+i%5)-at.x,680.0)-20,fposmod(i*83.0-at.y+sin(t*.6+i)*26-t*(3+i%3),400.0)-20)
			var glow := .35+.35*sin(t*1.7+i*1.9)
			var tint := Color(.55,1,.9) if deep else (Color(.82,.94,.62) if i%3 else Color(1,.75,.48))
			Organic.dot(self,p,3.8,Color(tint,.10*glow))
			Organic.dot(self,p,1.2,Color(tint,glow*.9))
	if room.bubble.active:return
	if room.duration>0:
		write(room.message,Vector2(320,331),minf(1.03,570.0/measure(room.message)),GOLD)
	elif room.focus and room.focus.label!="":
		write(room.focus.label,Vector2(320,331),.95,GOLD)
