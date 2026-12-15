extends Resource

const Order = preload("res://resources/characters/order.gd")
const Mastery = preload("res://resources/progression/mastery.gd")
const HEROES = Order.PLAYABLE
const NAMES = {"nobody":"The Nobody","rat":"The Rat","puddle":"The Puddle","mole":"The Mole","clown":"The Clown","brick":"The Brick","pigeon":"Pigeon","zombie":"The Zombie","magician":"The Magician","turtle":"The Turtle","moth":"Moth","ghost":"Ghost","mermaid":"Mermaid","necromancer":"Necromancer","dj":"DJ","toaster":"The Toaster","hyppoe":"Hyppoe"}
const RANKS = ["F","D","C","B","A","S"]
const POINTS = [0,100,250,450,700,1000]
const OLD_POINTS = [0,3,5,7,9,10]
const SLOTS = {"active":[1,2,2,3,3,3],"passive":[1,1,2,2,3,3]}
static var CHALLENGES: Dictionary = Mastery.build()
const RANK_REWARDS = ["Main, dodge, signature and innate","Second special and first custom special slot",
	"Second passive, first custom passive slot and ultimate","Third special and second custom special slot",
	"Third passive and second custom passive slot","Mastery cosmetic, portrait border and emblem"]
# Name, owner, unlock rank, slot type, description.
const ABILITIES = {
	"bash":["Bag Bash","nobody",0,"active","Lunge into a heavy bag strike."],
	"burst":["Splash Burst","puddle",0,"active","Knock back foes in a wide splash."],
	"glob":["Water Glob","puddle",1,"active","Throw a long-range splash."],
	"seam":["Firm Seam","nobody",1,"passive","Take 20% less knockback."],
	"skate":["Soft Steps","puddle",1,"passive","Walk and sprint 5% faster."],
	"lining":["Double Lining","nobody",3,"passive","Gain 2 maximum HP."],
	"eddy":["Little Eddy","puddle",3,"passive","Recover special cooldowns 8% sooner."],
	"stitch":["Last Stitch","nobody",5,"passive","Add 5 px to basic melee reach."],
	"stillwater":["Still Water","puddle",5,"passive","Cut basic recovery time by 10%."],
	"rotten_bite":["Rotten Bite","rat",0,"active","A powerful bite that adds several poison stacks."],
	"filthy_trail":["Filthy Trail","rat",1,"active","Leave pools of poison as you move."],
	"plague_bomb":["Plague Bomb","rat",3,"active","Lob a rotten bomb into an infectious cloud."],
	"scavenger":["Scavenger","rat",0,"passive","Find extra Scraps from defeated enemies."],
	"contamination":["Contamination","rat",2,"passive","Defeated enemies spread their poison nearby."],
	"dirty_fighter":["Dirty Fighter","rat",4,"passive","Deal bonus damage to afflicted enemies."],
	"jack_box":["Jack-in-the-Box","clown",0,"active","Set a spring-loaded proximity trap."],
	"punchline":["Punchline","clown",1,"active","Distract enemies with an exploding decoy."],
	"balloon_trouble":["Balloon Trouble","clown",3,"active","Attach an expanding explosive balloon."],
	"last_laugh":["Last Laugh","clown",0,"passive","Defeated enemies sometimes burst into confetti."],
	"practical_joke":["Practical Joke","clown",2,"passive","Traps may activate a second time."],
	"comedy_errors":["Comedy of Errors","clown",4,"passive","A successful dodge briefly increases critical chance."],
	"surprise_excavation":["Surprise Excavation","mole",0,"active","Erupt upward and launch nearby foes."],
	"sinkhole":["Sinkhole","mole",1,"active","Collapse ground and draw enemies inward."],
	"fault_line":["Fault Line","mole",3,"active","Send a chain of eruptions along a fracture."],
	"ambush_predator":["Ambush Predator","mole",0,"passive","Gain damage on an attack after emerging."],
	"aftershock":["Aftershock","mole",2,"passive","Heavy hits periodically send out a tremor."],
	"seismic_awareness":["Seismic Awareness","mole",4,"passive","Sense enemies and punish unaware targets."],
	"hat_trick":["Hat Trick","magician",0,"active","Summon three independently attacking bunnies."],
	"rabbit_rally":["Rabbit Rally","magician",1,"active","Boost allied summons' speed and damage."],
	"big_bunny":["The Big Bunny","magician",3,"active","Summon a giant bunny that charges and slams."],
	"pop_bomb":["Pop Bomb","toaster",0,"active","Lob a charred slice that bursts wider when hot."],
	"cord_arc":["Cord Arc","toaster",1,"active","A spark that leaps from foe to foe."],
	"crumb_spill":["Crumb Spill","toaster",3,"active","Strew burning crumbs across the ground."],
	"thermostat":["Thermostat","toaster",0,"passive","Hit harder above three fifths heat."],
	"conductive":["Conductive","toaster",2,"passive","Sparks leap one foe further."],
	"warm_welcome":["Warm Welcome","toaster",4,"passive","Dodging leaves hot crumbs behind."],
	"demolition":["Demolition","brick",0,"active","A slam that sends a destructive shockwave."],
	"stone_orbit":["Orbiting Masonry","brick",1,"active","Whirl loose stones around yourself."],
	"tremor_line":["Foundation Crack","brick",3,"active","Split the ground in a staggering line."],
	"mortar":["Old Mortar","brick",0,"passive","Shrug off every third blow."],
	"crumbling_blow":["Crumbling Blow","brick",2,"passive","Deal more damage to staggered foes."],
	"rubble":["Leave Rubble","brick",4,"passive","Heavy finishers leave slowing rubble."],
	"shell_guard":["Shell Guard","turtle",0,"active","Absorb and reflect, then burst outward."],
	"lantern_ward":["Lantern Ward","turtle",1,"active","A circle of light that turns projectiles."],
	"shell_cannon":["Shell Cannon","turtle",3,"active","Spin forward through everything."],
	"elder_patience":["Elder Patience","turtle",0,"passive","Absorbing empowers your next main attack."],
	"moss_mend":["Moss Mend","turtle",2,"passive","Every third absorbed harm heals 1 HP."],
	"thorned_ruins":["Thorned Ruins","turtle",4,"passive","Attackers who reach you are hurt."],
	"grasping_hand":["Grasping Hand","zombie",0,"active","Throw a hand that clings and drinks."],
	"limb_lob":["Borrowed Leg","zombie",1,"active","Hurl a leg that bursts on landing."],
	"grave_waltz":["Grave Waltz","zombie",3,"active","Spin through foes, striking repeatedly."],
	"second_helping":["Second Helping","zombie",0,"passive","Heal from damage dealt by any attack."],
	"refuses_rest":["Refuses to Rest","zombie",2,"passive","Survive one fatal blow in each room."],
	"desperate_manners":["Desperate Manners","zombie",4,"passive","At low HP, hit and heal harder."],
	"multiplying_rabbits":["Multiplying Like Rabbits","magician",0,"passive","Bunny kills can produce an additional bunny."],
	"strength_numbers":["Strength in Numbers","magician",2,"passive","Gain damage per allied summon, up to a cap."],
	"parting_gift":["Parting Gift","magician",4,"passive","Defeated summons burst with magic."]
}
const ROSTER_TREE = {
	"nobody":{"at":Vector2(320,106),"ranks":{}},
	"rat":{"at":Vector2(192,139),"ranks":{"nobody":1}},
	"puddle":{"at":Vector2(445,139),"ranks":{"nobody":1}},
	"mole":{"at":Vector2(123,176),"ranks":{"rat":2}},
	"clown":{"at":Vector2(231,176),"ranks":{"rat":2}},
	"brick":{"at":Vector2(393,176),"ranks":{"puddle":2}},
	"pigeon":{"at":Vector2(506,176),"ranks":{"puddle":2}},
	"zombie":{"at":Vector2(93,213),"ranks":{"mole":3}},
	"magician":{"at":Vector2(217,213),"ranks":{"clown":3}},
	"turtle":{"at":Vector2(393,213),"ranks":{"brick":3}},
	"moth":{"at":Vector2(506,213),"ranks":{"pigeon":3}},
	"ghost":{"at":Vector2(157,245),"ranks":{"zombie":3,"magician":3}},
	"mermaid":{"at":Vector2(460,245),"ranks":{"turtle":3,"moth":3}},
	"necromancer":{"at":Vector2(100,274),"ranks":{"ghost":4}},
	"dj":{"at":Vector2(305,274),"ranks":{"ghost":3,"mermaid":3}},
	"toaster":{"at":Vector2(538,274),"ranks":{"mermaid":4},"interim":{"turtle":3}},
	"hyppoe":{"at":Vector2(305,303),"ranks":{"nobody":5,"rat":5,"puddle":5,"mole":5,"clown":5,"brick":5,"pigeon":5,"zombie":5,"magician":5,"turtle":5,"moth":5,"ghost":5,"mermaid":5,"necromancer":5,"dj":5,"toaster":5}}
}
# Reward ID maps to [star flag, scraps].
const MILESTONES = {
	"Nowhere":[true,8],"Crooked Crossroads":[false,5],"Overgrown Trail":[false,3],
	"patched":[true,14],"rain":[true,12],"puddle.key":[true,12],
	"rain.diary":[false,8],"lookout":[false,7],"nook":[false,5],"well":[false,4],
	"roots.pickled_pea":[true,10],"roots.choir":[false,8],"roots.gardener":[true,20],
	"odd.two_c":[true,12]
}
# Every requirement in a node must pass. Omitted fields impose no condition.
const TREE = {
	"nobody":{"label":"The Nobody","at":Vector2(158,125),"hero":"nobody"},
	"puddle":{"label":"The Puddle","at":Vector2(468,125),"hero":"puddle"},
	"bash":{"label":"Bag Bash","at":Vector2(106,184),"parents":["nobody"],"ranks":{"nobody":1}},
	"burst":{"label":"Splash Burst","at":Vector2(385,184),"parents":["puddle"],"ranks":{"puddle":1}},
	"glob":{"label":"Water Glob","at":Vector2(538,184),"parents":["puddle"],"ranks":{"puddle":2}},
	"odd.two_c":{"label":"Kindred Oddities","at":Vector2(321,237),"parents":["nobody","puddle"],
		"bends":{"puddle":Vector2(312,166)},"ranks":{"nobody":2,"puddle":2},"facts":["Nowhere"]},
	"odd.mastered":{"label":"Both guests mastered","at":Vector2(320,277),"parents":["odd.two_c"],
		"ranks":{"nobody":5,"puddle":5},"facts":["roots.gardener"]}
}
const GLOBALS = {
	"heart":["Roomier seams","+2 max HP per level",[14,26,43]],
	"force":["Heavier hands","+1 basic damage per level",[17,30,48]],
	"guard":["Sturdy lining","20% less push per level. L2 braces hard hits.",[14,29]],
	"pace":["Softer soles","+4% movement speed per level",[13,24,40]]
}
const SPECIAL_COSTS = [13,24,39]
const ACCESS = {"roots":{"stars":0,"power":1}}

# A guest whose authored prerequisite is not implemented yet uses its provisional route.
static func needs(id: String) -> Dictionary:
	var node: Dictionary = ROSTER_TREE[id]
	for hero in node.ranks:
		if hero not in HEROES and node.has("interim"):return node.interim
	return node.ranks

static func rank_reward(hero: String,level: int) -> String:
	if level not in [1,2,3,4]:return RANK_REWARDS[level]
	var kit: Dictionary = Order.KITS[hero]
	var ability: String = {"1":kit.specials[1],"2":kit.passives[1],"3":kit.specials[2],"4":kit.passives[2]}[str(level)]
	var result: String = ["","First custom special slot","First custom passive slot",
		"Second custom special slot","Second custom passive slot"][level]
	if ABILITIES.has(ability):result += " + "+ABILITIES[ability][0]
	if level==2 and not kit.ultimate.is_empty():result += " + "+Order.ULTIMATES[kit.ultimate][0]
	return result
