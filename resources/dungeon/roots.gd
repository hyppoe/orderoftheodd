extends RefCounted
const TYPES = ["entrance","combat","hard","puzzle","reward","rest","strange","merchant","secret","seal","boss"]
const DIM = Vector2(640,360)
const BOUNDS = Rect2(52,100,536,210)
const PORTS = {Vector2.UP:Vector2(320,96),Vector2.DOWN:Vector2(320,314),Vector2.LEFT:Vector2(47,201),Vector2.RIGHT:Vector2(593,201)}
const ROOMS = {
	"hall":{"title":"The Landing","type":"entrance","cell":Vector2(0,2)},
	"nest":{"title":"Grub Nursery","type":"combat","cell":Vector2(0,1),"difficulty":1,"wave":[["grub",150,167],["grub",416,149],["grub",495,243]]},
	"lamp":{"title":"Night Light","type":"rest","cell":Vector2(1,1),"props":[["lampstand",320,206]]},
	"spores":{"title":"Spore Beds","type":"combat","cell":Vector2(1,0),"difficulty":2,"wave":[["spore",209,156],["grub",334,189],["spore",458,239]]},
	"chimes":{"title":"Brass Choir","type":"puzzle","cell":Vector2.ZERO,"props":[["bell0",158,222],["bell1",320,222],["bell2",482,222]],"order":["bell0","bell2","bell1"]},
	"mill":{"title":"The Mill","type":"hard","cell":Vector2(0,-1),"difficulty":3,"wave":[["stump",273,151],["spore",127,228],["grub",447,164]]},
	"gate":{"title":"Neat Rows","type":"seal","cell":Vector2(1,-1),"props":[["rake",320,133]]},
	"tin":{"title":"Biscuit Tin","type":"reward","cell":Vector2(2,0),"props":[["box",322,208]],"reward":{"kind":"heal","amount":10}},
	"lost":{"title":"Pickled Pea","type":"secret","cell":Vector2(1,2),"props":[["jar",320,210]]}
}
const LINKS = [["hall","nest"],["nest","lamp"],["nest","chimes"],["lamp","spores"],["spores","chimes"],
	["spores","tin"],["lamp","lost","hidden"],["chimes","mill","choir"],["mill","gate"]]
static func templates():
	var result = ROOMS.duplicate(true)
	for id in result:
		result[id].merge({"size":DIM,"bounds":BOUNDS,"ports":PORTS,"art":id,"wave":[],"props":[],"difficulty":0})
	return result
