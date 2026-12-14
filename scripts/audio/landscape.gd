extends Node
var layers := {}
func _ready():
	for id in ["forest","room","town","pond","roots"]:
		var speaker := AudioStreamPlayer.new()
		var clip: AudioStreamWAV = load("res://assets/region/"+id+".wav")
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = clip.get_length()*clip.mix_rate
		speaker.stream = clip
		speaker.volume_db = -65
		add_child(speaker)
		layers[id] = speaker

func blend(area,dt):
	if AudioServer.is_bus_mute(0):return
	for id in layers:
		var speaker = layers[id]
		if not speaker.playing:speaker.play(randf_range(0,8))
		speaker.volume_db = move_toward(speaker.volume_db,-10 if id==area else -65,dt*38)
