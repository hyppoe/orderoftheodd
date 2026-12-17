extends RefCounted
# Nowhere's residents, errands, restorations, decorations, doorways and quiet mysteries.
# Every ID here is stored in saves: never rename one.

# name, voice pitch, where they stand. "old" names a sprite the town already had;
# the rest are drawn by art_source/nowhere_folk.py. A route is walked point to point.
const CAST := {
	"quill":{"name":"Quill","pitch":1.08,"role":"Clerk of restorations"},
	"mortar":{"name":"Mortar","pitch":.82,"role":"Mason"},
	"pincushion":{"name":"Sergeant Pincushion","pitch":.7,"role":"Drill sergeant"},
	"posy":{"name":"Posy","pitch":1.34,"role":"Grower"},
	"orrin":{"name":"Orrin","pitch":.93,"role":"Lamplighter"},
	"pim":{"name":"Pim","pitch":1.62,"role":"Resident"},
	"bell":{"name":"Old Bell","pitch":.62,"role":"Resident"},
	"marlow":{"name":"Marlow","pitch":1.0,"role":"Traveller"},
	"index":{"name":"Index","pitch":.69,"role":"Librarian","old":"folio"}
}

# Where each stands. Later rows win, once their building is open.
# [needed restoration or "", place ("" is outdoors), route points]
const ROUNDS := {
	"quill":[["","in_town_hall",[Vector2(112,34)]]],
	"mortar":[["","",[Vector2(670,-590),Vector2(890,-592),Vector2(850,-560)]],["inn","",[Vector2(-690,-800),Vector2(-470,-806)]],
		["archive","",[Vector2(250,190),Vector2(215,110),Vector2(285,250)]]],
	"pincushion":[["","",[Vector2(-1700,455),Vector2(-1620,440)]]],
	"posy":[["","",[Vector2(-340,8),Vector2(-280,16),Vector2(-330,40)]]],
	"orrin":[["","",[Vector2(85,-330),Vector2(70,-200),Vector2(95,-470)]]],
	"pim":[["","",[Vector2(-215,235),Vector2(-285,205),Vector2(-200,190)]]],
	"bell":[["","",[Vector2(250,-160)]]],
	"marlow":[["","",[Vector2(890,-586),Vector2(900,-575)]],["inn","in_inn",[Vector2(0,26)]]],
	# Shut inside the Archive until the back rope is pulled.
	"index":[["overdue","",[Vector2(-700,-800),Vector2(-690,-812)]],["archive","in_archive",[Vector2(96,34)]]]
}

