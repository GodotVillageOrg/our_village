@tool
extends Node2D
## Parquet nosings, binding and stone kerbs laid on top of the existing TileMap.
enum Surface { READING_DAIS, RUNNER, CLAY_KERB, TILE_KERB, FOUNDATION }
@export var surface := Surface.READING_DAIS:
	set(value):
		surface = value
		queue_redraw()
@export var span := Vector2i(336, 102):
	set(value):
		span = value
		queue_redraw()

func r(x: int, y: int, w: int, h: int, c: String) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), Color(c))

func _draw() -> void:
	match surface:
		Surface.READING_DAIS: _dais()
		Surface.RUNNER: _runner()
		Surface.CLAY_KERB, Surface.TILE_KERB: _kerb()
		Surface.FOUNDATION: _foundation()

func _dais() -> void:
	var w := span.x
	var h := span.y
	r(6, 6, w, h + 14, "312c3844")
	r(0, 0, w, h + 14, "44323b")
	for row in range(0, h, 12):
		var offset := (row / 12 % 3) * 32
		for start in range(-offset, w, 96):
			var left := maxi(0, start)
			var size := mini(start + 96, w) - left
			var color: String = ["ab7956", "986b51", "b18460", "a57456"][posmod(row / 12 + start / 32, 4)]
			r(left, row, size - 2, mini(10, h - row), color)
			r(left + 2, row, size - 5, 2, "c09369")
			r(left + 6, row + 6, mini(size - 12, 32), 2, "93654e")
	r(w - 8, 0, 8, h + 10, "654448")
	r(w - 8, 0, 2, h, "d1a375")
	r(0, h - 2, w, 4, "e0b57d")
	r(0, h + 2, w, 7, "765044")
	for x in range(20, w - 6, 84):
		r(x, h + 3, 4, 5, "48353c")
		r(x, h + 3, 2, 2, "c49767")
	# One inset step opens the reading bench toward the main room.
	var x := w - 146
	r(x + 4, h + 16, 104, 8, "362d363d")
	r(x, h + 7, 104, 15, "4c373b")
	r(x + 2, h + 8, 100, 6, "ba936a")
	r(x + 2, h + 12, 100, 2, "e1bd88")
	r(x + 2, h + 15, 100, 4, "87634f")

func _runner() -> void:
	var w := span.x
	var h := span.y
	for side in [0, 1]:
		var x := 0 if side == 0 else w - 28
		r(x, 0, 28, h, "70554d")
		for y in range(0, h, 48):
			r(x + 2, y + 2, 24, mini(44, h - y - 2), "a17b5d")
			r(x + 4, y + 4, 2, mini(39, h - y - 4), "bc946b")
			r(x + 16, y + 14, 2, mini(17, h - y - 14), "89654f")
		var edge := 24 if side == 0 else w - 34
		r(edge, 0, 10, h, "3a4747")
		r(edge + 3, 0, 4, h, "b49c72")
		for y in range(8, h - 2, 12):
			r(edge + 4, y, 2, 4, "6d7260")
	for y in [0, h - 5]:
		r(28, y, w - 56, 5, "465451")
		r(30, y + 2, w - 60, 1, "ccb38a")

func _kerb() -> void:
	var horizontal := span.x >= span.y
	var length := maxi(span.x, span.y)
	var depth := mini(span.x, span.y)
	var tile := surface == Surface.TILE_KERB
	if not horizontal:
		draw_set_transform(Vector2(depth, 0), PI / 2.0)
	r(0, 0, length, depth, "34454c" if tile else "65424a")
	for x in range(0, length, 24 if tile else 32):
		var width := mini(24 if tile else 32, length - x)
		r(x + 1, 1, width - 2, depth - 3, "88a9a5" if tile else "ae7967")
		r(x + 2, 1, width - 4, 2, "c2cabb" if tile else "cb9b78")
		r(x + 3, depth - 3, width - 5, 1, "627f81" if tile else "865d57")

func _foundation() -> void:
	r(4, 0, span.x - 4, 16, "22202b")
	for x in range(0, span.x, 42):
		var width := mini(42, span.x - x)
		r(x + 1, 1, width - 2, 10, "56505a")
		r(x + 2, 1, width - 5, 2, "797078")
		r(x + 4, 8, width - 8, 3, "45404c")
	r(6, 13, span.x - 12, 3, "312d3b")
