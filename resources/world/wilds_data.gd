extends RefCounted
# The Discarded Woods: its people, errands, encounters, finds and few words. Saved IDs: never rename.

# id: [name, position, voice pitch]
const FOLK := {
	"wren":["Wren",Vector2(1270,930),1.1],
	"hobb":["Hobb",Vector2(1800,520),.82],
	"tallow":["Sister Tallow",Vector2(-380,-1090),1.3]
}

# Errands. `goal` is the count needed; progress is read from flags and clears.
const QUESTS := {
	"something_roots":{"giver":"wren","title":"Something in the Roots","scraps":25,"goal":1},
	"hunt":{"giver":"wren","title":"Horns in the Hollow","scraps":20,"goal":1},
	"names":{"giver":"tallow","title":"Names on the Bark","scraps":12,"goal":3},
	"candles":{"giver":"tallow","title":"Three Small Flames","scraps":14,"goal":3},
	"wheel":{"giver":"hobb","title":"The Missing Cog","scraps":14,"goal":1}
}

const LINES := {
	"wren":{
		"greet":["Stay near the light. I keep it so people can find the way back.","Lately some of them forget there was a way."],
		"something_roots.offer":["The garden under the great stump used to be somebody's. Now the name is gone from every post.","Something down there is still tidying. Go and see what it keeps."],
		"something_roots.wait":["The stair is in the stump, west of the old oak."],
		"something_roots.second":["It was a glove. A gardening glove, looking after a garden with no one in it.","The roots it cut came from the north-west. The glasshouse. Whatever grows there is eating more than soil."],
		"something_roots.wait2":["The broken glasshouse, past the shrine. Mind what you breathe."],
		"something_roots.thanks":["It had swallowed whole afternoons. People's. I could hear them coming loose.","Something is rubbing this wood out, a little at a time. Take these. Somebody should remember you came."],
		"hunt.offer":["There's an old stag in the bell hollow. It was old before I was lit.","It stopped knowing what it was. Now it only charges."],
		"hunt.wait":["The bell hollow, north of the crossing. Don't stand in front of its horns."],
		"hunt.thanks":["It's quiet there now. The bell almost rang."],
		"done":["The light's still here. So are you. That's two things."]
	},
	"tallow":{
		"greet":["Careful of the wax. I am the last one who tends this shrine.","I think I am. There may have been others."],
		"names.offer":["Travellers carve their names on the dead trees so the wood will hold them.","The cuts are healing over. Find three and read them aloud before they close."],
		"names.wait":["Three name trees: by the great head, south of this shrine, and near the eastern glade."],
		"names.thanks":["Ysolde. Fenn. Marrow Kay. Yes. I had lost the middle one.","It will stay a while longer now."],
		"candles.offer":["Three lamp stones have gone dark, and things gather at each.","Clear them and set the wicks. Fire is a good way of insisting."],
		"candles.wait":["Lamp stones: near the drowned grove, beside the bell hollow, and on the road to the glasshouse."],
		"candles.thanks":["I can see all three from here. I could not, a moment ago."],
		"done":["The flames are counting themselves. Three. Three. Good."]
	},
	"hobb":{
		"greet":["Don't mind me, I'm only salvaging. Everything here was thrown away once. Some of it twice."],
		"wheel.offer":["The mill wheel on the north water threw its cog, and the thing that lives in the drowned grove swallowed it.","Fetch it back. A wheel that turns remembers what it was for."],
		"wheel.wait":["The drowned grove, west of the oak. Look for the chest under the old wheel."],
		"wheel.thanks":["That's the one. Listen: it's trying to turn already.","Don't ask me what it grinds. I've forgotten."],
		"done":["If you find a second moon down a well, I'm buying."]
	}
}