# What residents say. "first" once; "after.<building or quest>" once; "form.<guest>" once; then "talk" in turn.
const WORDS := {
	"quill":{"first":["Quill. I keep the list of what Nowhere means to be again.","Bring me the requirements and I will bring the stamp."],
		"talk":[["Every restoration begins with a form. Some of them also end with one."],["The ledger on the desk has all of it. Costs, needs, who is waiting."],["I corrected a date yesterday. Today it has uncorrected itself."]],
		"after.inn":["The Inn, open! I had the ribbon ready. I have had it ready for some time."],
		"after.archive":["With the Archive open I can finally check my own spelling."],
		"form.toaster":["Please stand well away from the paperwork."],"form.puddle":["You are dripping on a permit."]},
	"mortar":{"first":["Name's Mortar. I put things back where they stood.","Town Hall pays in gratitude. The stone merchant wants Scraps."],
		"talk":[["A wall remembers where it was. You just have to ask it politely."],["Never trust a building with no cracks. It's hiding them."],["My sprout says it'll rain. My sprout is often wrong."]],
		"after.inn":["Look at that door swing! Barely a complaint out of it.","Next I'll have a look at the Archive."],
		"after.archive":["Two down. I might sit. Don't tell Quill I sat."],
		"form.brick":["Now THAT is a fine bit of stonework. Do you ever stand still? I could use you."],"form.mole":["Mind my foundations."]},
	"pincushion":{"first":["SERGEANT Pincushion. These grounds are for practice, not for showing off.","The straw lot never pay out, so don't go farming them.","Talk to me and we'll go over what you're carrying."],
		"talk":[["Change your shape, change your stance. Try the whole wardrobe on the dummies."],["A good loadout is one you can find in a panic."],["At ease. You're allowed to hit things."]],
		"after.inn":["A bed for recruits! I mean guests. I mean recruits."],
		"form.ghost":["You cannot drill what you cannot poke. I have tried."],"form.pigeon":["Feet on the ground, soldier."]},
	"posy":{"first":["Posy! I sell things that grow and a few things that hold them.","Come back whenever your windowsill looks lonely."],
		"talk":[["Ferns like a corner. Nobody ever asks them, but they do."],["The fountain water is good for roots. Don't ask what the coins are good for."],["A garden is a promise you keep on Tuesdays. No, you don't have to. It waits."]],
		"after.inn":["I left a window box on the Inn's step. Secretly. In broad daylight."],
		"after.water":["The south beds haven't looked like that since... since. Well. Since."],
		"form.puddle":["Oh! Would you stand in the blue pot for a little while?"],"form.turtle":["A moving flower bed. I have ideas."]},
	"orrin":{"first":["Orrin. I wake the lamps. Somebody has to tell them it's evening."],
		"talk":[["It is very nearly evening. It has been very nearly evening for a long while."],["A lamp that goes out on its own is thinking about something."]],
		"after.lamps":["The north road can see itself again. Thank you."],
		"form.moth":["Please. Not the glass."],"form.ghost":["You're a bit lit from inside yourself, aren't you?"]},
	"pim":{"first":["I'm Pim. I'm the king of this bit of pavement.","You can stay if you bow. You don't have to bow."],
		"talk":[["The sky's got a low star, a far one and a shy one. I drew them."],["My kite is practising being a bird."],["Bell says she's older than the fountain. The fountain says nothing."]],
		"after.archive":["The book snail lets me turn ONE page. It's always the same page."],
		"form.rat":["Do you want a crown? A small one?"],"form.clown":["Do the face again. No. The other face."]},
	"bell":{"first":["Mm? Oh. A new one. Or an old one. Sit, if your legs like.","They call me Old Bell. I was a new bell for almost a week."],
		"talk":[["There were more stalls on this square once. Or there will be."],["Seven strokes on the old stone. I only ever rang six."],["You look like somebody I haven't met yet."]],
		"after.inn":["That window used to be lit just so. I am nearly sure."],
		"after.archive":["Good. Put things on shelves while they still have names."],
		"form.necromancer":["Don't go calling anyone on my account."],"form.hyppoe":["...You again. No. Sorry. An old bell's mistake."]},
	"marlow":{"first":["Marlow. Passing through. I've been passing through since spring, or since several springs.","The Inn took my fancy and then it shut its door."],
		"talk":[["I've got everything I own on my back and nowhere to set it down."],["One more look at the square and then I'm off. Probably."]],
		"after.inn":["My own desk! My own bell! I've unpacked a sock.","Come in whenever. The beds are only slightly creaky."],
		"form.turtle":["Ah. A fellow who travels with the house."]},
	"index":{"first":["Quiet, please. The atlas is dreaming.","Thank you for the door. I had read everything on the inside of it."],
		"talk":[["I file things by how much they would be missed."],["Bring me nothing. Things brought to me tend to be someone's only copy."]],
		"after.archive":["The shelves are standing up straight. Read at the desk whenever you like."],
		"form.magician":["If you make one book vanish I will notice which."]},
	"heel":{"after.inn":["Two keys on every hook at the Inn now. I approve."],"form.puddle":["That bag would hold half my stock."]},
	"brass":{"after.archive":["Index has a book on clocks. I've asked for the pages that agree."],"form.toaster":["A fine mechanism. Who services you?"]}
}

