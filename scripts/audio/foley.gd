extends Node
var clips := {}
var channels := []
var index := 0

func _ready():
	for i in 7:
		var channel := AudioStreamPlayer.new()
		add_child(channel)
		channels.append(channel)
	var tones := {"punch":243,"hook":174,"finish":107,"bash":82,"roll":132,
		"lash":381,"burst":290,"glob":457,"surge":321,"bite":144,"spit":523,
		"slam":71,"hit":166,"thump":93,"ouch":230,"gone":267}
	for id in tones:
		var clip := AudioStreamWAV.new()
		var wet = id in ["lash","burst","glob","surge","spit"]
		var heavy = id in ["finish","bash","burst","slam","gone","thump"]
		clip.mix_rate = 22050
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		var samples := 5700 if heavy else 3100
		var data := PackedByteArray()
		data.resize(samples*2)
		var grain := 0.0
		var phase := 0.0
		for j in samples:
			var u := float(j)/samples
			grain = lerpf(grain,randf_range(-1,1),.23)
			var bend := (.7+fmod(u*3,1.0)) if wet else 1.6-u*1.17
			phase += TAU*tones[id]*bend/22050
			var voice := sin(phase)*(.68 if wet or heavy else .34)+grain*(.41 if wet else 1.2)
			data.encode_s16(j*2,int(11200*voice*minf(u*25,1)*pow(1-u,1.6)))
		clip.data = data
		clips[id] = clip

func play_cue(id):
	if AudioServer.is_bus_mute(0) or not clips.has(id) or channels.is_empty():return
	var player = channels[index]
	index = (index+1)%channels.size()
	player.stream = clips[id]
	player.pitch_scale = randf_range(.93,1.07)
	player.play()
