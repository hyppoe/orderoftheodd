extends RefCounted
# What each guest can do to the world. Tags are matched against a mechanism's `accepts`.

# Intrinsic to the body or its nature.
const TRAITS = {
	"nobody":["handle"], "puddle":["seep","wade"], "rat":["squeeze"], "clown":["decoy"],
	"mole":["dig"], "magician":["summon"], "toaster":["power","ignite"], "brick":["break","push","weight"],
	"turtle":["swim","wade","reflect"], "zombie":["limb"], "pigeon":["fly"], "moth":["light","reveal"],
	"mermaid":["sing","swim","wade","dive"], "ghost":["phase","possess"], "dj":["rhythm","shatter"],
	"necromancer":["commune"], "hyppoe":["element"]
}
# Capabilities no borrowed ability may grant.
const EXCLUSIVE = ["handle","seep","wade","squeeze","push","weight","swim","fly","phase","dive"]
# Abilities carry their tags with them when another guest equips them.
const ABILITY = {
	"demolition":["break"], "tremor_line":["break"], "stone_orbit":["break"], "cathedral_fall":["break"],
	"pop_bomb":["ignite"], "toast_a":["ignite"], "toast_b":["ignite"], "toast_c":["ignite"], "cord_arc":["power"],
	"breakfast_rush":["ignite","power"], "guiding_light":["light","reveal"], "lunar_bloom":["light","reveal"],
	"hat_trick":["summon"], "rabbit_rally":["summon"], "big_bunny":["summon"],
	"jack_box":["decoy"], "punchline":["decoy"], "balloon_trouble":["decoy"],
	"grasping_hand":["limb"], "limb_lob":["limb"], "sirens_call":["sing"], "sea_song":["sing"],
	"bass_drop":["shatter","rhythm"], "vinyl_shot":["shatter"], "loop_station":["rhythm"], "absolute_banger":["shatter","rhythm"],
	"shell_guard":["reflect"], "possession":["possess"],
	"surprise_excavation":["dig"], "sinkhole":["dig"], "fault_line":["dig"], "rise_again":["commune"],
	"spellcraft":["element"], "cloud_burst":["element"], "spark_a":["element"], "spark_b":["element"], "spark_c":["element"]
}
# How far each capability reaches, in pixels, beyond arm's length.
const REACH = {"summon":190.0,"limb":125.0,"decoy":140.0,"element":120.0,"sing":120.0,"light":95.0,"reveal":95.0,
	"ignite":60.0,"power":60.0,"shatter":80.0}
const ARM := 42.0
# The action a guest visibly performs when using a mechanism with their own nature.
const GESTURE = {
	"nobody":"bash", "puddle":"burst", "rat":"scurry", "clown":"punchline", "mole":"excavate_up",
	"magician":"hat_trick", "toaster":"pop_bomb", "brick":"keystone", "turtle":"shell_bump", "zombie":"grasping_hand",
	"pigeon":"flutter", "moth":"guiding_light", "mermaid":"sirens_call", "ghost":"haunting", "dj":"bass_drop",
	"necromancer":"rise_again", "hyppoe":"spellcraft"
}
const CALLING = {
	"nobody":"Everyday hands", "puddle":"Slips under doors", "rat":"Cracks and pipes", "clown":"Decoys",
	"mole":"Digs and finds", "magician":"Sends rabbits", "toaster":"Power and flame", "brick":"Breaks and weighs",
	"turtle":"Deep water, hard shell", "zombie":"A detachable reach", "pigeon":"Crosses gaps", "moth":"Shows the hidden",
	"mermaid":"Song and depths", "ghost":"Veils and vessels", "dj":"Rhythm and ring", "necromancer":"Hears the buried",
	"hyppoe":"Elements"
}

static func tags(hero: String) -> Array:
	return TRAITS.get(hero,[])

static func cast_tags(move_id: String) -> Array:
	return ABILITY.get(move_id,[]).filter(func(t):return t not in EXCLUSIVE)
