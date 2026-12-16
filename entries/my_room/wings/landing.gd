extends Node2D

var _visitor: VillagePlayer
var _camera: Camera2D


func configure_player(player: VillagePlayer) -> void:
	var camera := player.get_node("Camera2D") as Camera2D
	_visitor = player
	_camera = camera
	var view := get_viewport_rect().size
	var height := 456.0 if $Wing.floor_id == "level_2f" else 506.0
	camera.zoom = Vector2.ONE * clampf(minf(view.x / 724.0, view.y / height), 1.0, 3.0)
	camera.limit_left = -30
	camera.limit_right = 1374
	camera.limit_top = -56
	camera.limit_bottom = $Wing.floor_height + 44
	camera.reset_smoothing()


func _physics_process(_dt: float) -> void:
	if not is_instance_valid(_visitor):
		return
	var feet := _visitor.position
	var look := Vector2(0, -18)
	# Keep the far end of each room visible from its activity. Ease out toward the hall.
	for room: Dictionary in $Wing/Carpentry.level.rooms:
		var q: Array = room.rect
		var rect := Rect2(q[0]*48,q[1]*48,q[2]*48,q[3]*48)
		if room.id == "stair" or not rect.has_point(feet):
			continue
		var across := absf(feet.x - 672.0) - 144.0
		var bias := (rect.get_center() - feet) * 0.72
		look += bias.clamp(Vector2(-92,-128), Vector2(92,92)) * smoothstep(0.0,110.0,across)
		break
	_camera.position = look.round()
