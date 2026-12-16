extends SceneTree
# Writes a character sheet with its cell grid drawn, so spills can be seen: -- <id> [sheet|move|act]
func _init():
	var args := OS.get_cmdline_user_args()
	var id: String = args[0]
	var p = load("res://resources/characters/%s.tres" % id)
	var image: Image = p.sheet.get_image()
	if image.is_compressed():image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(image.get_width()/4,image.get_height()/p.rows)
	var out := Image.create(image.get_width(),image.get_height(),false,Image.FORMAT_RGBA8)
	out.fill(Color("8d8a70"))
	out.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i.ZERO)
	for x in range(0,out.get_width(),cell.x):out.fill_rect(Rect2i(x,0,1,out.get_height()),Color.RED)
	for y in range(0,out.get_height(),cell.y):out.fill_rect(Rect2i(0,y,out.get_width(),1),Color.RED)
	out.save_png("res://tests/009a/%s-sheet.png" % id)
	quit()
