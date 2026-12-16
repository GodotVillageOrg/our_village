@tool
extends Node2D

@export var crossbeam := false:
	set(value):
		crossbeam = value
		queue_redraw()

@onready var passage: Area2D = $Passage
var fade: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	passage.body_entered.connect(_update_lintel.unbind(1))
	passage.body_exited.connect(_update_lintel.unbind(1))


func _update_lintel() -> void:
	var target := 0.18 if passage.has_overlapping_bodies() else 1.0
	if fade and fade.is_valid():
		fade.kill()
	fade = create_tween()
	fade.tween_property(self, "self_modulate:a", target, 0.12)


func _draw() -> void:
	if crossbeam:
		draw_rect(Rect2(-12, -4, 120, 16), Color("#3e323b"))
		draw_rect(Rect2(-11, -3, 118, 6), Color("#956d59"))
		draw_rect(Rect2(-10, -3, 116, 2), Color("#c39a73"))
		draw_rect(Rect2(-10, 4, 116, 5), Color("#79544b"))
		for x: int in [2, 84]:
			for i in 6:
				var left := x if x == 2 else x + i * 2
				draw_rect(Rect2(left, 11 + i * 2, 12 - i * 2, 2), Color("#76564d"))
	# The pair frames a two-tile opening, leaving the walking surface visible.
	for x in [-9, 93]:
		draw_rect(Rect2(x, 0, 12, 17), Color("#332d37"))
		draw_rect(Rect2(x + 1, 1, 10, 9), Color("#a68069"))
		draw_rect(Rect2(x + 2, 2, 8, 2), Color("#d2ac85"))
		draw_rect(Rect2(x + 1, 11, 10, 4), Color("#755652"))
		draw_rect(Rect2(x + 5, 12, 2, 2), Color("#c9a575"))
