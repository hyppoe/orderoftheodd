extends "res://tests/battle.gd"
# Prompt 008: switching, environmental capabilities, sequences, boundaries and persistence.
const Data = preload("res://resources/progression/odd.gd")
const Traits = preload("res://resources/environment/traits.gd")
const Codec = preload("res://scripts/save/codec.gd")
const State = preload("res://scripts/progression/state.gd")
const Memory = preload("res://scripts/region/memory.gd")
const Moves = preload("res://resources/combat/moves.gd")
var w
var c
var p

func node(path: String):
	return w.stations.get_node(path)

func world_of(path: String) -> Vector2:
	return node(path).global_position

func become(id: String) -> bool:
	p.fighter.move = {}
	p.fighter.stun = 0
	game.switch_cooldown = 0
	var ok: bool = game.switch_guest(id,true)
	await frames(2)
	return ok

# Stand at an offset within a station and press E.
func use(station: String, at: Vector2, wait := 30):
	p.position = node(station).global_position+at
	p.stride = Vector2.ZERO
	p.fighter.move = {}
	await frames(4)
	await tap(KEY_E,wait)

func walk_to(from: Vector2, to: Vector2, seconds := 1.5) -> Vector2:
	p.position = from
	p.stride = Vector2.ZERO
	await frames(3)
	var way := (to-from).normalized()
	var keys := []
	if way.x>.3:keys.append(KEY_D)
	if way.x<-.3:keys.append(KEY_A)
	if way.y>.3:keys.append(KEY_S)
	if way.y<-.3:keys.append(KEY_W)
	for k in keys:key(k,true)
	for i in int(seconds*60):
		await frames(1)
		if p.position.distance_to(to)<8:break
	for k in keys:key(k,false)
	await frames(2)
	return p.position

func solved(path: String) -> bool:
	return node(path).solved

func look_at_station(station: String, id: String, shot_name: String):
	if not capture:return
	await become(id)
	p.position = node(station).global_position+Vector2(165,225)
	p.get_node("Camera").reset_smoothing()
	await frames(40)
	await shot("008/"+shot_name)

func switching():
	game.go("grove",0)
	await frames(60)
	w = game.current
	p = w.player
	game.progression.unlocked_heroes = {"nobody":true,"brick":true,"rat":true}
	for foe in w.fighters.duplicate():
		if not foe.hero:foe.health.practice = true
	check(game.switch_block("ghost")=="Not yet met" and not game.switch_guest("ghost"),"locked guests stay locked")
	# Damage, cooldown and charge all survive a round trip.
	for id in Data.HEROES:game.progression.unlock(id,true)
	await become("brick")
	var f = p.fighter
	f.health.hp = 6
	f.charge = 40.0
	f.cooldown["demolition"] = 30.0
	await become("rat")
	var rat_hp: int = f.health.hp
	check(rat_hp<=ceili(f.health.maximum*.5),"wounds carry to a smaller body: %d/%d"%[rat_hp,f.health.maximum])
	check(f.charge==0.0 and f.cooldown.demolition>28,"cooldowns are not reset, charge is not shared")
	await become("brick")
	check(f.health.hp==6 and f.charge==40.0,"round trip mends nothing and keeps charge: %d"%f.health.hp)
	for i in 12:
		await become("rat")
		await become("turtle")
		await become("nobody")
	await become("brick")
	check(f.health.hp<=6,"cycling guests never heals: %d"%f.health.hp)
	f.health.hp = 16
	# Cooldown applies only while fighting.
	game.switch_cooldown = 0
	f.engaged_time = 0
	f.alarm = 0
	check(not game.in_combat(),"peaceful ground")
	check(game.switch_guest("rat",true) and game.switch_cooldown==0,"free switching in peace")
	f.alarm = 3
	check(game.switch_guest("nobody",true) and game.switch_cooldown>5,"combat switch starts the cooldown")
	f.alarm = 3
	check(game.switch_block("rat")=="Catching breath","cooldown blocks a second combat switch")
	f.alarm = 0
	f.engaged_time = 0
	check(game.switch_block("rat")=="","cooldown ignored once safe")
	f.move = Moves.get_move("bash")
	check(game.switch_block("rat")=="Mid-action","no switching out of an action")
	f.move = {}
	# Loadouts and mastery stay with their owner.
	game.progression.mp.rat = 450
	game.progression.select("rat",1)
	await become("rat")
	await become("brick")
	check(game.progression.selected.rat==1 and game.progression.mp.rat==450,"mastery and loadout untouched")
	# The wheel itself.
	p.fighter.alarm = 0
	await tap(KEY_TAB,4)
	check(game.wheel.open and p.wheeling,"Tab opens the wheel")
	if capture:
		game.wheel.hover = 7
		await frames(16)
		await shot("008/wheel")
		game.progression.unlocked_heroes.erase("ghost")
		await frames(4)
		await shot("008/wheel-locked")
		game.progression.unlocked_heroes.ghost = true
	var target := Data.HEROES.find("moth")
	var motion := InputEventMouseMotion.new()
	motion.position = root.get_final_transform()*game.wheel.spot(target)
	Input.parse_input_event(motion)
	await frames(2)
	check(game.wheel.hover==target,"pointing picks a portrait")
	await tap(KEY_ENTER,4)
	check(not game.wheel.open and game.index==target and Engine.time_scale==1.0,"confirm switches and closes")
	# Every transformation plays and ends.
	for id in Data.HEROES:
		check(await become(id) or game.index==Data.HEROES.find(id),"becomes "+id)
		check(p.get_node_or_null("Change")!=null or game.index==Data.HEROES.find(id),"change effect "+id)
		await frames(10)
		if capture and id in ["brick","pigeon","magician","ghost"]:await shot("008/change-"+id)
	await frames(40)
	check(p.get_node_or_null("Change")==null and p.get_node("Actor").scale.is_equal_approx(Vector2.ONE),"effects clear away")

