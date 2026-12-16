@tool
extends Node2D
## Fitted timber cabinet below a worktop. Sink, jars and cups remain atlas sprites.
@export var width := 144:
	set(value):
		width = value
		queue_redraw()
@export var glazed := false:
	set(value):
		glazed = value
		queue_redraw()

func r(x: int, y: int, w: int, h: int, tone: String) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), Color(tone))

func _draw() -> void:
	var left := -width / 2
	var paint := "476261" if glazed else "956548"
	var edge := "779187" if glazed else "c49369"
	var dark := "354b4e" if glazed else "684747"
	r(left + 4, -9, width - 8, 9, "46383e")
	r(left, -44, width, 39, "382f38")
	r(left + 2, -38, width - 4, 30, paint)
	var count := maxi(2, roundi(width / 44.0))
	for i in count:
		var x := left + 3 + (width - 6) * i / count
		var span := left + 3 + (width - 6) * (i + 1) / count - x
		r(x, -36, span - 1, 25, dark)
		r(x + 2, -34, span - 5, 21, edge)
		r(x + 4, -32, span - 9, 18, paint)
		r(x + span / 2 - 3, -31, 7, 5, "584646")
		r(x + span / 2 - 3, -32, 6, 3, "d8ad75")
	r(left - 2, -49, width + 4, 11, "59454a")
	r(left - 2, -57, width + 4, 15, "b9b8a3" if glazed else "b48f6a")
	r(left, -56, width, 2, "ded3b1" if glazed else "d9b78c")
	r(left - 2, -43, width + 4, 3, "d4c6a5")
	for x in range(left + 42, -left - 10, 63):
		r(x, -55, 2, 12, "979b8d" if glazed else "937155")
