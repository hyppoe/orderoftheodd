extends Node
var layers := {}
func _ready():
	for id in ["below","pulse","scrape","gardener"]:
		var p = AudioStreamPlayer.new()
		var wav: AudioStreamWAV = load("res://assets/roots/"+id+".wav")
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = int(wav.get_length()*wav.mix_rate)
		p.stream = wav
		p.volume_db = -65
		add_child(p)
		layers[id] = p

func mix(active,sealed,dt,boss := false):
	if AudioServer.is_bus_mute(0):return
	for id in layers:
		var on = id=="below" or (active and not boss and id=="pulse") or (sealed and id=="scrape") or (boss and id=="gardener")
		var p = layers[id]
		if on and not p.playing:p.play()
		if not on and p.volume_db<=-65 and p.playing:p.stop()
		p.volume_db = move_toward(p.volume_db,-11 if on else -65,dt*53)

func cue(id):
	if AudioServer.is_bus_mute(0):return
	var p = AudioStreamPlayer.new()
	p.stream = load("res://assets/roots/"+id+".wav")
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
