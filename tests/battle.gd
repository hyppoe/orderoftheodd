extends "res://tests/play.gd"

var cursor: Vector2
func aim_at(point):
	var mouse := InputEventMouseMotion.new()
	mouse.position = game.current.get_canvas_transform()*point
	cursor = mouse.position
	root.push_input(mouse,true)

func click(button):
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.position = root.get_final_transform()*cursor
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	e = e.duplicate()
	e.pressed = false
	Input.parse_input_event(e)
	await frames(1)

func place(x,y):
	var p = game.current.player
	p.position = Vector2(x,y)
	p.get_node("Camera").reset_smoothing()
	await frames(3)

func run():
	capture = DisplayServer.get_name()!="headless"
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(60)
	game.progression.mp.nobody = 100
	game.progression.unlock("puddle")
	game.progression.mp.puddle = 100
	check(InputMap.action_get_events("fullscreen")[0].keycode==KEY_F11,"F11 key")
	if capture:
		root.size = Vector2i(1130,790)
		await frames(12)
		var scale_factor = root.get_final_transform().get_scale()
		print("Resize ",root.size," scale ",scale_factor)
		check(absf(scale_factor.x-1.765625)<.02 and absf(scale_factor.x-scale_factor.y)<.01,"aspect")
		await tap(KEY_F11,16)
		check(root.mode==Window.MODE_FULLSCREEN,"F11")
		await tap(KEY_F11,16)
		root.size = Vector2i(1280,720)
	for i in 2:
		game.go("woods",i)
		await frames(48)
		await place(893,374)
		await shot("combat/trail")
		await tap(KEY_E,56)
		check(game.pending=="grove","entry")
		var w = game.current
		var p = w.player
		var f = p.fighter
		check(w.fighters.size()==8,"spawns")
		await shot("combat/grove")
		await place(289,346)
		aim_at(Vector2(400,329))
		await frames(2)
		key(KEY_A,true)
		await click(1)
		await frames(4)
		print("aim ",f.aim," v ",p.velocity," hit ",f.hits.size())
		check(f.aim.x>.9 and p.stride.x<0,"independent")
		key(KEY_A,false)
		await shot("combat/lash" if i else "combat/punch")
		await frames(3)
		check(f.hits.size()==1,"basic connects once")
		await shot("combat/lash2" if i else "combat/punch2")
		await frames(18)
		if not i:
			for id in ["hook","finish"]:
				await place(288,346)
				aim_at(Vector2(420,328))
				await click(1)
				await frames(6)
				check(f.move.get("id")==id and f.hits.size()==1,id)
				await shot("combat/"+id)
				await frames(24)
		await place(288,346)
		aim_at(Vector2(435,325))
		await click(2)
		await frames(6)
		await shot("combat/burst-start" if i else "combat/bash-start")
		await frames(6)
		check(f.hits.size()>0,"special connects")
		await shot("combat/burst" if i else "combat/bash")
		await frames(34)
		await click(2)
		check(f.move.is_empty() and f.cooldown[f.kit.primary]>0,"cooldown")
		if i:
			await place(500,347)
			aim_at(Vector2(658,322))
			await tap(KEY_Q,13)
			await shot("combat/glob")
			await frames(42)
			print("aim glob ",f.aim," health ",w.fighters[2].health.hp, " target ",w.fighters[2].global_position, " at ",p.position);check(w.fighters[2].health.hp==9,"glob damage")
		await place(245,346)
		key(KEY_D,true)
		await tap(KEY_SPACE,4)
		var before = f.health.hp
		check(f.dodging(),"dodge active")
		w.fighters[2].strike(f,f.Moves.get_move("bite"),Vector2.LEFT)
		check(f.health.hp==before and (not i or f.boost>0),"dodge avoided")
		await shot("combat/surge" if i else "combat/roll")
		key(KEY_D,false)
		await frames(35)
		await tap(KEY_R,48)
		check(game.current!=w,"reset")
		w = game.current
		p = w.player
		f = p.fighter
		await place(605,338)
		await frames(12)
		await shot("combat/grub")
		await frames(29)
		check(f.health.hp==9,"bite lands")
		await frames(36)
		for j in 4:
			if w.fighters.size()<8:break
			var target = w.fighters[2]
			p.position = target.global_position-Vector2(31,0)
			aim_at(p.position+Vector2(99,-17))
			await click(1)
			await frames(30)
		check(w.fighters.size()==7,"enemy death")
		await place(955,357)
		await frames(19)
		await shot("combat/spore")
		await frames(35)
		await shot("combat/spit")
		await frames(72)
		check(f.health.hp<9,"spore damage")
		await place(1460,363)
		await frames(29)
		await shot("combat/stump")
		var hp = f.health.hp
		key(KEY_UP,true)
		await tap(KEY_SPACE,20)
		key(KEY_UP,false)
		await frames(10)
		check(f.health.hp==hp,"avoid slam")
		await place(1899,368)
		await frames(15)
		await shot("combat/mixed")
		f.health.immunity = 0
		f.health.damage(20,Vector2.LEFT*150,.5)
		await frames(26)
		await shot("combat/defeat")
		await frames(79)
		check(game.current!=w and game.current.player.fighter.health.hp==10,"respawn")
		await place(165,378)
		await tap(KEY_E,46)
		check(game.pending=="return","return path")
	game.queue_free()
	await frames(4)
	var until := Time.get_ticks_msec()+350
	while Time.get_ticks_msec()<until:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "BATTLE PASS")
	quit(int(failed))
