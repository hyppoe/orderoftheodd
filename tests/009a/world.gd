extends "res://tests/kits007b.gd"
# Star rewards and migration, region and dungeon definitions, building states, saves,
# the legacy overworld and a real walk between two fixture regions.
const Stars = preload("res://resources/progression/stars.gd")
const Regions = preload("res://resources/world/regions.gd")
const Dungeons = preload("res://resources/world/dungeons.gd")
const Buildings = preload("res://resources/world/buildings.gd")
const Memory = preload("res://scripts/region/memory.gd")

func stars():
	check(Stars.BUDGET.values().reduce(func(a,b):return a+b)==Stars.TOTAL,"budget totals 360")
	check(Stars.TIERS.values().reduce(func(a,b):return a+b)==8,"eight per dungeon")
	var mains := Dungeons.LIST.size()
	check(mains*3==Stars.BUDGET.standard and mains*5==Stars.BUDGET.higher,"thirty dungeons fill both dungeon budgets")
	var s := State.new()
	var total := 0
	for tier in Stars.TIERS:
		check(s.finish_run(s.begin_run(),"nobody","victory",3,tier,false),"victory "+tier)
		total += Stars.TIERS[tier]
		# The flawless accomplishment adds its own Star on the first clean clear.
		check(s.star_count()==total+1 and Dungeons.stars_taken("rotten_roots",s.stars)==total,"reward "+tier)
		var scraps: int = s.scraps
		s.finish_run(s.begin_run(),"nobody","victory",3,tier,false)
		check(s.star_count()==total+1 and s.scraps>scraps,"replay pays Scraps only "+tier)
	check(not s.award_star("quest/none") and not s.award_star("dungeon/hall_mirrors/standard") and not s.stars.has("quest/none"),"nothing for unbuilt content")
	var legacy_total := 0
	for id in Stars.LEGACY:legacy_total += Stars.value(id)
	check(legacy_total<=Stars.BUDGET.secret,"prototype discoveries fit the hidden budget")

func migration():
	var old := State.new()
	old.tier_clears = {"standard":true,"challenging":true,"peculiar":true}
	old.facts = {"roots.gardener":true,"Nowhere":true}
	old.stars = {"tier/standard":true,"tier/challenging":true,"tier/peculiar":true,"roots.gardener":true,"Nowhere":true,"accomplishment/flawless":true,"future/thing":true}
	var data := Codec.snapshot(old)
	var fresh := State.new()
	Codec.apply_progress(fresh,data)
	check(fresh.star_count()==8 and not fresh.stars.has("roots.gardener") and fresh.stars.has("future/thing"),"old save: 3+1+2, Nowhere, flawless; unknown IDs kept")
	var again := State.new()
	Codec.apply_progress(again,Codec.snapshot(fresh))
	check(again.stars==fresh.stars,"migration is repeatable")
	var early := State.new()
	early.facts = {"roots.gardener":true}
	early.stars = {"roots.gardener":true}
	var loaded := State.new()
	Codec.apply_progress(loaded,Codec.snapshot(early))
	check(loaded.star_count()==3,"a pre-tier victory becomes the Standard reward")