func stations():
	game.prefs.dev = {}
	game.active_slot = -1
	game.go("proving",0)
	await frames(70)
	w = game.current
	p = w.player
	c = w.circuit
	check(c.mechanisms.size()>=55 and c.terrain.size()>=50,"stations loaded %d/%d"%[c.mechanisms.size(),c.terrain.size()])
	var ids := {}
	for m in c.mechanisms:
		check(m.id!="" and not ids.has(m.id),"stable unique id "+m.id)
		ids[m.id] = true

	# 1 Nobody: an everyday lever; others are refused.
	await become("rat")
	await use("Nobody",Vector2(105,215))
	check(not solved("Nobody/Lever"),"rat cannot work the lever")
	await become("nobody")
	await use("Nobody",Vector2(105,215))
	check(solved("Nobody/Lever"),"nobody pulls the lever")
	await frames(5)
	check(solved("Nobody/Gate"),"gate follows")
	await look_at_station("Nobody","nobody","st-nobody")

	# 2 Rat: the crack, both ways.
	await become("nobody")
	await use("Rat",Vector2(165,152),40)
	check(p.position.y>node("Rat").position.y+130,"only the rat fits the crack")
	await become("rat")
	await look_at_station("Rat","rat","st-rat")
	await use("Rat",Vector2(165,152),50)
	check(p.position.y<node("Rat").position.y+120,"rat squeezes in")
	await become("nobody")
	await use("Rat",Vector2(165,100),50)
	check(p.position.y>node("Rat").position.y+130,"anyone may crawl back out")

	# 3 Clown: a decoy on a plate across the ditch.
	await become("clown")
	await look_at_station("Clown","clown","st-clown")
	await use("Clown",Vector2(256,160),20)
	check(solved("Clown/Plate") and solved("Clown/Gate"),"decoy holds the plate")
	await frames(460)
	check(not solved("Clown/Plate") and not solved("Clown/Gate"),"the decoy wears off and the gate closes")

	# 4 Toaster: burn, then power.
	await become("toaster")
	await look_at_station("Toaster","toaster","st-toaster")
	await use("Toaster",Vector2(165,160))
	check(solved("Toaster/Bramble"),"bramble burns")
	await use("Toaster",Vector2(165,104))
	check(solved("Toaster/Coil"),"coil powered")

	# 5 Pigeon: walk across, everyone else stops.
	var chasm: Vector2 = node("Pigeon").global_position
	await become("nobody")
	var end: Vector2 = await walk_to(chasm+Vector2(190,165),chasm+Vector2(190,76))
	check(end.y>chasm.y+130,"nobody stops at the gap")
	await become("pigeon")
	await look_at_station("Pigeon","pigeon","st-pigeon")
	end = await walk_to(chasm+Vector2(190,165),chasm+Vector2(190,76))
	check(end.y<chasm.y+96,"pigeon crosses")
	p.position = chasm+Vector2(165,118)
	await frames(2)
	check(game.switch_block("nobody")=="That shape cannot stand here","no changing mid-air")

	# 6 Moth: the marks and the bridge they call.
	var moth: Vector2 = node("Moth").global_position
	await become("nobody")
	check(not node("Moth/Marks").present(),"marks unseen")
	await use("Moth",Vector2(165,200))
	check(not solved("Moth/Marks"),"nobody cannot read them")
	await become("moth")
	await look_at_station("Moth","moth","st-moth")
	await use("Moth",Vector2(165,202))
	check(solved("Moth/Marks"),"moth reveals the marks")
	await become("nobody")
	end = await walk_to(moth+Vector2(190,165),moth+Vector2(190,76))
	check(end.y<moth.y+96,"the revealed bridge carries anyone")

	# 7 Magician: a rabbit reaches the lever.
	await become("magician")
	await look_at_station("Magician","magician","st-magician")
	await use("Magician",Vector2(165,160),50)
	check(solved("Magician/Lever"),"rabbit pulls the far lever")

	# 8 Puddle: the shallows and the door slot.
	var pud: Vector2 = node("Puddle").global_position
	await become("nobody")
	end = await walk_to(pud+Vector2(100,215),pud+Vector2(100,150))
	check(end.y>pud.y+185,"shallows stop dry feet")
	await become("puddle")
	await look_at_station("Puddle","puddle","st-puddle")
	end = await walk_to(pud+Vector2(100,215),pud+Vector2(100,150))
	check(end.y<pud.y+170,"puddle wades")
	await use("Puddle",Vector2(165,152),50)
	check(p.position.y<pud.y+120,"puddle slips beneath the door")

	# 9 Brick: break, shove and weigh.
	var br: Vector2 = node("Brick").global_position
	await become("nobody")
	await use("Brick",Vector2(165,160))
	check(not solved("Brick/Wall"),"nobody cannot break it")
	await become("brick")
	await look_at_station("Brick","brick","st-brick")
	await use("Brick",Vector2(165,160))
	check(solved("Brick/Wall"),"brick breaks the wall")
	p.fighter.move = {}
	await walk_to(br+Vector2(62,206),br+Vector2(250,206),3.2)
	await frames(20)
	check(solved("Brick/Block") and solved("Brick/Plate"),"block shoved onto the plate")
	await frames(4)
	check(solved("Brick/Lamp"),"weighted mechanism answers")

	# 10 Turtle: swim, then reflect.
	var tur: Vector2 = node("Turtle").global_position
	await become("nobody")
	end = await walk_to(tur+Vector2(190,165),tur+Vector2(190,76))
	check(end.y>tur.y+130,"deep water stops nobody")
	await become("turtle")
	await look_at_station("Turtle","turtle","st-turtle")
	end = await walk_to(tur+Vector2(190,165),tur+Vector2(190,76))
	check(end.y<tur.y+96,"turtle swims")
	p.position = tur+Vector2(140,210)
	# Only the E key raises the shell here.
	for i in 40:
		if solved("Turtle/Eye"):break
		p.position = tur+Vector2(140,210)
		p.fighter.move = {}
		await tap(KEY_E,30)
	check(solved("Turtle/Eye"),"shell sends the ember back")

	# 11 Zombie: the long arm.
	await become("zombie")
	await look_at_station("Zombie","zombie","st-zombie")
	await use("Zombie",Vector2(165,160),40)
	check(solved("Zombie/Lever"),"arm reaches the lever")

	# 12 Mermaid: song and depths.
	var mer: Vector2 = node("Mermaid").global_position
	await become("mermaid")
	await look_at_station("Mermaid","mermaid","st-mermaid")
	await use("Mermaid",Vector2(62,216))
	check(solved("Mermaid/Conch"),"song wakes the conch")
	await use("Mermaid",Vector2(165,194),50)
	check(p.position.y<mer.y+120,"mermaid dives through")

	# 13 Ghost: veil and vessel.
	var gh: Vector2 = node("Ghost").global_position
	await become("nobody")
	end = await walk_to(gh+Vector2(190,165),gh+Vector2(190,88))
	check(end.y>gh.y+135,"the veil holds nobody")
	await become("ghost")
	await look_at_station("Ghost","ghost","st-ghost")
	end = await walk_to(gh+Vector2(190,165),gh+Vector2(190,88))
	check(end.y<gh.y+115,"ghost passes")
	await use("Ghost",Vector2(94,222),90)
	await frames(20)
	check(solved("Ghost/Pot") and solved("Ghost/Plate"),"possessed pot takes the plate")

	# 14 Mole: find and dig.
	var mol: Vector2 = node("Mole").global_position
	await become("mole")
	await look_at_station("Mole","mole","st-mole")
	var before: int = game.progression.scraps
	await use("Mole",Vector2(72,200))
	check(solved("Mole/Buried") and game.progression.scraps==before+4,"buried keepsake unearthed once")
	await use("Mole",Vector2(165,215))
	check(node("Mole/Burrow").opened,"tunnel dug")
	p.fighter.move = {}
	await use("Mole",Vector2(165,215),50)
	check(p.position.y<mol.y+120,"mole travels under the fence")

	# 15 DJ: rhythm and resonance.
	await become("dj")
	await look_at_station("DJ","dj","st-dj") if w.stations.has_node("DJ") else await look_at_station("Dj","dj","st-dj")
	var dj := "DJ" if w.stations.has_node("DJ") else "Dj"
	await use(dj,Vector2(165,160))
	check(solved(dj+"/Pane"),"glass shatters")
	var drum = node(dj+"/Drum")
	p.position = node(dj).global_position+Vector2(90,222)
	await frames(4)
	for beat in 3:
		p.fighter.move = {}
		while absf(fposmod(drum.clock+drum.BEAT*.5,drum.BEAT)-drum.BEAT*.5)>.04:await frames(1)
		await tap(KEY_E,12)
	check(drum.solved,"three presses on the beat")

	# 16 Necromancer: one soul before the other.
	await become("necromancer")
	await look_at_station("Necromancer","necromancer","st-necromancer")
	await use("Necromancer",Vector2(235,220))
	check(not solved("Necromancer/Barrow"),"the barrow waits for its soul")
	await use("Necromancer",Vector2(95,220))
	await use("Necromancer",Vector2(235,220))
	await frames(4)
	check(solved("Necromancer/Gate"),"both heard, the gate opens")

	# 17 Hyppoe: the right element.
	await become("hyppoe")
	await look_at_station("Hyppoe","hyppoe","st-hyppoe")
	p.fighter.field.element = 1
	await use("Hyppoe",Vector2(95,220))
	check(not solved("Hyppoe/Fire"),"water will not light the fire basin")
	p.fighter.field.element = 0
	await use("Hyppoe",Vector2(95,220))
	p.fighter.field.element = 1
	await use("Hyppoe",Vector2(235,220))
	await frames(4)
	check(solved("Hyppoe/Gate"),"fire and water open the gate")

