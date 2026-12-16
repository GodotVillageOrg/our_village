extends "res://entries/my_room/planning/fire_activity.gd"
## Reuses the interactive chart with a cloud transition over the live 2D room.

signal station_received(id: String)
const TRAVELERS := ["attlerock","brittle","giants","bramble","ember"]
const LOCK_TIME := 1.6
var manual_station := ""
var locked_seconds := 0.0

@export var cloud_material_template: ShaderMaterial = preload("res://entries/my_room/assets/stargazing/cloud_transition.tres")
const CATALOG := preload("res://entries/my_room/scripts/stargazing/orbit_catalog.gd")
const ChartHud := preload("res://entries/my_room/scripts/stargazing/star_chart_hud.gd")
const ORBIT_ATLAS := preload("res://entries/my_room/assets/stargazing/textures/orbit_atlas.png")
const THRUST := preload("res://entries/my_room/assets/stargazing/audio/thrust.wav")

const CLOUDS_CLOSED_AT := 2.8
const SHOW_SKY_AT := 2.94
const THRUST_AT := 3.08
const REVEAL_AT := 3.12
const TRANSITION_END := 4.48
const DRAG_THRESHOLD := 6.0
const ROTATION_SPEED := 0.008
const FOCUS_TIME := 0.24
const FOCAL_LENGTH := 520.0
const NEAR_FRACTION := 0.14
const MUSIC_FADE_SECONDS := 0.45
const MUSIC_GAIN_DB := -5.0

var clouds := ColorRect.new()
var cloud_material: ShaderMaterial
var thrust_player := AudioStreamPlayer.new()
var chart_hud := ChartHud.new()
var drag_button := MOUSE_BUTTON_NONE
var view_basis := Basis.IDENTITY
var space_stars := PackedVector4Array()
var last_observed_body := ""
var music_id := ""
var music_players: Dictionary[String, AudioStreamPlayer] = {}
var music_fades: Dictionary[String, Tween] = {}
var focus_body := ""
var focus_from := Vector3.ZERO
var focus_elapsed := 0.0
var room_camera: Camera2D
var room_zoom := Vector2.ONE
var room_offset := Vector2.ZERO
var pull_offset := Vector2.ZERO
@onready var scope: InteractiveComponent = $"../Observe"
@onready var room_prompt: CanvasItem = $"../Observe/Prompt"
var prompt_was_visible := false


func _ready() -> void:
	atlas = ORBIT_ATLAS
	bodies = CATALOG.BODIES
	sounds = CATALOG.MUSIC
	for stream: AudioStreamMP3 in sounds.values():
		stream.loop = true
	_make_starfield()
	super._ready()
	add_child(chart_hud)
	chart_hud.return_pressed.connect(_enter.bind("room"))

	cloud_material = cloud_material_template.duplicate() as ShaderMaterial
	clouds.material = cloud_material
	clouds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clouds)
	clouds.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clouds.hide()

	thrust_player.stream = THRUST
	thrust_player.volume_db = -7.0
	add_child(thrust_player)
	set_process(false)
	set_process_input(false)


func _make_starfield() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 176538
	for i in 2300:
		var depth := rng.randf_range(-1.0, 1.0)
		var azimuth := rng.randf() * TAU
		var circle := sqrt(1.0 - depth * depth)
		space_stars.append(Vector4(cos(azimuth) * circle, sin(azimuth) * circle, depth, rng.randf()))


func _observation_time() -> float:
	return float(Time.get_ticks_usec()) / 1_000_000.0


func _controls() -> void:
	panel.hide()
	chart_hud.visible = state == "sky"


func player_interact(_player: Node2D) -> void:
	if state != "room" or GameShell.is_busy():
		return
	room_camera = get_viewport().get_camera_2d()
	if is_instance_valid(room_camera):
		room_zoom = room_camera.zoom
		room_offset = room_camera.offset
		pull_offset = scope.global_position - room_camera.get_screen_center_position()
	prompt_was_visible = room_prompt.visible
	room_prompt.hide()

	# Prepare the same orbit camera as the original chart while it is still covered.
	super._enter("rise")
	var right := Vector3(cos(yaw), -sin(yaw), 0.0)
	var down := Vector3(sin(yaw) * sin(pitch), cos(yaw) * sin(pitch), -cos(pitch))
	view_basis = Basis(right, down, right.cross(down))
	seconds = _observation_time()
	state = "clouds"
	clouds.show()
	_update_clouds(0.0)
	set_process(true)
	set_process_input(true)


func _process(delta: float) -> void:
	seconds = _observation_time()
	if state == "sky":
		_scan(delta)
		var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if movement != Vector2.ZERO:
			_pan_chart(-movement * (170.0 * delta))
		elif not focus_body.is_empty():
			_update_focus(delta)
		surface.queue_redraw()
		return
	if state != "clouds":
		return

	var previous := intro
	intro = minf(intro + delta, TRANSITION_END)
	if is_instance_valid(room_camera) and intro < SHOW_SKY_AT:
		var pull := smoothstep(0.0, 2.32, intro)
		room_camera.zoom = room_zoom * lerpf(1.0, 0.64, pull)
		room_camera.offset = room_offset + pull_offset * pull
		room_camera.force_update_scroll()
	elif previous < SHOW_SKY_AT and intro >= SHOW_SKY_AT:
		_restore_room_camera()

	if previous < THRUST_AT and intro >= THRUST_AT:
		thrust_player.play()

	_update_clouds(intro)
	surface.queue_redraw()
	if intro >= TRANSITION_END:
		clouds.hide()
		_enter("sky")


