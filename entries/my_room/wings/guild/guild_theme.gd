extends RefCounted
## Apply a temporary theme to the shared village controls, then restore their
## original overrides (including absent ones) on close, cancel or scene change.
const CHOICE_TINT := preload("res://entries/my_room/wings/guild/choice_tint.gdshader")

var ui: DialogueUI
var panel: PanelContainer
var padding: MarginContainer
var label: Label
var decoration: Node2D
var _saved: Array = []
var _last := Rect2()
var _tint: ShaderMaterial


func _remember(node: Object, keys: Array) -> void:
	for key in keys:
		_saved.append([node,key,node.get(key)])


func attach(window: DialogueUI, paint: Callable = Callable()) -> void:
	ui=window
	panel=ui.get_node("Panel")
	padding=panel.get_node("Margin")
	label=padding.get_node("Text")
	_remember(ui,["auto_close","chars_per_second"])
	_remember(panel,["theme_override_styles/panel","offset_left","offset_top","offset_right","offset_bottom"])
	_remember(label,["material","horizontal_alignment","autowrap_mode","theme_override_font_sizes/font_size",
		"theme_override_colors/font_color","theme_override_colors/font_shadow_color",
		"theme_override_constants/shadow_offset_x","theme_override_constants/shadow_offset_y","theme_override_constants/line_spacing"])
	for side in ["left","right","top","bottom"]:
		_remember(padding,["theme_override_constants/margin_"+side])
		padding.add_theme_constant_override("margin_"+side,0)
	ui.auto_close=false
	panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	label.autowrap_mode=TextServer.AUTOWRAP_OFF
	label.add_theme_color_override("font_color",Color("fffaf1"))
	label.add_theme_color_override("font_shadow_color",Color("0a0907"))
	label.add_theme_constant_override("shadow_offset_x",0)
	if not paint.is_valid():
		return
	decoration=Node2D.new()
	decoration.name="GuildOrnaments"
	decoration.set_meta(&"guild_trim",true)
	decoration.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	panel.add_child(decoration)
	panel.move_child(decoration,0)
	decoration.draw.connect(paint)


func select_choice(index: int) -> void:
	if _tint == null:
		_tint = ShaderMaterial.new()
		_tint.shader = CHOICE_TINT
		_tint.set_shader_parameter("active_ink", Color("fff8df"))
		_tint.set_shader_parameter("quiet_ink", Color("d8cfbd"))
		label.material = _tint
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	_tint.set_shader_parameter("second_selected", index == 1)


func arrange(view: Transform2D, box: Rect2, text_origin: Vector2, pitch: float, font_px: int = 16) -> void:
	var z:=view.get_scale().x
	var rect:=Rect2((view*box.position).round(),(box.size*z).round())
	if rect!=_last or panel.position!=rect.position or panel.size!=rect.size:
		_last=rect
		var px:=maxi(1,roundi(font_px*z))
		var f:=label.get_theme_font("font")
		var h:=roundi(f.get_height(px))
		var v:=roundi(pitch*z)
		var lines:=1+label.text.count("\n")
		var top:=roundi(text_origin.y*z-f.get_ascent(px))
		var bottom:=roundi(rect.size.y)-top-h-(lines-1)*v
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if _tint else HORIZONTAL_ALIGNMENT_LEFT
		if _tint:
			_tint.set_shader_parameter("split_y", (h+v)*0.5)
		label.add_theme_font_size_override("font_size",px)
		label.add_theme_constant_override("line_spacing",v-h)
		label.add_theme_constant_override("shadow_offset_y",maxi(1,roundi(z)))
		padding.add_theme_constant_override("margin_left",roundi(text_origin.x*z))
		padding.add_theme_constant_override("margin_right",0)
		padding.add_theme_constant_override("margin_top",maxi(0,top))
		padding.add_theme_constant_override("margin_bottom",maxi(0,bottom))
		panel.size=rect.size
		panel.position=rect.position
		if decoration:
			decoration.position=-box.position*z
			decoration.scale=Vector2.ONE*z
	if decoration:
		decoration.queue_redraw()


func detach() -> void:
	if is_instance_valid(decoration):
		decoration.hide()
		decoration.queue_free()
	for entry in _saved:
		if is_instance_valid(entry[0]):
			entry[0].set(entry[1],entry[2])
	_saved.clear()
