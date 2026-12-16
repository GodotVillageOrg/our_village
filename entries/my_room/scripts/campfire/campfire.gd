extends Node2D


func _ready() -> void:
	$RoastWalk.arrived.connect($RoastActivity.start_roasting)


func player_interact(player: Node2D) -> void:
	if $RoastActivity.active:
		$RoastActivity.player_interact(player)
	elif not GameShell.is_busy():
		$RoastWalk.start($RoastStand.global_position)
