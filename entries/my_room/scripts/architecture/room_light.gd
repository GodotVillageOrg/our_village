@tool
extends Node2D
## Pixel-sized occlusion bands stay attached to the room. Window light falls to the southeast.
@export var extent := Vector2i(480, 192):
	set(value):
		extent = value
		queue_redraw()
@export var window_x := -1:
	set(value):
		window_x = value
		queue_redraw()
@export var glass_width := 90:
	set(value):
		glass_width = value
		queue_redraw()
## Optional return: the east wall moves left after a corner. A west opening
## suppresses the old shadow strip across the threshold of the side gallery.
@export var east_return := Vector2i.ZERO
@export var west_opening := Vector2i.ZERO

func _draw() -> void:
	var w := extent.x
	var h := extent.y
	for band in 3:
		var distance := 3 + band * 5
		var shade := Color(0.14, 0.12, 0.20, 0.075)
		draw_rect(Rect2(0, 0, w, distance), shade)
		if west_opening.y>west_opening.x:
			draw_rect(Rect2(0,distance,distance,west_opening.x-distance),shade)
			draw_rect(Rect2(0,west_opening.y,distance,h-west_opening.y),shade)
		else:
			draw_rect(Rect2(0, distance, distance, h - distance), shade)
		var east:=Color(0.15, 0.13, 0.2, 0.045)
		if east_return.y>0:
			draw_rect(Rect2(w-distance,distance,distance,east_return.x-distance),east)
			draw_rect(Rect2(w-east_return.y-distance,east_return.x,distance,h-east_return.x),east)
		else:
			draw_rect(Rect2(w-distance,distance,distance,h-distance),east)
	if window_x < 0: return
	for row in range(0, 48, 2):
		var x := window_x + (row / 4) * 2
		var light := Color(0.86, 0.90, 0.77, 0.13 if row < 32 else 0.085)
		if row >= 20 and row < 24: continue
		for offset in [0, glass_width / 2 + 3]:
			draw_rect(Rect2(x + offset, row, glass_width / 2 - 3, 2), light)
