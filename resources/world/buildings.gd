extends RefCounted
# Nowhere's fifteen major buildings: identity and restoration state only. Geometry is 009B
# and services are 009C. See docs/NOWHERE_BLUEPRINT.md.
# Columns: district ("" is settled with the concept art in 009B), state on a new save.
const LIST := {
	"home":["south","open"],
	"odd_shop":["east","open"],
	"workshop":["west","open"],
	"training_grounds":["west","open"],
	"town_hall":["central","open"],
	"lost_doorway":["","open"],
	"archive":["north","closed"],
	"inn":["east","closed"],
	"wardrobe":["","closed"],
	"laboratory":["west","closed"],
	"curiosity_shop":["east","closed"],
	"observatory":["outskirts","restricted"],
	"forgotten_well":["outskirts","restricted"],
	"locked_house":["outskirts","restricted"],
	"clocktower":["north","restricted"]
}
# Restoration only ever moves forward. It is kept in region memory, so no save change is needed.
const STATES := ["restricted","closed","open"]

static func flag(id: String,state: String) -> String:
	return "building.%s.%s" % [id,state]

static func state_of(id: String,memory) -> String:
	if not LIST.has(id):return ""
	for i in range(STATES.size()-1,0,-1):
		if memory.flags.has(flag(id,STATES[i])):return STATES[i]
	return LIST[id][1]

static func advance(id: String,state: String,memory) -> bool:
	if not LIST.has(id) or STATES.find(state)<=STATES.find(state_of(id,memory)):return false
	memory.flags[flag(id,state)] = true
	return true
