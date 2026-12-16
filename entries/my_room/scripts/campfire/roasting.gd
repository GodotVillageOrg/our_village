extends Node2D
## Campfire/RoastActivity draws the held skewer directly in the room.

const SUGAR := preload("res://entries/my_room/assets/campfire/sprites/marshmallow_states.png")
const EMBERS := preload("res://entries/my_room/assets/campfire/sprites/embers_strip.png")
const SOUND_PULL_OUT := preload("res://entries/my_room/assets/campfire/sfx/skewer_draw.wav")
const REPLACE_CUES: Array[AudioStream] = [
	preload("res://entries/my_room/assets/campfire/sfx/replace_01.wav"),
	preload("res://entries/my_room/assets/campfire/sfx/replace_02.wav"),
]
const IGNITE_CUES: Array[AudioStream] = [
	preload("res://entries/my_room/assets/campfire/sfx/ignite_01.wav"),
	preload("res://entries/my_room/assets/campfire/sfx/ignite_02.wav"),
	preload("res://entries/my_room/assets/campfire/sfx/ignite_03.wav"),
]
const BLOW_CUES: Array[AudioStream] = [
	preload("res://entries/my_room/assets/campfire/sfx/blow_01.wav"),
	preload("res://entries/my_room/assets/campfire/sfx/blow_02.wav"),
	preload("res://entries/my_room/assets/campfire/sfx/blow_03.wav"),
	preload("res://entries/my_room/assets/campfire/sfx/blow_04.wav"),
]
const SOUND_EAT_TOASTED := preload("res://entries/my_room/assets/campfire/sfx/eat_toasted.wav")
const SOUND_EAT_BURNT := preload("res://entries/my_room/assets/campfire/sfx/eat_burnt.wav")
const SOUND_EMBERS := preload("res://entries/my_room/assets/campfire/sfx/embers.wav")
const SOUND_DISCARD := preload("res://entries/my_room/assets/campfire/sfx/discard.wav")
const SOUND_BURNOUT := preload("res://entries/my_room/assets/campfire/sfx/burnout.wav")

@export_group("手动火堆", "manual_")
@export var manual_heat_point: Marker2D
@export_range(0.5, 30.0, 0.5, "suffix:s") var manual_roast_seconds := 3.0
@export_range(0.5, 30.0, 0.5, "suffix:s") var manual_toasted_seconds := 4.0
@export var manual_show_hints := true

enum RoastState { RAW, TOASTED, BURNING, BURNT, EMPTY }

const FRAME_SIZE := Vector2(CharacterSheet.FRAME_W, CharacterSheet.FRAME_H)
const SUGAR_SIZE := Vector2(16, 16)
const FIRE_EDGE_OFFSET := 27.0
const BURN_SHRINK_AT := 5.0
const BURN_OUT_AT := 7.0
const RELIGHT_AFTER := 3.0
const SUGAR_FRAMES := [0, 3, 4, 4]
const E_HINTS := ["", "吃掉", "吹灭", "吃掉", "换一颗"]
# Hand positions in punch frame 3, in the sheet's right/up/left/down order.
const GRIPS := [Vector2(43, 75), Vector2(39, 72), Vector2(4, 75), Vector2(36, 91)]

var active := false
var roast_state := RoastState.RAW
var elapsed := 0.0
var effect_age := 0.0
var burn_age := 0.0
var sugar_scale := 1.0
var actor_sheet := CharacterSheet.new()
var player: Node2D
var art: Sprite2D
var art_visible := true
var prompt: CanvasItem
var prompt_visible := false
var pose_region := Rect2()
var body_origin := Vector2.ZERO
var grip := Vector2.ZERO
var tip := Vector2.ZERO
var ember_audio := AudioStreamPlayer2D.new()

var help := VBoxContainer.new()
var primary := Button.new()
var secondary := Button.new()
var primary_label := Label.new()
var secondary_label := Label.new()


func _ready() -> void:
	$FoodAction.monitorable = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ember_loop := SOUND_EMBERS.duplicate() as AudioStreamWAV
	ember_loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	ember_loop.loop_begin = 0
	ember_loop.loop_end = roundi(ember_loop.get_length() * ember_loop.mix_rate)
	ember_audio.stream = ember_loop
	ember_audio.volume_db = -15.0
	ember_audio.max_distance = 420.0
	add_child(ember_audio)

	var hud := CanvasLayer.new()
	hud.layer = 12
	add_child(hud)
	hud.add_child(help)
	help.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	help.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	help.offset_left = -24
	help.offset_right = -24
	help.offset_top = 24
	help.offset_bottom = 24
	help.add_theme_constant_override("separation", 8)
	var key_style := StyleBoxFlat.new()
	key_style.bg_color = Color("#252722")
	key_style.border_color = Color("#ada899")
	key_style.set_border_width_all(1)
	key_style.border_width_bottom = 3
	key_style.set_corner_radius_all(4)
	_setup_hint(primary, primary_label, "E", key_style)
	_setup_hint(secondary, secondary_label, "Q", key_style)
	primary.pressed.connect(_use_food)
	secondary.pressed.connect(_discard_or_leave)
	help.hide()
	hide()
	set_process(false)
	set_process_input(false)


