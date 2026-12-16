@tool
extends StaticBody2D
## 墙面与「碰撞」共用一个矩形。调整子节点的矩形尺寸会同时改变墙面。

enum Profile { BACK, SIDE, FRONT, LOW }
@export_enum("背墙", "侧墙", "前景矮墙", "低隔墙") var profile := 0:
	set(value):
		profile = value
		queue_redraw()
@export_enum("灰泥", "营地松木", "餐厅护墙板", "茶室釉砖", "厨房木板") var finish := 0:
	set(value):
		finish = value
		queue_redraw()
## One continuous bearing wall can have different interior linings in adjacent rooms.
@export var finish_changes: Dictionary[int, int] = {}:
	set(value):
		finish_changes = value
		queue_redraw()
## 侧墙的竖直侧面朝左，用于房间东边的墙段。
@export var inner_face_left := false:
	set(value):
		inner_face_left = value
		queue_redraw()
@export_flags("左端转角", "右端转角") var corners := 0:
	set(value):
		corners = value
		queue_redraw()
## 横墙两端各可让出一格给贯通的纵墙。侧面朝向与相邻纵墙一致。
@export_flags("左端纵墙贯通", "右端纵墙贯通") var side_runs := 0:
	set(value):
		side_runs = value
		queue_redraw()
## 仅封住面向门洞的纵墙断面，通长木料在交界处不加端帽。
@export_flags("北端临门", "南端临门") var door_ends := 0:
	set(value):
		door_ends = value
		queue_redraw()

const WALL_WIDTH := 48
const INK := Color("#252332")
const RECESS := Color("#3d3038")
const WALNUT := Color("#61454a")
const END_GRAIN := Color("#785753")
const CAP := Color("#835f55")
const CAP_LIGHT := Color("#ab8569")
const EDGE := Color("#c69f79")
const SHADE := Color("#40323d")
const PIN := Color("#be976e")
const PLASTER := Color("#bda58c")

var _bounds := Rect2()

func _ready() -> void:
	_read_bounds()
	set_process(Engine.is_editor_hint())

func _process(_delta: float) -> void:
	# Includes moving the collision locally or making its shape unique in the Inspector.
	_read_bounds()

func _read_bounds() -> void:
	var collider := get_node_or_null("碰撞") as CollisionShape2D
	if not collider or not collider.shape is RectangleShape2D:
		return
	var size := (collider.shape as RectangleShape2D).size
	var bounds := Rect2((collider.position - size / 2).round(), size.round())
	if _bounds != bounds:
		_bounds = bounds
		queue_redraw()

func _r(x: int, y: int, w: int, h: int, c: Color) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(x, y, w, h), c)

func _draw() -> void:
	var w := int(_bounds.size.x)
	var h := int(_bounds.size.y)
	if w < 4 or h < 4:
		return
	if profile == Profile.SIDE:
		_side(w, h, _bounds.position, inner_face_left)
		return
	# Divide the footprint once. The skirting and wall panels stop at the inside face.
	var turns := corners if profile == Profile.BACK else 0
	var runs := turns | side_runs
	var left := WALL_WIDTH if runs & 1 else 0
	var right := WALL_WIDTH if runs & 2 else 0
	if w - left - right < 16:
		left = 0
		right = 0
		turns = 0
	for end: int in [1, 2]:
		if (left if end == 1 else right) == 0:
			continue
		var turn := (turns & end) != 0
		var rise := mini(18, h / 3) if turn else 0
		var origin := _bounds.position + Vector2(0 if end == 1 else w - WALL_WIDTH, rise)
		_side(WALL_WIDTH, h - rise, origin, end == 2 if turn else inner_face_left, false)
	draw_set_transform(_bounds.position + Vector2(left, 0))
	var run := w - left - right
	match profile:
		Profile.LOW:
			_front(run, h)
		Profile.FRONT:
			_front(run, mini(h, 43))
		_:
			_back(run, h, left)
			if turns:
				var depth := mini(18, h / 3)
				for end: int in [1, 2]:
					if turns & end:
						var origin := _bounds.position + Vector2(0 if end == 1 else w, 0)
						draw_set_transform(origin, 0, Vector2(1 if end == 1 else -1, 1))
						_turn(depth)

