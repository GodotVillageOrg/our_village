@tool
extends "res://entries/my_room/scripts/expedition/pixels.gd"
## The glass is 32 by 21 native pixels. All screen coordinates are local to it.

enum Face { BOOT, EYES, GREET, TALK, CAUGHT, HEART, PAD, PADDLE, TRAIL, STATIC, BATTERY, SLEEP, YAWN }

const CYAN := "50f8ff"
const WHITE := "d7ffff"
const PINK := "ff8192"
const EDGE := "162039"
const MARKS := {
	"heart": ["01100110", "12211221", "12222221", "01222210", "00122100", "00011000"],
	"pad": ["0111111110", "1111111111", "1121111311", "1222113111", "1121111111", "1100000011"],
	"zzz": ["111", "001", "010", "100", "111"],
}

var face := Face.EYES
var clock := 0.0
var phase := 0.0
var blink := false
var gaze := 0
var light := 1.0


# Stepped corners keep the rim sharp at the game's native scale.
func bevel(x: int, y: int, w: int, h: int, cut: int, color: String) -> void:
	rect(x, y + cut, w, h - cut * 2, color)
	for row in cut:
		var inset := cut - row
		rect(x + inset, y + row, w - 2 * inset, 1, color)
		rect(x + inset, y + h - 1 - row, w - 2 * inset, 1, color)


func _mark(key: String, x: int, y: int, scale_px: int, palette: Array) -> void:
	for line: String in MARKS[key]:
		for col in line.length():
			var pen := int(line[col])
			if pen:
				rect(x + col * scale_px, y, scale_px, scale_px, palette[pen - 1])
		y += scale_px


func _eyes() -> void:
	for side: int in [-1, 1]:
		var x := side * 6 + gaze
		glow(x, 0, 9, 10, Color("17d5ff66"))
		if face == Face.CAUGHT:
			bevel(x - 3, -5, 6, 10, 1, WHITE)
			rect(x - 1, -2, 2, 4, "0879a6")
		elif blink or face == Face.YAWN:
			rect(x - 3, 0, 6, 2, CYAN)
		elif face in [Face.GREET, Face.TALK]:
			rect(x - 2, -4, 4, 2, WHITE)
			for i: int in [-1, 1]:
				rect(x + 2*i - 1, -3, 2, 2, CYAN)
				rect(x + 3*i - 1, -1, 2, 2, CYAN)
			rect(x - 2, 3, 4, 1, PINK)
		else:
			bevel(x - 3, -5, 6, 10, 1, "0b83b1")
			rect(x - 2, -5, 4, 9, CYAN)
			rect(x - 2, -4, 3, 6, WHITE)
	if face == Face.TALK:
		var gap := 1 + roundi(1.5 + 1.5 * sin(clock * 15.0))
		rect(-3, 3, 1, 2, CYAN)
		rect(2, 3, 1, 2, CYAN)
		bevel(-2, 4, 4, gap, 1 if gap > 2 else 0, WHITE)
	elif face == Face.YAWN:
		bevel(-2, 4, 4, 4, 1, CYAN)
		rect(-1, 5, 2, 2, "102544")


# Two screensavers. They never capture movement or interaction input.
func _paddle() -> void:
	for y in range(-8, 10, 4):
		rect(0, y, 1, 2, "39638c")
	var t := phase * 1.54
	for side in 2:
		var catch_time := 2.0 * roundf((t - side) * 0.5) + side
		var aim := 6.0 * sin(catch_time * 2.25 + 0.4)
		rect(-14 + 26*side, aim - 3, 2, 7, CYAN if side == 0 else PINK)
	for i in range(3, -1, -1):
		var u := t - i * 0.042
		var x := -11 + pingpong(u, 1.0) * 22
		var y := 6.0 * sin(u * 2.25 + 0.4)
		rect(x - 1, y - 1, 2, 2, [WHITE, CYAN, "228daa", "205077"][i])


func _trail() -> void:
	# A little pulse chases a star along a closed, right-angled circuit.
	const WAY := [Vector2i(-12,-6), Vector2i(0,-6), Vector2i(0,0),
		Vector2i(6,0), Vector2i(6,-6), Vector2i(12,-6), Vector2i(12,6),
		Vector2i(-12,6), Vector2i(-12,-6)]
	var head := int(phase * 10.0)
	for i in range(9, -2, -1):
		var offset := posmod(head - i if i >= 0 else (head / 7 + 1) * 7, 28) * 3
		var at: Vector2i = WAY[0]
		for j in range(1, WAY.size()):
			var delta: Vector2i = WAY[j] - at
			var length := absi(delta.x) + absi(delta.y)
			if offset < length:
				at += delta.sign() * offset
				break
			offset -= length
			at = WAY[j]
		if i < 0:
			rect(at.x - 2, at.y, 5, 1, PINK)
			rect(at.x, at.y - 2, 1, 5, "ffd890")
		else:
			var width := 3 if i == 0 else 2
			rect(at.x - 1, at.y - 1, width, width, WHITE if i == 0 else (CYAN if i < 6 else "1a8fc1"))


func _phosphor() -> void:
	match face:
		Face.BOOT:
			var stretch := clampf(phase / 0.26, 0, 1)
			rect(-14 * stretch, 0, 28 * stretch, 1, WHITE)
			if phase > 0.26:
				var h := mini(7, int((phase - 0.26) * 36))
				rect(-13, -h, 26, h * 2, "2ee4ff33")
				rect(-12, 0, clampf((phase - 0.26) * 42, 0, 24), 2, CYAN)
		Face.HEART:
			_mark("heart", -8, -6 + roundi(sin(phase * 6.0)), 2, ["fd6389", "ffabc1"])
			rect(-5, -3, 2, 2, WHITE)
		Face.PAD:
			_mark("pad", -10, -6, 2, [CYAN, "14609f", PINK])
		Face.PADDLE:
			_paddle()
		Face.TRAIL:
			_trail()
		Face.BATTERY:
			bevel(-9, -5, 16, 10, 1, PINK)
			rect(7,-2,2,4,PINK)
			rect(-8,-4,14,8,"152543")
			if fmod(phase, 0.45) < 0.31:
				rect(-7,-3,3,6,"ffb77a")
		Face.SLEEP:
			for x in [-10, 3]:
				rect(x, 2, 6, 1, "5497b9")
			_mark("zzz", 8, -6 - int(fmod(phase * 3, 3)), 1, ["b9e4ee"])
		Face.STATIC:
			_eyes()
			for i in 9:
				var x := posmod(i*23 + int(clock*31), 20) - 13
				rect(x, i*2 - 8, 3 + i%5, 1, CYAN if i%2 else PINK)
		_:
			_eyes()


func glass() -> void:
	bevel(-18,-13,36,26,4,"9a938e")
	bevel(-18,-13,36,25,4,EDGE)
	bevel(-17,-12,34,23,4,"344562")
	bevel(-16,-11,32,21,3,"07132b")
	bevel(-15,-9,30,18,2,"102444")
	bevel(-14,-3,28,11,2,"11315a")
	glow(0, 0, 17, 13, Color(0.0,0.56,0.93,0.12*light))
	_phosphor()
	for y in range(-8, 9, 3):
		rect(-14,y,28,1,"07183129")
	# Curved glass: a hard catchlight and two faint reflected steps.
	rect(-12,-10,8,1,"a7ebff8c")
	rect(-14,-9,3,1,"cdf3ff97")
	rect(-15,-8,2,4,"7be2ff78")
	rect(-13,-7,1,2,"deffffac")
	rect(11,7,3,1,"62b2d97f")
	rect(8,8,4,1,"4279b1")
