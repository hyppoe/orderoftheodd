extends RefCounted
# Hyppoe's elemental grammar. Two runes pick a spell; during Impossible Spell a
# third rune bolts its rider onto the pair. Everything is data, so a combination
# is a shape (form) plus the statuses it leaves behind.
const ORDER = ["f","w","l","e","a"]
const ELEMENTS = {
	"f":{"name":"Fire","color":Color("e8703f"),"art":"fire","status":{"scorch":2.0}},
	"w":{"name":"Water","color":Color("5f9ccf"),"art":"water","status":{"slow":1.6}},
	"l":{"name":"Lightning","color":Color("f4cc4f"),"art":"spark","status":{"arc":1}},
	"e":{"name":"Earth","color":Color("b08a66"),"art":"rock","status":{"push":150}},
	"a":{"name":"Arcane","color":Color("d27bc4"),"art":"arcane","status":{"pierce":1}}
}
# power multiplies the Spellcraft blow; tick repeats it inside a lasting zone.
const PAIRS = {
	"ff":{"name":"Inferno","form":"zone","radius":66,"life":4.0,"tick":.6,"power":.45,"status":{"scorch":2.4},"art":"fire"},
	"fw":{"name":"Steam Burst","form":"burst","radius":82,"life":.6,"power":.9,"status":{"confuse":3.0,"push":260},"art":"puff0"},
	"fl":{"name":"Plasma Storm","form":"seekers","radius":14,"life":4.0,"count":3,"power":.6,"status":{"scorch":1.2},"art":"spark"},
	"fe":{"name":"Molten Ground","form":"zone","radius":74,"life":5.0,"tick":.75,"power":.35,"status":{"slow":1.2,"scorch":1.0},"art":"rock"},
	"fa":{"name":"Phoenix Flame","form":"phoenix","radius":26,"life":1.1,"power":1.3,"status":{"scorch":2.0},"heal":1,"art":"phoenix"},
	"ww":{"name":"Tidal Wave","form":"wave","radius":54,"life":.9,"power":1.0,"status":{"push":380,"slow":2.0},"art":"water"},
	"wl":{"name":"Thunderpool","form":"zone","radius":70,"life":4.5,"tick":1.1,"power":.7,"status":{"stun":.45},"art":"spark"},
	"we":{"name":"Living Roots","form":"zone","radius":76,"life":3.6,"tick":.9,"power":.35,"status":{"root":1.0},"art":"vine"},
	"wa":{"name":"Healing Rain","form":"zone","radius":80,"life":5.0,"tick":1.2,"power":.25,"status":{"weaken":2.0},"heal":1,"art":"rain"},
	"ll":{"name":"Chain Storm","form":"chain","radius":190,"life":.5,"count":5,"power":.9,"status":{"stun":.2},"art":"spark"},
	"le":{"name":"Magnetic Field","form":"zone","radius":100,"life":3.2,"tick":.8,"power":.3,"status":{"pull":120},"reflect":true,"art":"rock"},
	"la":{"name":"Arcane Lightning","form":"beam","radius":20,"life":.4,"power":1.6,"status":{"weaken":3.0},"art":"arcane"},
	"ee":{"name":"Earthquake","form":"ring","radius":52,"life":.9,"count":7,"power":.85,"status":{"stun":.35,"push":180},"art":"rock"},
	"ea":{"name":"Crystal Fortress","form":"fortress","radius":46,"life":7.0,"tick":.7,"power":.5,"shield":3,"status":{"push":170},"art":"crystal"},
	"aa":{"name":"Reality Rift","form":"rift","radius":105,"life":1.6,"power":2.0,"status":{"pull":200},"art":"rift"}
}
const RIDERS = {
	"f":{"prefix":"Blazing","status":{"scorch":2.2},"power":.1},
	"w":{"prefix":"Drenching","status":{"slow":2.4},"radius":1.2},
	"l":{"prefix":"Crackling","status":{"arc":2},"power":.1},
	"e":{"prefix":"Towering","status":{"stun":.3},"radius":1.1},
	"a":{"prefix":"Echoing","status":{},"echo":true}
}

static func key(runes: Array) -> String:
	var sorted := runes.duplicate()
	sorted.sort_custom(func(a,b):return ORDER.find(a)<ORDER.find(b))
	return "".join(PackedStringArray(sorted))

# The first two runes stored choose the pair; the third is the rider.
static func combine(runes: Array) -> Dictionary:
	if runes.size()<2:return {}
	var spell: Dictionary = PAIRS[key(runes.slice(0,2))].duplicate(true)
	spell.key = key(runes)
	if runes.size()>2:
		var rider: Dictionary = RIDERS[runes[2]]
		spell.name = rider.prefix+" "+spell.name
		spell.power += rider.get("power",0.0)
		spell.radius = roundi(spell.radius*rider.get("radius",1.0))
		spell.echo = rider.get("echo",false)
		for id in rider.status:spell.status[id] = maxf(spell.status.get(id,0),rider.status[id])
	return spell
