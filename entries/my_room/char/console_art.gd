@tool
extends "res://entries/my_room/char/crt_display.gd"
## Piece coordinates are in screen pixels, with the character's feet at (0,0).
const SHELL := "efe7d1"
const TOP := "fff9e4"
const PLASTIC := "c4b6a6"
const SEAM := "817b80"
const SKY := "79c7ff"
const FOLD := "4083c7"
const SHADE := "2d528b"
const ICE := "b6ecff"
const RUBBER := "293253"

var warmth := 0.0
var fire_side := -1
var pulse := 1.0
var stretch := 0.0
var adjust := 0.0
var stride := 0
var foot_phase := -1
var bounce := 0
var sway := 0


func _screw(x: int, y: int) -> void:
	rect(x,y,2,2,SEAM)
	rect(x,y,1,1,TOP)


func _cross(x: int, y: int, unit: int, color: String) -> void:
	rect(x+unit,y,unit,3*unit,color)
	rect(x,y+unit,3*unit,unit,color)


func _beacon(x: int, y: int) -> void:
	rect(x-1,y-1,5,3,SEAM)
	rect(x,y,3,1,"79faac")
	glow(x+1,y,5,3,Color(0.1,1.0,0.61,0.22*pulse))


func _keys() -> void:
	_cross(-13,12,2,SEAM)
	_cross(-13,11,2,EDGE)
	rect(-11,11,2,1,"657591")
	for i in 2:
		var x := 5+i*5
		var y := 14-i
		bevel(x-1,y-2,5,5,1,SEAM)
		rect(x,y-1,3,3,EDGE)
		rect(x,y-1,3,2,"3987e0" if i==0 else "ef515c")
		rect(x,y-1,2,1,"8edfff" if i==0 else "ff9a86")
	_beacon(-4,14)


func _back() -> void:
	# Recessed rear housing, vent louvers, AV sockets and power switch.
	bevel(-17,-12,34,26,3,SEAM)
	bevel(-16,-11,32,23,2,"d0c5b4")
	bevel(-15,-10,30,20,2,SHELL)
	rect(-12,-10,24,1,TOP)
	for i in 3:
		rect(-10,-7+3*i,20,2,SEAM)
		rect(-10,-7+3*i,19,1,"443f50")
		rect(-10,-5+3*i,20,1,TOP)
	rect(-12,5,24,7,SEAM)
	rect(-11,6,22,5,RUBBER)
	for i in 3:
		rect(-10+i*4,7,3,3,["f2bb58",TOP,"ff7772"][i])
		rect(-9+i*4,8,1,1,EDGE)
	rect(4,7,6,3,EDGE)
	rect(6,7,3,1,PLASTIC)
	for x in [-14,12]:
		_screw(x,-9)
		_screw(x,2)
	_beacon(9,15)


func _cup(x: int, y: int, profile: bool) -> void:
	var w := 14 if profile else 8
	var left := x - w/2
	bevel(left,y-9,w,18,2,EDGE)
	bevel(left+1,y-8,w-2,16,2,RUBBER)
	bevel(left+2,y-7,w-4,12,1,"536481")
	rect(left+3,y-7,w-6,1,"a6bbcd")
	var ring := Color("2574a7").lerp(Color("4af8f0"),pulse).to_html(false)
	if profile:
		bevel(x-5,y-5,10,10,2,ring)
		bevel(x-3,y-3,6,6,1,EDGE)
		rect(x-1,y-1,2,2,WHITE)
	else:
		rect(x-1,y-5,2,9,ring)
		rect(x-1,y-5,1,3,WHITE)
	glow(x,y,9,11,Color(0.06,0.87,1.0,0.2*pulse))