func _update_clouds(time: float) -> void:
	var reveal := clampf((time - REVEAL_AT) / (TRANSITION_END - REVEAL_AT), 0.0, 1.0)
	cloud_material.set_shader_parameter("elapsed", time)
	cloud_material.set_shader_parameter("mist", smoothstep(0.24, 1.42, time))
	cloud_material.set_shader_parameter("cover", smoothstep(1.12, CLOUDS_CLOSED_AT, time))
	cloud_material.set_shader_parameter("spread", 1.0 - pow(1.0 - reveal, 3.0))


func _sky(_progress: float) -> void:
	var to_view := view_basis.transposed()
	var bounds := Rect2(Vector2.ZERO, FRAME)
	for star in space_stars:
		var direction := to_view * Vector3(star.x, star.y, star.z)
		if direction.z >= -0.1:
			continue
		var point := CHART_CENTER - Vector2(direction.x, direction.y) * (FOCAL_LENGTH / direction.z)
		if bounds.has_point(point):
			var side := 2 if star.w > 0.97 else 1
			var color := Color("#465e6d").lerp(Color("#b8c7ca"), star.w)
			surface.draw_rect(Rect2(point.floor(), Vector2(side, side)), color)


func _project(point: Vector3, origin: Vector3, view_scale: float) -> Vector3:
	var relative := view_basis.transposed() * (point - origin)
	var distance_ratio := 1.0 - relative.z * view_scale / FOCAL_LENGTH
	if distance_ratio <= NEAR_FRACTION:
		return Vector3.INF
	var pixel := CHART_CENTER + Vector2(relative.x, relative.y) * (view_scale / distance_ratio)
	return Vector3(pixel.x, pixel.y, relative.z)


func _marker_magnification(depth: float, view_scale: float) -> float:
	return clampf(1.0 / (1.0 - depth * view_scale / FOCAL_LENGTH), 0.35, 3.0)


func _draw_scene() -> void:
	if state != "clouds":
		super._draw_scene()
		return
	if intro < SHOW_SKY_AT:
		return

	var factor := _screen_scale()
	surface.draw_rect(Rect2(Vector2.ZERO, surface.size), Color("#0c1924"))
	surface.draw_set_transform((surface.size - FRAME * factor) * 0.5, 0, Vector2.ONE * factor)
	_sky(1.0)

	if intro >= 3.44:
		var chart_progress := lerpf(0.20, 1.0, smoothstep(3.44, 4.41, intro))
		_draw_chart(chart_progress)
	elif intro >= REVEAL_AT:
		var radius := roundf(2.0 + 3.0 * smoothstep(REVEAL_AT, 3.44, intro))
		surface.draw_texture_rect_region(atlas, Rect2(CHART_CENTER - Vector2.ONE * radius, Vector2.ONE * radius * 2), Rect2(0, 0, 64, 64))
	surface.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (
		event.is_action_pressed("ui_cancel") or event.keycode == KEY_Q
	):
		_enter("room")
		get_viewport().set_input_as_handled()
		return
	if state == "clouds":
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.keycode == KEY_TAB and event.pressed and not event.echo:
		var slot := TRAVELERS.find(selected)
		var step := -1 if event.shift_pressed else 1
		if slot<0 and step<0:
			slot = 0
		_tune(TRAVELERS[posmod(slot+step,TRAVELERS.size())])
		focus_body = selected
		focus_from = anchor
		focus_elapsed = 0.0
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.keycode == KEY_F and event.pressed and not event.echo:
		if not selected.is_empty():
			focus_body = selected
			focus_from = anchor
			focus_elapsed = 0.0
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		if _chart_mouse_button(event):
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and drag_button != MOUSE_BUTTON_NONE:
		_update_chart_drag(event)
		get_viewport().set_input_as_handled()


func _update_chart_drag(event: InputEventMouseMotion) -> void:
	match drag_button:
		MOUSE_BUTTON_LEFT:
			travel += event.relative.length()
		MOUSE_BUTTON_MIDDLE:
			_pan_chart(event.relative / _screen_scale())
		MOUSE_BUTTON_RIGHT:
			var turn := Basis(Vector3.UP, -event.relative.x * ROTATION_SPEED)
			var tilt := Basis(Vector3.RIGHT, -event.relative.y * ROTATION_SPEED)
			view_basis = (view_basis * turn * tilt).orthonormalized()


