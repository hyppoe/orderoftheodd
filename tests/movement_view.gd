extends SceneTree
# Idle, walk and sprint frames for the named guests: -- out.png name,name
func _initialize():
	var args := OS.get_cmdline_user_args()
	var names := args[1].split(",")
	var sheet := Image.create(1320,110*names.size(),false,Image.FORMAT_RGBA8)
	sheet.fill(Color("b59a66"))
	for n in names.size():
		var profile: Resource = load("res://resources/characters/"+names[n]+".tres")
		var image: Image = profile.sheet.get_image()
		if image.is_compressed():image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		var legacy: bool = not profile.illustrated
		var columns := 8 if legacy else 4
		var rows: int = profile.rows if profile.illustrated else (25 if profile.liquid else 15)
		var cell := Vector2i(image.get_width()/columns,image.get_height()/rows)
		for i in 12:
			var at := Vector2i(i%4,i/4) if not legacy else Vector2i([0,2,4,6][i%4],[0,5,10][i/4]+1)
			var frame := image.get_region(Rect2i(at*cell,cell))
			var factor := minf(108.0/cell.x,108.0/cell.y)
			frame.resize(int(cell.x*factor),int(cell.y*factor),Image.INTERPOLATE_LANCZOS)
			sheet.blend_rect(frame,Rect2i(Vector2i.ZERO,frame.get_size()),Vector2i(i*110,n*110))
	sheet.save_png(args[0])
	quit()
