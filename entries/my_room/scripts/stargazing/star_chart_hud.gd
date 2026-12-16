extends Control
## Corner controls for the manual room's star chart.

signal return_pressed

const INSET := 24.0
const INK := Color("#f1f0e6")
const SUBTLE := Color("#b9c5c7")

var back_button := Button.new()
var zoom_label := Label.new()
var observation := HBoxContainer.new()
var body_sprite := TextureRect.new()
var body_name := Label.new()
var track_name := Label.new()
var cap_style := StyleBoxFlat.new()
var focus_hint: HBoxContainer
var dial := Label.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cap_style.bg_color = Color("#222a2e")
	cap_style.border_color = Color("#778285")
	cap_style.set_border_width_all(1)
	cap_style.border_width_bottom = 3
	cap_style.set_corner_radius_all(4)

	var back := HBoxContainer.new()
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_theme_constant_override("separation", 8)
	back_button.text = "返回"
	back_button.flat = true
	back_button.focus_mode = Control.FOCUS_NONE
	back_button.add_theme_font_size_override("font_size", 22)
	back_button.add_theme_color_override("font_color", INK)
	back_button.pressed.connect(func(): return_pressed.emit())
	back.add_child(back_button)
	back.add_child(_keycap("Esc"))
	_place_corner(back, Control.PRESET_TOP_LEFT, Vector2(INSET, INSET))

	_style_label(dial,18,Color("9edaca"))
	dial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place_corner(dial,Control.PRESET_CENTER_BOTTOM,Vector2(0,-INSET-2))
	dial.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_reset_dial()

	var hints := VBoxContainer.new()
	hints.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hints.add_theme_constant_override("separation", 8)
	for pair in [["点选", "左键"], ["平移", "中键"], ["环绕", "右键"], ["缩放", "滚轮"]]:
		hints.add_child(_hint_row(pair[0], pair[1]))
	focus_hint = _hint_row("聚焦", "F")
	hints.add_child(focus_hint)
	focus_hint.hide()
	_place_corner(hints, Control.PRESET_TOP_RIGHT, Vector2(-INSET, INSET))

	_style_label(zoom_label, 20, SUBTLE)
	_place_corner(zoom_label, Control.PRESET_BOTTOM_LEFT, Vector2(INSET, -INSET))
	set_zoom(1.0)

	observation.mouse_filter = Control.MOUSE_FILTER_IGNORE
	observation.add_theme_constant_override("separation", 10)
	body_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_sprite.custom_minimum_size = Vector2(45, 45)
	body_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	body_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	observation.add_child(body_sprite)
	var labels := VBoxContainer.new()
	labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.alignment = BoxContainer.ALIGNMENT_CENTER
	labels.add_theme_constant_override("separation", 1)
	_style_label(body_name, 22, INK)
	_style_label(track_name, 16, Color("#e6c38f"))
	body_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	track_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	labels.add_child(body_name)
	labels.add_child(track_name)
	observation.add_child(labels)
	_place_corner(observation, Control.PRESET_BOTTOM_RIGHT, Vector2(-INSET, -INSET))
	observation.hide()
	hide()


func set_zoom(value: float) -> void:
	zoom_label.text = "%.2f×" % value


func show_body(body: Dictionary, atlas: Texture2D, music_playing: bool) -> void:
	_reset_dial()
	var icon := AtlasTexture.new()
	icon.atlas = atlas
	icon.region = Rect2(0, int(body.row) * 64, 64, 64)
	body_sprite.texture = icon
	body_name.text = str(body.name)
	track_name.text = "♫  " + str(body.track) if music_playing else ""
	track_name.visible = music_playing
	observation.show()
	focus_hint.show()


func _reset_dial() -> void:
	dial.text = "Tab　切换旅行者信号"


func tuning(progress: float, station: String) -> void:
	var bars := clampi(floori(progress*8),0,8)
	if bars >= 8:
		dial.text = "班卓琴声已录下　·　Tab  换台" if station=="brittle" else "信号清晰　·　Tab  换台"
	else:
		dial.text = "收听　"+"▮".repeat(bars)+"·".repeat(8-bars)


func clear_body() -> void:
	_reset_dial()
	observation.hide()
	focus_hint.hide()


func over_return_button(point: Vector2) -> bool:
	return visible and back_button.get_global_rect().has_point(point)


func _style_label(label: Label, points: int, color: Color) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("#0c141b"))
	label.add_theme_constant_override("outline_size", 4)


func _keycap(text: String) -> PanelContainer:
	var cap := PanelContainer.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.custom_minimum_size = Vector2(55, 32)
	cap.add_theme_stylebox_override("panel", cap_style)
	var glyph := Label.new()
	glyph.text = text
	glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(glyph, 16, INK)
	cap.add_child(glyph)
	return cap


func _hint_row(title: String, key: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 12)
	var action := Label.new()
	action.text = title
	_style_label(action, 21, INK)
	row.add_child(action)
	row.add_child(_keycap(key))
	return row


func _place_corner(item: Control, preset: LayoutPreset, inset: Vector2) -> void:
	add_child(item)
	item.grow_horizontal = Control.GROW_DIRECTION_BEGIN if inset.x < 0 else Control.GROW_DIRECTION_END
	item.grow_vertical = Control.GROW_DIRECTION_BEGIN if inset.y < 0 else Control.GROW_DIRECTION_END
	item.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	item.offset_left = inset.x
	item.offset_right = inset.x
	item.offset_top = inset.y
	item.offset_bottom = inset.y
