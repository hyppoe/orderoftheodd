extends Sprite2D
var story := []
var key: String
var pitch := 1.0
func setup(row):
	key = row[0]
	pitch = {"accountant":.81,"box":1.25}.get(key,1.0)
	position = Vector2(row[1],row[2])
	offset.y = -47
	# Redrawn 007B contours live beside the other illustrated vectors.
	var drawn: bool = key in ["accountant","shelfroot","bell0","bell1","bell2"]
	texture = load(("res://assets/illustrated/" if drawn else "res://assets/roots/")+key+(".svg" if drawn else ".png"))
	if key in ["accountant","shelfroot"]:
		scale = Vector2.ONE/3
		offset.y = -75