func _headphones(back: bool, lift: int) -> void:
	# The padding sits behind the ceramic lip. Each cup can move independently.
	for side: int in [-1,1]:
		var x := 21*side
		rect(x-2,-13,5,15,EDGE)
		rect(x,-13,2,10,"697797")
		rect(x-1,-7,3,4,PLASTIC)
		_cup(x,3-(lift if side==1 else 0),false)
	if not back and lift < 2:
		rect(19,6,2,5,EDGE)
		rect(17,9,3,3,EDGE)
		rect(11,9,7,2,EDGE)
		bevel(8,7,7,5,1,EDGE)
		rect(9,8,5,2,"4b5979")
		rect(9,8,2,1,PINK)


func _band() -> void:
	bevel(-18,-21,36,7,3,EDGE)
	rect(-14,-20,28,2,"50597b")
	rect(-12,-19,23,1,"8294ab")
	rect(-5,-19,10,1,CYAN)
	for side: int in [-1,1]:
		rect(18*side-2,-18,5,6,EDGE)
		rect(19*side-1,-15,3,4,"637398")


func _case(back: bool, lift: int) -> void:
	_band()
	bevel(-22,-18,44,38,5,EDGE)
	bevel(-20,-16,40,35,4,SEAM)
	bevel(-20,-16,40,33,4,PLASTIC)
	bevel(-20,-16,39,32,4,SHELL)
	rect(-16,-16,31,2,TOP)
	rect(-20,-12,1,23,TOP)
	rect(-17,16,33,1,"daceb5")
	rect(18,-12,1,23,"dac9af")
	if back:
		_back()
	else:
		glass()
		_keys()
	_headphones(back,lift)


func _profile() -> void:
	# A shallow curved leading edge and a distinctly deeper CRT behind it.
	bevel(-21,-13,31,28,4,EDGE)
	bevel(-19,-11,26,25,3,SEAM)
	bevel(-19,-11,26,22,3,PLASTIC)
	rect(-18,-9,22,3,SHELL)
	for i in 3:
		rect(-18+i*3,-3,2,8,"605769")
		rect(-18+i*3,-3,1,7,"534859")
		rect(-16+i*3,-3,1,8,SHELL)
	_screw(-17,-7)
	_screw(-17,8)
	bevel(-10,-17,29,36,4,EDGE)
	bevel(-8,-15,26,32,3,PLASTIC)
	bevel(-7,-15,24,30,3,SHELL)
	rect(-5,-15,19,2,TOP)
	rect(8,-13,1,26,PLASTIC)
	rect(9,-13,1,26,TOP)
	for i in 3:
		rect(4,-5+i*3,3,1,SEAM)
	bevel(11,-18,11,38,3,EDGE)
	bevel(12,-16,9,34,2,PLASTIC)
	rect(13,-15,7,30,SHELL)
	rect(14,-15,5,2,TOP)
	bevel(16,-12,7,24,2,EDGE)
	rect(17,-10,5,20,"143754")
	rect(19,-8,3,14,"1b5979")
	rect(19,-5,2,8,CYAN if not blink else "24577e")
	rect(20,-4,1,6,WHITE if not blink else "265e87")
	rect(16,13,3,2,"f25460")
	rect(17,13,2,1,"ffb2a0")
	# Headband and boom, in profile.
	bevel(-8,-21,13,6,2,EDGE)
	rect(-6,-20,9,1,"7682a2")
	rect(-8,-17,8,15,EDGE)
	rect(-7,-17,5,12,"46587c")
	rect(-6,-17,1,9,"899db4")
	rect(-5,-8,2,5,"b3c8da")
	_cup(-4,3,true)
	rect(0,6,6,2,EDGE)
	rect(5,7,2,3,EDGE)
	rect(6,9,8,2,EDGE)
	bevel(11,7,7,5,1,EDGE)
	rect(12,8,5,2,"5e6984")
	rect(15,8,2,1,PINK)


