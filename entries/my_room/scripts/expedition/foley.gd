extends Node
## Original engine rumble, mechanical latches and short radio squelch.
## PCM loops are generated once. No per-frame audio buffer allocation.
const RATE := 22050
const COALS := preload("res://entries/my_room/assets/expedition/coals.wav")
const PINE := preload("res://entries/my_room/assets/expedition/pine_wind.wav")
var fire := AudioStreamPlayer.new()
var ridge := AudioStreamPlayer.new()
var motor := AudioStreamPlayer.new()
var click := AudioStreamPlayer.new()
var air := AudioStreamPlayer.new()
var clips := {}
var volume := 0.0


func _ready() -> void:
	for node in [motor,click,air]:
		add_child(node)
	click.volume_db = -9
	air.volume_db = -17
	_ambient(fire,COALS)
	_ambient(ridge,PINE)


func _ambient(channel: AudioStreamPlayer, clip: AudioStreamWAV) -> void:
	var loop := clip.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length()*loop.mix_rate)
	channel.stream = loop
	channel.volume_linear = 0.0
	add_child(channel)


func _balance(channel: AudioStreamPlayer, level: float, dt: float) -> void:
	if level<=0.0 and not channel.playing:
		return
	if not channel.playing:
		channel.play()
	var next := move_toward(channel.volume_linear,level,dt*0.84)
	channel.volume_linear = next
	if next<0.0001 and level==0.0:
		channel.stop()


func environment(feet: Vector2, open_air: float, dt: float) -> void:
	var wood := 1.0-smoothstep(30.0,435.0,feet.distance_to(Vector2(144,624)))
	var trees := 1.0-smoothstep(0.0,539.0,feet.distance_to(Vector2(-101,680)))
	_balance(fire,0.42*open_air*wood,dt)
	_balance(ridge,0.42*open_air*trees,dt)


func _sound(id: String, seconds: float, loop := false) -> AudioStreamWAV:
	if clips.has(id):
		return clips[id]
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	var n := roundi(RATE*seconds)
	var bytes := PackedByteArray()
	bytes.resize(n*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 651237
	var bass := 0.0
	var mid := 0.0
	for i in n:
		var t := float(i)/RATE
		var grain := rng.randf_range(-1.0,1.0)
		bass = lerpf(bass,grain,0.022)
		mid = lerpf(mid,grain,0.23)
		var wave := 0.0
		match id:
			"engine":
				wave = (0.25*sin(TAU*53*t+0.5*sin(TAU*7*t))+0.15*sin(TAU*114*t)+0.06*sin(TAU*215*t))
				wave += bass*1.58+mid*0.32+grain*0.033
				wave *= 0.8+sin(TAU*4*t)*0.09
			"hoist","lower":
				var u := t/seconds
				var phase := TAU*t*(192.0+115.0*u if id=="hoist" else 422.0-115.0*u)
				var coils := 0.14*sin(phase)+0.05*sin(2.01*phase)+0.04*sin(3.0*phase)
				wave = (coils+0.18*bass)*(0.85+0.15*cos(TAU*5*u))*pow(sin(PI*u),1.5)
			"tuner":
				wave = mid*exp(-14*t)*0.91+sin(TAU*(790.0-2800*t)*t)*0.09*exp(-25*t)
			"latch":
				var h := t if t<0.122 else t-0.122
				wave = (0.49*sin(740*h)+0.82*mid+0.34*sin(2180*h))*exp(-38*h)
			"reply":
				var h := t if t<0.17 else t-0.17
				wave = (0.23*sin(TAU*h*(623.0 if t<0.17 else 933.0))+0.082*sin(TAU*1251*h))*exp(-10*h)
			"breath":
				wave = (1.26*bass+0.53*mid)*pow(sin(PI*t/seconds),2.0)
		var envelope := minf(1.0,minf(i,n-i-1)/68.0)
		bytes.encode_s16(i*2,roundi(clampf(wave*envelope,-1.0,1.0)*29000.0))
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = n
	clips[id] = wav
	return wav


func cue(id: String) -> void:
	if id=="breath":
		air.stream = _sound("breath",1.15)
		air.play()
	else:
		var seconds := float({"reply":0.56,"hoist":0.77,"lower":0.59}.get(id,0.25))
		click.stream = _sound(id,seconds)
		click.play()


func drive(amount: float, pitch: float, dt: float) -> void:
	if amount>0 and not motor.playing:
		motor.stream = _sound("engine",1.0,true)
		motor.volume_linear = 0.0
		motor.play()
	volume = move_toward(volume,amount,dt*2.1)
	motor.volume_linear = volume*0.48
	motor.pitch_scale = pitch
	if volume<=0.0:
		motor.stop()


func stop() -> void:
	volume = 0.0
	motor.stop()
	air.stop()
	click.stop()


func _exit_tree() -> void:
	# A landing keeps the ambience. Only leaving the room ends both loops.
	stop()
	for channel in [fire, ridge]:
		channel.stop()
		channel.stream = null