# ---------------------------------------------------------------- errands
# giver, title, scraps, decoration granted, and what is said along the way.
const QUESTS := {
	"lamps":{"giver":"orrin","title":"Lights Out","scraps":10,"deco":"paper_lantern",
		"offer":["Three lamps on the north road have gone cold.","They wake in one order only: the moon first, the bell answers it, and the star is always late.","Each one wears its charm. Would you?"],
		"wait":["Moon, then bell, then star. Touch the lamps along the north road."],
		"thanks":["All three, and in the right order. You have a kind touch for a paper bag.","Take this. I made it on a slow night."]},
	"keys":{"giver":"marlow","title":"Somewhere to Sleep","scraps":10,"deco":"",
		"offer":["The Inn's spare key walked off with the last guest.","They paid with a button, said they'd watch the east water below the curiosities, and never came back.","If the key turns up, I might finally stay."],
		"wait":["East water, below the Curiosity Shop. Where the bridge can see it."],
		"thanks":["That's the one. Warm, too.","Tell Quill. With a key and a few Scraps of timber, the Inn can open."]},
	"overdue":{"giver":"","title":"Overdue","scraps":10,"deco":"",
		"offer":[],"wait":[],"thanks":[]},
	"drill":{"giver":"pincushion","title":"Four Straw Soldiers","scraps":12,"deco":"training_banner",
		"offer":["A drill! All four straw soldiers, struck within eight seconds of the first.","Any shape, any trick. Move those feet."],
		"wait":["All four within eight seconds. The straw lot are waiting."],
		"thanks":["Outstanding. Nearly respectable.","Hang this somewhere you can be proud at it."]},
	"hum":{"giver":"pim","title":"The Humming Bridge","scraps":10,"deco":"music_box",
		"offer":["One of the bridges is humming. At night. It's ALWAYS night-ish, so.","Stand on them and listen. It gets louder when you're close. I'm not scared. You go."],
		"wait":["Listen at the bridges. Loud means close."],
		"thanks":["A box! It plays the song. Everybody knows that song.","...Who taught it to me? You keep it. It's looking at me."]},
	"water":{"giver":"posy","title":"Thirsty Beds","scraps":12,"deco":"bird_bath",
		"offer":["The beds on the lawn south of Town Hall are parched and the pipes have opinions.","Three wheels, three spouts. Each wheel turns more than one thing. Get all three running."],
		"wait":["All three spouts at once. The wheels share pipes."],
		"thanks":["Listen to them drink! Oh, well done.","This has been waiting for a garden that deserves it."]}
}

# ---------------------------------------------------------------- restoration
# needs: quests done, flags, Stars kept (progression), Scraps paid.
const PROJECTS := {
	"inn":{"name":"The Odd Inn","cost":30,"stars":0,"quests":["keys"],"resident":"marlow",
		"words":"Boards down, keys on hooks, lamps at the step. Marlow would keep it."},
	"archive":{"name":"The Archive","cost":40,"stars":2,"quests":["overdue"],"resident":"index",
		"words":"Shelves righted and the door eased. Index would open a reading desk."}
}
# Listed so the town remembers them; nothing here can be started yet.
const LATER := {
	"wardrobe":["Wardrobe","Needs a tailor from somewhere with bunting. No road there yet."],
	"laboratory":["Laboratory","Needs equipment from a place of gears. No road there yet."],
	"observatory":["Observatory","Needs a telescope from somewhere very cold. No road there yet."],
	"curiosity_shop":["Curiosity Shop","Nobody has decided what it is missing."]
}

# ---------------------------------------------------------------- decorations
# name, description, price (0: not sold), seller, footprint, place: "in", "out", "any" or "wall", kind, art
const DECOR := {
	"armchair":["Plum armchair","Deep enough to lose an afternoon in.",18,"heel",Vector2(48,16),"in","Furniture","deco_armchair"],
	"tea_table":["Tea table","A cloth, a pot, two sugars missing.",16,"heel",Vector2(52,18),"any","Furniture","deco_tea_table"],
	"bookcase":["Narrow bookcase","Every spine reads slightly differently each week.",20,"heel",Vector2(86,20),"in","Furniture","in_shelf"],
	"floor_lamp":["Apricot lamp","Warm light with a slight lean.",12,"heel",Vector2(26,10),"in","Lighting","deco_floor_lamp"],
	"moon_picture":["Framed moon","Somebody painted it from memory.",15,"heel",Vector2(46,42),"wall","Wall art","deco_moon_picture"],
	"patch_map":["Patchwork map","None of the places are where it says.",15,"heel",Vector2(62,38),"wall","Wall art","deco_patch_map"],
	"stone_owl":["Stone owl","It faced the other way a moment ago.",22,"heel",Vector2(34,14),"any","Ornament","deco_stone_owl"],
	"potted_fern":["Potted fern","Likes a corner. Says so, quietly.",8,"posy",Vector2(30,12),"any","Vegetation","deco_potted_fern"],
	"topiary":["Three-tier topiary","Trimmed by someone who lost count.",12,"posy",Vector2(30,12),"any","Vegetation","deco_topiary"],
	"flower_barrow":["Flower barrow","A whole bed that can be wheeled about.",14,"posy",Vector2(60,18),"out","Vegetation","deco_flower_barrow"],
	"bench":["Garden bench","With a cushion someone will miss.",14,"posy",Vector2(66,14),"out","Furniture","deco_bench"],
	"lamp_post":["Street lantern","The same kind that lines the square.",24,"posy",Vector2(20,10),"out","Lighting","lamppost"],
	"paper_lantern":["Paper lantern","Orrin's slow-night work.",0,"",Vector2(26,10),"any","Lighting","deco_paper_lantern"],
	"training_banner":["Drill banner","Awarded, loudly.",0,"",Vector2(32,58),"wall","Wall art","deco_training_banner"],
	"music_box":["Humming box","It plays the song everyone knows.",0,"",Vector2(42,14),"any","Ornament","deco_music_box"],
	"bird_bath":["Bird bath","The bird was not included, and stayed.",0,"",Vector2(40,16),"out","Ornament","deco_bird_bath"],
	"gardener_trophy":["Gardener's cup","For the first time the roots let you through.",0,"",Vector2(38,14),"any","Trophy","deco_gardener_trophy"],
	"keystone":["Keystone","Cut for the first building brought back.",0,"",Vector2(40,14),"any","Trophy","deco_keystone"]
}
# Most copies of one shop piece a home can hold.
const MOST := 3

