extends SceneTree
# Audits every character sheet: ink on a cell edge means a frame is clipped or bleeds into its neighbour.
# Pass "shots" to also write magnified contact sheets.
func _init():
	var ids: Array = load("res://resources/progression/odd.gd").HEROES
	var bad := 0
	for id in ids:
		var p = load("res://resources/characters/%s.tres" % id)
		# A rigged guest never shows its placeholder sheet.
		var sheets := [] if p.rig else [["sheet",p.sheet,4 if p.illustrated else 8,p.rows if p.illustrated else (25 if p.liquid else 15)]]
		if p.move:sheets.append(["move",p.move,8,3])
		if p.act:sheets.append(["act",p.act,6 if p.rig else 4,11 if p.rig else 4])
		for row in sheets:
			var image: Image = row[1].get_image()
			if image.is_compressed():image.decompress()
			var w: int = image.get_width()/int(row[2])
			var h: int = image.get_height()/int(row[3])
			var hits := []
			for f in row[2]*row[3]:
				var cell := Rect2i((f%row[2])*w,(f/row[2])*h,w,h)
				var sides := ""
				for side in 4:
					var count := 0
					for i in (w if side<2 else h):
						var at := [Vector2i(i,0),Vector2i(i,h-1),Vector2i(0,i),Vector2i(w-1,i)][side] as Vector2i
						if image.get_pixelv(cell.position+at).a>.35:count += 1
					if count>0:sides += "TBLR"[side]+str(count)
				if sides!="":hits.append("r%dc%d %s" % [f/row[2],f%row[2],sides])
			print("%s %s %dx%d cell %dx%d edge=%d %s" % [id,row[0],image.get_width(),image.get_height(),w,h,hits.size(),", ".join(hits.slice(0,14))])
			bad += hits.size()
	print("TOTAL ",bad)
	print("SHEETS PASS" if bad==0 else "SHEETS FAIL")
	quit(int(bad>0))
