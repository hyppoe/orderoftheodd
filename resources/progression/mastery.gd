extends RefCounted
# Row: ID, event, target, required rank, instruction, Mastery Points, optional prerequisite ID.
# Rank F opens short lessons, later ranks open chains and feats. Targets are tuned with
# tests/mastery007b.gd so D arrives in minutes and S takes an hour or more of play.

# Lessons every guest learns: [suffix, event, target, rank, text, MP, prerequisite suffix].
const COMMON = [
	["first","basic",12,0,"Land {n} main attacks",10,""],
	["special","signature",5,0,"Connect with your signature {n} times",10,""],
	["close_call","dodge",3,0,"Dodge {n} incoming attacks",10,""],
	["counter","follow",3,0,"Strike soon after {n} clean dodges",15,""],
	["clear","kill",8,0,"Defeat {n} foes",15,""],
	["trail","explore",2,0,"Discover 2 landmarks",10,""],
	["chain","combo",4,0,"Finish {n} full main combos",15,""],
	["first_room","room",1,0,"Clear a Rotten Roots fight",15,""],
	["steady","basic",90,1,"Land {n} more main attacks",25,"first"],
	["flourish","combo",18,1,"Finish {n} more full combos",25,"chain"],
	["cycle","follow",14,1,"Strike after {n} more clean dodges",25,"counter"],
	["borrow","shared",8,1,"Land {n} borrowed ability hits",25,""],
	["hunt","kill",35,1,"Defeat {n} more foes",30,"clear"],
	["practiced","signature",22,1,"Connect with your signature {n} more times",25,"special"],
	["cull","kill",90,2,"Defeat {n} more foes",45,"hunt"],
	["guard","dodge",28,2,"Dodge {n} more attacks",35,"close_call"],
	["hard_room","hard_room",3,2,"Clear {n} hard fights",40,""],
	["clean","clean_room",4,2,"Clear {n} fights without damage",45,""],
	["rhythm","mix",8,2,"Link two specials on one foe {n} times",40,""],
	["drill","basic",450,3,"Land {n} more main attacks",60,"steady"],
	["veteran","kill",170,3,"Defeat {n} more foes",75,"cull"],
	["boss","victory",1,3,"Defeat The Gardener",60,""],
	["weave","mix",30,3,"Link specials {n} more times",60,"rhythm"],
	["higher","higher_victory",1,3,"Win above Standard difficulty",75,""],
	["untouched","flawless",1,4,"Win a run without taking damage",150,""],
	["legend","kill",300,4,"Defeat {n} more foes",100,"veteran"],
	["again","victory",3,4,"Defeat The Gardener 3 more times",60,"boss"]
]
# Each guest's own lessons, full IDs.
const OWN = {
	"nobody":[
		["n.bash","hit.bash",8,0,"Land {n} Bag Bashes",15],
		["n.finish","hit.finish",10,0,"Land {n} combo finishers",15],
		["n.follow","hit.finish",35,1,"Land {n} more combo finishers",30,"n.finish"],
		["n.shared","shared",25,1,"Land {n} more borrowed ability hits",30,"nobody.borrow"],
		["n.mix","mix",10,1,"Link abilities on one foe {n} times",30],
		["n.roll","shared_kill",10,2,"Finish {n} foes with borrowed abilities",45],
		["n.punch","hit.bash",40,2,"Land {n} more Bag Bashes",40,"n.bash"],
		["n.final","shared_kill",35,3,"Finish {n} more foes with borrowed abilities",70,"n.roll"],
		["n.bag","hit.bash",100,3,"Land {n} more Bag Bashes",60,"n.punch"],
		["n.hero","shared",140,4,"Land {n} more borrowed ability hits",100,"n.shared"],
		["n.closer","hit.finish",140,4,"Land {n} more combo finishers",100,"n.follow"],
		["n.toss","hit.scrap_toss",15,1,"Hit {n} foes with Scrap Toss",30],
		["n.whirl","hit.paper_whirl",30,3,"Catch foes in Paper Whirl {n} times",60]
	],
	"puddle":[
		["p.lash","hit.lash",30,0,"Land {n} Liquid Lashes",15],
		["p.burst","hit.burst",10,0,"Land {n} Splash Burst hits",15],
		["puddle.shallows","shallows",1,0,"Cross the pond shallows",15],
		["p.glob","hit.glob",15,1,"Land {n} Water Globs",30],
		["puddle.fluid","fluid",10,1,"Flow under combat pressure {n} times",25],
		["p.surge","multi",5,1,"Catch 3 foes in one splash {n} times",30],
		["puddle.cast.flash_flood","cast.flash_flood",3,2,"Unleash Flash Flood 3 times",40],
		["puddle.tide","fluid",35,2,"Flow under pressure {n} more times",45,"puddle.fluid"],
		["puddle.downpour","hit.glob",60,3,"Land {n} more Water Globs",65,"p.glob"],
		["puddle.wave","multi",20,3,"Catch 3 foes at once {n} more times",70,"p.surge"],
		["puddle.deluge","flood_hit",30,4,"Sweep {n} foes with Flash Flood",100],
		["puddle.ocean","fluid",90,4,"Flow under pressure {n} more times",100,"puddle.tide"],
		["puddle.riptide","hit.riptide",30,3,"Drag foes through Riptide {n} times",60]
	],
	"rat":[
		["rat.poison","poison",15,0,"Apply poison {n} times",15],
		["rat.hit.rotten_bite","hit.rotten_bite",8,0,"Land {n} Rotten Bites",15],
		["rat.passage","passage",1,0,"Squeeze through the drainage pipe",15],
		["rat.poison_tick","poison_tick",70,1,"Deal {n} poison ticks",25],
		["rat.hit.filthy_trail","hit.filthy_trail",25,1,"Catch foes in Filthy Trail {n} times",30],
		["rat.scavenge","scavenge",3,1,"Scavenge {n} extra Scraps",20],
		["rat.spread","spread",6,2,"Spread poison from {n} defeated foes",40],
		["rat.cast.infestation","cast.infestation",3,2,"Unleash Infestation 3 times",40],
		["rat.boss_poison","boss_poison",25,2,"Keep poison on The Gardener for {n} ticks",50],
		["rat.hit.plague_bomb","hit.plague_bomb",30,3,"Infect with Plague Bomb {n} times",60],
		["rat.gnaw_kill","gnaw_kill",30,3,"Finish {n} poisoned foes with Gnaw",75],
		["rat.dirty","dirty",90,4,"Punish afflicted foes {n} times",100],
		["rat.king","boss_poison",100,4,"Poison The Gardener for {n} more ticks",100,"rat.boss_poison"]
	],
	"clown":[
		["clown.hit.juggling_act","hit.juggling_act",20,0,"Land {n} juggled ball hits",15],
		["clown.trick","trick",8,0,"Catch {n} foes with your tricks",15],
		["clown.plate","plate",1,0,"Fool the pressure plate with a decoy",15],
		["clown.ricochet","ricochet",15,1,"Ricochet into a second foe {n} times",25],
		["clown.lure","lure",10,1,"Lure {n} foes to a decoy",25],
		["clown.hit.punchline","hit.punchline",20,1,"Catch {n} foes in exploding decoys",30],
		["clown.double_trap","double_trap",4,2,"Trigger {n} Practical Joke repeats",40],
		["clown.cast.grand_finale","cast.grand_finale",3,2,"Stage the Grand Finale 3 times",40],
		["clown.multi","multi",8,2,"Catch 3 foes in one blast {n} times",50],
		["clown.balloon","balloon",25,3,"Pop {n} attached balloons",65],
		["clown.combo_trick","trick_mix",12,3,"Blow up a lured foe with a second trick {n} times",75],
		["clown.critical","critical",35,4,"Land {n} critical hits after Slapstick",100],
		["clown.encore","multi",35,4,"Catch 3 foes at once {n} more times",100,"clown.multi"]
	],
	"mole":[
		["mole.hit.surprise_excavation","hit.surprise_excavation",8,0,"Land {n} Surprise Excavations",15],
		["mole.surface","surface",8,0,"Choose your emergence {n} times",15],
		["mole.tremor","tremor",1,0,"Find the buried keepsake",15],
		["mole.hit.sinkhole","hit.sinkhole",20,1,"Catch {n} foes in Sinkhole",30],
		["mole.scramble","scramble",12,1,"Scramble past {n} attacks",25],
		["mole.ambush","ambush",12,1,"Land {n} ambushes after emerging",30],
		["mole.aftershock","aftershock",12,2,"Trigger {n} Aftershocks",40],
		["mole.cast.underground_uprising","cast.underground_uprising",3,2,"Start 3 Underground Uprisings",40],
		["mole.under","under_strike",10,2,"Emerge beneath {n} foes",50],
		["mole.hit.fault_line","hit.fault_line",45,3,"Hit foes with {n} Fault Line eruptions",60],
		["mole.ambusher","ambush",60,3,"Land {n} more ambushes",70,"mole.ambush"],
		["mole.seismic","seismic",45,4,"Punish {n} unaware foes",100],
		["mole.avalanche","multi",20,4,"Catch 3 foes in one eruption {n} times",100]
	],
	"magician":[
		["magician.mark","mark",15,0,"Mark {n} targets with cards",15],
		["magician.summon_hit","summon_hit",30,0,"Have summons land {n} strikes",15],
		["magician.retrieve","retrieve",1,0,"Send a bunny for the distant keepsake",15],
		["magician.rally_hit","rally_hit",40,1,"Have rallied summons hit {n} times",30],
		["magician.multiply","multiply",5,1,"Gain {n} bunnies from summon defeats",30],
		["magician.summon_kill","summon_kill",12,1,"Have summons defeat {n} marked or unmarked foes",25],
		["magician.numbers","numbers",60,2,"Strike {n} times with Strength in Numbers",45],
		["magician.cast.rabbitastrophe","cast.rabbitastrophe",3,2,"Unleash 3 bunny armies",40],
		["magician.marked","marked_kill",20,2,"Have bunnies defeat {n} marked foes",50],
		["magician.hit.big_bunny","hit.big_bunny",30,3,"Hit {n} times with The Big Bunny",60],
		["magician.troupe","troupe",60,3,"Strike {n} times beside six or more bunnies",70],
		["magician.gift","gift",14,4,"Leave {n} Parting Gifts",100],
		["magician.maestro","marked_kill",70,4,"Have bunnies defeat {n} more marked foes",100,"magician.marked"]
	],
	"toaster":[
		["toaster.pop","hit.pop_bomb",8,0,"Burst {n} foes with Pop Bomb",15],
		["toaster.vent","vent",2,0,"Overheat and vent twice",15],
		["toaster.ember","ember",1,0,"Rekindle the little stove",15],
		["toaster.hot","hot_kill",10,1,"Defeat {n} foes while running hot",30],
		["toaster.arc","hit.cord_arc",20,1,"Shock foes {n} times with Cord Arc",25],
		["toaster.links","chain",10,1,"Chain electricity between foes {n} times",30],
		["toaster.rush","cast.breakfast_rush",3,2,"Serve 3 Breakfast Rushes",40],
		["toaster.conduct","chain",40,2,"Chain electricity {n} more times",50,"toaster.links"],
		["toaster.vents","vent",12,2,"Vent a full grill {n} more times",40,"toaster.vent"],
		["toaster.crumbs","hit.crumb_spill",40,3,"Scorch {n} foes with Crumb Spill",60],
		["toaster.inferno","hot_kill",60,3,"Defeat {n} more foes while hot",70,"toaster.hot"],
		["toaster.grid","chain",120,4,"Chain electricity {n} more times",100,"toaster.conduct"],
		["toaster.baker","multi",30,4,"Catch 3 foes in one blast {n} times",100]
	],
	"brick":[
		["brick.demolition","hit.demolition",8,0,"Land {n} Demolition hits",15],
		["brick.stagger","stagger",5,0,"Stagger {n} foes",15],
		["brick.cairn","cairn",1,0,"Rebuild the leaning cairn",15],
		["brick.keystone","hit.keystone",25,1,"Land {n} heavy finishers",30],
		["brick.orbit","hit.stone_orbit",25,1,"Strike {n} times with Orbiting Masonry",25],
		["brick.shrug","shrug",6,1,"Shrug off {n} blows with Old Mortar",30],
		["brick.stagger2","stagger",30,2,"Stagger {n} more foes",50,"brick.stagger"],
		["brick.cathedral","cast.cathedral_fall",3,2,"Raise 3 Cathedral Falls",40],
		["brick.multi","multi",8,2,"Catch 3 foes in one shockwave {n} times",50],
		["brick.crack","hit.tremor_line",40,3,"Hit foes with {n} Foundation Cracks",60],
		["brick.crumble","crumble",45,3,"Strike {n} staggered foes",70],
		["brick.quake","multi",30,4,"Catch 3 foes at once {n} more times",100,"brick.multi"],
		["brick.unyielding","stagger",110,4,"Stagger {n} more foes",100,"brick.stagger2"]
	],
	"turtle":[
		["turtle.absorb","absorb",5,0,"Absorb {n} damage with Shell Guard",15],
		["turtle.riposte","counter",3,0,"Release {n} loaded counters",15],
		["turtle.rest","rest",1,0,"Light a wayside lantern",15],
		["turtle.reflect","reflect",5,1,"Turn back {n} projectiles",30],
		["turtle.ward","hit.lantern_ward",25,1,"Strike {n} times with Lantern Ward",25],
		["turtle.absorb2","absorb",25,1,"Absorb {n} more damage",30,"turtle.absorb"],
		["turtle.counter2","counter",14,2,"Release {n} more loaded counters",50,"turtle.riposte"],
		["turtle.bloom","cast.sanctuary_bloom",3,2,"Bring the Sanctuary into bloom 3 times",40],
		["turtle.moss","mend",8,2,"Heal {n} times with Moss Mend",40],
		["turtle.cannon","hit.shell_cannon",35,3,"Flatten {n} foes with Shell Cannon",60],
		["turtle.mirror","reflect",30,3,"Turn back {n} more projectiles",70,"turtle.reflect"],
		["turtle.bulwark","counter",45,4,"Release {n} more loaded counters",100,"turtle.counter2"],
		["turtle.thorns","thorn",40,4,"Punish {n} attackers with Thorned Ruins",100]
	],
	"zombie":[
		["zombie.drain","lifesteal",5,0,"Recover {n} HP from your own strikes",15],
		["zombie.hand","hit.grasping_hand",10,0,"Land {n} Grasping Hand hits",15],
		["zombie.grave","grave",1,0,"Tidy your own grave",15],
		["zombie.low","low_kill",8,1,"Defeat {n} foes while badly hurt",35],
		["zombie.leg","hit.limb_lob",18,1,"Hit {n} foes with the Borrowed Leg",25],
		["zombie.drain2","lifesteal",18,1,"Recover {n} more HP",30,"zombie.drain"],
		["zombie.night","cast.unrestful_night",3,2,"Begin 3 Unrestful Nights",40],
		["zombie.refuse","refuse",3,2,"Refuse to fall {n} times",45],
		["zombie.drain3","lifesteal",50,2,"Recover {n} more HP",50,"zombie.drain2"],
		["zombie.waltz","hit.grave_waltz",45,3,"Land {n} Grave Waltz hits",60],
		["zombie.brink","low_kill",35,3,"Defeat {n} more foes while badly hurt",70,"zombie.low"],
		["zombie.glutton","lifesteal",130,4,"Recover {n} more HP",100,"zombie.drain3"],
		["zombie.gentleman","low_kill",80,4,"Defeat {n} more foes on the brink",100,"zombie.brink"]
	],
	"pigeon":[
		["pigeon.dive","hit.dive_bomb",8,0,"Land {n} Dive Bombs",15],
		["pigeon.aerial","aerial_hit",10,0,"Strike {n} times from the air",15],
		["pigeon.roost","roost",1,0,"Claim the high perch",15],
		["pigeon.delivery","hit.delivery",20,1,"Splatter foes {n} times",30],
		["pigeon.peck","hit.peck_c",25,1,"Land {n} final pecks",30],
		["pigeon.aerial2","aerial_hit",35,1,"Strike {n} more times from the air",30,"pigeon.aerial"],
		["pigeon.flock","cast.birds_feather",3,2,"Summon 3 flocks",40],
		["pigeon.shiny","shiny",6,2,"Pocket {n} shiny things",40],
		["pigeon.gust","hit.wing_gust",30,3,"Buffet foes {n} times",60],
		["pigeon.ace","aerial_hit",100,3,"Strike {n} more times from the air",75,"pigeon.aerial2"],
		["pigeon.monarch","hit.dive_bomb",60,4,"Land {n} more Dive Bombs",100,"pigeon.dive"]
	],
	"moth":[
		["moth.hypno","hit.hypnotic_dust",10,0,"Dust {n} foes with Hypnotic Dust",15],
		["moth.lit","light_hit",15,0,"Strike {n} times beside a light",15],
		["moth.markings","markings",1,0,"Read the hidden writing",15],
		["moth.confused","confused_hit",6,1,"Make confused foes hit friends {n} times",30],
		["moth.drawn","drawn",8,1,"Draw {n} foes to your light",25],
		["moth.bloom","cast.lunar_bloom",3,2,"Open 3 Lunar Blooms",40],
		["moth.dazed","dazed_hit",30,2,"Strike dazed foes {n} times",45],
		["moth.confused2","confused_hit",20,2,"Turn friends on each other {n} more times",50,"moth.confused"],
		["moth.betray","confused_kill",12,3,"Fell {n} foes by their friends",75],
		["moth.lantern","light_hit",160,4,"Strike {n} more times beside a light",100,"moth.lit"],
		["moth.weaver","dazed_hit",130,4,"Strike dazed foes {n} more times",100,"moth.dazed"]
	],
	"mermaid":[
		["mermaid.siren","hit.sirens_call",10,0,"Charm {n} foes",15],
		["mermaid.charmed","charmed_hit",10,0,"Strike charmed foes {n} times",15],
		["mermaid.tide","tide",1,0,"Sing to the old sluice",15],
		["mermaid.bubble","hit.bubble_prison",10,1,"Burst {n} bubbles on foes",30],
		["mermaid.combo","bubble_combo",10,1,"Strike bubbled foes {n} times",30],
		["mermaid.charmed2","charmed_hit",35,1,"Strike charmed foes {n} more times",30,"mermaid.charmed"],
		["mermaid.song","cast.sea_song",3,2,"Sing the Forgotten Sea 3 times",40],
		["mermaid.resonate","resonance_max",8,2,"Reach full Resonance {n} times",45],
		["mermaid.undertow","hit.undertow",30,3,"Batter foes {n} times in the Undertow",60],
		["mermaid.combo2","bubble_combo",45,3,"Strike bubbled foes {n} more times",70,"mermaid.combo"],
		["mermaid.diva","charmed_hit",120,4,"Strike charmed foes {n} more times",100,"mermaid.charmed2"]
	],
	"ghost":[
		["ghost.phase","phase",5,0,"Phase through {n} foes",15],
		["ghost.possess","possess",3,0,"Possess {n} tired foes",15],
		["ghost.veil","veil",1,0,"Pass the spectral barrier",15],
		["ghost.hosted","possess_hit",12,1,"Land {n} strikes in a borrowed body",35],
		["ghost.haunt","hit.haunting",15,1,"Haunt {n} foes",25],
		["ghost.other","cast.other_side",3,2,"Open the Other Side 3 times",40],
		["ghost.spread","haunt_spread",8,2,"Spread a haunting {n} times",45],
		["ghost.hosted2","possess_hit",30,2,"Land {n} more borrowed strikes",50,"ghost.hosted"],
		["ghost.wail","hit.fright_wail",30,3,"Shriek at foes {n} times",60],
		["ghost.poltergeist","possess",30,4,"Possess {n} more tired foes",100,"ghost.possess"],
		["ghost.phantom","phase",90,4,"Phase through {n} more foes",100,"ghost.phase"]
	],
	"dj":[
		["dj.beat","beat",15,0,"Act on the beat {n} times",15],
		["dj.drop","hit.bass_drop",8,0,"Catch {n} foes in a Bass Drop",15],
		["dj.pane","resonate",1,0,"Shatter the brittle pane",15],
		["dj.skip","skip",5,1,"Beat Skip {n} times",30],
		["dj.vinyl","hit.vinyl_shot",18,1,"Hit {n} foes with Vinyl Shot",30],
		["dj.loop","loop",4,2,"Complete {n} loops",40],
		["dj.banger","cast.absolute_banger",3,2,"Drop 3 Absolute Bangers",40],
		["dj.groove","groove_max",6,2,"Reach full groove {n} times",45],
		["dj.replay","replay_hit",20,3,"Have the loop land {n} hits",60],
		["dj.tempo","beat",90,3,"Act on the beat {n} more times",70,"dj.beat"],
		["dj.headline","groove_max",30,4,"Reach full groove {n} more times",100,"dj.groove"],
		["dj.encore","banger_hit",40,4,"Hit foes {n} times with the Banger",100]
	],
	"necromancer":[
		["necro.soul","soul",8,0,"Collect {n} souls",15],
		["necro.raise","raise",4,0,"Raise {n} fallen foes",15],
		["necro.listen","commune",1,0,"Lay the forgotten soul to rest",15],
		["necro.risen","risen_hit",30,1,"Have the raised land {n} hits",30],
		["necro.sacrifice","sacrifice",6,1,"Sacrifice {n} servants",30],
		["necro.army","cast.dead_remember",3,2,"Call 3 armies of the fallen",40],
		["necro.blast","sacrifice_hit",15,2,"Catch {n} foes in a sacrifice",45],
		["necro.host","raise",30,3,"Raise {n} more foes",60,"necro.raise"],
		["necro.wisp","wisp_hit",20,3,"Strike {n} times with released wisps",60],
		["necro.harvest","soul",60,4,"Collect {n} more souls",100,"necro.soul"],
		["necro.legion","risen_hit",200,4,"Have the raised land {n} more hits",100,"necro.risen"]
	],
	"hyppoe":[
		["hyppoe.rune","rune",15,0,"Store {n} runes",15],
		["hyppoe.spell","spell",6,0,"Cast {n} combined spells",15],
		["hyppoe.anomaly","study",1,0,"Probe the folded space",15],
		["hyppoe.notes","discover",5,1,"Record {n} spells in the spellbook",30],
		["hyppoe.vary","variety",8,1,"Cast a different spell {n} times",30],
		["hyppoe.strike","spell_hit",40,2,"Hit foes {n} times with spells",40],
		["hyppoe.book","discover",5,2,"Record {n} more spells",45,"hyppoe.notes"],
		["hyppoe.impossible","cast.impossible_spell",3,2,"Attempt 3 Impossible Spells",40],
		["hyppoe.triple","triple",8,3,"Cast {n} three-rune spells",60],
		["hyppoe.storm","spell_hit",150,3,"Hit foes {n} more times with spells",70,"hyppoe.strike"],
		["hyppoe.scholar","discover",5,4,"Record {n} further spells",100,"hyppoe.book"],
		["hyppoe.sage","triple",25,4,"Cast {n} more three-rune spells",100,"hyppoe.triple"]
	]
}