func _setup_hint(button: Button, action: Label, key: String, key_style: StyleBoxFlat) -> void:
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	help.add_child(button)

	var content := HBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.alignment = BoxContainer.ALIGNMENT_END
	content.add_theme_constant_override("separation", 12)
	button.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	action.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action.add_theme_font_size_override("font_size", 24)
	action.add_theme_constant_override("outline_size", 5)
	action.add_theme_color_override("font_color", Color("#fff8eb"))
	action.add_theme_color_override("font_outline_color", Color("#302720"))
	content.add_child(action)

	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.custom_minimum_size = Vector2(38, 36)
	cap.add_theme_stylebox_override("panel", key_style)
	content.add_child(cap)
	var glyph := Label.new()
	glyph.text = key
	glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glyph.add_theme_font_size_override("font_size", 20)
	glyph.add_theme_color_override("font_color", Color("#fff8eb"))
	cap.add_child(glyph)
	content.minimum_size_changed.connect(func(): button.custom_minimum_size = content.get_combined_minimum_size())
	button.custom_minimum_size = content.get_combined_minimum_size()


func start_roasting() -> void:
	if active:
		return
	if not is_instance_valid(manual_heat_point):
		push_warning("请在 RoastActivity 的手动火堆分组指定 Heat Point。")
		return
	player = get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		return
	art = player.get_node_or_null("Sprite") as Sprite2D
	if not art or not art.texture:
		return

	var fire := manual_heat_point.global_position
	var direction := CharacterSheet.dir_from_vector(fire - player.global_position)
	# Use the frame index so the pose and its hand anchor are from the same frame.
	var frame := actor_sheet.frame_index("punch", direction, 3)
	var frame_cell := Vector2(frame % CharacterSheet.SHEET_COLS, floori(float(frame) / CharacterSheet.SHEET_COLS))
	pose_region = Rect2(frame_cell * FRAME_SIZE, FRAME_SIZE)
	body_origin = player.global_position.round() - Vector2(FRAME_SIZE.x * 0.5, FRAME_SIZE.y)
	grip = body_origin + Vector2(GRIPS[direction])
	tip = (fire + fire.direction_to(grip) * FIRE_EDGE_OFFSET).round()

	art_visible = art.visible
	art.hide()
	prompt = get_parent().get_node_or_null("InteractiveComponent/Prompt") as CanvasItem
	if prompt:
		prompt_visible = prompt.visible
		prompt.hide()

	active = true
	$FoodAction.global_position = player.global_position + Vector2(0, -40)
	$FoodAction.monitorable = true
	GameShell.set_controls_locked(self, true)
	show()
	set_process(true)
	set_process_input(true)
	_start_timer()
	_play_cue(SOUND_PULL_OUT, grip)


func _start_timer() -> void:
	elapsed = 0.0
	burn_age = 0.0
	sugar_scale = 1.0
	_set_roast_state(RoastState.RAW)


func _set_roast_state(state: RoastState) -> void:
	if state == RoastState.BURNING and roast_state != RoastState.BURNING:
		_play_cue(IGNITE_CUES.pick_random(), tip)
		ember_audio.global_position = tip
		ember_audio.play()
	elif roast_state == RoastState.BURNING and state != RoastState.BURNING:
		ember_audio.stop()
	roast_state = state
	effect_age = 0.0
	_refresh_hint()
	queue_redraw()


func _play_cue(clip: AudioStream, at_position: Vector2) -> void:
	var voice := AudioStreamPlayer2D.new()
	voice.stream = clip
	voice.volume_db = -5.0
	voice.max_distance = 420.0
	add_child(voice)
	voice.global_position = at_position
	voice.finished.connect(voice.queue_free, CONNECT_ONE_SHOT)
	voice.play()


func _is_charred() -> bool:
	return roast_state == RoastState.BURNING or roast_state == RoastState.BURNT


