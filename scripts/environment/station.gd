@tool
extends Node2D
# The signboard of a testing station: whose it is, or which sequence.

@export var hero := ""
@export var title := ""
var held: Texture2D

func _draw():
	var font := ThemeDB.fallback_font
	preload("res://scripts/art/organic.gd").pool(self,Vector2(64,4),66,15,Color(.2,.13,.13,.82),3)
	if hero!="":
		var texture: Texture2D
		if hero in ["nobody","puddle"]:
			var sheet: Texture2D = load("res://assets/illustrated/"+hero+".svg")
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(0,0,sheet.get_width()/8.0,sheet.get_height()/(25.0 if hero=="puddle" else 15.0))
			texture = atlas
		else:texture = load("res://assets/illustrated/order_"+hero+"_portrait.svg")
		var fit := 28.0/maxf(texture.get_width(),texture.get_height())
		held = texture
		draw_texture_rect(texture,Rect2(Vector2(16,2)-texture.get_size()*fit*.5,texture.get_size()*fit),false)
	draw_string(font,Vector2(32,8),title,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("f2e6cc"))