# Per-guest multipliers on the base targets, by the rank that opens the lesson.
# Each kit earns events at its own speed; see tests/mastery007b.gd.
const PACE = {
	"nobody":[2.34,1.03,1.30,2.50,0.60],
	"puddle":[1.89,1.39,2.08,2.50,2.30],
	"rat":[2.87,1.31,2.12,2.50,3.37],
	"clown":[2.87,1.28,2.04,2.50,1.05],
	"mole":[2.87,1.57,2.19,2.50,2.44],
	"magician":[2.82,1.39,2.08,2.50,1.10],
	"toaster":[2.87,1.58,1.60,2.20,0.89],
	"brick":[2.87,1.31,2.08,2.50,0.84],
	"turtle":[2.87,1.31,2.12,2.50,1.08],
	"pigeon":[1.80,1.60,1.60,2.40,1.60],
	"moth":[1.80,1.60,1.50,2.00,1.00],
	"mermaid":[1.80,1.60,1.50,2.00,1.00],
	"ghost":[1.80,1.60,1.50,2.00,1.00],
	"dj":[1.80,1.60,1.70,3.00,1.70],
	"necromancer":[1.80,1.60,1.30,2.00,1.00],
	"hyppoe":[1.80,1.60,1.60,3.20,1.90],
	"zombie":[2.87,1.43,2.00,2.20,0.60]
}

static func lesson_row(hero: String, id: String, base: Array) -> Array:
	var row := base.duplicate()
	row[0] = id
	# Only lessons that spell their count as {n} are paced.
	if "{n}" in row[4]:
		var pace: float = 1.0 if row[1]=="discover" else PACE[hero][row[3]]
		var scaled: float = row[2]*pace
		var grain := 1 if scaled<20 else (5 if scaled<100 else 10)
		row[2] = maxi(1,roundi(scaled/grain)*grain)
		row[4] = row[4].replace("{n}",str(row[2]))
	return row

static func build() -> Dictionary:
	var catalog := {}
	for hero in OWN:
		var rows := []
		for lesson in COMMON:
			var row := lesson_row(hero,hero+"."+lesson[0],lesson.slice(0,6))
			if not lesson[6].is_empty():row.append(hero+"."+lesson[6])
			rows.append(row)
		for own in OWN[hero]:
			rows.append(lesson_row(hero,own[0],own))
		# Listed by the rank that opens them, so the journal reads as a path.
		var sorted := []
		for tier in 6:
			for row in rows:
				if row[3]==tier:sorted.append(row)
		catalog[hero] = sorted
	return catalog
