extends Sprite2D
var story := []
var key: String
var pitch := 1.0
func setup(row):
	key = row[0]
	pitch = {"accountant":.81,"box":1.25}.get(key,1.0)
	position = Vector2(row[1],row[2])
	offset.y = -47
	texture = load(("res://assets/illustrated/" if key in ["accountant","shelfroot"] else "res://assets/roots/")+key+(".svg" if key in ["accountant","shelfroot"] else ".png"))
	if key in ["accountant","shelfroot"]:
		scale = Vector2.ONE/3
		offset.y = -75
