extends RefCounted
const Roots = preload("res://resources/dungeon/roots.gd")
var rooms: Dictionary
var edges := {}
var states := {}
var discovered := {}
var current := "hall"
var direction := Vector2.UP
var notes := []
var secret := false
var stats := {}

func _init(templates=Roots.templates(),links=Roots.LINKS):
	rooms = templates
	for id in rooms:
		edges[id] = {}
	for pair in links:
		var a = pair[0]
		var b = pair[1]
		var dir = rooms[b].cell-rooms[a].cell
		assert(rooms[a].ports.has(dir) and rooms[b].ports.has(-dir))
		assert(not edges[a].has(dir) and not edges[b].has(-dir))
		var tag = pair[2] if pair.size()>2 else ""
		edges[a][dir] = {"id":b,"tag":tag}
		edges[b][-dir] = {"id":a,"tag":tag}
	edges.hall[Vector2.DOWN] = {"id":"outside","tag":""}

func enter():
	var room = rooms[current]
	discovered[current] = true
	if not states.has(current):
		states[current] = {"combat":"active","hard":"active","puzzle":"incomplete","reward":"available"}.get(room.type,"entered")
	for edge in edges[current].values():
		if known(edge) and edge.id!="outside":discovered[edge.id] = true
	return room

func known(edge):
	return edge.tag!="hidden" or secret

func locked(edge):
	return states[current]=="active" or (edge.tag=="choir" and states.get("chimes")!="solved")

func remember(f):
	stats = {"hp":f.health.hp,"cd":f.cooldown.duplicate(),"boost":f.boost,"immune":f.health.immunity}

func restore(f):
	if stats.is_empty():return
	f.health.hp = stats.hp
	f.cooldown = stats.cd.duplicate()
	f.boost = stats.boost
	f.health.immunity = stats.immune

func collect(f):
	if states[current]!="available":return ""
	var reward = rooms[current].reward
	if reward.kind=="heal":
		f.health.hp = mini(f.health.maximum,f.health.hp+reward.amount)
		states[current] = "collected"
		return "Butter biscuits!   Full health"
	return ""