func _chart_mouse_button(event: InputEventMouseButton) -> bool:
	var over_return := chart_hud.over_return_button(event.position)
	if over_return and (event.pressed or drag_button != event.button_index):
		return false
	match event.button_index:
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT:
			if event.pressed:
				drag_button = event.button_index
				travel = 0.0
				if drag_button == MOUSE_BUTTON_RIGHT and not focus_body.is_empty():
					_update_focus(FOCUS_TIME)
			elif drag_button == event.button_index:
				if drag_button == MOUSE_BUTTON_LEFT and travel < DRAG_THRESHOLD and not over_return:
					_pick_body(_virtual(event.position))
				drag_button = MOUSE_BUTTON_NONE
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				var factor := 1.15 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15
				_zoom_at(_virtual(event.position), factor)
		_:
			return false
	return true


func _world_offset(screen_offset: Vector2, chart_zoom: float) -> Vector3:
	return (view_basis.x * screen_offset.x + view_basis.y * screen_offset.y) / (CHART_SCALE * chart_zoom)


func _pan_chart(offset: Vector2) -> void:
	focus_body = ""
	anchor -= _world_offset(offset, zoom)


func _update_focus(delta: float) -> void:
	focus_elapsed = minf(FOCUS_TIME, focus_elapsed + delta)
	var target: Vector3 = _positions(seconds)[focus_body]
	anchor = focus_from.lerp(target, smoothstep(0.0, FOCUS_TIME, focus_elapsed))


func _zoom_at(point: Vector2, factor: float) -> void:
	var previous_zoom := zoom
	_magnify(factor)
	var offset := point - CHART_CENTER
	if focus_body.is_empty():
		anchor += _world_offset(offset, previous_zoom) - _world_offset(offset, zoom)
	chart_hud.set_zoom(zoom)


func _scan(delta: float) -> void:
	if manual_station.is_empty():
		return
	var channel := music_players.get(manual_station) as AudioStreamPlayer
	if channel == null or not channel.playing or channel.stream_paused or music_id!=manual_station:
		locked_seconds = 0.0
		return
	locked_seconds += delta
	chart_hud.tuning(locked_seconds/LOCK_TIME, manual_station)
	if locked_seconds>=LOCK_TIME:
		station_received.emit(manual_station)
		manual_station = ""


func _tune(id: String, manual := true) -> void:
	for body: Dictionary in bodies:
		if body.id != id:
			continue
		selected = id
		last_observed_body = id
		var playing := _change_music(id)
		manual_station = id if playing and manual and id in TRAVELERS else ""
		locked_seconds = 0.0
		chart_hud.show_body(body, atlas, playing)
		return


func _change_music(id: String) -> bool:
	var stream := sounds.get(id) as AudioStreamMP3
	var next_id := id if stream != null else ""
	if next_id == music_id:
		return stream != null

	if not music_id.is_empty():
		_fade_music(music_id, 0.0)
	music_id = next_id
	if stream == null:
		return false

	var player := music_players.get(id) as AudioStreamPlayer
	if player == null:
		# Reuse the original audio player for the first song.
		player = sound if music_players.is_empty() else AudioStreamPlayer.new()
		if not player.is_inside_tree():
			add_child(player)
		player.stream = stream
		music_players[id] = player
	if not player.playing:
		player.volume_linear = 0.0
		player.play(fposmod(_observation_time(), stream.get_length()))
	sound = player
	_fade_music(id, db_to_linear(MUSIC_GAIN_DB))
	return true


func _fade_music(id: String, gain: float) -> void:
	var previous := music_fades.get(id) as Tween
	if previous != null:
		previous.kill()
	var player := music_players[id]
	var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	music_fades[id] = fade
	fade.tween_property(player, "volume_linear", gain, MUSIC_FADE_SECONDS)
	if gain == 0.0:
		fade.tween_callback(player.stop)
	fade.finished.connect(func(): music_fades.erase(id))


func _stop_music() -> void:
	_change_music("")


func _enter(next: String) -> void:
	manual_station = ""
	locked_seconds = 0.0
	super._enter(next)
	drag_button = MOUSE_BUTTON_NONE
	focus_body = ""
	if next == "sky":
		last_pick_time = -2000
		chart_hud.clear_body()
		chart_hud.set_zoom(zoom)
		if not last_observed_body.is_empty():
			_tune(last_observed_body,false)
	if next == "room":
		_restore_room_camera()
		_restore_room_prompt()
		clouds.hide()
		thrust_player.stop()
		set_process(false)
		set_process_input(false)


func _restore_room_camera() -> void:
	if is_instance_valid(room_camera):
		room_camera.zoom = room_zoom
		room_camera.offset = room_offset
		room_camera.force_update_scroll()
	room_camera = null


func _restore_room_prompt() -> void:
	if prompt_was_visible and is_instance_valid(room_prompt) and is_instance_valid(scope):
		room_prompt.visible = scope.has_player()
	prompt_was_visible = false


func _exit_tree() -> void:
	_restore_room_camera()
	_restore_room_prompt()
	for fade: Tween in music_fades.values():
		fade.kill()
	for player: AudioStreamPlayer in music_players.values():
		player.stop()
	thrust_player.stop()
	if is_instance_valid(shell):
		shell.set_controls_locked(self, false)