func definitions():
	check(Regions.CONNECTIONS.size()==12 and Regions.REGIONS.size()==10,"nine regions, the legacy one, twelve passages")
	for link in Regions.CONNECTIONS:
		check(Regions.REGIONS.has(link[0]) and Regions.REGIONS.has(link[1]),"passage names real regions "+str(link))
	var needs := {"nowhere":0,"discarded_woods":0,"dustlands":8,"rustworks":15,"broken_carnival":15,"forgotten_sea":25,"forgotten_frost":38,"paperwilds":50,"last_hours":75}
	for id in needs:check(Regions.REGIONS[id].stars==needs[id],"requirement "+id)
	var reached := ["nowhere"]
	var i := 0
	while i<reached.size():
		for next in Regions.neighbors(reached[i]):
			if next not in reached:reached.append(next)
		i += 1
	check(reached.size()==9,"all nine regions connect to Nowhere")
	check(needs.values().max()<=Stars.TOTAL-Stars.BUDGET.higher,"no requirement needs a higher difficulty")
	var kinds := {"main":0,"optional":0,"secret":0}
	for id in Dungeons.LIST:
		check(Regions.REGIONS.has(Dungeons.region_of(id)),"dungeon region "+id)
		kinds[Dungeons.kind(id)] += 1
	check(kinds=={"main":15,"optional":9,"secret":6},"15 main, 9 optional, 6 secret "+str(kinds))
	check(Dungeons.LIST.keys().filter(Dungeons.implemented)==["rotten_roots","overgrown_conservatory","beneath_mushrooms"],"only the three Discarded Woods dungeons are playable")
	var s := State.new()
	check(Regions.refusal("nowhere","dustlands",s)=="The way is not yet made","planned regions are unavailable")
	var memory := Memory.new()
	check(Buildings.LIST.size()==15 and Buildings.state_of("archive",memory)=="closed","buildings start as documented")
	check(Buildings.advance("archive","open",memory) and not Buildings.advance("archive","closed",memory) and Buildings.state_of("archive",memory)=="open","restoration only moves forward")

func walking():
	Regions.fixtures = {"nowhere":"res://tests/009a/region_a.tscn","discarded_woods":"res://tests/009a/region_b.tscn"}
	var s := State.new()
	check(Regions.refusal("nowhere","discarded_woods",s)=="","open passage")
	check(Regions.refusal("nowhere","last_hours",s)=="No path leads there","no shortcut without a path")
	Regions.fixtures.dustlands = "res://tests/009a/region_b.tscn"
	check(Regions.refusal("nowhere","dustlands",s)=="8 Stars needed","Stars hold the way")
	s.facts["breach.nowhere.dustlands"] = true
	check(Regions.refusal("nowhere","dustlands",s)=="","a breach fact allows sequence breaking")
	Regions.fixtures.erase("dustlands")
	game.go("region/nowhere/start",0)
	await frames(70)
	var world = game.current
	check(world.region_id=="nowhere" and world.player.position.distance_to(Vector2(320,180))<4,"arrive at the named point")
	check(world.get_children().filter(func(n):return n is Node2D and n.get("region_id")!=null).size()==1,"only this region's content is loaded")
	world.player.position = Vector2(600,180)
	await frames(90)
	world = game.current
	check(world.region_id=="discarded_woods" and world.arrival=="gate","walking through an exit changes region")
	await frames(40)
	check(world.region_id=="discarded_woods","arriving does not bounce straight back")
	check(game.progression.facts.has("region.discarded_woods") and game.world_scene=="region/discarded_woods/gate","reached region is recorded")
	await tap(KEY_ESCAPE,30)
	check(world.stopped and world.pause.visible,"pause works in a region")
	await tap(KEY_ESCAPE,30)
	check(Codec.scene_known("region/nowhere/start"),"built region survives a save")
	Regions.fixtures = {}
	check(not Codec.scene_known("region/rustworks/start"),"an unbuilt region falls back to the start")

func legacy():
	for id in Regions.LEGACY_SCENES:check(Codec.scene_known(id),"legacy scene kept "+id)
	await tap(KEY_QUOTELEFT,20)
	check(game.console.execute("/teleport forgotten").begins_with("Traveling"),"developer route to the prototype")
	await frames(100)
	check(game.pending=="woods" and game.current.sites.has("bell") and game.current.enemies.size()==7,"prototype overworld intact")
	await shot("009a/shots/legacy")

func run():
	capture = DisplayServer.get_name()!="headless"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tests/009a/shots"))
	stars()
	migration()
	definitions()
	game = load("res://scenes/main.tscn").instantiate()
	game.store.directory = ProjectSettings.globalize_path("res://.godot/009a-world-"+str(OS.get_process_id()))
	root.add_child(game)
	await frames(55)
	await tap(KEY_QUOTELEFT,20)
	await tap(KEY_ESCAPE,20)
	await frames(60)
	await walking()
	await legacy()
	print("P009A FAIL" if failed else "P009A PASS")
	quit(int(failed))
