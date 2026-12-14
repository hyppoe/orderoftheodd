extends RefCounted

const RARITY = ["Common","Uncommon","Rare","Peculiar"]
const COLORS = [Color("e3cfa8"),Color("b6c08b"),Color("bdb4d2"),Color("e3a77d")]
# Name, description, trigger, target, rarity, visibility, Scraps, optional durable reward.
const ITEMS = {
	"sprout":["Leave It Growing","Defeat The Gardener.","tier.any",1,1,"visible",10,"cosmetic.sprout_seal"],
	"pocket":["A Pocket in the Roots","Find a secret room in Rotten Roots.","secret.roots",1,1,"visible",8],
	"choir":["Small to Tall","Solve the Brass Choir.","fact.roots.choir",1,0,"visible",5],
	"nobody_s":["Somebody After All","Reach S rank with The Nobody.","rank.nobody.s",1,2,"visible",24,"star"],
	"puddle_s":["A Very Deep Puddle","Reach S rank with The Puddle.","rank.puddle.s",1,2,"visible",24,"star"],
	"borrow_nobody":["Water Under the Bag","Land three borrowed ability hits as The Nobody.","shared.nobody",3,1,"visible",10],
	"borrow_puddle":["Bash in a Splash","Land three borrowed ability hits as The Puddle.","shared.puddle",3,1,"visible",10],
	"flawless":["Unscuffed","Finish a Rotten Roots run without taking damage.","run.flawless",1,3,"visible",36,"star"],
	"challenging":["Tough Soil","Clear Challenging Rotten Roots.","tier.challenging",1,1,"visible",10],
	"severe":["Deep Roots","Clear Severe Rotten Roots.","tier.severe",1,2,"visible",16],
	"nightmare":["Up All Night","Clear Nightmare Rotten Roots.","tier.nightmare",1,2,"visible",24],
	"peculiar":["Against the Grain","Clear Peculiar Rotten Roots.","tier.peculiar",1,3,"visible",36],
	"nowhere":["A Place Called Nowhere","Find Nowhere in the Discarded Woods.","fact.Nowhere",1,0,"visible",4],
	"box":["Good Health, Allegedly","Take the Unhelpful Box's sure thing.","box.sure",1,0,"hidden",5],
	"pea":["A Name Crossed Out","Read the label in the secret room.","fact.roots.pickled_pea",1,1,"mysterious",9,"lore.pea_label","Something pickled refuses a name."]
}
