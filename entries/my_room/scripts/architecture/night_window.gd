@tool
extends Node2D
## Timber sash or brass oculus. The view through each pane comes from the camp art.
const PINES := preload("res://entries/my_room/assets/lunar_outpost/architecture/veranda.png")
const PLANET := preload("res://entries/my_room/assets/lunar_outpost/architecture/planet_window.png")
@export var aperture := Vector2i(118, 62):
	set(value):
		aperture = value
		queue_redraw()
@export var round_port := false:
	set(value):
		round_port = value
		queue_redraw()

func r(x: int, y: int, w: int, h: int, c: String) -> void:
	draw_rect(Rect2(x, y, w, h), Color(c))

func _draw() -> void:
	var w := maxi(28, aperture.x)
	var h := maxi(32, aperture.y)
	var depth := h / 2 if round_port else 16
	var image := PLANET if round_port else PINES
	# Crop the existing sky inside the source window frame at its original pixel pitch.
	var source := Rect2(88, 10, 68, 54) if round_port else Rect2(38, 6, 112, 60)
	for y in range(0, h, 2):
		var from_end := mini(y, h - y - 2) if round_port else y
		var v := clampf((depth - from_end - 1.0) / depth, 0.0, 1.0)
		var margin := roundi((1.0 - sqrt(1.0 - v * v)) * w / 4) * 2
		var width := w - 2 * margin
		r(margin + 4, y + 4, width, 2, "48363f")
		r(margin, y, width, 2, "302d39")
		if width < 16 or y < 2 or y >= h - 2: continue
		r(margin + 2, y, width - 4, 2, "c29869" if y < h / 2 else "987158")
		if y < 6 or y >= h - 6: continue
		r(margin + 4, y, width - 8, 2, "705252")
		if width < 20: continue
		var left := margin + 7
		var pane_width := w - 2 * left
		var uv := Rect2(source.position.x + source.size.x * left / w, source.position.y + source.size.y * y / h, source.size.x * pane_width / w, source.size.y * 2 / h)
		draw_texture_rect_region(image, Rect2(left, y, pane_width, 2), uv)
	if round_port:
		for point in [Vector2i(w / 2, 3), Vector2i(3, h / 2), Vector2i(w - 6, h / 2), Vector2i(w / 2, h - 6)]:
			r(point.x, point.y, 3, 3, "f0c58a")
		return
	r(w / 2 - 3, 5, 6, h - 10, "4e3b41")
	r(w / 2 - 2, 5, 2, h - 10, "b68b66")
	r(8, h / 2, w - 16, 3, "806055")
	for x in [-18, w + 2]:
		r(x + 2, 12, 16, h - 10, "61464a")
		r(x, 10, 16, h - 12, "40383e")
		r(x + 2, 12, 12, h - 16, "50675c")
		for y in range(16, h - 6, 8):
			r(x + 2, y, 12, 4, "789080")
			r(x + 3, y, 9, 1, "a6af91")
	r(-5, h - 3, w + 10, 8, "4c393e")
	r(-6, h - 4, w + 10, 3, "d3ac7c")
	r(-4, h, w + 10, 2, "976c53")
