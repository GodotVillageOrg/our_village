@tool
extends Node2D

@onready var sky: ColorRect = $"星空背景/夜空"

func _ready() -> void:
	sky.draw.connect(_draw_stars)


func _draw_stars() -> void:
	# The editor simulates the base window size even when the whole map is framed.
	var bounds := Rect2(Vector2.ZERO, sky.size)
	if Engine.is_editor_hint():
		bounds = bounds.merge(Rect2(-96, -128, 1536, 1136))
		sky.draw_rect(bounds, sky.color)
	# Keep the same stars over the original house when the visible sky
	# expands on the west. Extra space gets its own independent star field.
	var main := minf(bounds.size.x,1440.0)
	var west := bounds.size.x-main
	_star_strip(Rect2(bounds.position+Vector2(west,0),Vector2(main,bounds.size.y)),7841)
	if west>0:
		_star_strip(Rect2(bounds.position,Vector2(west,bounds.size.y)),7482)


func _star_strip(bounds: Rect2, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	for i in int(bounds.get_area() / 3400):
		var point := bounds.position + Vector2(random.randf(), random.randf()) * bounds.size
		var intensity := random.randf_range(0.12, 0.46)
		sky.draw_rect(Rect2(point.floor(), Vector2(2, 2)), Color(0.62, 0.78, 0.95, intensity))


func configure_player(player: VillagePlayer) -> void:
	var camera := player.get_node("Camera2D") as Camera2D
	var view := get_viewport_rect().size
	var scale_factor := clampf(minf(view.x / 736.0, view.y / 448.0), 1.0, 3.0)
	camera.zoom = Vector2.ONE * scale_factor
	camera.limit_left = -36
	camera.limit_top = -940 if has_node("公会酒馆") else -72
	camera.limit_right = 1380
	camera.limit_bottom = 880
	if has_node("公会酒馆"):
		get_node("公会酒馆").configure_player(player)
	if has_node("西侧发射台"):
		get_node("西侧发射台").configure_player(player)
	camera.reset_smoothing()
