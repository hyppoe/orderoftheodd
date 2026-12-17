extends RefCounted
const Progress = preload("res://scripts/progression/state.gd")
const Places = preload("res://scripts/region/places.gd")
const Run = preload("res://scripts/dungeon/run.gd")
const Regions = preload("res://resources/world/regions.gd")
const FIELDS = {
	"stars":true,"facts":true,"claims":true,"completed":true,"tier_clears":true,"keepsakes":true,"unlocked_heroes":true,"spellbook":true,
	"counters":false,"mp":false,"globals":false,"abilities":false,"selected":false,"accomplishments":false
}

static func stable_id(value: Variant) -> bool:
	return value is String or value is StringName

static func ledger(value: Variant, flags := false) -> bool:
	if not value is Dictionary or value.size()>50000:return false
	for key in value:
		if not stable_id(key) or str(key).is_empty() or str(key).length()>160:return false
		if flags:
			if not value[key] is bool or not value[key]:return false
		elif not value[key] is int or value[key]<0:return false
	return true

static func snapshot(model) -> Dictionary:
	var data := {"mastery_version":2,"legacy_borrowed":model.legacy_borrowed,"scraps":model.scraps,"run_serial":model.run_serial,"loadouts":model.loadouts}
	for key in FIELDS:data[key] = model.get(key)
	return data.duplicate(true)

static func apply_progress(model,data: Dictionary):
	var old: bool = data.get("mastery_version",1)==1
	model.legacy_borrowed = data.get("legacy_borrowed",old)
	if old and not data.has("unlocked_heroes"):model.unlocked_heroes.puddle = true
	model.scraps = data.scraps
	model.run_serial = data.run_serial
	for key in FIELDS:model.get(key).merge(data.get(key,{}),true)
	model.loadouts.merge(data.get("loadouts",{}).duplicate(true),true)
	Progress.Stars.migrate(model.stars,model.tier_clears,model.facts)
	for hero in Progress.Data.HEROES:
		if old and hero in ["nobody","puddle"] and model.mp[hero]<=10:
			var points: int = model.mp[hero]
			for i in range(Progress.Data.OLD_POINTS.size()-1,-1,-1):
				if points<Progress.Data.OLD_POINTS[i]:continue
				var base: int = Progress.Data.OLD_POINTS[i]
				var next: int = Progress.Data.OLD_POINTS[mini(i+1,5)]
				var floor_mp: int = Progress.Data.POINTS[i]
				var span: int = Progress.Data.POINTS[mini(i+1,5)]-floor_mp
				model.mp[hero] = floor_mp+floori(float(points-base)*span/maxi(1,next-base))
				break
		if old and hero in ["nobody","puddle"]:
			for preset in model.loadouts[hero]:
				var core: String = Progress.Data.Order.KITS[hero].specials[0]
				var previous: String = preset.active[0]
				if previous!=core and previous in ["","bash","burst","glob"]:
					if not previous.is_empty() and previous not in preset.active.slice(1):
						var available: int = preset.active.find("",1)
						if available>=1:preset.active[available] = previous
					preset.active[0] = core
				if not preset.passive[0].is_empty() and preset.passive[1].is_empty():preset.passive[1] = preset.passive[0]
		model.selected[hero] = mini(model.selected[hero],2)
		for entry in Progress.Data.CHALLENGES[hero]:
			if model.counters.has(entry[0]):model.counters[entry[0]] = mini(model.counters[entry[0]],entry[2])
	for key in Progress.Data.GLOBALS:
		if model.globals.has(key):model.globals[key] = mini(model.globals[key],model.costs(key).size())
	for key in Progress.Data.ABILITIES:
		if model.abilities.has(key):model.abilities[key] = mini(model.abilities[key],model.costs(key).size())
	for key in Progress.Accomplishments.ITEMS:
		if model.accomplishments.has(key):model.accomplishments[key] = mini(model.accomplishments[key],Progress.Accomplishments.ITEMS[key][3])

static func validate_progress(data: Variant) -> bool:
	if not data is Dictionary:return false
	if data.get("mastery_version",1) not in [1,2] or not data.get("legacy_borrowed",false) is bool:return false
	for key in ["scraps","run_serial"]:
		if not data.get(key) is int or data[key]<0 or data[key]>9007199254740991:return false
	for key in FIELDS:
		if not ledger(data.get(key,{}),FIELDS[key]):return false
	for key in data.get("claims",{}):
		if str(key).begins_with("run/"):
			var serial: String = str(key).trim_prefix("run/")
			if not serial.is_valid_int() or serial.to_int()<1 or serial.to_int()>data.run_serial:return false
	var loadouts = data.get("loadouts",{})
	if not loadouts is Dictionary:return false
	for hero in loadouts:
		if not stable_id(hero) or not loadouts[hero] is Array or loadouts[hero].size()!=3:return false
		for preset in loadouts[hero]:
			if not preset is Dictionary:return false
			for kind in ["active","passive"]:
				var slots = preset.get(kind)
				if not slots is Array or slots.size()!=3:return false
				for id in slots:
					if not stable_id(id):return false
	return true

