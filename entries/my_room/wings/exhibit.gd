extends Node2D
## Drawing coordinates are room-local. Only the item's sort point moves to its feet.
const Acoustics := preload("res://entries/my_room/wings/soundscape.gd")
var _soundscape: Acoustics
var t := 0.0
var player: VillagePlayer
var active := false
var bounds := Vector2i.ZERO
var hud: CanvasLayer
var _ink: Node2D
var _parts: Array[Node2D] = []
var _redraw_time := 0.0
var _colors := {}
var _lights := {}
var _track: AudioStreamPlayer
var animated := true


func paint() -> void:
	pass


func item(_id: String) -> void:
	pass


func front() -> void:
	pass


func use(_id: String) -> void:
	pass


func key(_code: Key) -> void:
	pass


func tick(_dt: float) -> void:
	pass


func cancel() -> void:
	pass


func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_layer("Ground", Vector2.ZERO, -5, paint)
	_layer("Foreground", Vector2.ZERO, 8, front)


func add_piece(id: String, feet: Vector2) -> void:
	_layer(id, feet, 0, item.bind(id))


func _layer(id: String, feet: Vector2, depth: int, painter: Callable) -> void:
	var part := Node2D.new()
	part.name = id
	part.position = feet
	part.z_index = depth
	part.draw.connect(_draw_part.bind(part, painter))
	_parts.append(part)
	add_child(part)


func _draw_part(part: Node2D, painter: Callable) -> void:
	_ink = part
	part.draw_set_transform(-part.position)
	painter.call()


func refresh() -> void:
	for part in _parts:
		part.queue_redraw()


func _process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as VillagePlayer
		if not is_instance_valid(player):
			return
	t += delta
	tick(delta)
	_redraw_time -= delta
	if animated and _redraw_time <= 0.0:
		_redraw_time = 0.05
		var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
		if active or view.intersects(Rect2(global_position, Vector2(bounds)).grow(100)):
			refresh()


func _input(event: InputEvent) -> void:
	if not active or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		cancel()
		finish()
		note("已退出，可继续走动", 1.3)
	elif event.keycode in [KEY_SPACE, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_A, KEY_D, KEY_W, KEY_S, KEY_Z, KEY_X, KEY_R, KEY_Q, KEY_KP_ENTER]:
		key(event.keycode)
	else:
		return
	get_viewport().set_input_as_handled()
	refresh()


func interact(who: Node2D, id: String) -> void:
	if not active and GameShell.is_busy():
		return
	player = who as VillagePlayer
	use(id)
	refresh()


func begin() -> void:
	hud.clear_message()
	active = true
	GameShell.set_controls_locked(self, true)


func finish() -> void:
	active = false
	GameShell.set_controls_locked(self, false)
	if hud != null:
		hud.clear_sticky()
	refresh()


func _exit_tree() -> void:
	if active:
		GameShell.set_controls_locked(self, false)


func note(message: String, seconds: float = 3.0) -> void:
	if hud != null:
		hud.announce(message, seconds, self)


func focal() -> Vector2:
	return to_local(get_canvas_transform().affine_inverse() * get_viewport_rect().get_center()).round()


func _audio_node() -> Acoustics:
	if not _soundscape:
		_soundscape = Acoustics.new()
		_soundscape.name = "Acoustics"
		add_child(_soundscape)
	return _soundscape


func sound(kind: String, hz: float = 440.0, duration: float = 0.26, gain: float = 0.55) -> void:
	if is_inside_tree():
		_audio_node().hit(kind,hz,duration,gain)


func ambience(kind: String, strength: float) -> void:
	# In overlapping camera views only the room containing the player's feet has a bed.
	if not is_instance_valid(player) or not Rect2(Vector2.ZERO, Vector2(bounds)).has_point(to_local(player.global_position)):
		strength = 0
	if strength > 0.001 or _soundscape:
		_audio_node().bed(kind, strength)


func tone(hz: float = 440.0, duration: float = 0.14) -> void:
	if not is_inside_tree():
		return
	if not _track:
		_track = AudioStreamPlayer.new()
		add_child(_track)
	var wav := AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var count := maxi(16, roundi(duration * wav.mix_rate))
	var data := PackedByteArray()
	data.resize(2 * count)
	for i in count:
		var phase := i * TAU * hz / wav.mix_rate
		var gain := minf(1.0, i / 100.0) * pow(1.0 - float(i) / count, 1.7)
		data.encode_s16(i * 2, int(4900 * gain * (sin(phase) + 0.2 * sin(phase * 2.0))))
	wav.data = data
	_track.stream = wav
	_track.play()


func _col(value) -> Color:
	if value is Color:
		return value
	if not _colors.has(value):
		_colors[value] = Color(value)
	return _colors[value]


func r(x, y, w, h, c) -> void:
	if w > 0 and h > 0:
		_ink.draw_rect(Rect2(roundf(x), roundf(y), roundf(w), roundf(h)), _col(c))


func l(x1, y1, x2, y2, c, width = 1) -> void:
	_ink.draw_line(Vector2(x1,y1).round(),Vector2(x2,y2).round(),_col(c),width,false)


func e(x, y, rx, ry, c) -> void:
	var a := absi(roundi(rx))
	var b := absi(roundi(ry))
	var tint := _col(c)
	for row in range(-b, b + 1):
		var dx := roundi(a * sqrt(1.0 - float(row * row) / maxi(1,b * b)))
		_ink.draw_rect(Rect2(roundf(x) - dx, roundf(y) + row, 2*dx+1, 1), tint)


func poly(points: Array, c) -> void:
	var vertices := PackedVector2Array()
	for point in points:
		vertices.append(Vector2(point[0],point[1]).round())
	if Geometry2D.triangulate_polygon(vertices).size():
		_ink.draw_colored_polygon(vertices, _col(c))


func halo(cx, cy, rx, ry, c) -> void:
	if rx <= 0 or ry <= 0:
		return
	if not _lights.has("radial"):
		var light := GradientTexture2D.new()
		light.width = 96
		light.height = 96
		light.fill = GradientTexture2D.FILL_RADIAL
		light.fill_from = Vector2(0.5,0.5)
		light.fill_to = Vector2(1.0,0.5)
		light.gradient = Gradient.new()
		light.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0)])
		_lights["radial"] = light
	_ink.draw_texture_rect(_lights["radial"], Rect2(cx-rx,cy-ry,rx*2,ry*2), false, _col(c))


func label_at(x,y,text:String,size:int,c) -> void:
	var font: Font = hud.hint.get_theme_default_font()
	_ink.draw_string(font, Vector2(x,y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, _col(c))