func _turn(depth: int) -> void:
	# A mitre connects the 18 px north cap to the 30 px side rail.
	_r(0, 0, WALL_WIDTH + 2, depth, INK)
	for y in range(2, depth):
		var seam := 2 + (y - 2) * 28 / (depth - 2)
		_r(2, y, seam - 2, 1, CAP)
		_r(3, y, mini(2, seam - 3), 1, CAP_LIGHT)
		_r(seam, y, 1, 1, RECESS)
		if y < depth - 1:
			var shade := CAP_LIGHT if y < 4 else (EDGE if y >= depth - 3 else CAP)
			_r(seam + 1, y, WALL_WIDTH + 1 - seam, 1, shade)

func _top(w: int, depth: int) -> void:
	_r(0, 0, w, depth, INK)
	_r(2, 2, w - 4, depth - 4, CAP)
	_r(4, 2, w - 8, 2, CAP_LIGHT)
	_r(3, 5, w - 6, 1, Color("#94705c"))
	# Short, interrupted grain keeps long runs quiet at gameplay scale.
	for x in range(12, w - 18, 43):
		var y := 7 + (x * 3 % maxi(2, depth - 10))
		_r(x, y, mini(w - x - 4, 8 + x % 19), 1, Color("#725451"))
		_r(x + 3, y + 1, 6, 1, Color("#98715d"))
	for x in range(94, w - 16, 144):
		for n in range(0, depth - 4, 2):
			_r(x + n / 2, n + 2, 2, 2, END_GRAIN)
	_r(2, depth - 3, w - 4, 2, EDGE)

func _diamond(cx: int, cy: int, radius: int, color: Color) -> void:
	for y in range(-radius, radius + 1):
		var dx := radius - absi(y)
		_r(cx - dx, cy + y, 1, 1, color)
		_r(cx + dx, cy + y, 1, 1, color)

func _front(w: int, h: int) -> void:
	# A continuous cut through the wall. Lit oak on top; recessed panels below.
	h = maxi(h, 12)
	var top := mini(15, h / 2)
	_r(0, 0, w, h, INK)
	_r(2, top, w - 4, h - top - 3, SHADE)
	_r(2, top + 2, w - 4, 4, END_GRAIN)
	_r(4, top + 6, w - 8, 2, WALNUT)
	for x in range(6, w - 7, 96):
		var span := mini(90, w - x - 5)
		_r(x, top + 10, span, h - top - 19, RECESS)
		_r(x + 1, top + 11, span - 2, 1, Color("#795752"))
		_r(x + 2, top + 13, span - 4, h - top - 25, Color("#62454a"))
		_r(x + 3, h - 12, span - 7, 2, Color("#4d3943"))
		if span >= 68 and (x - 6) % 288 == 96:
			var cx := x + span / 2
			var cy := top + (h - top) / 2
			_r(x + 8, cy, span / 2 - 17, 1, END_GRAIN)
			_r(cx + 9, cy, span / 2 - 17, 1, END_GRAIN)
			_diamond(cx, cy, 4, CAP_LIGHT)
			_r(cx, cy, 1, 1, PIN)
		elif span >= 32:
			var mid := x + span / 2
			_r(x + 5, top + 15, span / 3, 1, Color("#735050"))
			_r(mid, top + 17, span / 4, 1, Color("#573e44"))
	_r(2, h - 8, w - 4, 3, WALNUT)
	_r(2, h - 5, w - 4, 1, END_GRAIN)
	# Projecting bottom moulding and a stepped undercut ground the foreground edge.
	_r(1, h - 4, w - 2, 2, Color("#59454a"))
	_r(3, h, w - 6, 2, Color("#322b38"))
	_r(5, h + 2, w - 10, 2, Color("#211f2d"))
	_r(7, h + 4, w - 14, 2, Color(0.05, 0.05, 0.09, 0.38))
	_top(w, top)
	# The diagonal joint continues the side rail into the outside corner.
	for i in range(1, top - 2):
		for end in [1, 2]:
			if (corners & end) == 0:
				continue
			var run := 28 - i
			var left := 2 if end == 1 else w - 2 - run
			_r(left, i, run, 1, CAP)
			var seam := left + run - 1 if end == 1 else left
			_r(seam, i, 1, 1, RECESS)
			_r(seam + (1 if end == 1 else -1), i, 1, 1, CAP_LIGHT)
			_r(3 if end == 1 else w - 5, i, 2, 1, CAP_LIGHT)
	for x in [2, w - 16]:
		if (x == 2 and (corners & 1) == 0) or (x != 2 and (corners & 2) == 0):
			_r(x, 2, 14, top - 5, END_GRAIN)
			_r(x + 1, 3, 12, top - 8, CAP)
			_r(x + 3, 5, 8, 1, CAP_LIGHT)
		_r(x + 4, top, 6, h - top - 9, END_GRAIN)
		_r(x + 4, top + 1, 2, h - top - 12, CAP)
	for x in range(46, w - 8, 192):
		_r(x, top + 8, 4, h - top - 17, WALNUT)
		_r(x + 1, top + 9, 2, 2, PIN)