static func memory_data(memory) -> Dictionary:
	return {"seen":memory.seen,"flags":memory.flags,"pins":memory.pins,
		"conversations":memory.conversations,"sequence":memory.sequence,"town":memory.town.duplicate(true),
		"fog":memory.fog.get_data() if memory.fog else PackedByteArray()}

static func validate_memory(data: Variant) -> bool:
	if not data is Dictionary:return false
	for key in ["seen","flags","pins","conversations"]:
		if not ledger(data.get(key,{}),key!="conversations"):return false
	if not valid_town(data.get("town",{})):return false
	var fog = data.get("fog",PackedByteArray())
	return data.get("sequence",0) is int and data.get("sequence",0) in [0,1,2,3] and fog is PackedByteArray and fog.size() in [0,684*520*4]

# Keepsakes are optional: saves from before 009C have none.
static func valid_town(data: Variant) -> bool:
	if not data is Dictionary or not ledger(data.get("owned",{})):return false
	var placed = data.get("placed",[])
	if not placed is Array or placed.size()>400:return false
	for item in placed:
		if not item is Dictionary or not stable_id(item.get("id")) or not stable_id(item.get("zone")) or not item.get("flip") is bool:return false
		for axis in ["x","y"]:
			if not (item.get(axis) is float or item.get(axis) is int) or not is_finite(float(item[axis])):return false
	return true

static func apply_memory(memory,data: Dictionary):
	if data.has("town"):memory.town.merge(data.town.duplicate(true),true)
	for key in ["seen","flags","pins","conversations","sequence"]:
		if data.has(key):
			var value = data[key]
			memory.set(key,value.duplicate() if value is Dictionary else value)
	var fog: PackedByteArray = data.get("fog",PackedByteArray())
	if not fog.is_empty():memory.fog = Image.create_from_data(684,520,false,Image.FORMAT_RGBA8,fog)

static func scene_known(id: String) -> bool:
	if id in ["woods","surface","grove","return"]:return true
	# A region without a content scene cannot be loaded, so the journey resumes at the start.
	if id.begins_with("region/"):return id.count("/")==2 and Regions.built(id.get_slice("/",1))
	return id.get_slice("/",0) in ["room","door"] and id.count("/")==1 and Places.DESTINATIONS.has(id.get_slice("/",1))

static func number(value: Variant, maximum := 1000000000.0) -> bool:
	return (value is float or value is int) and value>=0 and value<=maximum

static func valid_run(data: Variant,progress: Dictionary) -> bool:
	if not data is Dictionary:return false
	if data.is_empty():return true
	for key in ["dungeon","hero","tier","room"]:
		if not data.get(key) is String or data[key].is_empty():return false
	for key in ["id","seed","loot","effect_rng","hits","defeated","unbanked"]:
		if not data.get(key) is int:return false
	if data.id<=0 or data.id>progress.run_serial or progress.get("claims",{}).has("run/"+str(data.id)):return false
	if data.hits<0 or data.defeated<0 or data.unbanked<0:return false
	for key in ["states","rewards"]:
		if not data.get(key) is Dictionary:return false
		for id in data[key]:
			if not stable_id(id) or not stable_id(data[key][id]):return false
	for key in ["discovered","recovery","events","stacks","healing"]:
		if not ledger(data.get(key),key in ["discovered","recovery","events"]):return false
	if not data.get("secret") is bool or not data.get("damage_taken") is bool:return false
	if not data.get("notes") is Array or data.notes.size()>3:return false
	for name in data.notes:
		if name not in ["bell0","bell1","bell2","valve0","valve1","valve2","cap0","cap1","cap2"]:return false
	for key in ["seconds","cup","brace"]:
		if not number(data.get(key)):return false
	if data.get("direction") not in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:return false
	var stats = data.get("stats")
	if not stats is Dictionary or not stats.get("hp") is int or stats.hp<1 or stats.hp>9999:return false
	for key in ["immune","boost","guard","follow","slow"]:
		if not number(stats.get(key,0.0),120):return false
	if not stats.get("cd") is Dictionary:return false
	for key in stats.cd:
		if not stable_id(key) or not number(stats.cd[key],120):return false
	if not number(stats.get("heat",0.0),100) or not number(stats.get("charge",0.0),100) or not number(stats.get("rally",0.0),6):return false
	if stats.has("kit_rng") and not stats.kit_rng is int:return false
	var souls = stats.get("souls",0)
	if not souls is int or souls<0 or souls>10:return false
	var fallen = stats.get("fallen",[])
	if not fallen is Array or fallen.size()>12 or fallen.any(func(kind):return kind not in ["grub","spore","stump"]):return false
	var summons = stats.get("summons",[])
	if not summons is Array or summons.size()>8:return false
	var giants := 0
	for summon in summons:
		if not summon is Dictionary or summon.get("kind") not in ["bunny","giant"]:return false
		if summon.get("move")!=("hat_trick" if summon.kind=="bunny" else "big_bunny"):return false
		if not summon.get("hp") is int or summon.hp not in range(1,13):return false
		if not summon.get("damage") is int or summon.damage not in range(1,30):return false
		if not number(summon.get("life"),20) or not (summon.get("wait") is float or summon.get("wait") is int):return false
		if not is_finite(float(summon.wait)) or not summon.get("offspring") is bool:return false
		if summon.kind=="giant":giants += 1
	if giants>1:return false
	# Unknown dungeons remain readable at slot level and can return to the overworld.
	return data.get("layout") is Dictionary

