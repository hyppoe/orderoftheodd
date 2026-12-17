extends "res://scripts/dungeon/wild_boss.gd"
# The Spore King: a slow procession of one. It calls its colony up out of the floor, drives
# it forward and, at the last, puts out the light.

func _init():
	title = "The Spore King"
	phases = ["The Audience","The Colony Rises","Lights Out"]
	NAMES = ["Crown Slam","Spore Rain","Colony Rings","Call the Colony","Rot Lash"]
	kinds = ["whirl","mortar","ring","special","lash"]
	winds = [.95,.85,1.0,.8,.9]
	order = [[3,0,1,2,0],[3,2,1,4,0],[3,2,4,1,0]]
	epitaph = "The court stops humming."
	prefix = "king"
	hit_points = 164
	pitch = .7

func move(_dt):
	var delta: Vector2 = room.player.position-position
	velocity = delta.normalized()*(34+phase*14) if delta.length()>64 else Vector2.ZERO
	move_and_slide()

func special_plan():
	marks.clear()
	var room_for: int = 3+phase+tier_level/2-kin("sporeling").size()
	for i in clampi(room_for,0,3+int(tier_level>=3)):
		marks.append(confine(position+Vector2.from_angle(i*TAU/4.0+step)*92))

func special_act():
	for i in marks.size():
		var kind := "puffball" if tier_level>=2 and i==0 and phase>0 else "sporeling"
		summon(kind,marks[i])
	# A raised arm sends the whole colony forward at once.
	if phase>=1:
		for foe in kin("sporeling"):
			foe.f.cooldown.clear()
			foe.f.boost = 2.0

func draw_warnings():
	super()
	if state=="wind" and kinds[attack]=="special":
		for mark in marks:patch(mark-position,16,Color(.3,.6,.6,.35),Color("7ce8d4"))
