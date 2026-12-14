extends "res://tests/walk.gd"
var timings := []
var stamp := 0
func sample():
	var now := Time.get_ticks_usec()
	if stamp>0:timings.append((now-stamp)/1000.0)
	stamp = now

func run():
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(46)
	game.go("woods",1)
	await frames(66)
	w = game.current
	key(KEY_SHIFT,true)
	process_frame.connect(sample)
	for path in [
		[[600,273],[619,-10],[650,-188],[489,-333],[537,-457],[282,-471],[117,-531],[-82,-436],[-315,-463]],
		[[-474,-470],[-465,-532],[-458,-716],[-438,-857],[-399,-966],[-382,-1064]],
		[[-179,-1150],[230,-1037],[608,-1026]],
		[[632,-1342],[434,-1582],[526,-1807],[324,-2005]],
		[[534,-1805],[421,-1572],[625,-1338],[690,-1145],[680,-1040]],
		[[988,-1099],[1292,-983],[1187,-527],[1299,-314],[1755,-293],[1925,-661],[1780,-962],[1732,-1161]]
	]:
		if not await follow(path):
			failed = true
			break
		print(w.player.position," health ",w.player.fighter.health.hp)
	process_frame.disconnect(sample)
	timings.sort()
	print("Frames ",timings.size()," median ms ",timings[timings.size()/2]," p95 ",timings[int(timings.size()*.95)]," max ",timings.back())
	game.queue_free()
	await frames(4)
	for i in 35:
		OS.delay_msec(8)
		await process_frame
	print("FAILED" if failed else "LOOPS PASS")
	quit(int(failed))
