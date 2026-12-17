extends RefCounted
const Data = preload("res://resources/progression/odd.gd")
const Difficulty = preload("res://resources/dungeon/difficulty.gd")
const Accomplishments = preload("res://resources/progression/accomplishments.gd")
const Stars = preload("res://resources/progression/stars.gd")
signal changed
const Dungeons = preload("res://resources/world/dungeons.gd")
var unlocked_heroes := {"nobody":true}
var legacy_borrowed := false
var tier_clears := {}
var accomplishments := {}
var keepsakes := {}
var spellbook := {}
var scraps := 0
var stars := {}
var facts := {}
var claims := {}
var counters := {}
var completed := {}
var mp := {"nobody":0,"puddle":0}
var globals := {}
var abilities := {}
var selected := {"nobody":0,"puddle":0}
var loadouts := {}
var notices: Array[String] = []
var run_serial := 0

func _init():
	for hero in Data.HEROES:
		mp[hero] = 0
		selected[hero] = 0
		loadouts[hero] = []
		for i in 3:
			loadouts[hero].append({"active":Data.Order.KITS[hero].specials.duplicate(),"passive":Data.Order.KITS[hero].passives.duplicate()})

func rank(hero: String) -> int:
	for i in range(Data.POINTS.size()-1,-1,-1):
		if mp.get(hero,0)>=Data.POINTS[i]:return i
	return 0

func event(hero: String,tag: String):
	if hero not in Data.HEROES:return
	var current := rank(hero)
	# Chained goals begin counting only after the goal before them is finished.
	var ready := completed.duplicate()
	for row in Data.CHALLENGES.get(hero,[]):
		if current<row[3] or row[1]!=tag or completed.has(row[0]):continue
		if row.size()>6 and not ready.has(row[6]):continue
		counters[row[0]] = mini(row[2],counters.get(row[0],0)+1)
		if counters[row[0]]==row[2]:
			completed[row[0]] = true
			mp[hero] += row[5]
			toast("+%d MP  %s" % [row[5],row[4]])
		changed.emit()
	if current!=rank(hero):
		toast(Data.NAMES[hero]+" reached rank "+Data.RANKS[rank(hero)])
		for level in range(current+1,rank(hero)+1):toast(Data.rank_reward(hero,level))
		for id in Data.HEROES:
			if node_state(id)=="Available" and Data.needs(id).get(hero,6) in range(current+1,rank(hero)+1):
				toast(Data.NAMES[id]+" is available in The Odd")
	if rank(hero)==Data.POINTS.size()-1:accomplish("rank."+hero+".s")
	if tag=="shared":accomplish("shared."+hero)
	check_tree()

func accomplish(trigger: String):
	for id in Accomplishments.ITEMS:
		var entry: Array = Accomplishments.ITEMS[id]
		var count: int = accomplishments.get(id,0)
		if entry[2]!=trigger or count>=entry[3]:continue
		accomplishments[id] = count+1
		changed.emit()
		if count+1!=entry[3] or not credit("accomplishment/"+id,entry[6]):continue
		var reward: String = entry[7] if entry.size()>7 else ""
		if reward=="star":award_star("accomplishment/"+id)
		elif not reward.is_empty():keepsakes[reward] = true
		toast("Accomplished: "+entry[0])

# The Rotten Roots ladder keeps its original bare tier keys; later dungeons are prefixed.
static func tier_key(tier: String,dungeon := "rotten_roots") -> String:
	return tier if dungeon=="rotten_roots" else dungeon+"/"+tier

func tier_open(id: String,dungeon := "rotten_roots") -> bool:
	var i := Difficulty.ORDER.find(id)
	return i==0 or (i>0 and tier_clears.has(tier_key(Difficulty.ORDER[i-1],dungeon)))

func toast(message: String):
	if notices.size()==12:notices.pop_front()
	notices.append(message)

func requirements(rule: Dictionary) -> bool:
	for hero in rule.get("ranks",{}):
		if rank(hero)<rule.ranks[hero]:return false
	for id in rule.get("facts",[]):
		if not facts.has(id):return false
	return star_count()>=rule.get("stars",0)

func check_tree():
	if not facts.has("odd.two_c") and requirements(Data.TREE["odd.two_c"]):discover("odd.two_c")
	if requirements(Data.TREE["odd.mastered"]):facts["odd.mastered"] = true

func spend(amount: int) -> bool:
	if amount<0 or scraps<amount:return false
	scraps -= amount
	changed.emit()
	return true

func credit(id: String,amount: int) -> bool:
	if id.is_empty() or claims.has(id) or amount<0:return false
	claims[id] = true
	scraps += amount
	changed.emit()
	return true

func discover(id: String):
	if facts.has(id):return
	facts[id] = true
	changed.emit()
	accomplish("fact."+id)
	var reward: Array = Data.MILESTONES.get(id,[])
	if not reward.is_empty():
		credit("milestone/"+id,reward[1])
		if reward[0]:award_star(id)
	if id=="Nowhere":check_tree()

# Each reward ID pays out once per save.
func award_star(id: String) -> bool:
	var amount := Stars.value(id)
	if amount==0 or stars.has(id):return false
	stars[id] = true
	changed.emit()
	toast("+%d %s   %d kept" % [amount,"Star" if amount==1 else "Stars",star_count()])
	return true

func star_count() -> int:
	return Stars.count(stars)

func begin_run() -> int:
	run_serial += 1
	return run_serial