# id: [position, kinds with offsets, elite indexes]
const ENCOUNTERS := {
	"road":[Vector2(1600,1190),[["grub",-40,0],["grub",50,30]],[]],
	"crossing":[Vector2(720,640),[["stalker",-90,-40],["grub",60,40],["grub",100,-30]],[]],
	"oak_south":[Vector2(-140,300),[["thornback",-60,0],["grub",80,50]],[]],
	"oak_east":[Vector2(280,100),[["stalker",0,0],["spore",70,-60]],[]],
	"rot_door":[Vector2(-620,-150),[["spore",-130,10],["spore",140,-20],["grub",0,70]],[]],
	"grove_bank":[Vector2(-760,520),[["mire",0,-40],["mire",-60,90]],[]],
	"grove_heart":[Vector2(-1080,760),[["mire",30,0],["mire",-90,-40],["strangler",-140,60]],[0]],
	"mushroom_path":[Vector2(-1420,960),[["sporeling",-30,0],["sporeling",30,30],["sporeling",0,-40],["puffball",80,10]],[]],
	"deep_mouth":[Vector2(-1900,1110),[["knight",-60,20],["sporeling",90,40],["sporeling",120,-10]],[]],
	"bear_road":[Vector2(-1420,400),[["stalker",-40,0],["stalker",60,40]],[]],
	"bear_court":[Vector2(-1930,170),[["husk",-90,30],["husk",100,40],["grub",0,90]],[]],
	"north_bend":[Vector2(-1900,-520),[["mantis",0,0],["thornback",60,90]],[]],
	"glass_court":[Vector2(-1540,-900),[["biter",-160,0],["biter",170,-20],["wisp",0,60]],[]],
	"glass_side":[Vector2(-1080,-1100),[["pot",0,0],["pot",70,40]],[]],
	"shrine_road":[Vector2(-520,-640),[["husk",0,0],["spore",60,-70]],[]],
	"rust_road":[Vector2(-660,-1420),[["thornback",0,0],["thornback",30,-90]],[0]],
	"mill_road":[Vector2(120,-1360),[["mantis",0,0],["mantis",80,30]],[]],
	"mill":[Vector2(480,-1380),[["husk",-50,40],["stalker",90,20],["stalker",150,-40]],[]],
	"carnival_road":[Vector2(1120,-1520),[["thornback",0,0],["strangler",110,-20],["grub",-90,30]],[1]],
	"span_side":[Vector2(760,-520),[["stalker",0,0],["grub",60,50]],[]],
	"bell_west":[Vector2(880,-300),[["husk",0,0],["mantis",60,60]],[]],
	"glade":[Vector2(1930,-290),[["mantis",-60,0],["mantis",80,40],["stalker",10,-70]],[0]],
	"east_road":[Vector2(2000,110),[["thornback",0,0],["grub",-40,80]],[]],
	"village":[Vector2(1960,500),[["husk",-60,60],["husk",90,20],["husk",20,-90]],[1]],
	"ruin_road":[Vector2(1310,570),[["stalker",0,0],["spore",80,30]],[]],
	"glade_road":[Vector2(1440,-520),[["mire",0,0],["strangler",90,30]],[]],
	"nook":[Vector2(-2300,-700),[["mantis",0,0]],[0]],
	"cellar":[Vector2(2320,-780),[["mimic",0,0]],[]],
	"grotto":[Vector2(-250,1360),[["mimic",-70,0],["sporeling",60,20],["sporeling",90,-30]],[]],
	"candle_grove":[Vector2(-620,560),[["spore",-50,-20],["mire",60,30],["grub",0,60]],[]],
	"candle_bell":[Vector2(1210,-680),[["husk",-30,0],["spore",70,40]],[]],
	"candle_glass":[Vector2(-980,-1110),[["strangler",-20,-20],["biter",60,30]],[]],
	"hollow":[Vector2(1000,-660),[["hollow",0,0]],[]]
}
# Lamp stones for Three Small Flames: encounter that guards each.
const CANDLES := {"candle_grove":Vector2(-640,540),"candle_bell":Vector2(1230,-700),"candle_glass":Vector2(-960,-1120)}
const NAME_TREES := {"ysolde":[Vector2(-1780,260),"Ysolde"],"fenn":[Vector2(-260,-840),"Fenn"],"kay":[Vector2(2080,-240),"Marrow Kay"]}
# id: [position, Scraps, guarding encounter or ""]
const CHESTS := {
	"crossing":[Vector2(870,590),8,"crossing"],
	"mill":[Vector2(560,-1360),10,"mill"],
	"village":[Vector2(2040,540),12,"village"],
	"glade":[Vector2(2010,-330),14,"glade"],
	"cog":[Vector2(-1140,610),10,"grove_heart"],
	"carnival":[Vector2(1700,-1580),10,"carnival_road"],
	"bear":[Vector2(-2140,240),10,"bear_court"],
	"nook":[Vector2(-2360,-710),16,"nook"],
	"cellar":[Vector2(2360,-790),16,"cellar"],
	"isle":[Vector2(290,1180),18,""],
	"grotto":[Vector2(-250,1400),12,"grotto"]
}
# Places worth a Star for finding: id: [position, reach, title, words, mystery kept at the Archive]
const SECRETS := {
	"head":[Vector2(-2040,70),70,"The Great Head",["Stitches as thick as rope. One eye is still a button.","The other socket is warm, and something in it blinks too slowly to be sure."],"head"],
	"bell":[Vector2(1060,-750),64,"The Fallen Bell",["There is no tower anywhere near. There is no mark where one stood.","It hums when you breathe out."],"bell"],
	"hollow_oak":[Vector2(40,110),52,"Inside the Mother Oak",["Rings upon rings of names, grown over.","The newest ring is blank, and the right height for you."],"oak"],
	"bench":[Vector2(-1152,448),56,"A Bench",["A bench. Somebody waited here. The wood is still a little warm."],"bench"],
	"nook":[Vector2(-2300,-690),70,"A Nursery Gone Quiet",["A ring of small beds, all made. None slept in.","The door they faced is no longer there."],""],
	"cellar":[Vector2(2320,-770),70,"A Cellar Without a House",["Jars labelled in your handwriting. You have never been here."],"jars"],
	"isle":[Vector2(290,1200),80,"The Island Table",["Two places laid. One chair pushed back.","The water has not dared come closer."],""],
	"grotto":[Vector2(-250,1380),90,"The Glowing Grotto",["The caps lean toward you all at once, as if you had said something."],""]
}
# Words on things, with no reward beyond themselves.
const SIGNS := {
	Vector2(1760,1380):["Signpost","NOWHERE: behind you.","THE WOODS: all around, unfortunately."],
	Vector2(800,520):["Signpost","North, the bell hollow. East, the old village. West, the oak.","Someone has added: the oak was not always west."],
	Vector2(-240,40):["Signpost","West, the stump. South-west, the drowned grove."],
	Vector2(-520,-640):["Signpost","North, the shrine. West, the Conservatory. PLEASE DO NOT WATER."],
	Vector2(940,-580):["Signpost","BEWARE OF THE. The rest has faded."],
	Vector2(-1800,-620):["Signpost","The Conservatory. Visiting hours: before."],
	Vector2(-720,-1640):["The Rustworks gate","Chained from the far side. Beyond it, something large is still working.","The road is not yet made."],
	Vector2(1580,-1590):["The Carnival arch","The bridge past the arch has not finished being there.","The road is not yet made."],
	Vector2(1860,590):["A ruined doorstep","A welcome mat, a key hook, and no house. The key hook is shiny with use."],
	Vector2(-300,-1140):["The shrine","The carving has been worn smooth where the name should be.","Candles are still lit for it."]
}
