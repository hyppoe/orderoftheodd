extends SceneTree
# -- out.png columns name,name...  : tiles captures at half size for review.
func _initialize():
	var args := OS.get_cmdline_user_args()
	var names: PackedStringArray = args[2].split(",")
	var cols := int(args[1])
	var sheet: Image
	for i in names.size():
		var image := Image.load_from_file("res://tests/008/"+names[i]+".png")
		image.resize(640,360,Image.INTERPOLATE_LANCZOS)
		image.convert(Image.FORMAT_RGBA8)
		if not sheet:sheet = Image.create(640*cols,360*ceili(names.size()/float(cols)),false,Image.FORMAT_RGBA8)
		sheet.blit_rect(image,Rect2i(0,0,640,360),Vector2i(i%cols*640,i/cols*360))
	sheet.save_png(args[0])
	quit()
