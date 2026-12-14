extends AudioStreamPlayer
var sounds := []
var gap := 0.0
func _ready():
	for tone in [205,246,275]:
		var sample := AudioStreamWAV.new()
		sample.mix_rate = 22050
		sample.format = AudioStreamWAV.FORMAT_16_BITS
		var bytes := PackedByteArray()
		bytes.resize(3600)
		for i in 1800:
			var t := i/1800.0
			var phase = TAU*t*.0816*tone*(1.22-.24*t)
			var value := sin(phase)+.47*sin(phase*3)+.19*sin(phase*5)
			bytes.encode_s16(i*2,int(6800*value*sin(t*PI)))
		sample.data = bytes
		sounds.append(sample)

func _process(dt):
	gap -= dt

func chirp(profile,level):
	if gap>0 or level==0 or AudioServer.is_bus_mute(0):return
	stream = sounds.pick_random()
	pitch_scale = profile.pitch*randf_range(.89,1.13)
	volume_db = linear_to_db(level*.1)
	play()
	gap = randf_range(.078,.125)
