extends RefCounted
# The outdoor ground is far too large for one texture, so the painted shapes are
# kept as data and built into a single mesh. It stays sharp at any window size.
static func build(path: String) -> MeshInstance2D:
	var shapes: Array = JSON.parse_string(FileAccess.get_file_as_string(path))
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	for shape in shapes:
		var flat: Array = shape[2]
		var points := PackedVector2Array()
		for i in range(0,flat.size(),2):points.append(Vector2(flat[i],flat[i+1]))
		var tint := Color(shape[0])
		var pieces: Array = [points]
		if shape[1]>0:pieces = Geometry2D.offset_polyline(points,shape[1]*.5,Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND)
		for piece in pieces:
			var tris := Geometry2D.triangulate_polygon(piece)
			for index in tris:
				vertices.append(piece[index])
				colors.append(tint)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var node := MeshInstance2D.new()
	node.mesh = mesh
	return node