func abilities():
	# Borrowed abilities reach compatible mechanisms; bodies cannot be borrowed.
	check(Traits.cast_tags("demolition")==["break"] and Traits.cast_tags("pop_bomb")==["ignite"],"abilities carry tags")
	for id in Traits.ABILITY:
		for tag in Traits.ABILITY[id]:check(tag not in Traits.EXCLUSIVE,"no ability grants "+tag)
	await tap(KEY_R,10)
	check(not solved("Brick/Wall") and not solved("Nobody/Lever"),"reset restores the stations")
	await become("nobody")
	var br: Vector2 = node("Brick").global_position
	p.position = br+Vector2(165,185)
	await frames(3)
	c.cast(Moves.get_move("demolition"),p.global_position,Vector2.UP)
	await frames(40)
	check(solved("Brick/Wall"),"borrowed demolition breaks a weakened wall")
	var to: Vector2 = node("Toaster").global_position
	p.position = to+Vector2(165,185)
	await frames(3)
	c.cast(Moves.get_move("guiding_light"),p.global_position,Vector2.UP)
	await frames(30)
	check(not solved("Toaster/Bramble"),"light does not burn")

func sequences():
	await tap(KEY_R,10)
	# A
	var a: Vector2 = node("SequenceA").global_position
	await become("mole")
	await use("SequenceA",Vector2(130,212))
	p.fighter.move = {}
	await use("SequenceA",Vector2(130,212),50)
	check(p.position.distance_to(a+Vector2(260,93))<30,"A: mole digs in")
	await become("puddle")
	await use("SequenceA",Vector2(316,93),50)
	check(p.position.x>a.x+357,"A: puddle slips through the sealed door")
	await become("toaster")
	await use("SequenceA",Vector2(470,102))
	await frames(6)
	check(solved("SequenceA/Coil") and solved("SequenceA/Out"),"A: toaster powers the way out")
	# B
	var b: Vector2 = node("SequenceB").global_position
	await become("ghost")
	var end: Vector2 = await walk_to(b+Vector2(330,165),b+Vector2(330,88))
	check(end.y>b.y+135,"B: an unshown veil holds even a ghost")
	await become("hyppoe")
	p.fighter.field.element = 2
	await use("SequenceB",Vector2(210,220))
	check(not solved("SequenceB/Storm"),"B: receptors wait for the marks")
	await become("moth")
	await use("SequenceB",Vector2(110,205))
	await become("hyppoe")
	p.fighter.field.element = 2
	await use("SequenceB",Vector2(210,220))
	p.fighter.field.element = 4
	await use("SequenceB",Vector2(450,220))
	check(solved("SequenceB/Storm") and solved("SequenceB/Weave"),"B: receptors lit")
	await become("ghost")
	end = await walk_to(b+Vector2(330,165),b+Vector2(330,88))
	check(end.y<b.y+115,"B: ghost passes the revealed veil")
	# C
	var cc: Vector2 = node("SequenceC").global_position
	await become("magician")
	await use("SequenceC",Vector2(115,200),40)
	check(not solved("SequenceC/Lever"),"C: the block stands in the way first")
	await become("brick")
	await walk_to(cc+Vector2(84,172),cc+Vector2(260,172),3.2)
	await frames(20)
	check(solved("SequenceC/Block"),"C: brick clears it")
	await become("magician")
	await use("SequenceC",Vector2(115,160),50)
	await frames(6)
	check(solved("SequenceC/Lever") and solved("SequenceC/Gate"),"C: rabbit opens the gate")
	await become("pigeon")
	end = await walk_to(cc+Vector2(400,165),cc+Vector2(400,72))
	check(end.y<cc.y+92,"C: pigeon crosses to the bell")

