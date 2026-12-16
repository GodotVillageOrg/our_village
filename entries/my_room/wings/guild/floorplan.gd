extends RefCounted
## The same plan drives the drawing order, footprints, navigation and interaction.
## A grid cell is 48 px. Positive Y is toward the front edge of the cutaway.
const TILE := 48
const SIZE := Vector2i(18, 8)
const VIEW := Rect2(-48, -116, 960, 540)
const TABLE := Rect2i(3, 4, 2, 2)
const BAR := Rect2i(9, 3, 7, 1)
const RETURN := Rect2i(15, 4, 1, 1)
const BODIES := {
	"fern": Rect2i(0, 0, 1, 1),
	"record": Rect2i(1, 0, 2, 1),
	"cabinet": Rect2i(10, 0, 6, 1),
	"casks": Rect2i(16, 0, 2, 1),
	"letter": TABLE,
	"bar": BAR,
	"return_bar": RETURN,
	"supplies": Rect2i(16, 7, 2, 1),
	"seat_window": Rect2i(2, 4, 1, 1),
	"seat_table": Rect2i(5, 4, 1, 1),
	"seat_left": Rect2i(10, 4, 1, 1),
	"seat": Rect2i(12, 4, 1, 1),
	"seat_end": Rect2i(14, 4, 1, 1)
}
const SEATS := {
	"seat_window": CharacterSheet.DIR_RIGHT, "seat_table": CharacterSheet.DIR_LEFT,
	"seat_left": CharacterSheet.DIR_RIGHT, "seat": CharacterSheet.DIR_LEFT,
	"seat_end": CharacterSheet.DIR_LEFT
}
const LABELS := {
	"record": "听留声机", "letter": "在桌边打听消息", "notices": "读公会公告",
	"counter": "按铃找弥露", "register": "询问公会登记",
	"seat_window": "在窗边坐下", "seat_table": "在桌边坐下",
	"seat_left": "在吧台左侧坐下", "seat": "在吧台坐下", "seat_end": "在吧台右侧坐下"
}
const BELL_X := 456
const BOOK_X := 648
const NOTICE_X := 360


static func floor_box(id: String) -> Rect2:
	var cells: Rect2i = BODIES[id]
	return Rect2(cells.position * TILE, cells.size * TILE)


static func solid(id: String) -> Rect2:
	var area := floor_box(id)
	if SEATS.has(id):
		return area.grow(-7)
	return area


static func anchor(id: String) -> Vector2:
	match id:
		"counter": return Vector2(BELL_X, BAR.position.y*TILE+24)
		"register": return Vector2(BOOK_X, BAR.position.y*TILE+24)
		"notices": return Vector2(NOTICE_X, 0)
		_: return floor_box(id).get_center()


static func stool_top(id: String) -> Vector2:
	return anchor(id) + Vector2(0, -16)


static func sort_point(id: String) -> Vector2:
	var rect := solid(id)
	return Vector2(rect.get_center().x,rect.end.y)


static func detector(id: String) -> Rect2:
	# TalkArea is centred 80 px north of the feet when looking up and on
	# the feet when looking down. Both sides must reach the same object.
	var point := anchor(id)
	var offset := Vector2(0, -32)
	var size := Vector2(36, 30)
	match id:
		"letter":
			size = Vector2(76, 62)
		"record":
			size = Vector2(68, 24)
		"notices":
			offset.y = -31
			size = Vector2(62, 30)
		_:
			if SEATS.has(id):
				offset.y = -26
				size = Vector2(22, 18)
	return Rect2(point + offset - size*0.5, size)


static func reachable(id: String, feet: Vector2, side: bool) -> bool:
	var d:=feet-anchor(id)
	# Keep the full gap between stools available to the bell and the ledger.
	if id in ["seat_left","seat","seat_end"] and feet.y<200:
		return false
	return d.length()<=64.0 and (side or absf(d.x)<=30.0)
