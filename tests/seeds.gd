extends SceneTree
const Generator = preload("res://resources/dungeon/generator.gd")
const Run = preload("res://scripts/dungeon/run.gd")

func _initialize():
	var layouts := {}
	var timer := Time.get_ticks_usec()
	for seed_value in 160:
		var layout = Generator.generate(seed_value)
		if not Generator.validate(layout):
			push_error("Invalid layout for seed %s" % seed_value)
			quit(1)
			return
		if layout != Generator.generate(seed_value):
			push_error("Non-deterministic layout for seed %s" % seed_value)
			quit(1)
			return
		layouts[hash(layout)] = true
	var run = Run.create(0,17)
	if layouts.size()!=160 or not run or not run.edges.has("garden"):
		push_error("Seed diversity or visit assembly failed")
		quit(1)
		return
	print("SEEDS PASS 160 unique, deterministic, valid layouts. Elapsed ms ",(Time.get_ticks_usec()-timer)/1000.0)
	quit()
