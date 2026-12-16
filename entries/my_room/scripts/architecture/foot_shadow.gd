@tool
extends Node2D
## All coordinates follow the visible contact patch, in native room pixels.
@export var footprint := Vector2i(64, 20):
	set(value):
		footprint = value
		queue_redraw()

func _draw() -> void:
	var width := maxi(8, footprint.x)
	var depth := maxi(4, footprint.y)
	_patch(Vector2i(8, 4), width + 12, depth + 6, Color("#251e3633"))
	_patch(Vector2i(4, 2), width + 4, depth + 2, Color("#28203340"))
	_patch(Vector2i.ZERO, width - 4, maxi(4, depth - 4), Color("#251d3247"))

func _patch(center: Vector2i, width: int, depth: int, tint: Color) -> void:
	var rows := maxi(2, ceili(depth / 2.0))
	for i in rows:
		var v := (i + 0.5) / rows * 2.0 - 1.0
		var half := maxi(2, roundi(sqrt(1.0 - v * v) * width * 0.25) * 2)
		draw_rect(Rect2(center.x - half, center.y - rows + i * 2, half * 2, 2), tint)
