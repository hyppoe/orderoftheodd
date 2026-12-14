extends "res://scripts/menus/ink.gd"
const Motion = preload("res://scripts/transitions/motion.gd")
var journal

func _process(_dt: float):
	queue_redraw()

func _draw():
	if not journal or journal.visible or journal.notice_seconds<=0 or journal.game.get_node("Wipe").busy:return
	var scene = journal.game.current
	if not scene is Node2D or scene.bubble.active or scene.stopped:return
	var phase := Motion.eased(minf((3.2-journal.notice_seconds)*5.5,journal.notice_seconds*5.5))
	if phase<=0:return
	var rect := Rect2(164,9-(1.0-phase)*30,312,28)
	board(rect,Color(.31,.25,.21,.94*phase))
	write(journal.recent,rect.get_center(),minf(.81,294.0/maxi(1,measure(journal.recent))),Color(1,.92,.78,phase))
