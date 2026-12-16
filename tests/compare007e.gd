extends SceneTree
# Before/after sheet for vectorised art: old bitmap (left, hard-sampled) beside the SVG.
# -- out.png x3 then entries "path:cropx,cropy,cropw,croph"
func _initialize():
	var args := OS.get_cmdline_user_args()
	var factor := float(args[1])
	var rows := []
	var width := 0
	var height := 0
	for entry in args.slice(2):
		var parts := entry.split(":")
		var numbers := parts[1].split_floats(",")
		var crop := Rect2i(numbers[0],numbers[1],numbers[2],numbers[3])
		var old := Image.load_from_file("res://assets/"+parts[0]+".png").get_region(crop)
		old.convert(Image.FORMAT_RGBA8)
		old.resize(int(crop.size.x*factor),int(crop.size.y*factor),Image.INTERPOLATE_NEAREST)
		var fresh := Image.new()
		fresh.load_svg_from_string(FileAccess.get_file_as_string("res://assets/"+parts[0]+".svg"),factor)
		fresh = fresh.get_region(Rect2i(crop.position*factor,old.get_size()))
		rows.append([old,fresh])
		width = maxi(width,old.get_width()*2+12)
		height += old.get_height()+12
	var sheet := Image.create(width,height,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("b59b68"))
	var y := 0
	for row in rows:
		sheet.blend_rect(row[0],Rect2i(Vector2i.ZERO,row[0].get_size()),Vector2i(0,y))
		sheet.blend_rect(row[1],Rect2i(Vector2i.ZERO,row[1].get_size()),Vector2i(row[0].get_width()+12,y))
		y += row[0].get_height()+12
	sheet.save_png(args[0])
	quit()
