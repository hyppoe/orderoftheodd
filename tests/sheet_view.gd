extends SceneTree
# Renders illustrated SVGs side by side to one PNG: -- out.png name[,name] [scale]
func _initialize():
	var args := OS.get_cmdline_user_args()
	var images := []
	var size := Vector2i.ZERO
	for name in args[1].split(","):
		var image := Image.new()
		image.load_svg_from_string(FileAccess.get_file_as_string("res://assets/illustrated/"+name+".svg"),float(args[2]) if args.size()>2 else 1.0)
		images.append(image)
		size = Vector2i(size.x+image.get_width()+12,maxi(size.y,image.get_height()))
	var sheet := Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("b59a66"))
	var x := 0
	for image in images:
		image.convert(Image.FORMAT_RGBA8)
		sheet.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(x,0))
		x += image.get_width()+12
	sheet.save_png(args[0])
	quit()
