extends SceneTree
# Tiles screenshots: -- out.png columns tile_width dir name[,name...]
func _initialize():
	var args := OS.get_cmdline_user_args()
	var names := args[4].split(",")
	var columns := int(args[1])
	var width := int(args[2])
	var height := roundi(width*9.0/16.0)
	var sheet := Image.create(columns*width,ceili(names.size()/float(columns))*height,false,Image.FORMAT_RGBA8)
	for i in names.size():
		var image := Image.load_from_file(args[3].path_join(names[i]+".png"))
		if not image:continue
		image.convert(Image.FORMAT_RGBA8)
		# Crop to the middle of the room, where the fight is.
		image = image.get_region(Rect2i(image.get_width()/5,image.get_height()/5,image.get_width()*3/5,image.get_height()*3/5))
		image.resize(width,height,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(i%columns*width,i/columns*height))
	sheet.save_png(args[0])
	quit()