func finish_run(id: int,hero: String,outcome: String,unbanked: int,tier := "standard",damage_taken := true,dungeon := "rotten_roots") -> bool:
	if id<=0 or id>run_serial or outcome not in ["victory","defeat","abandoned"]:return false
	var reward_id := "run/"+str(id)
	if not tier_open(tier,dungeon) or not credit(reward_id,Difficulty.payout(maxi(0,unbanked),outcome,tier)):return false
	if outcome=="victory":
		discover(Dungeons.boss_fact(dungeon))
		event(hero,"victory")
		if tier!="standard":event(hero,"higher_victory")
		if not damage_taken:event(hero,"flawless")
		var key := tier_key(tier,dungeon)
		if not tier_clears.has(key):
			tier_clears[key] = true
			credit("tier/"+key,Difficulty.TIERS[tier].first)
			var next := Difficulty.ORDER.find(tier)+1
			if next<Difficulty.ORDER.size():toast(Difficulty.TIERS[Difficulty.ORDER[next]].name+" unlocked")
		award_star("dungeon/%s/%s" % [dungeon,tier])
		accomplish("tier.any")
		accomplish("tier."+tier)
		if not damage_taken:accomplish("run.flawless")
	return true

func slot_count(hero: String,kind: String) -> int:
	return Data.SLOTS[kind][rank(hero)]

func eligible(hero: String,id: String) -> bool:
	if not Data.ABILITIES.has(id):return false
	var card = Data.ABILITIES[id]
	if card[2]==0:return hero==card[1]
	return rank(card[1])>=card[2]

func loadout(hero: String) -> Dictionary:
	var preset: Dictionary = loadouts[hero][selected[hero]]
	var active: Array = preset.active.duplicate()
	var passive: Array = preset.passive.duplicate()
	for kind in Data.SLOTS:
		var slots := active if kind=="active" else passive
		for i in slots.size():
			if i==0:
				var core: String = Data.Order.KITS[hero].specials[0] if kind=="active" else Data.Order.KITS[hero].passives[0]
				slots[i] = core
			elif legacy_borrowed and kind=="active" and slots[i] in ["bash","burst","glob"] and (is_legacy_borrow(hero,slots[i]) or hero=="puddle" and slots[i]=="glob"):continue
			elif i>=slot_count(hero,kind) or not eligible(hero,slots[i]) or slots[i]==slots[0]:slots[i] = ""
	return {"active":active,"passive":passive}

# Returns true the first time a combination is cast.
func discover_spell(key: String,title: String) -> bool:
	if spellbook.has(key):return false
	spellbook[key] = true
	var pairs := spellbook.keys().filter(func(k):return k.length()==2).size()
	toast("Spellbook: "+title+("" if key.length()>2 else "  (%d of 15)" % pairs))
	changed.emit()
	return true

func select(hero: String,slot: int) -> bool:
	if not selected.has(hero) or slot<0 or slot>=loadouts[hero].size():return false
	selected[hero] = slot
	changed.emit()
	return true

func equip(hero: String,kind: String,slot: int,id: String) -> bool:
	if not selected.has(hero) or not Data.SLOTS.has(kind) or slot<1 or slot>=slot_count(hero,kind):return false
	var slots: Array = loadouts[hero][selected[hero]][kind]
	if not id.is_empty() and (not eligible(hero,id) or Data.ABILITIES[id][2]==0 or Data.ABILITIES[id][3]!=kind or (id in slots and slots[slot]!=id)):return false
	slots[slot] = id
	changed.emit()
	return true

func is_legacy_borrow(hero: String,id: String) -> bool:
	var card = Data.ABILITIES[id]
	return card[1]!=hero and rank(card[1])>=(2 if id=="glob" else 1)

func node_state(id: String) -> String:
	if id not in Data.HEROES:return "Not Implemented"
	if unlocked_heroes.has(id):return "Unlocked"
	return "Available" if requirements({"ranks":Data.needs(id)}) else "Locked"

func unlock(id: String,force := false) -> bool:
	if id not in Data.HEROES:return false
	if unlocked_heroes.has(id):return true
	if not force and node_state(id)!="Available":return false
	unlocked_heroes[id] = true
	changed.emit()
	toast(Data.NAMES[id]+" joined the Order")
	return true

func owned(id: String) -> int:
	return globals.get(id,abilities.get(id,0))

func speed_for(hero: String) -> float:
	var passives: Array = loadout(hero).passive
	return 1.0+.04*owned("pace")+(.05 if "skate" in passives else 0.0)+(.12 if "lightweight" in passives else 0.0)

func costs(id: String) -> Array:
	if Data.GLOBALS.has(id):return Data.GLOBALS[id][2]
	if Data.ABILITIES.has(id) and Data.ABILITIES[id][3]=="active":return Data.SPECIAL_COSTS
	return []

func purchase(id: String,at_workshop: bool) -> bool:
	var options := costs(id)
	var level := owned(id)
	if not at_workshop or level>=options.size() or scraps<options[level]:return false
	scraps -= options[level]
	if Data.GLOBALS.has(id):globals[id] = level+1
	else:abilities[id] = level+1
	changed.emit()
	return true

func power() -> int:
	var result := 1
	for level in globals.values():result += level
	for level in abilities.values():result += level
	return result

func access(id: String) -> Dictionary:
	if not Data.ACCESS.has(id):return {"open":false,"recommended":0}
	var rule = Data.ACCESS[id]
	return {"open":requirements(rule),"recommended":rule.power}