func _back(w: int, h: int, start: int) -> void:
	var top := mini(18, h / 3)
	var foot := mini(13, h / 4)
	var face := maxi(1, h - top - foot)
	_r(0, 0, w, h, INK)
	var plaster := PLASTER if finish == 0 else Color("#6d5050")
	_r(2, top, w - 4, face, plaster)
	_r(2, top, w - 4, 5, Color("#806c67") if finish == 0 else SHADE)
	_r(2, top + 5, w - 4, 3, Color("#aa9180") if finish == 0 else WALNUT)
	if finish == 0 and h >= 70:
		var rail_y := h - foot - 18
		_r(2, rail_y, w - 4, 18, Color("#a38a79"))
		_r(2, rail_y + 1, w - 4, 2, Color("#c1a387"))
		for x in range(30, w - 8, 32):
			_r(x, rail_y + 4, 1, 13, Color("#967c70"))
	for x in range(8, w - 10, 35):
		var y := top + 9 + (x * 7) % maxi(1, face - 14)
		_r(x, y, 3 + x % 8, 1, Color("#b09881") if finish == 0 else Color("#60484b"))
		_r(x + 5, y + 1, 2, 1, Color("#c6ad90") if finish == 0 else END_GRAIN)
	var stops: Array[int] = [0]
	for offset in finish_changes:
		if offset > start and offset < start + w:
			stops.append(offset - start)
	stops.sort()
	stops.append(w)
	var material := finish
	var first := -1
	for offset in finish_changes:
		if offset <= start and offset > first:
			material = finish_changes[offset]
			first = offset
	for i in range(stops.size() - 1):
		var x := stops[i]
		_lining(x, top, stops[i + 1] - x, face, finish_changes.get(start + x, material))
	_r(0, h - foot, w, 2, RECESS)
	_r(2, h - foot + 2, w - 4, foot - 4, WALNUT)
	_r(2, h - foot + 2, w - 4, 2, CAP_LIGHT)
	_r(2, h - 5, w - 4, 2, END_GRAIN)
	# Timber studs belong to the wall face. They stop under the cap and at the plinth.
	var studs: Array[int] = [2]
	for x in range(143 - start, w - 15, 144):
		studs.append(x)
	if w > 27:
		studs.append(w - 12)
	for x in studs:
		_r(x, top, 10, face, RECESS)
		_r(x + 1, top + 1, 6, face - 2, END_GRAIN)
		_r(x + 2, top + 4, 1, face - 8, CAP)
		_r(x + 3, top + 6, 2, 2, PIN)
		if face > 30 and finish == 0:
			for n in range(0, 13):
				var step := (12 - n) / 2 * 2
				var left := maxi(2, x - step)
				var right := mini(w - 2, x + 10 + step)
				_r(left, top + n, mini(x - left, 3), 1, END_GRAIN)
				_r(right - 2, top + n, 2, 1, END_GRAIN)
	_top(w, top)
	_r(1, h, w - 2, 3, Color(0.09, 0.07, 0.12, 0.30))
	_r(3, h + 3, w - 6, 3, Color(0.09, 0.07, 0.12, 0.12))

