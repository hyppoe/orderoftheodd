extends RefCounted
# Name, voice pitch, introduction, Nobody, Puddle, repeat.
const CAST = {
	"wick":["Wick",1.42,"I light the road to Nowhere. Someone has to go first.","Your bag is quite close to my head.","Would you mind walking downwind?","The square is east of the crooked sign."],
	"pip":["Pip",1.69,"I'm counting the trees. They keep moving.","Have you seen a squirrel in there?","You go on. I'll watch the bank.","Little cap, middle cap, big cap. That's how the rain plays them."],
	"cham":["Cham",1.19,"The ceiling drips in B flat.","A paper roof! How brave.","I've been expecting you. One drop at a time.","Thimble misplaced our cork by the big spoon."],
	"thimble":["Tack",.76,"I'm the roof mender. It's a round job.","A spare fold would make a fine gutter.","You're very good at finding leaks.","I used to sew sleeves. Much less weather."],
	"heel":["Lefty",.97,"Everything here is one of a pair.","That bag would hold half my stock.","No refunds on things you dissolve.","The other shop is missing."],
	"folio":["Index",.69,"Quiet, please. The atlas is dreaming.","I have a whole shelf of people with no names.","We keep the coastlines on the bottom shelf.","No one borrowed the stairs. I checked."],
	"brass":["Ratchet",.87,"I made a clock that waits for you.","Hold still. I'm measuring your shadow.","I could make you a handle.","It works perfectly twice a week."],
	"moth":["Nettle",1.32,"I keep the bell quiet until morning.","There's a dry bed for you at the inn.","We turned down the bath for you.","The well repeats everything except my name."]
}
const NOTES = {
	"fork":["Crooked sign","East to Nowhere. West to Somewhere Else.","North to Rotten Roots. Definitely not a shortcut."],
	"spoon":["Table spoon","The handle is buried six feet deep. Dinner must have been enormous."],
	"notice":["Notices","Found a shadow by the well. Please collect before noon.","Inn to the south. Library to the north. Mind the borrowed steps."],
	"bell":["Tea bell","The clapper is wrapped in a tiny knitted scarf."],
	"well":["Old well","You lean over the stones.","From far below, a chair scrapes across a floor."],
	"empty":["Shutters","Two plates are still set. One of them is warm."],
	"roots":["Rotten Roots","The roots tighten when you breathe in.","No space to pass. Better leave them asleep."],
	"cave":["Dry nook","A mouse has collected every left shoe for miles."],
	"portrait":["Photograph","Nowhere in winter. There is a tall blue house where the well should be."],
	"jam":["Jar of noise","A small Tuesday rattles inside."],
	"flask":["A bargain","An empty bottle of patience. Half price."],
	"machine":["Odd gears","A little wheel turns the big wheel. The big wheel turns a page."],
	"plan":["Blueprint","A device for winding up very long goodbyes."],
	"ledger":["Guests","Last night, three umbrellas and a very tired cloud."],
	"book1":["Local birds","The common hat migrates in a strong wind."],
	"book2":["Town survey","The village has eleven roofs. Every recount finds a different eleven."],
	"book3":["Errata","On page nine, replace the word gone with out for a walk."],
	"blanket":["Tea bed","Someone has tucked a tea bag under the quilt."],
	"stool":["Lost button","The inscription reads: If found, please sit."],
	"hidden":["Rain diary","The last entry is dated tomorrow. It says to bring a towel."],
	"vista":["Old lookout","Through a gap in the trees you can see the same hill twice."],
	"rim":["Nest","Three small spoons sleep here, one inside another."],
	"hint":["Rain song","When the rain starts, the smallest cap sings first. Each voice is bigger than the last."],
	"closed":["Stone seam","The hillside has grown around an old door. It has no hinges on this side."]
}
