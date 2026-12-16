extends Node2D
# Root of one region's content scene. Holds only what belongs to the place: ground and walls
# as ordinary children, "Depth" for y-sorted scenery, "Arrivals" (Marker2D by arrival ID) and
# "Exits" (region_exit.gd). The player, camera and interface come from region_host.gd.
@export var region_id := ""
@export var bounds := Rect2(-640,-360,1280,720)

func arrival(id: String) -> Vector2:
	var spot := get_node_or_null("Arrivals/"+id)
	if not spot:spot = get_node_or_null("Arrivals/start")
	return spot.global_position if spot else bounds.get_center()

func exits() -> Array:
	return $Exits.get_children() if has_node("Exits") else []
