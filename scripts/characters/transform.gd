extends Node2D
# The moment of changing shape. Each guest arrives with their own drawn pieces and
# their own movement; it never holds up play.

const LIFE := .46
# pieces: drawn art, how they travel, how many, size. body: starting squash, height and turn.
const STYLES := {
	"nobody":{"art":["odd_scrap"],"path":"flutter","count":6,"size":13,"body":[Vector2(.7,1.25),0,0.0]},
	"puddle":{"art":["fx_water","fx_ripple"],"path":"splash","count":8,"size":16,"body":[Vector2(1.7,.25),0,0.0]},
	"rat":{"art":["fx_crumb0","fx_crumb1","fx_crumb2"],"path":"scatter","count":9,"size":9,"body":[Vector2(1.35,.5),0,0.0]},
	"clown":{"art":["fx_confetti0","fx_confetti2","fx_confetti4","fx_balloon1"],"path":"burst","count":12,"size":12,"body":[Vector2(.5,.5),-10,TAU]},
	"mole":{"art":["fx_rock","fx_puff0"],"path":"erupt","count":8,"size":14,"body":[Vector2(1.3,.3),14,0.0]},
	"magician":{"art":["fx_card0","fx_card3","fx_card5","fx_star1"],"path":"spiral","count":9,"size":15,"body":[Vector2(.15,1.3),0,0.0]},
	"toaster":{"art":["fx_toast0","fx_toast1","fx_crumb3"],"path":"pop","count":7,"size":15,"body":[Vector2(1.2,.7),0,0.0]},
	"brick":{"art":["brick_s0","brick_s2","brick_s3","brick_s4","brick_p1"],"path":"assemble","count":10,"size":15,"body":[Vector2(.85,.85),-16,0.0]},
	"turtle":{"art":["fx_ring4","fx_dustring1"],"path":"shell","count":4,"size":34,"body":[Vector2(1.45,.45),0,0.0]},
	"zombie":{"art":["fx_hand0","fx_leg","fx_arm"],"path":"assemble","count":5,"size":17,"body":[Vector2(1.0,.55),0,-.45]},
	"pigeon":{"art":["fx_feather0","fx_feather1"],"path":"flutter","count":11,"size":15,"body":[Vector2(1.25,.8),-30,0.0]},
	"moth":{"art":["fx_dust","fx_orb"],"path":"spiral","count":9,"size":13,"body":[Vector2(.6,1.1),-22,0.0]},
	"mermaid":{"art":["fx_bubble","fx_note0","fx_water"],"path":"rise","count":10,"size":13,"body":[Vector2(.75,1.3),10,0.0]},
	"ghost":{"art":["fx_wisp0","fx_wisp1"],"path":"rise","count":8,"size":19,"body":[Vector2(.4,1.6),-18,0.0]},
	"dj":{"art":["fx_vinyl","fx_note1","fx_beat0"],"path":"pulse","count":8,"size":14,"body":[Vector2(1.3,1.3),0,0.0]},
	"necromancer":{"art":["fx_soul0","fx_soul1","fx_miasma"],"path":"gather","count":8,"size":17,"body":[Vector2(.9,.3),0,0.0]},
	"hyppoe":{"art":["fx_arcane","fx_spark","fx_fire","fx_water","fx_rock"],"path":"orbit","count":5,"size":15,"body":[Vector2(.55,.55),-12,-TAU]}
}

var style := {}
var age := 0.0
var textures := []

func setup(hero: String, actor: Node2D):
	style = STYLES[hero]
	z_index = 3
	for name in style.art:textures.append(load("res://assets/illustrated/"+name+".svg"))
	var start: Array = style.body
	actor.scale = start[0]
	actor.position.y = start[1]
	actor.rotation = start[2]
	actor.modulate = Color(1,.93,.8,.25)
	var tween := actor.create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(actor,"scale",Vector2.ONE,.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(actor,"rotation",0.0,.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(actor,"modulate",Color.WHITE,.24)

func _process(dt: float):
	age += dt
	if age>=LIFE:queue_free()
	queue_redraw()

# Hand-set stations, so no burst is evenly spaced.
const SPREAD := [-2.9,-1.2,.5,2.2,-2.0,-.2,1.5,2.8,-2.4,-.8,.9,1.9]

func _draw():
	var t := clampf(age/LIFE,0,1)
	var out := 1.0-pow(1.0-t,3.0)
	for i in style.count:
		var texture: Texture2D = textures[i%textures.size()]
		var a: float = SPREAD[i%SPREAD.size()]
		var at := Vector2.from_angle(a)
		var turn := a+t*2.5
		var size: float = style.size*(1.0+(i%3-1)*.18)
		var alpha := 1.0-smoothstep(.65,1.0,t)
		match style.path:
			"burst":at = at*out*(30+i%3*9)+Vector2(0,-18+28*t*t)
			"scatter":at = Vector2(at.x*out*42,-absf(sin(t*PI*2+i))*9*(1-t))
			"erupt":at = Vector2(at.x*out*30,-sin(t*PI)*(26+i%4*9))
			"splash":at = Vector2(at.x*out*36,at.y*out*10-sin(t*PI)*16)
			"flutter":at = Vector2(at.x*(12+out*22)+sin(t*9+i)*6,-40+t*42+at.y*10)
			"spiral":at = Vector2.from_angle(a+t*6)*(32-out*14)*Vector2(1,.5)+Vector2(0,-4-t*34-i%4*3)
			"pop":at = Vector2(at.x*out*26,-10-sin(t*PI)*(34+i%3*8))
			"assemble":
				at = at*(1.0-out)*48+Vector2(0,-14)
				turn = (1.0-out)*a*2
				alpha = minf(1,t*5)*(1.0-smoothstep(.7,1,t))
			"gather":
				at = at*(1.0-out)*40+Vector2(0,-6-t*22)
				turn = 0
			"rise":
				at = Vector2(at.x*18+sin(t*7+i)*5,6-out*(24+i%4*10))
				turn = sin(t*5+i)*.3
			"shell":
				at = Vector2(0,-6-i*4)
				size = style.size*(.5+out*.9)+i*5
				turn = i*.7+t*(2 if i%2 else -2)
			"pulse":
				at = at*(14+sin(t*PI*3)*7+out*12)+Vector2(0,-16)
				turn = 0
			"orbit":
				at = Vector2.from_angle(i*TAU/5+t*7)*(30-out*16)+Vector2(0,-18)
				turn = 0
		draw_set_transform(at,turn,Vector2.ONE)
		var shape := texture.get_size()
		var fit := size/maxf(shape.x,shape.y)
		draw_texture_rect(texture,Rect2(-shape*fit*.5,shape*fit),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