static func playable_run(data: Dictionary) -> bool:
	if data.is_empty() or not Run.Dungeons.STYLE.has(data.dungeon) or not Run.Difficulty.TIERS.has(data.tier):return false
	var theme: String = Run.Wilds.THEMES.get(data.dungeon,"")
	var arts := ["hall","nest","lamp","spores","mill","gate","chimes","tin","box","accountant","lost","garden"]
	var props := ["shelfroot","box","bell0","bell1","bell2","lampstand","jar","accountant","rake"]
	var order := ["bell0","bell2","bell1"]
	var foes: Array = Run.Generator.COST.keys()
	if theme!="":
		arts = arts.map(func(art):return theme+"_"+art)
		props = ["box","lampstand","rake","planter","capstool","valve0","valve1","valve2","cap0","cap1","cap2","sunvalve","glowcap","glowcap2","potting_table","elder_cap","seedjar","sleeper"]
		order = Run.Wilds.PUZZLE[data.dungeon]
		foes = Run.Wilds.KINDS[data.dungeon]
	if data.hero not in Progress.Data.HEROES:return false
	var layout: Dictionary = data.layout
	if not layout.get("rooms") is Dictionary or not layout.get("links") is Array:return false
	if not layout.rooms.has("hall") or not layout.rooms.has(data.room) or layout.rooms.size()>64 or layout.links.size()>128:return false
	for id in layout.rooms:
		var room = layout.rooms[id]
		if not stable_id(id) or not room is Dictionary:return false
		var standard = Run.Generator.Roots
		if not room.get("cell") is Vector2 or not room.cell.is_finite() or room.get("ports")!=standard.PORTS or room.get("size")!=standard.DIM or room.get("bounds")!=standard.BOUNDS:return false
		if room.get("art") not in arts:return false
		if room.get("type") not in ["entrance","combat","hard","rest","puzzle","reward","strange","secret","gate","seal","boss"]:return false
		if not room.get("props") is Array or room.props.size()>20 or not room.get("title") is String:return false
		for prop in room.props:
			if not valid_placement(prop):return false
			if prop[0] not in props:return false
		if room.type=="puzzle" and room.get("order")!=order:return false
		if room.type=="reward" and (not room.get("reward") is Dictionary or not number(room.reward.get("amount"),20)):return false
		if room.type=="rest" and not number(room.get("recovery",4),20):return false
		if room.type in ["combat","hard"]:
			if not room.get("waves") is Array or room.waves.is_empty() or room.waves.size()>8 or room.get("wave")!=room.waves[0]:return false
			for wave in room.waves:
				if not wave is Array or wave.is_empty() or wave.size()>12:return false
				for spawn in wave:
					if not valid_placement(spawn) or spawn[0] not in foes:return false
	for link in layout.links:
		if not link is Array or link.size() not in [2,3] or not stable_id(link[0]) or not stable_id(link[1]):return false
		if link.size()==3 and link[2] not in ["","hidden"]:return false
		if not layout.rooms.has(link[0]) or not layout.rooms.has(link[1]):return false
		if layout.rooms[link[1]].cell-layout.rooms[link[0]].cell not in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:return false
	return Run.Generator.validate(layout)

static func valid_placement(row: Variant) -> bool:
	return row is Array and row.size()==3 and stable_id(row[0]) and number(row[1],640) and number(row[2],360)

static func validate(data: Variant) -> bool:
	if not data is Dictionary:return false
	if not validate_progress(data.get("progress")) or not validate_memory(data.get("memory")):return false
	if not data.get("scene") is String or not data.get("hero") is String or not number(data.get("playtime")):return false
	if data.has("position") and (not data.position is Vector2 or not data.position.is_finite() or data.position.abs().length()>5000):return false
	return valid_run(data.get("run",{}),data.progress)