func _process(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(manual_heat_point):
		_finish()
		return

	if roast_state == RoastState.RAW or roast_state == RoastState.TOASTED:
		elapsed += delta
		if elapsed >= manual_roast_seconds + manual_toasted_seconds:
			_set_roast_state(RoastState.BURNING)
		elif roast_state == RoastState.RAW and elapsed >= manual_roast_seconds:
			_set_roast_state(RoastState.TOASTED)
	elif _is_charred():
		effect_age += delta
		if roast_state == RoastState.BURNING:
			burn_age += delta
			if burn_age >= BURN_OUT_AT:
				_set_roast_state(RoastState.EMPTY)
				_play_cue(SOUND_BURNOUT, tip)
				return
			var shrink := inverse_lerp(BURN_SHRINK_AT, BURN_OUT_AT, burn_age)
			sugar_scale = 1.0 - clampf(shrink, 0.0, 1.0)
		elif effect_age >= RELIGHT_AFTER:
			_set_roast_state(RoastState.BURNING)
			return
		queue_redraw()


func _draw() -> void:
	if not active or not is_instance_valid(art):
		return
	# Use room coordinates for both the player sprite and the skewer.
	draw_set_transform_matrix(global_transform.affine_inverse())
	var handle_end := (grip + tip.direction_to(grip) * 6).round()
	draw_line(tip, handle_end, Color("#48352d"), 3)
	draw_line(tip + Vector2.UP, handle_end + Vector2.UP, Color("#c39a69"), 1)
	draw_texture_rect_region(art.texture, Rect2(body_origin, FRAME_SIZE), pose_region)

	if roast_state == RoastState.EMPTY:
		return
	var sugar_frame: int = SUGAR_FRAMES[roast_state]
	var sugar_region := Rect2(Vector2(sugar_frame * SUGAR_SIZE.x, 0), SUGAR_SIZE)
	var visible_size := Vector2.ONE * maxf(1.0, roundf(SUGAR_SIZE.x * sugar_scale))
	draw_texture_rect_region(SUGAR, Rect2(tip - (visible_size / 2).floor(), visible_size), sugar_region)
	if roast_state == RoastState.BURNING:
		var flame_frame := 1 + floori(effect_age * 10.0) % 6
		var ember_region := Rect2(flame_frame * 48 + 11, 8, 26, 31)
		draw_texture_rect_region(EMBERS, Rect2(tip - Vector2(11, 23), Vector2(22, 24)), ember_region)
		for i in 3:
			var phase := fmod(effect_age * 1.6 + i / 3.0, 1.0)
			var spark := tip + Vector2(3 + sin(phase * 6 + i) * 4, -17 - phase * 14)
			draw_rect(Rect2(spark.round(), Vector2(2, 2)), Color(1.0, 0.65, 0.25, 1.0 - phase))
	elif roast_state == RoastState.BURNT:
		for i in 3:
			var phase := fmod(effect_age * 1.2 + i / 3.0, 1.0)
			var smoke := tip + Vector2(sin(phase * 5 + i) * 3, -9 - phase * 13)
			draw_rect(Rect2(smoke.round(), Vector2(3, 2)), Color(0.84, 0.8, 0.71, (1 - phase) * 0.64))


func _use_food() -> void:
	match roast_state:
		RoastState.TOASTED, RoastState.BURNT:
			var clip := SOUND_EAT_BURNT if roast_state == RoastState.BURNT else SOUND_EAT_TOASTED
			_set_roast_state(RoastState.EMPTY)
			_play_cue(clip, grip)
		RoastState.BURNING:
			_set_roast_state(RoastState.BURNT)
			_play_cue(BLOW_CUES.pick_random(), grip)
		RoastState.EMPTY:
			_start_timer()
			_play_cue(REPLACE_CUES.pick_random(), grip)


func _discard_or_leave() -> void:
	if _is_charred():
		_set_roast_state(RoastState.EMPTY)
		_play_cue(SOUND_DISCARD, tip + Vector2.DOWN * 12)
	else:
		_finish()


func _refresh_hint() -> void:
	help.visible = manual_show_hints and active
	if not help.visible:
		return
	var e_hint: String = E_HINTS[roast_state]
	primary.visible = not e_hint.is_empty()
	primary_label.text = e_hint
	secondary_label.text = "丢弃" if _is_charred() else "起身"


func player_interact(_player: Node2D) -> void:
	if active:
		_use_food()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == KEY_Q:
		_discard_or_leave()
	elif event.keycode == KEY_ESCAPE:
		_finish()
	else:
		return
	get_viewport().set_input_as_handled()


func _finish() -> void:
	if not active:
		return
	active = false
	$FoodAction.monitorable = false
	hide()
	help.hide()
	set_process(false)
	set_process_input(false)
	ember_audio.stop()
	if is_instance_valid(art):
		art.visible = art_visible
	if is_instance_valid(prompt):
		var interaction := prompt.get_parent() as InteractiveComponent
		prompt.visible = prompt_visible and interaction != null and interaction.has_player()
	var shell := get_node_or_null("/root/GameShell")
	if shell:
		shell.set_controls_locked(self, false)


func _exit_tree() -> void:
	_finish()
	for child in get_children():
		if child is AudioStreamPlayer2D:
			child.stop()