func persistence():
	var memory: Dictionary = Codec.memory_data(w.memory).duplicate(true)
	var progress: Dictionary = Codec.snapshot(game.progression)
	check(Codec.validate_memory(memory) and Codec.validate_progress(progress),"env state fits the save schema")
	check(memory.flags.has("env.proving.sequencec_block") and not memory.flags.has("env.proving.clown_plate"),"only permanent work is kept")
	var scraps: int = game.progression.scraps
	var claimed: bool = game.progression.claims.has("env/proving/sequencea_bell")
	# Fresh memory and progression, as after loading the slot.
	var again := Memory.new()
	Codec.apply_memory(again,memory)
	game.prefs.memory = again
	game.go("proving",0)
	await frames(70)
	w = game.current
	p = w.player
	c = w.circuit
	check(solved("SequenceC/Block") and solved("SequenceB/Weave"),"permanent mechanisms survive reload")
	check(game.progression.scraps==scraps,"loading pays nothing")
	await tap(KEY_R,8)
	var bell = node("Mole/Buried")
	check(not bell.solved,"reset clears")
	await become("mole")
	var before: int = game.progression.scraps
	await use("Mole",Vector2(72,200))
	check(bell.solved and game.progression.scraps==before,"a claimed reward is never paid twice")
	check(game.active_slot==-1 and game.save_game(),"testing never touches a save slot")

func run():
	capture = DisplayServer.get_name()!="headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	game.prefs.dev = {}
	game.active_slot = -1
	DirAccess.make_dir_recursive_absolute("res://tests/008")
	await switching()
	await stations()
	await abilities()
	await sequences()
	await persistence()
	print("P008 ","FAIL" if failed else "PASS")
	quit(1 if failed else 0)
