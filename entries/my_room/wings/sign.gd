extends CanvasLayer
## A single feedback channel, including when two nearby talk areas overlap.
var hint := Label.new()
var _box := PanelContainer.new()
var _left := 0.0
var _sticky := false
var _who: VillagePlayer
var _source: Node2D
var _range := Rect2()
var _icon: CanvasItem
var _icon_alpha := 1.0


func _ready() -> void:
	layer = 6
	var anchor := CenterContainer.new()
	add_child(anchor)
	anchor.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	anchor.offset_top = -74
	anchor.offset_bottom = -8
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor.add_child(_box)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("151720f2")
	style.set_border_width_all(2)
	style.border_color = Color("987656")
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	_box.add_theme_stylebox_override("panel",style)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(hint)
	hint.add_theme_font_size_override("font_size",18)
	hint.add_theme_color_override("font_color",Color("fff2ce"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.hide()


func announce(message: String, seconds: float, source: Node2D = null) -> void:
	_source = source
	if source:
		_range = Rect2(source.global_position, Vector2(source.bounds)).grow(32)
		# The scale returns the player to a different room before sending its letter.
		if source.name == "scales" and is_instance_valid(_who):
			_range = Rect2(_who.global_position-Vector2(168,120),Vector2(336,240))
	hint.text = message
	_left = seconds
	_sticky = seconds <= 0
	_box.visible = not message.is_empty()


func clear_sticky() -> void:
	if _sticky:
		clear_message()


func clear_message() -> void:
	_left = 0
	_sticky = false
	_source = null
	_box.hide()


func _process(delta: float) -> void:
	if not is_instance_valid(_who):
		_who = get_tree().get_first_node_in_group("player") as VillagePlayer
		if not is_instance_valid(_who):
			return
		_icon = _who.get_node_or_null("TalkIcon")
		if _icon:
			_icon_alpha = _icon.modulate.a
	var target := _who.talk_target
	var nearby := is_instance_valid(target) and target.has_meta("wing_label")
	# The shared E sign otherwise covers small upper-wall details such as the mirror.
	if _icon:
		_icon.modulate.a = 0.0 if nearby else _icon_alpha
	if _source and (not _range.has_point(_who.global_position) or (nearby and target.get_meta("wing_room", "") != _source.name)):
		clear_message()
	if _left > 0:
		_left -= delta
	if _sticky or _left > 0:
		_box.visible = not GameShell.is_dialogue_open() and not hint.text.is_empty()
		return
	_box.hide()
	if nearby and not GameShell.is_busy():
		var white_square := target.global_position + Vector2(0,38)
		if target.name == &"portal_pickup" and _who.global_position.distance_to(white_square)>41:
			hint.text = "移到橙门前的白框里"
		else:
			hint.text = "E　" + str(target.get_meta("wing_label"))
		_box.show()