# id: [where, rect, "floor" or "wall", name]. "home" is indoors; "city" is outdoors.
const ZONES := {
	"home_floor":["home",Rect2(-276,-12,552,170),"floor","Home"],
	"home_wall":["home",Rect2(-284,-172,200,100),"wall","Home wall"],
	"garden":["city",Rect2(-700,890,380,150),"floor","Home garden"],
	"square_west":["city",Rect2(-370,110,250,160),"floor","West square"],
	"square_east":["city",Rect2(125,110,250,160),"floor","East square"]
}
# Where decorating starts, by place.
const CHESTS := {"home":[Vector2(-232,62)],"city":[Vector2(-512,900),Vector2(-384,252),Vector2(390,252)]}

# ---------------------------------------------------------------- lost doorways
# id: [name, region, arrival, position]
const DOORWAYS := {
	"south":["South gardens","nowhere","lost_south",Vector2(-135,540)],
	"west":["Workshop lane","nowhere","lost_west",Vector2(-1080,-112)],
	"north":["Woods road","nowhere","lost_north",Vector2(-880,-872)],
	"east":["Eastern verge","nowhere","lost_east",Vector2(1850,152)],
	"woods_camp":["Lantern camp","discarded_woods","lost_camp",Vector2(1150,900)],
	"woods_west":["The great head","discarded_woods","lost_west",Vector2(-1690,-30)],
	"woods_north":["Under the shrine","discarded_woods","lost_north",Vector2(-110,-1150)]
}

# ---------------------------------------------------------------- mysteries
# Found once, kept at the Archive's reading desk. Nothing here explains itself.
const LORE := {
	"glove":["The gardener's glove","It tidied a garden for someone who is not anywhere. The soil there had been turned every day."],
	"afternoons":["Swallowed afternoons","Some of the Glasshouse's harvest was hours. People got most of them back. Nobody can say which are missing."],
	"cog":["A cog with a maker's mark","The stamp is a door with no frame. No mill in Nowhere uses it."],
	"head":["The great head","Stitched by hands about the size of anyone's, scaled up a hundredfold."],
	"bell":["A bell without a tower","It fell from nowhere high enough to matter, and did not break."],
	"oak":["Rings of names","The oak keeps them after their owners forget. The newest ring is blank."],
	"bench":["A warm bench","Whoever waited there left no footprints in either direction."],
	"jars":["Jars in your hand","Labelled carefully. The writing is certainly yours. The dates are not dates."],
	"tune":["A tune from a bridge","Everyone hums it. Nobody remembers learning it."],
	"hands":["The clock's hands","They had moved since last time. Backwards, by the look of it."],
	"photograph":["A guestbook photograph","The square in winter. In it stands a building that has never been there."],
	"catalogue":["A catalogue card","It describes a paper bag opening this door. The ink is very old."],
	"name":["A mislaid name","For a moment Posy could not find the roof mender's name. It was not on the tip of anyone's tongue."]
}
