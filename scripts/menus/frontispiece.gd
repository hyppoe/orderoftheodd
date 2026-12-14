extends "res://scripts/menus/ink.gd"
var letters := []
var clock := 0.0
func _ready():
	for row in [["O",67,64,-.11,.91],["R",122,58,-.06,.91],["D",177,57,.025,.94],["E",231,58,-.07,.91],["R",285,62,.09,.91],
			["O",130,146,-.09,1.27],["D",207,143,.055,1.27],["D",283,138,-.095,1.27]]:
		var glyph = Sprite2D.new()
		glyph.texture = load("res://assets/illustrated/letter"+row[0]+".png")
		glyph.scale = Vector2.ONE*row[4]/3.0
		glyph.position = Vector2(row[1],row[2])
		glyph.rotation = row[3]
		if letters.size()>=5:glyph.modulate = Color("ffb54e")
		add_child(glyph)
		letters.append([glyph,row[2]])

func _process(dt):
	clock += dt
	for i in letters.size():
		var age = maxf(clock-i*.032,0)
		letters[i][0].position.y = letters[i][1]-cos(age*13)*exp(-age*8)*18

func _draw():
	write("of",Vector2(63,132),1.45)
	write("the",Vector2(60,156),1.42)
