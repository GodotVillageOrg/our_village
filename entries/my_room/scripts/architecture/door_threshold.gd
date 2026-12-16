@tool
extends Node2D
## 以门洞左上角为原点。木板、门沿和地毯均为可选通行区域的装饰。
@export_enum("南北通道", "东西通道", "外门台阶") var direction := 0:
	set(value):
		direction = value
		queue_redraw()
@export var opening := Vector2i(96, 96):
	set(value):
		opening = value
		queue_redraw()
@export var woven_mat := false:
	set(value):
		woven_mat = value
		queue_redraw()
## 门垫相对门洞中心的偏移，单位为像素。旋转织纹时仍使用场景的横纵轴。
@export var mat_offset := Vector2i.ZERO:
	set(value):
		mat_offset = value
		queue_redraw()
## 北门可露出连续的 TileMap 地板，不在走道上再覆盖一层木板。
@export var use_room_floor := false:
	set(value):
		use_room_floor = value
		queue_redraw()

@export_enum("木压条", "陶石", "青石") var sill_material := 0:
	set(value):
		sill_material = value
		queue_redraw()

func _r(x: int, y: int, w: int, h: int, col: String) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), Color(col))

func _draw() -> void:
	var w := opening.x
	var h := opening.y
	if w < 8 or h < 8:
		return
	var side := direction == 1
	if direction == 2:
		_entry_steps(w, h)
		return
	if sill_material > 0:
		_stone(w, h, side)
		return
	if not use_room_floor:
		_r(0, 0, w, h, "534349")
	var across := h if side else w
	var length := w if side else h
	for p in range(0, across, 12):
		if use_room_floor:
			break
		var step := mini(12, across - p)
		var c := ["91684f", "a37857", "9a7054", "8a6350"][p / 12 % 4] as String
		if not side:
			_r(p + 1, 0, step - 1, length, c)
			_r(p + 2, 3, 1, length - 6, "a17c64")
			_r(p + 7, 7 + p % 11, 1, 9 + p % 15, "795b52")
		else:
			_r(0, p + 1, length, step - 1, c)
			_r(3, p + 2, length - 6, 1, "a17c64")
			_r(8 + p % 29, p + 7, 11 + p % 17, 1, "795b52")
	# The inner return is dark near the back of the jamb and opens towards the floor.
	if side:
		for inset in range(5):
			draw_rect(Rect2(0, inset, w, 1), Color(0.13, 0.11, 0.16, (5 - inset) * 0.09))
			draw_rect(Rect2(0, h - 1 - inset, w, 1), Color(0.13, 0.11, 0.16, (5 - inset) * 0.06))
	else:
		for inset in range(8):
			draw_rect(Rect2(inset, 1, 1, h - inset / 2), Color(0.13, 0.11, 0.16, (8 - inset) * 0.075))
			draw_rect(Rect2(w - 1 - inset, 1, 1, h - inset / 2), Color(0.13, 0.11, 0.16, (8 - inset) * 0.035))
	if not use_room_floor:
		for p in [2, (w if side else h) - 6]:
			if side:
				_r(p, 1, 4, h - 2, "5d4645")
				_r(p + 1, 3, 2, h - 6, "c59c70")
			else:
				_r(1, p, w - 2, 4, "5d4645")
				_r(3, p + 1, w - 6, 2, "c59c70")
	if woven_mat and across >= 42 and length >= 30:
		# Orient the long edge across the walking direction. Leave the fringe on the sill.
		var mw := mini(76, across - 10)
		var mh := mini(26, length - 10)
		var x := (across - mw) / 2
		var y := (length - mh) / 2
		if side:
			draw_set_transform(Vector2(mat_offset) + Vector2(w, 0), PI / 2.0)
		else:
			draw_set_transform(Vector2(mat_offset))
		_r(x, y + 2, mw + 1, mh, "493e40")
		for n in range(2, mw - 2, 4):
			_r(x + n, y - 2, 2, mh + 4, "ae9674")
		_r(x, y, mw, mh, "3f5652")
		_r(x + 2, y + 2, mw - 4, mh - 4, "9e9870")
		_r(x + 3, y + 3, mw - 6, mh - 6, "536e64")
		for i in range(-7, 8):
			var half := 7 - absi(i)
			_r(x + mw / 2 - half, y + mh / 2 + i, 1, 1, "c1b782")
			_r(x + mw / 2 + half, y + mh / 2 + i, 1, 1, "c1b782")
		_r(x + mw / 2 - 1, y + mh / 2 - 1, 3, 3, "d2bf89")
		for dx in [12, mw - 13]:
			_r(x + dx, y + mh / 2 - 3, 1, 7, "91a18a")
			_r(x + dx - 2, y + mh / 2, 5, 1, "c1b782")

func _stone(w: int, h: int, side: bool) -> void:
	var cool := sill_material == 2
	# Continue the floor under the header; a slab spans the direction of travel.
	# Its long uninterrupted tread reads horizontally, unlike the vertical wall cladding.
	var span := h if side else w
	var run := w if side else h
	if side:
		draw_set_transform(Vector2(w, 0), PI / 2.0)
	_r(0, 0, span, run, "60484a")
	for y in range(0, run, 12):
		var shade: String = (["986f5d", "a77a64"] if cool else ["95664d", "a07151"])[y / 12 % 2]
		_r(1, y + 1, span - 2, mini(10, run - y - 1), shade)
		_r(3, y + 2, span - 6, 1, "b58c70")
		var joint := span / 3 if y % 24 else span * 2 / 3
		_r(joint, y + 1, 2, mini(10, run - y - 1), "765550")
	var sill := run / 2 - 8
	_r(0, sill, span, 21, "48545a" if cool else "73574e")
	_r(1, sill + 1, span - 2, 14, "9fafa6" if cool else "c09c7c")
	_r(3, sill + 2, span - 6, 2, "ced2b9" if cool else "e0c09a")
	_r(span * 2 / 3, sill + 2, 2, 12, "82918c" if cool else "a9866e")
	_r(1, sill + 15, span - 2, 3, "748388" if cool else "997866")
	if cool:
		for y in range(sill + 21, run, 16):
			_r(1, y, span - 2, mini(15, run - y), "849e9d")
			_r(2, y, span - 4, 2, "b2c0b1")
			var offset := 11 if y % 32 < 16 else 26
			for joint in range(offset, span - 2, 36):
				_r(joint, y, 2, mini(15, run - y), "647e80")
	for x in [0, span - 6]:
		_r(x, 0, 6, run, "554248")
		_r(x + 1, 0, 2, run, "957361")
	# Stepped shadows follow the jamb, leaving most of the walking surface exposed.
	for i in 3:
		draw_rect(Rect2(6 + i * 2, 1, 2, run - 3 - i * 5), Color(0.1, 0.09, 0.16, 0.22 - 0.05 * i))

func _entry_steps(w: int, h: int) -> void:
	_r(0, 0, w, h, "483e48")
	_r(2, 0, w - 4, h - 40, "94775f")
	for x in range(12, w, 16):
		_r(x, 0, 2, h - 40, "71564c")
	# Two dressed-stone treads and the shadow under each nosing.
	for y in [h - 42, h - 21]:
		_r(0, y, w, 14, "9b9190")
		_r(1, y + 1, w - 2, 2, "c2b5a0")
		_r(w / 2 + (10 if y == h - 42 else -10), y + 2, 2, 10, "7c7377")
		_r(0, y + 13, w, 3, "cab89e")
		_r(1, y + 16, w - 2, 4, "655b64")
	# The dressed landing meets the floor directly.