func _hoodie(side: bool, back: bool) -> void:
	# The waistband meets the shorts on the original animated sheet.
	var w := 11 if side else 14
	bevel(-w,-38,2*w,26,3,EDGE)
	bevel(1-w,-37,2*w-2,23,2,SHADE)
	bevel(2-w,-36,2*w-4,20,3,FOLD)
	bevel(3-w,-34,2*w-6,17,2,SKY)
	rect(3-w,-16,2*w-6,2,"64b0ee")
	rect(4-w,-15,2*w-8,1,ICE)
	for x in range(5-w,w-4,4):
		rect(x,-16,1,2,FOLD)
	if back or side:
		bevel(-w-1,-40,w*2+1,18,5,SHADE)
		bevel(-w,-39,w*2-1,15,4,FOLD)
		bevel(-w,-38,w*2-2,12,4,"9bdeff")
		rect(-w+4,-29,w+1,2,SKY)
		rect(-w+4,-34,w+3,1,ICE)
		rect(-2,-32,1,7,"69b8ec")
		if side:
			rect(8,-32,1,10,TOP)
	else:
		# Zip pocket, two hood cords and a single stitched D-pad.
		bevel(-9,-22,18,6,2,FOLD)
		bevel(-8,-22,16,5,2,"71bdf4")
		rect(-7,-22,14,1,ICE)
		for x in [-9,7]:
			rect(x,-33,2,8,SHADE)
			rect(x,-33,1,7,TOP)
			rect(x,-26,2,2,EDGE)
		_cross(-5,-29,3,"4587bd")
		_cross(-5,-30,3,EDGE)
		rect(-2,-29,1,1,ICE)
		rect(2,-26,1,1,CYAN)
		for x in [-1,1]:
			bevel(8*x-7,-40,14,9,3,SHADE)
			bevel(8*x-6,-39,12,7,2,ICE)
			rect(8*x-4,-34,8,2,SKY)
		glow(0,-34,18,10,Color(0.18,0.95,1,0.46*light))


func _mitten(x: int, y: int) -> void:
	bevel(x-4,y-4,8,8,2,EDGE)
	bevel(x-3,y-3,6,6,1,PLASTIC)
	rect(x-2,y-3,4,4,TOP)
	rect(x-2,y+1,2,1,SEAM)


func _shoe(x: int, heel: int, profile: bool, back: bool, far: bool) -> void:
	var toe := x + 2 if profile else x
	var w := 7 if profile else 6
	var ankle := clampi(x, -8, 8)
	# A dark sock and an off-white rubber sole visibly separate the feet.
	bevel(ankle-4, -13, 8, 10+heel, 1, EDGE)
	rect(ankle-2, -10, 4, 3, "80bed7")
	bevel(toe-w, heel-8, 2*w, 8, 2, EDGE)
	bevel(toe-w+1, heel-7, 2*w-2, 5, 1, "3d5083" if far else FOLD)
	rect(toe-w+2,heel-3,2*w-4,2,PLASTIC if far else TOP)
	if back:
		rect(toe-2,heel-7,4,4,SHADE)
		rect(toe-1,heel-6,2,2,CYAN)
	elif profile:
		rect(toe+2,heel-5,4,2,SHELL)
		rect(toe-4,heel-6,5,1,ICE)
		rect(toe-4,heel-5,2,1,CYAN)
	else:
		rect(toe-3,heel-5,6,2,PLASTIC if far else SHELL)
		rect(toe-2,heel-7,4,1,ICE)
		rect(toe-1,heel-6,2,1,WHITE)


func _step(profile: bool, back: bool) -> void:
	if foot_phase < 0:
		if profile:
			_shoe(-5, -1, true, false, true)
			_shoe(2, 0, true, false, false)
		else:
			_shoe(-8, 0, false, back, false)
			_shoe(8, 0, false, back, false)
		return
	# The original feet alternate every three frames of the six-frame walk.
	if profile:
		var reach: int = [8, 11, 0, -8, -11, 0][foot_phase]
		var lift: int = [0, -1, 0, -3, -5, -2][foot_phase]
		_shoe(-reach, -5-lift, true, false, true)
		_shoe(reach, lift, true, false, false)
	else:
		var lead := (1 if foot_phase < 3 else -1) * (-1 if back else 1)
		var gap := 6 if foot_phase%3 == 1 else 8
		_shoe(-lead*gap, -5, false, back, true)
		_shoe(lead*gap, 0, false, back, false)


