extends "res://scripts/menus/ink.gd"
# The character wheel. Hold Tab (or the Back button), point and let go; or tap it
# and choose with the mouse or arrows.

const Data = preload("res://resources/progression/odd.gd")
const Traits = preload("res://resources/environment/traits.gd")
const Organic = preload("res://scripts/art/organic.gd")
const Motion = preload("res://scripts/transitions/motion.gd")
const CENTRE := Vector2(320,180)
const RING := Vector2(176,130)
const HOLD := .26
# World speed while choosing with foes about.
const SLOW := .3

var game
var open := false
var phase := 0.0
var held := 0.0
var holding := false
var hover := -1
var refusal := ""
var shake := 0.0

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(PRESET_FULL_RECT)
	hide()

func available() -> bool:
	var w = game.current
	if not is_instance_valid(w) or not w is Node2D or w.process_mode==Node.PROCESS_MODE_DISABLED:return false
	if game.get_node("Wipe").busy or w.stopped or w.departing or w.bubble.active or w.defeat>0 or w.get("sheet"):return false
	if game.journal.visible or game.get_node("Maps/Atlas").expanded or (game.console and game.console.visible):return false
	if not w.dungeon and (w.get("picking_tier") or w.get("tier_closing")):return false
	return true

func show_wheel():
	if open or not available():return
	open = true
	holding = true
	held = 0.0
	hover = -1
	refusal = ""
	show()
	game.current.player.wheeling = true
	if game.in_combat():Engine.time_scale = SLOW

func close():
	if not open:return
	open = false
	holding = false
	Engine.time_scale = 1.0
	var w = game.current
	if is_instance_valid(w) and w is Node2D:w.player.set_deferred("wheeling",false)

func spot(i: int) -> Vector2:
	return CENTRE+Vector2.from_angle(-PI*.5+i*TAU/Data.HEROES.size())*RING

func point_at(at: Vector2) -> int:
	var v := (at-CENTRE)/RING
	if v.length()<.42:return -1
	return posmod(roundi((v.angle()+PI*.5)/(TAU/Data.HEROES.size())),Data.HEROES.size())

func choose(i: int):
	if i<0:return
	var id: String = Data.HEROES[i]
	var why: String = game.switch_block(id)
	if why=="" and game.switch_guest(id):
		close()
		return
	refusal = why
	shake = .3

func step(by: int):
	var at: int = hover if hover>=0 else game.index
	for k in Data.HEROES.size():
		at = posmod(at+by,Data.HEROES.size())
		if game.progression.unlocked_heroes.has(Data.HEROES[at]):break
	hover = at

func _input(e: InputEvent):
	if e.is_action_pressed("wheel") and not e.is_echo():
		if open:close()
		else:show_wheel()
		if open or e is InputEventKey:get_viewport().set_input_as_handled()
		return
	if not open:return
	if e.is_action_released("wheel"):
		# A held wheel chooses on release; a quick tap leaves it open.
		if held>=HOLD:
			if hover>=0 and hover!=game.index:choose(hover)
			else:close()
		holding = false
	elif e is InputEventMouseMotion:
		hover = point_at(e.position)
	elif e is InputEventMouseButton:
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:choose(point_at(e.position))
		elif e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:close()
	elif e.is_action_pressed("back"):close()
	elif e.is_action_pressed("confirm"):choose(hover)
	elif e.is_action_pressed("right") or e.is_action_pressed("down"):step(1)
	elif e.is_action_pressed("left") or e.is_action_pressed("up"):step(-1)
	else:return
	get_viewport().set_input_as_handled()

func _process(dt: float):
	var real := dt/maxf(.05,Engine.time_scale)
	if open:
		if holding:held += real
		if not available():close()
		var aim := Input.get_vector("aim_left","aim_right","aim_up","aim_down")
		if aim.length()>.5:hover = posmod(roundi((aim.angle()+PI*.5)/(TAU/Data.HEROES.size())),Data.HEROES.size())
	phase = Motion.sample(phase,open,real,not game.prefs.waves)
	shake = maxf(0,shake-real)
	visible = phase>0
	if visible:queue_redraw()

func portrait(id: String, at: Vector2, side: float, tint: Color):
	var texture: Texture2D = game.journal.portraits[id]
	var shape := texture.get_size()
	var fit := side/maxf(shape.x,shape.y)
	draw_texture_rect(texture,Rect2(at-shape*fit*.5,shape*fit),false,tint)

func _draw():
	var ease := Motion.eased(phase)
	draw_rect(Rect2(0,0,640,360),Color(.13,.08,.1,.55*ease))
	var progression = game.progression
	for i in Data.HEROES.size():
		var id: String = Data.HEROES[i]
		var at: Vector2 = CENTRE.lerp(spot(i),.7+.3*ease)
		var mine: bool = progression.unlocked_heroes.has(id)
		var current: bool = i==game.index
		var picked := i==hover
		var size := 27.0 if picked else 22.0
		if picked and shake>0:at.x += sin(shake*60)*3
		Organic.pool(self,at+Vector2(0,2),size*.86,size*.78,Color(.31,.22,.2,.95*ease) if mine else Color(.16,.12,.13,.85*ease),i)
		if current:Organic.ring(self,at+Vector2(0,1),size,size*.94,Color(1,.83,.46,ease),3.0,i)
		elif picked:Organic.ring(self,at+Vector2(0,1),size,size*.94,Color(.96,.91,.8,ease),2.0,i)
		portrait(id,at,size*1.6,Color(1,1,1,ease) if mine else Color(.07,.05,.07,.8*ease))
		if not mine:draw_texture_rect(preload("res://assets/illustrated/env_lock.svg"),Rect2(at+Vector2(4,3),Vector2(13,13)),false,Color(1,1,1,ease))
	var shown: int = hover if hover>=0 else game.index
	var id: String = Data.HEROES[shown]
	var mine: bool = progression.unlocked_heroes.has(id)
	Organic.pool(self,CENTRE,86,56,Color(.22,.15,.15,.93*ease),5)
	write(Data.NAMES[id] if mine else "?",CENTRE+Vector2(0,-18),1.0,Color(1,.88,.62,ease))
	body(Traits.CALLING[id] if mine else "Not yet met",CENTRE+Vector2(0,2),150,9,Color(.95,.9,.8,ease))
	var note := refusal
	if note=="" and shown==game.index:note = "You, at present"
	if game.switch_cooldown>0 and game.in_combat():
		note = "Catching breath  %.0f" % ceilf(game.switch_cooldown)
		Organic.ring(self,CENTRE,92,62,Color(1,.74,.4,.9*ease),2.4,2,game.switch_cooldown/game.SWITCH_COOLDOWN)
	body(note,CENTRE+Vector2(0,20),156,8,Color(.86,.72,.58,ease))
