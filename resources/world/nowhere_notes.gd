extends RefCounted
# Everything the city says when looked at. Lore clues stay unexplained (docs/LORE_BIBLE.md).

# Buildings that are not yet open: speaker, then lines.
const SHUT := {
	"inn":["The Odd Inn","The windows are warm and someone has swept the step.","Half the keys are missing from their hooks. No rooms tonight."],
	"wardrobe":["Wardrobe","Closed. A dress form waits in the window wearing one glove."],
	"laboratory":["Laboratory","Something cracked the big pipe. It still breathes out, now and then.","A card on the door: PLEASE DO NOT ANSWER THE APPARATUS."],
	"curiosity_shop":["Curiosity Shop","Shut tight. Every object in the window is facing away."],
	"archive":["The Archive","The door has settled into its frame. Behind the glass, shelves climb out of sight.","Dust lies on the step, except for one set of prints going in."],
	"observatory":["Observatory","A chain holds the doors. The telescope is aimed lower than the stars."],
	"locked_house":["Locked House","The stones here are far older than the street.","No handle. No keyhole. It is locked all the same."],
	"clocktower":["Clocktower","The three hands disagree.","You count the hours on the face. You count them again."]
}
# Looked at out in the open: speaker, then lines.
const LORE := {
	"forgotten_well":["Forgotten Well","A stone eye is set into the rim, wide open.","You drop a pebble. You are still waiting."],
	"lost_doorway":["Lost Doorway","A doorway with nothing on either side of it.","It is slightly warmer on the other side. There is no other side."],
	"tally_stone":["Old stone","Seven strokes, cut with care. There is room for more, but nobody has used it."],
	"plaque":["Plaque","IN THANKS TO — the name has been crossed out, then crossed out again."],
	"eye_stone":["Mossy stone","An open eye, carved long ago. Someone keeps the moss off it."],
	"broken_arch":["Broken arch","Older than anything near it. It does not match any building in town."],
	"fountain":["The fountain","The water runs from a figure nobody can name. Coins shine at the bottom, none of them the same."]
}
# Signposts, keyed by where they stand.
const SIGNS := {
	Vector2(120,480):["Signpost","North to the square. South to the old road."],
	Vector2(-1060,30):["Signpost","West to the Odd Shop. South to the Training Grounds."],
	Vector2(960,130):["Signpost","East to curiosities. Southeast to places best left shut."],
	Vector2(-640,-730):["Signpost","North to the woods. West to the Observatory."],
	Vector2(-1700,620):["Signpost","Training Grounds. Please do not feed the targets."]
}
# The first words from those who keep the open doors.
const GREET := {
	"heel":["Lefty","Everything here is one of a pair.","Scraps buy what the workshop sells. Ask again and see."],
	"brass":["Ratchet","I made a clock that waits for you.","Bring me Scraps and I will make you sturdier. Ask again when ready."]
}
