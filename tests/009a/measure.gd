extends SceneTree
# Renders each sheet cell on its own, with room around it, and reports how far the ink reaches past the cell.
func _init():
	var sheets := {}
	for id in load("res://resources/progression/odd.gd").HEROES:
		var p = load("res://resources/characters/%s.tres" % id)
		var cols := 4 if p.illustrated else 8
		var rows: int = p.rows if p.illustrated else (25 if p.liquid else 15)
		if not p.rig:sheets[p.sheet.resource_path] = [cols,rows]
		if p.move:sheets[p.move.resource_path] = [8,3]
		if p.act:sheets[p.act.resource_path] = [6 if p.rig else 4,11 if p.rig else 4]
	for path in sheets:
		var text := FileAccess.get_file_as_string(path)
		var box := RegEx.create_from_string('viewBox="0 0 ([0-9.]+) ([0-9.]+)"').search(text)
		var cell := Vector2(box.get_string(1).to_float()/sheets[path][0],box.get_string(2).to_float()/sheets[path][1])
		var groups := top_groups(text)
		var over := [0.0,0.0,0.0,0.0]
		var worst := ""
		for g in groups:
			var at := RegEx.create_from_string('^<g transform="translate\\(([-0-9.]+) ([-0-9.]+)\\)"').search(g)
			if not at:
				worst = "UNPLACED "+g.left(80)
				continue
			var origin := Vector2(at.get_string(1).to_float(),at.get_string(2).to_float())
			var margin := 64.0
			var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%f %f %f %f" stroke-linecap="round" stroke-linejoin="round">%s</svg>' % [(cell.x+margin*2)*2,(cell.y+margin*2)*2,origin.x-margin,origin.y-margin,cell.x+margin*2,cell.y+margin*2,g]
			var image := Image.new()
			image.load_svg_from_string(svg,1.0)
			var used := Rect2()
			var first := true
			for y in image.get_height():
				for x in image.get_width():
					if image.get_pixel(x,y).a>.2:
						var r := Rect2(x,y,1,1)
						used = r if first else used.merge(r)
						first = false
			if first:continue
			var lo := used.position/2.0-Vector2(margin,margin)
			var hi := used.end/2.0-Vector2(margin,margin)
			var spill := [-lo.x,hi.x-cell.x,-lo.y,hi.y-cell.y]
			for i in 4:over[i] = maxf(over[i],spill[i])
		print("%s cell %s frames %d/%d over L%.1f R%.1f T%.1f B%.1f %s" % [path.get_file(),cell,groups.size(),sheets[path][0]*sheets[path][1],over[0],over[1],over[2],over[3],worst])
	quit()

func top_groups(text: String) -> Array:
	var out := []
	var depth := 0
	var start := -1
	for m in RegEx.create_from_string("<g[ >]|</g>").search_all(text):
		if m.get_string()=="</g>":
			depth -= 1
			if depth==0:out.append(text.substr(start,m.get_end()-start))
		else:
			if depth==0:start = m.get_start()
			depth += 1
	return out
