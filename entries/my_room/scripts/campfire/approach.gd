extends Node

signal arrived

const WALK_SPEED := 90.0

var player: VillagePlayer
var path := PackedVector2Array()
var waypoint := 0
var animator := SheetAnimator.new()


func _ready() -> void:
	set_physics_process(false)


func start(target: Vector2) -> void:
	if is_instance_valid(player):
		return
	var actor := get_tree().get_first_node_in_group("player") as VillagePlayer
	if actor == null:
		return

	var map := actor.get_world_2d().navigation_map
	path = NavigationServer2D.map_get_path(map, actor.global_position, target, true)
	if path.is_empty() or path[-1].distance_to(target) > 1.0:
		push_warning("到不了 RoastStand，请检查 NavLayer。")
		return

	player = actor
	waypoint = 0
	GameShell.set_controls_locked(self, true)
	player.set_physics_process(false)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		_stop()
		return

	while waypoint < path.size() and player.global_position.distance_to(path[waypoint]) <= 0.5:
		waypoint += 1
	if waypoint == path.size():
		arrived.emit()
		_stop()
		return

	var offset := path[waypoint] - player.global_position
	player.velocity = offset.limit_length(WALK_SPEED * delta) / delta
	if player.move_and_slide() and player.get_real_velocity().length_squared() < 1.0:
		_stop()
		return

	animator.play("walk", CharacterSheet.dir_from_vector(offset))
	animator.advance(delta)
	var sprite := player.get_node("Sprite") as Sprite2D
	sprite.frame = animator.index()


func _stop() -> void:
	set_physics_process(false)
	if is_instance_valid(player):
		player.velocity = Vector2.ZERO
		player.set_physics_process(true)
	player = null
	GameShell.set_controls_locked(self, false)


func _exit_tree() -> void:
	if is_instance_valid(player):
		_stop()