func _sleeve(x: int, y: int, swing: int) -> void:
	bevel(x-5,y,11,15,3,EDGE)
	bevel(x-4,y+1,9,13,2,FOLD)
	bevel(x-4,y+2,8,9,2,SKY)
	rect(x-3,y+3,2,6,ICE)
	var hand := x+swing
	_mitten(hand,y+16)
	bevel(hand-5,y+7,11,8,2,SHADE)
	bevel(hand-4,y+7,9,6,2,SKY)
	rect(hand-3,y+11,7,2,FOLD)
	rect(hand-2,y+11,2,1,ICE)


func _raise_arm(side: int, amount: float) -> void:
	var x := side * (16 + roundi(12*amount))
	var y := -17 - roundi(34*amount)
	var elbow := Vector2i(side * (18+roundi(11*amount)), -24-roundi(10*amount))
	var shoulder := Vector2i(13*side,-32)
	for layer in 3:
		var r := 6-layer
		var color: String = [EDGE,FOLD,SKY][layer]
		for part in 2:
			var start := shoulder if part==0 else elbow
			var end := elbow if part==0 else Vector2i(x,y)
			for i in 6:
				var v := Vector2(start).lerp(Vector2(end),float(i)/5).round()
				bevel(int(v.x)-r,int(v.y)-r-layer/2,r*2,r*2,2,color)
	rect(elbow.x-3,elbow.y-3,5,1,ICE)
	rect(x-4,y+3,8,2,SHADE)
	if adjust == 0.0:
		_mitten(x,y)


func draw_resident(dir: int) -> void:
	var side := dir in [CharacterSheet.DIR_RIGHT,CharacterSheet.DIR_LEFT]
	var back := dir == CharacterSheet.DIR_UP
	var flip := -1 if dir == CharacterSheet.DIR_LEFT else 1
	oval(0,0,17,3,"11152f48",1)
	draw_set_transform(Vector2.ZERO,0,Vector2(flip,1))
	_step(side,back)
	draw_set_transform(Vector2(sway,bounce),0,Vector2(flip,1))
	_hoodie(side,back)
	if side:
		_sleeve(-2+stride,-33,stride)
	else:
		for sign_x: int in [-1,1]:
			var lift := maxf(stretch,adjust if sign_x==1 else 0.0)
			if lift > 0.05:
				_raise_arm(sign_x,lift)
			else:
				_sleeve(14*sign_x,-33+sign_x*stride,sign_x)
	var head_y := -56+bounce-roundi(3*stretch)+roundi(2*adjust)
	var origin := Vector2(sway,head_y)
	draw_set_transform(origin,0,Vector2(flip,1))
	if side:
		_profile()
	else:
		_case(back,roundi(3*adjust))
	if warmth > 0.01:
		var fire_x := fire_side*flip
		glow(fire_x*16,12,18,24,Color(1.0,0.46,0.13,0.39*warmth))
		rect(18*fire_x, -9,1,17,Color(1.0,0.78,0.44,0.78*warmth).to_html())
		rect(-12,17,25,1,Color(1.0,0.62,0.26,0.68*warmth).to_html())
	# During adjustment only the near hand passes in front of the ear cup.
	# Its wrist must track the sleeve throughout the reach and release.
	if adjust>0.05 and not side:
		draw_set_transform(Vector2(sway,bounce),0,Vector2.ONE)
		_mitten(16+roundi(12*adjust),-17-roundi(34*adjust))
	draw_set_transform(Vector2.ZERO)