func _side(w: int, h: int, origin: Vector2, face_left: bool, cast_shadow := true) -> void:
	# A narrower lit top and a shadowed inside face give the cutaway a direction.
	if face_left:
		draw_set_transform(origin + Vector2(w, 0), 0, Vector2(-1, 1))
	else:
		draw_set_transform(origin)
	var lip := maxi(8, w * 5 / 8)
	_r(0, 0, w, h, INK)
	_r(2, 0, lip - 2, h, CAP)
	_r(3, 0, 2, h, CAP_LIGHT)
	_r(lip - 3, 0, 2, h, EDGE)
	_r(lip, 0, w - lip - 2, h, RECESS)
	_r(lip + 2, 0, w - lip - 6, h, WALNUT)
	_r(lip + 3, 0, 2, h, END_GRAIN)
	_r(w - 4, 0, 2, h, Color("#795850"))
	for y in range(11, h - 10, 37):
		var x := 6 + y % maxi(1, lip - 13)
		_r(x, y, 1, 7 + y % 10, Color("#6e5250"))
		_r(x + 1, y + 3, 1, 5, Color("#97725d"))
	for y in range(78, h - lip / 3 - 4, 144):
		for i in range(3, lip - 2, 2):
			_r(i, y + i / 3, 2, 1, END_GRAIN)
		_r(lip, y + lip / 3, w - lip - 2, 3, SHADE)
		_r(lip + 2, y + lip / 3 + 3, w - lip - 6, 1, CAP)
	if cast_shadow:
		_r(w, 1, 3, h - 2, Color(0.09, 0.07, 0.12, 0.20))
	if w >= 24 and h >= 24:
		if door_ends & 1:
			_r(0, 0, w, 6, INK)
			_r(2, 2, w - 4, 4, END_GRAIN)
			_r(3, 2, w - 6, 2, CAP_LIGHT)
		if door_ends & 2:
			# The near end reveals a short vertical face, entirely inside the wall.
			_r(0, h - 19, w, 19, INK)
			_r(2, h - 18, w - 4, 5, CAP)
			_r(3, h - 17, w - 6, 2, EDGE)
			_r(2, h - 12, w - 4, 10, RECESS)
			_r(4, h - 11, w - 8, 7, WALNUT)
			_r(5, h - 11, w - 10, 2, END_GRAIN)
			for x in [7, w - 9]:
				_r(x, h - 9, 2, 2, PIN)

func _lining(x: int, y: int, w: int, h: int, material: int) -> void:
	if material == 0:
		return
	if material == 3:
		_r(x, y, w, h, Color("#707e79"))
		for row in range(0, h, 14):
			var stagger := 12 if row % 28 != 0 else 0
			for start in range(-stagger, w, 26):
				var left := maxi(0, start)
				var width := mini(start + 26, w) - left
				var high := mini(13, h - row)
				_r(x + left + 1, y + row, width - 2, high, Color("#99aba0") if (start + row) % 3 else Color("#a4b2a3"))
				_r(x + left + 2, y + row + 1, width - 4, 2, Color("#bac2af"))
		_r(x, y + h - 6, w, 3, Color("#526f6a"))
		return
	var shades: Array = ["765448", "91694e", "805b49"] if material == 4 else ["694747", "78514b", "624448"]
	if material == 2:
		_r(x, y, w, h, Color("#a47e68"))
		_r(x, y + 2, w, 4, Color("#8e695e"))
		y += h / 2
		h -= h / 2
	for row in range(0, h, 12):
		var high := mini(12, h - row)
		_r(x, y + row, w, high, Color("#49383e"))
		_r(x + 1, y + row + 2, w - 2, high - 3, Color(shades[row / 12 % 3]))
		_r(x + 2, y + row + 2, w - 4, 1, Color("#ab7959"))
		for start in range(18 + row % 20, w - 12, 94):
			_r(x + start, y + row + 6, mini(20, w - start - 2), 1, Color("#64484a"))
	if material == 2:
		_r(x, y, w, 4, Color("#c69d70"))
