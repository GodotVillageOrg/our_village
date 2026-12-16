extends Node
## Short original Foley, tones and seamless air loops. No file I/O or global bus changes.
const RATE := 16000
const TIMBRES := {
	# fundamental, upper partial, overtones, contact noise, pitch glide
	"bell":  [0.60, 2.71, 0.24, 0.03, 0.00],
	"wood":  [0.60, 1.49, 0.19, 0.20,-0.21],
	"leaf":  [0.05, 1.25, 0.05, 0.61, 0.00],
	"glass": [0.49, 3.13, 0.29, 0.04, 0.01],
	"metal": [0.46, 2.47, 0.27, 0.15,-0.04],
	"water": [0.54, 1.98, 0.13, 0.04, 0.65],
	"wind":  [0.05, 1.50, 0.02, 0.64,-0.17],
	"chord": [0.41, 1.25, 0.19, 0.00, 0.00],
	"cloth": [0.07, 1.41, 0.04, 0.76, 0.00],
	"stone": [0.62, 1.23, 0.09, 0.28,-0.31]
}
var _voices: Array[AudioStreamPlayer] = []
var _cursor := 0
var _bed: AudioStreamPlayer
var _bed_name := ""
var _goal := 0.0
var _level := 0.0
var _sound_bank := {}
var _loops := {}


func _voice() -> AudioStreamPlayer:
	var node := AudioStreamPlayer.new()
	add_child(node)
	return node


func _wav(buf: PackedByteArray, repeated: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.data = buf
	if repeated:
		stream.loop_begin = 0
		stream.loop_end = buf.size()/2
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func hit(kind: String, hz: float, seconds: float, gain: float) -> void:
	var params: Array = TIMBRES.get(kind,TIMBRES["bell"])
	var key := Vector2i(roundi(seconds*1000),roundi(hz))
	var id := kind+str(key)
	if not _sound_bank.has(id):
		var n := clampi(roundi(RATE*seconds),80,2*RATE)
		var buf := PackedByteArray()
		buf.resize(n*2)
		var rng := RandomNumberGenerator.new()
		rng.seed = id.hash()
		var phase := 0.0
		var filtered := 0.0
		var smooth := kind in ["leaf","cloth","wind"]
		for i in n:
			var age := float(i)/n
			phase += TAU*hz*(1.0+age*float(params[4]))/RATE
			var raw := rng.randf_range(-1,1)
			filtered = lerpf(filtered,raw,0.20 if smooth else 0.8)
			var v := sin(phase)*float(params[0])+sin(phase*float(params[1]))*float(params[2])
			if kind=="chord":
				v += 0.22*sin(phase*1.5)
			if smooth:
				filtered *= 0.65+0.35*sin(age*16)
			v += float(params[3]) * filtered
			var env := minf(1.0, i/(220.0 if smooth else 36.0)) * pow(1.0-age, 1.1 if smooth else 2.8)
			buf.encode_s16(i*2,clampi(roundi(v*env*12400),-30000,30000))
		if _sound_bank.size()>=40:
			_sound_bank.erase(_sound_bank.keys()[0])
		_sound_bank[id] = _wav(buf,false)
	if _voices.size() < 5:
		_voices.append(_voice())
	var voice := _voices[_cursor % _voices.size()]
	_cursor += 1
	voice.stream = _sound_bank[id]
	voice.volume_db = linear_to_db(clampf(gain,0.001,1.0))
	voice.play()


func _atmosphere(kind: String) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	var buf := PackedByteArray()
	var count := RATE * 2
	buf.resize(count*2)
	var low := 0.0
	var mid := 0.0
	var crack := 0.0
	for i in count:
		var u := float(i)/count
		var raw := rng.randf_range(-1,1)
		low = lerpf(low,raw,0.027)
		mid = lerpf(mid,raw,0.31)
		if raw > 0.9982:
			crack = 1.0
		crack *= 0.948
		var wave := low*0.85
		match kind:
			"rain":
				wave = 0.31*mid+0.11*raw+0.31*crack*sin(0.46*i)
			"stream":
				wave = 0.25*mid+0.52*low+0.20*crack*sin(0.27*i+10*crack)
			"hearth":
				wave = 0.74*low+0.6*crack*mid
			"hum":
				wave = 0.095*sin(TAU*120*u)+0.050*sin(TAU*242*u)+0.22*low
			"street":
				wave = 0.82*low+0.05*mid+0.025*sin(TAU*372*u)
			_:
				wave = 0.95*low+0.046*sin(TAU*340*u+3*sin(TAU*u))
		var fade := minf(1.0,minf(i,count-1-i)/100.0)
		buf.encode_s16(i*2,clampi(roundi(wave*fade*10400),-24000,24000))
	return _wav(buf,true)


func bed(kind: String, strength: float) -> void:
	_goal = clampf(strength,0,1)
	if _goal<0.001:
		return
	if not _bed:
		_bed = _voice()
	if kind != _bed_name:
		_bed_name = kind
		if not _loops.has(kind):
			_loops[kind] = _atmosphere(kind)
		_bed.stream = _loops[kind]
	if not _bed.playing:
		_bed.volume_db = -80
		_bed.play()
	set_process(true)


func _process(delta: float) -> void:
	if not _bed:
		set_process(false)
		return
	_level = lerpf(_level, _goal, 1.0-exp(-delta*10.0))
	_bed.volume_db = linear_to_db(maxf(0.0001,_level))
	if _level < 0.002 and _goal < 0.001:
		_bed.stop()
		set_process(false)
