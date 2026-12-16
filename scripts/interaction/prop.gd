extends StaticBody2D
var story: Array
func setup(id: String):
	story = preload("res://resources/dialogue/woods.gd").STORIES[id]
	$Art.texture = load("res://assets/illustrated/"+id+".svg")
	$Art.scale = Vector2.ONE/3
	$Art.position.y = -34
