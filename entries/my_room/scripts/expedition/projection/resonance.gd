extends AudioStreamPlayer2D
## Short, spatial, reversible stone movement under the existing contact cues.
## Generated once, with a quiet loop point and no samples from external games.
const RATE := 22050
var _level := 0.0


func _ready() -> void:
	max_distance = 625.0
	attenuation = 1.7
	volume_linear = 0.0
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = RATE
	tone.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tone.loop_end = RATE
	var pcm := PackedByteArray()
	pcm.resize(2*RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5187
	var grain := 0.0
	for i in RATE:
		var t := TAU*i/RATE
		grain = lerpf(grain,rng.randf_range(-1.0,1.0),0.074)
		var low := sin(98.0*t+0.23*sin(3.0*t))+0.6*sin(147.0*t)
		var high := sin(392.0*t)+0.56*sin(589.0*t)+0.28*sin(785.0*t)
		var friction := grain*(0.5+0.12*sin(9.0*t)+0.10*sin(13.0*t))*sin(0.5*t)
		var wave := 0.15*low+0.071*high+0.45*friction
		pcm.encode_s16(2*i,roundi(wave*26000.0))
	tone.data = pcm
	stream = tone


func track(spin: float, dt: float) -> void:
	var amplitude := sin(spin*PI) if spin>0.0 and spin<1.0 else 0.0
	_level = move_toward(_level,amplitude*0.28,dt*1.35)
	if _level<=0.0001:
		if playing:
			stop()
		return
	if not playing:
		play()
	pitch_scale = 0.78+spin*0.38
	volume_linear = _level
