extends RefCounted
# The town's ledger: errands, restorations, ownership and discoveries. It only reads and writes
# region memory and permanent progression, so it works the same with or without a scene.

const Data = preload("res://resources/world/town_data.gd")
const Buildings = preload("res://resources/world/buildings.gd")

# ------------------------------------------------------------------ errands
# "new", "active" or "done".
static func quest(id: String,memory) -> String:
	if memory.flags.has("quest.%s.done" % id):return "done"
	return "active" if memory.flags.has("quest."+id) else "new"

static func accept(id: String,memory):
	memory.flags["quest."+id] = true

# The task itself is finished and only needs reporting.
static func ready(id: String,memory) -> bool:
	return memory.flags.has("quest.%s.ready" % id)

static func set_ready(id: String,memory):
	memory.flags["quest.%s.ready" % id] = true

# Pays once: a Star, Scraps and any keepsake, all under permanent reward IDs.
static func complete(id: String,progression,memory) -> bool:
	if not Data.QUESTS.has(id) or quest(id,memory)=="done":return false
	memory.flags["quest."+id] = true
	memory.flags["quest.%s.done" % id] = true
	var row: Dictionary = Data.QUESTS[id]
	progression.credit("quest/"+id,row.scraps)
	progression.award_star("quest/"+id)
	if row.deco!="":grant(row.deco,memory)
	return true

# ------------------------------------------------------------------ restoration
static func restored(id: String,memory) -> bool:
	return Buildings.state_of(id,memory)=="open"

# [words, met] for every requirement of a project.
static func needs(id: String,progression,memory) -> Array:
	var project: Dictionary = Data.PROJECTS[id]
	var rows := []
	for errand in project.quests:
		rows.append(["Errand: "+Data.QUESTS[errand].title,quest(errand,memory)=="done"])
	if project.stars>0:rows.append(["%d Stars kept" % project.stars,progression.star_count()>=project.stars])
	rows.append(["%d Scraps" % project.cost,progression.scraps>=project.cost])
	return rows

static func ready_to_restore(id: String,progression,memory) -> bool:
	return Data.PROJECTS.has(id) and not restored(id,memory) and needs(id,progression,memory).all(func(row):return row[1])

static func restore(id: String,progression,memory) -> bool:
	if not ready_to_restore(id,progression,memory) or not progression.spend(Data.PROJECTS[id].cost):return false
	Buildings.advance(id,"open",memory)
	grant("keystone",memory)
	progression.toast(Data.PROJECTS[id].name+" is open again")
	return true

# ------------------------------------------------------------------ keepsakes and decorations
static func owned(id: String,memory) -> int:
	return int(memory.town.owned.get(id,0))

static func placed(id: String,memory) -> int:
	var n := 0
	for item in memory.town.placed:
		if item.id==id:n += 1
	return n

static func stored(id: String,memory) -> int:
	return maxi(0,owned(id,memory)-placed(id,memory))

# A keepsake is given once however often it is earned.
static func grant(id: String,memory):
	if Data.DECOR.has(id) and owned(id,memory)==0:memory.town.owned[id] = 1

static func buy(id: String,seller: String,progression,memory) -> bool:
	if not Data.DECOR.has(id):return false
	var row: Array = Data.DECOR[id]
	if row[2]<=0 or row[3]!=seller or owned(id,memory)>=Data.MOST or not progression.spend(row[2]):return false
	memory.town.owned[id] = owned(id,memory)+1
	return true

# Trophies follow what has already been done, so old saves receive them too.
static func sync(progression,memory):
	if progression.tier_clears.has("standard"):grant("gardener_trophy",memory)
	if Data.PROJECTS.keys().any(func(id):return restored(id,memory)):grant("keystone",memory)

# ------------------------------------------------------------------ mysteries
static func learn(id: String,progression,memory) -> bool:
	if not Data.LORE.has(id) or memory.flags.has("lore."+id):return false
	memory.flags["lore."+id] = true
	progression.toast("Noted: "+Data.LORE[id][0])
	return true

static func finished(memory) -> int:
	return Data.QUESTS.keys().filter(func(id):return quest(id,memory)=="done").size()
