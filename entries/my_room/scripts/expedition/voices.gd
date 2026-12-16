extends Node
## Keep the extra parts on the same beat as the whistle. Turning them up or
## down never seeks a playing instrument, so a chord can continue across Space.
const INSTRUMENTS := {"giants":"长笛","bramble":"口琴","ember":"鼓"}
var players: Dictionary[String,AudioStreamPlayer] = {}
var available := PackedStringArray()
var joined := false
var mix := 0.0
var _fader: Tween


func cue(chart: Node, tuned: Dictionary, phase: float) -> void:
	_stop_fade()
	joined = false
	mix = 0.0
	available.clear()
	for id: String in INSTRUMENTS:
		if not tuned.has(id):
			continue
		var channel := players.get(id) as AudioStreamPlayer
		if channel==null:
			channel = AudioStreamPlayer.new()
			channel.stream = chart.sounds[id]
			channel.name = id
			add_child(channel)
			players[id] = channel
		channel.volume_linear = 0.0
		channel.play(phase)
		available.append(id)


func _stop_fade() -> void:
	if _fader and _fader.is_valid():
		_fader.kill()


func toggle() -> void:
	_stop_fade()
	joined = not joined
	_fader = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in available.size():
		var channel := players[available[i]]
		var weight := 0.27 if available[i]=="ember" else 0.34
		var gain := weight*sqrt(2.0/(1.0+available.size())) if joined else 0.0
		_fader.tween_property(channel,"volume_linear",gain,1.2).set_delay(0.48*i if joined else 0.0)
	_fader.tween_property(self,"mix",1.0 if joined else 0.0,1.1)


func finish() -> void:
	_stop_fade()
	joined = false
	mix = 0.0
	if not available.is_empty():
		_fader = create_tween().set_parallel()
		for id in available:
			var channel := players[id]
			_fader.tween_property(channel,"volume_linear",0.0,0.38)
			_fader.tween_callback(channel.stop).set_delay(0.4)


func names() -> String:
	var parts := PackedStringArray()
	for id in available:
		parts.append(INSTRUMENTS[id])
	return "、".join(parts)
