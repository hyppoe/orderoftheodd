extends CanvasLayer
var busy := false
signal covered
signal revealed
func change(first := false):
	if busy:
		return
	busy = true
	var edge := PackedVector2Array([Vector2(-60,-5)])
	for i in range(-1,40):
		edge.append(Vector2(randf_range(674,724)+sin(i*.4)*17,i*10))
	edge.append(Vector2(-60,380))
	$Ink.polygon = edge
	$Ink.position.x = 0 if first else -780
	if not first:
		await create_tween().set_trans(Tween.TRANS_QUAD).tween_property($Ink,"position:x",0,.22).finished
	covered.emit()
	await create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).tween_property($Ink,"position:x",720,.28).finished
	busy = false
	revealed.emit()
