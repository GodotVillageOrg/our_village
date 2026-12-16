extends "res://entries/my_room/wings/exhibit.gd"
## B2·失重八音盒。井缘 E → 右 → 空格，跟箱穿蓝门；E 提箱，面南再 E 压盘。
## 南屋 E，右移一档，空格调准，E 停播。北架 E 收回。门与角色脚点均为房内坐标。
## 参考初代 04 号的单井、单盘和玻璃分区；两面选位、音簧与调音规则是本屋创作。
## https://theportalwiki.com/wiki/Portal_Test_Chamber_04
## https://i1.theportalwiki.net/img/d/d6/Portal_chamber04_02.png
const ROOM_EDITION := 3
const INK := "182637"
const ICE := "ddf8ff"
const CYAN := "65e6ff"
const AMBER := "ffc062"
const WHITE := "f7ffff"
const MUSIC := [220.0, 329.63, 392.0, 493.88, 440.0, 329.63, 246.94, 293.66]
const WELL := Vector2(168,168)
const ORANGE := Vector2(360,216)
const LANDING := Vector2(360,264)
const PLATE := Vector2(376,312)
const LAB := Rect2(0,0,480,432)
const ROOM := Rect2(0,480,480,192)
enum Cargo { DROP, BELOW, PASSING, LAND, HAND, PLACED }
enum Mode { WALK, GLASS, TUNE }
var cargo := Cargo.DROP
var mode := Mode.WALK
var elapsed := 0.0
var pending := false
var blue := Vector2(120,168)
var right := false
var cooldown := 0.0
var separated := true
var powered := false
var lamp_age := 0.0
var reverse := 0.0
var aim_flash := 0.0
var playing := false
var dial := 0
var tuned_dial := 0
var beat := -1
var countdown := 0.0
var sync_age := 0.0

func use(id: String) -> void:
	if active:
		key(KEY_SPACE)
		return
	match id:
		"main":
			_reset()
		"send":
			if cargo == Cargo.DROP:
				note("供料筒正在落箱。")
			elif cargo == Cargo.PASSING:
				note("让开橙门前的白框，方箱才能出来。")
			elif cargo == Cargo.BELOW:
				begin()
				mode = Mode.GLASS
				right = blue == WELL
				sound("glass", 530)
				_glass_hint()
			else:
				note("同一只方箱已出井。北墙扳手可收回重放。")
				aim_flash = 0.7
		"pickup":
			_lift()
		"music":
			if playing:
				_hush()
				sound("wood", 220)
				note("音簧停下了。再按 E 可以重调。")
			elif cargo != Cargo.PLACED:
				reverse = 1.3
				sound("metal", 164, 0.35)
				note("音簧只响了一下。沿灯线往北找红盘，用方箱把它压住。")
			else:
				begin()
				mode = Mode.TUNE
				dial = tuned_dial
				_preview_pitch()

func _glass_hint() -> void:
	note("← → 移动蓝门　观察哪一面托着箱底　空格打开　Esc 退回",0.0)

func key(code: Key) -> void:
	var dx := 0
	if code in [KEY_LEFT, KEY_A]:
		dx = -1
	elif code in [KEY_RIGHT, KEY_D]:
		dx = 1
	var confirm := code in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]
	if mode == Mode.GLASS:
		if dx != 0:
			right = dx > 0
			sound("glass", 784 if right else 510)
			_glass_hint()
		elif confirm:
			blue = WELL if right else Vector2(120,168)
			mode = Mode.WALK
			finish()
			if not right:
				sound("glass", 196, 0.42)
				note("井底只有回声。可空手试穿，再到井边按 E 重新选面。")
			else:
				cargo = Cargo.PASSING
				elapsed = 0
				sound("wind", 335, 0.46)
				note("选中了箱底！看橙门下的白框。")
		else:
			_glass_hint()
	elif mode == Mode.TUNE:
		if dx != 0:
			dial = clampi(dial+dx,0,2)
			_preview_pitch()
		elif confirm and dial == 1:
			tuned_dial = dial
			mode = Mode.WALK
			finish()
			playing = true
			beat = -1
			countdown = 0
			note("两道刻线都亮了。八音盒开始演奏，按 E 停下。")
		else:
			_preview_pitch()

func _preview_pitch() -> void:
	sync_age = 0
	var hint: String = ["低了一档，只剩单音。","双峰对齐。","高了一档，节拍断开了。"][dial]
	sound("bell", [220.0,440.0,659.25][dial],0.28)
	note(hint + "　← → 调音　空格确认　Esc 收手",0.0)

func cancel() -> void:
	mode = Mode.WALK
	dial = tuned_dial
	sound("wood", 270)

func _lift() -> void:
	# Both lifting and placing require the visitor's feet at the white mark.
	if to_local(player.global_position).distance_to(LANDING) > 41:
		aim_flash = 1.3
		sound("wood",145)
		note("先走到橙门和红盘之间的白框里，再按 E。")
		return
	if cargo == Cargo.HAND:
		var facing := player.get_node("TalkArea/CollisionShape2D") as CollisionShape2D
		if facing.position.y < -1:
			aim_flash = 1.3
			sound("wood", 145)
			note("站在白框内，朝下轻点一步，再按 E 把方箱放上红盘。")
			return
		cargo = Cargo.PLACED
		sound("metal", 270)
		note("电路接通。沿灯线穿过南门，去八音盒前按 E。",4)
	elif cargo == Cargo.LAND or cargo == Cargo.PLACED:
		cargo = Cargo.HAND
		sound("metal", 580)
		aim_flash = 1.0
		note("已提起方箱。站在白框面朝下，再按 E 安放。")
	elif cargo == Cargo.PASSING:
		note("请走出白框，给方箱留一个落点。")
	else:
		sound("wood", 166)
		note("方箱藏在西侧玻璃井下。先去井的北边按 E。")

func _hush() -> void:
	playing = false
	beat = -1
	if is_instance_valid(_track):
		_track.stop()

func _reset() -> void:
	_hush()
	cargo = Cargo.DROP
	blue = Vector2(120,168)
	right = false
	pending = false
	elapsed = 0
	reverse = 0
	aim_flash = 0
	cooldown = 0.4
	lamp_age = 0
	powered = false
	sound("metal", 248)
	note("已收回方箱。西侧井盖复位，等箱落下再选面。")

func _occupied(at: Vector2) -> bool:
	# Bodies only; the area used to interact at the exit must never obstruct travel.
	var box := RectangleShape2D.new()
	box.size = Vector2(28,18)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = box
	query.transform = Transform2D(0.0,to_global(at)+Vector2(0,-9))
	query.collision_mask = 7
	return not get_world_2d().direct_space_state.intersect_shape(query,1).is_empty()

func _physics_process(dt: float) -> void:
	if not is_instance_valid(player):
		return
	var feet := to_local(player.global_position)
	if cargo == Cargo.DROP and LAB.has_point(feet):
		elapsed += dt
		if elapsed >= 0.6:
			cargo = Cargo.BELOW
			sound("metal",180)
			note("筒里掉下一只方箱。去玻璃井北侧按 E。")
	if cargo == Cargo.PASSING:
		elapsed += dt
		if elapsed >= 0.42 and _occupied(LANDING):
			elapsed = 0.42
			if not pending:
				note("白框被挡住了，挪开后方箱会继续穿门。")
			pending = true
		elif elapsed >= 1.04:
			cargo = Cargo.LAND
			pending = false
			sound("metal", 347)
			if LAB.has_point(feet):
				note("跟着方箱走进蓝门，到橙门前按 E 提起它。",4)
	cooldown = maxf(0,cooldown-dt)
	var from_blue := ((feet-blue)/Vector2(21,17)).length_squared()<1.0
	var from_amber := ((feet-ORANGE)/Vector2(24,18)).length_squared()<1.0
	if not from_blue and not from_amber:
		separated = true
	elif separated and cooldown<=0 and not GameShell.is_busy() and cargo not in [Cargo.DROP,Cargo.PASSING]:
		var dest := LANDING if from_blue else blue-Vector2(0,48)
		separated = false
		cooldown = 0.32
		if not _occupied(dest):
			player.global_position = to_global(dest)
			sound("glass", 730 if from_blue else 380)
		else:
			note("门外有人，退开一步再试。")
	if not LAB.has_point(feet) and cargo == Cargo.HAND:
		cargo = Cargo.LAND
		aim_flash = 0
		note("方箱已退回橙门前的白框。")
	var down := cargo == Cargo.PLACED or ((feet-PLATE)/Vector2(36,18)).length_squared() < 1.0
	if down != powered:
		powered = down
		lamp_age = 0
		if LAB.has_point(feet):
			sound("metal",490 if down else 190)
			if down and cargo != Cargo.PLACED:
				note("脚踩只能短暂接通。方箱能把压盘留在低处。")
	if not ROOM.has_point(feet) or not powered:
		if playing:
			_hush()
		if mode == Mode.TUNE:
			cancel()
			finish()

func tick(dt: float) -> void:
	if is_instance_valid(player):
		var at := to_local(player.global_position)
		ambience("hum",clampf((258.0-at.distance_to(Vector2(240,197)))/480.0,0.0,0.33) if LAB.has_point(at) else 0.0)
	lamp_age += dt
	aim_flash = maxf(0,aim_flash-dt)
	reverse = maxf(0,reverse-dt)
	if mode == Mode.TUNE:
		sync_age += dt
		if dial==2 and sync_age-dt < 0.27 and sync_age>=0.27:
			sound("bell",329.63,0.10)
	if playing:
		countdown -= dt
		if countdown <= 0:
			beat = (beat+1)%MUSIC.size()
			countdown = 0.31 if beat!=7 else 0.66
			tone(MUSIC[beat],0.29)

func paint() -> void:
	_chamber()
	_listening_room()
	_wiring()
	_glass_well()
	_hatch()
	_pressure(376,312)
	for d: int in [-1,1]:
		for j: int in [-1,1]:
			var x := 360 + d*20
			var y := 264 + j*18
			l(x,y,x-d*9,y,WHITE,3)
			l(x,y,x,y-j*8,WHITE,3)
	_gate(360,216,false)
	if cargo == Cargo.PASSING and elapsed>0.42:
		var f := clampf((elapsed-0.42)/0.62,0,1)
		_cube(360,roundi(216+48*f-22*sin(f*PI)),minf(1.0,f*3.0))
	elif cargo == Cargo.LAND:
		_cube(360,264,1.0)
	elif cargo == Cargo.PLACED:
		_cube(376,305,1.0)
	if cargo == Cargo.HAND or aim_flash>0:
		for d: int in [-1,1]:
			l(376,298,376+8*d,288,"913c2e",4)
			l(376,296,376+8*d,286,WHITE,2)

func _glass_well() -> void:
	# Two cells wide, two deep. Lowered mullions, layered reflections and the cut wall
	r(94,142,100,100,INK)
	r(96,144,96,96,"426072")
	r(99,147,90,90,"223946")
	r(101,158,86,78,"101e2a")
	for i in 5:
		r(100+i*3,153+i*4,88-i*6,2,"527083")
		r(100+i*3,153+i*4,2,79-i*8,"456077")
		r(186-i*3,153+i*4,2,79-i*8,"375167")
	for x in [120,168]:
		r(x-17,161,33,54,"547084")
		r(x-16,163,31,49,"324656")
		r(x-12,176,24,2,"9bd3db")
		l(x-6,191,x,185,"92bece",2)
		l(x,185,x+6,191,"92bece",2)
	_gate(int(blue.x),168,true)
	if cargo == Cargo.BELOW:
		_cube(168,169,0.94)
	elif cargo == Cargo.PASSING and elapsed<0.42:
		_cube(168,169,1.0-elapsed/0.42)
	poly([[97,211],[139,146],[151,146],[101,224]],"d5ffff4c")
	poly([[146,234],[186,177],[186,185],[155,234]],"e2ffff31")
	r(96,144,96,2,ICE)
	r(98,235,92,2,"8ec6d4")
	r(142,146,2,89,"e6ffff88")
	r(189,145,2,90,"c2f7ff")
	for i in 6:
		r(102+i*15,239,7,2,"95e7ee")
	r(104,0,13,103,"2a3947")
	r(106,1,7,99,"507688")
	r(111,59,29,7,INK)
	r(111,61,27,2,"a3c6cc")
	r(124,52,48,49,"182538")
	r(126,55,44,43,"6693a8")
	r(130,56,35,37,"365368")
	r(130,56,4,37,"b6e6e6")
	for y in [57,91]:
		r(121,y,54,6,INK)
		r(122,y,52,2,"8cb6c4")
	for d: int in [-1,1]:
		l(148+21*d,95,168+20*d,120,INK,7)
		l(148+21*d,95,168+20*d,120,"94d2d5",3)
	e(168,121,26,9,INK)
	e(168,120,23,6,"86a8b1")
	e(168,121,17,4,"182535")
	if cargo==Cargo.DROP:
		_cube(168,roundi(121+48*pow(minf(1,elapsed/0.6),2)),0.96)
	elif cargo==Cargo.BELOW:
		for d: int in [-1,1]:
			l(168,138,168+8*d,132,"1d5168",3)

func _gate(x:int,y:int,is_blue:bool) -> void:
	var a := 23 if is_blue else 35
	var b := 23 if is_blue else 25
	var rim := "2085df" if is_blue else "f29933"
	var high := CYAN if is_blue else AMBER
	halo(x,y,a*1.75,b*1.82,"008bffb2" if is_blue else "ff851fa7")
	e(x,y,a+1,b+1,rim)
	e(x,y,a-1,b-1,WHITE)
	e(x,y,a-3,b-3,rim)
	e(x,y,a-5,b-5,"192c3f")
	if is_blue:
		# The far landing and the plate are live even before the cube is delivered.
		for d: int in [-1,1]:
			l(x+d*5,y-21,x+d*15,y+12,"6799a1",1)
		r(x-13,y-9,27,1,ICE)
		_pressure(x,y+10,true)
		if cargo==Cargo.LAND or cargo==Cargo.PLACED:
			_cube(x,y+8 if cargo==Cargo.PLACED else y-9,0.38)
	else:
		for j in [-12,0,12]:
			r(x-20,y+j,40,1,"587b8e")
		for j in [-16,-5,6,17]:
			r(x+j,y-10,2,21,"587b8e")
		e(x-10 if blue.x==120 else x,y,11,7,"77dbff")
		e(x-10 if blue.x==120 else x,y,9,5,"283d53")
		if cargo==Cargo.BELOW:
			_cube(x+12,y-2,0.59)
	for j in 14:
		var a1 := t*(1.4 if is_blue else -1.4)+j*2.4
		var spread := 1.0+fmod(t*0.35+j*0.11,0.22)
		r(x+roundi(cos(a1)*a*spread),y+roundi(sin(a1)*b*spread),2,2,WHITE if j%3 else high)
	if cooldown > 0 or (cargo==Cargo.PASSING and absf(elapsed-0.42)<0.13):
		halo(x,y,a*1.5,b*1.4,"e9ffffca")

func _pressure(x:int,y:int,small:=false) -> void:
	var w: int = 13 if small else 35
	var h: int = 7 if small else 18
	var travel := (1 if small else 3) if powered else (3 if small else 9)
	e(x,y+3,w,h,INK)
	e(x,y,w,h,"f1f4f3")
	e(x,y,w-2,h-2,"748594")
	e(x,y,w-4,h-3,INK)
	e(x,y,w-5,h-4,"7f2936")
	e(x,y-travel,w-5,h-4,"ca3733")
	e(x,y-travel-1,w-7,h-5,"f15d51")
	r(x-w/3,y-travel-2,2*w/3,2,"ffc19f")
	if not small:
		for d in [-1,1]:
			r(x+d*(w-3)-2,y-3,4,7,AMBER if powered else CYAN)
		if powered:
			halo(x,y,38,22,"ffae6148")

func _cube(x:int,y:int,s:float) -> void:
	if s<0.12:
		return
	e(x+2,y+15*s,20*s,5*s,"13222daf")
	for j in [0,2]:
		var w: float = (16-j)*s
		var v: float = (12-j)*s
		poly([[x-w,y-v],[x-v,y-w],[x+v,y-w],[x+w,y-v],[x+w,y+v],[x+v,y+w],[x-v,y+w],[x-w,y+v]], INK if j==0 else "829aa6")
	r(x-10*s,y-14*s,20*s,4*s,ICE)
	r(x-11*s,y-8*s,22*s,20*s,"596f7e")
	for dx: int in [-14,7]:
		for dy: int in [-11,5]:
			r(x+dx*s,y+dy*s,7*s,7*s,INK)
			r(x+dx*s,y+dy*s,6*s,5*s,WHITE)
	e(x,y,8*s,8*s,INK)
	e(x,y,6*s,6*s,"e1f3f5")
	e(x,y,4*s,4*s,"387687")
	e(x,y,2*s,2*s,AMBER)

func _hatch() -> void:
	r(314,192,92,41,INK)
	r(316,194,88,36,"45596a")
	for x in [318,393]:
		r(x,196,8,31,"a2b0b7")
		r(x,203,8,6,AMBER)

func _chamber() -> void:
	r(0, -36, 480, 468, "5c6874")
	for y in range(0, 432, 48):
		for x in range(0, 480, 48):
			var dark := (x == 0 or y == 384 or (x == 432 and y not in [144,192]))
			var tint := "b5c3ca" if (x / 48 + y / 48) % 3 else "afbec5"
			r(x + 1, y + 1, 47, 47, "2c3947" if dark else tint)
			r(x + 1, y + 1, 46, 2, "4c5b68" if dark else "dde7eb")
			r(x + 1, y + 3, 2, 43, "3b4958" if dark else "cdd9de")
			if dark:
				for j in range(6, 46, 6):
					r(x + 5, y + j, 38, 2, "222f3a")
			else:
				r(x + 24, y + 1, 1, 47, "8295a075")
				r(x + 1, y + 24, 47, 1, "8295a075")
				r(x + 38, y + 41, 4, 2, "a6b5bf")
	for x in range(0, 480, 48):
		r(x + 1, -36, 46, 34, "94a9b5")
		r(x + 2, -34, 44, 25, "c0d0d4")
		r(x + 2, -8, 44, 5, ICE)
		r(x + 3, 0, 42, 6, "435a6b70")
		halo(x + 24, -3, 38, 16, "c4fcff84")
	r(48,-36,240,40,INK)
	for i in 5:
		var k: int = 52+i*47
		r(k,-33,43,33,"6592a1")
		r(k+1,-32,41,27,"7da3ac")
		r(k+2,-31,37,23,"bbd8de")
		r(k+3,-30,35,3,WHITE)
		poly([[k+2,0],[k+35,0],[k+53,92],[k+10,92]],"f2ffff32")
		r(k+6,-3,32,3,ICE)
	r(304,7,24,37,INK)
	r(306,9,20,33,WHITE)
	label_at(307,24,"04",13,INK)
	r(308,29,16,2,INK)
	r(308,36,3,4,INK)
	r(315,36,9,4,INK)
	for y in [54, 290]:
		r(8, y, 10, 82, "121e28")
		r(10, y + 2, 6, 78, ICE)
		halo(16, y + 40, 44, 84, "75e5ff84")
	r(436, 145, 42, 4, ICE)
	r(436, 235, 42, 4, ICE)

func _wiring() -> void:
	for j in 36:
		var x := 376
		var y := 344 + j * 12
		if j >= 5 and j < 15:
			x = 376 - (j - 5) * 11
			y = 404
		elif j >= 15 and j < 25:
			x = 264
			y = 404 + (j - 15) * 12
		elif j >= 25:
			x = 264 - (j - 25) * 12
			y = 524
		if y >= 432 and y < 480:
			continue
		var on := (powered and lamp_age > j * 0.034) or (reverse>0 and absf(reverse/1.3 - j/35.0)<0.09)
		e(x, y, 5, 5, INK)
		e(x, y, 3, 3, AMBER if on else CYAN)
		if on:
			halo(x, y, 12, 12, "ffc337aa")
			r(x - 1, y - 1, 2, 2, WHITE)

func _listening_room() -> void:
	r(0, 480, 480, 192, "512f31")
	for y in range(480, 672, 16):
		r(1, y + 1, 478, 15, "895545" if y % 32 else "9d694e")
		r(1, y + 1, 478, 2, "bd835a")
		for x in range((y / 16) % 3 * 36, 480, 112):
			r(x, y + 1, 2, 15, "573637")
			r(x + 6, y + 10, mini(32, 472 - x), 2, "62413964")
	r(172, 557, 272, 98, "52343d")
	r(176, 561, 264, 90, "c48c59")
	r(179, 564, 258, 84, "395460")
	for x in range(185, 430, 12):
		r(x, 569, 6, 3, "b98d6b")
		r(x, 640, 6, 3, "b98d6b")
	if cargo == Cargo.PLACED:
		halo(94, 522, 97, 57, "ffac4a73")
	if playing:
		for j in 7:
			var a := fmod(t * 0.8 + j / 7.0, 1.0)
			var x := 132 + 75 * a + 10 * sin(t * 3.0 + j)
			var y := 506 - 50 * a
			e(x, y, 4, 3, "fff1a7")
			r(x + 2, y - 12, 2, 12, "fff1a7")

func item(id: String) -> void:
	match id:
		"projector":
			r(336,-8,96,58,INK)
			r(339,-5,90,40,"dfedf1")
			r(339,35,90,10,"547180")
			r(352,2,37,27,"2d4656")
			l(361,15,372,8,ICE,3)
			l(361,15,372,22,ICE,3)
			r(363,14,15,3,ICE)
			r(376,15,3,10,ICE)
			r(400,2,16,31,INK)
			var y := 16 if cargo==Cargo.DROP else 3
			r(394,y,28,13,"793a2f")
			r(395,y+1,26,8,"fb7241")
			r(397,y+2,21,2,"ffa45d")
		"listen":
			r(239, 573, 146, 49, "17192f77")
			r(242, 561, 140, 47, "3d2933")
			for x in [246, 368]:
				r(x, 596, 10, 26, "54333a")
				r(x, 618, 10, 5, "e3af63")
			for x in range(247, 373, 44):
				r(x, 566, 42, 32, "467581")
				r(x + 2, 567, 38, 3, "8fbbb4")
				r(x + 2, 593, 38, 5, "29515b")
			r(242, 599, 140, 5, "c68d58")
		"music_box":
			r(48, 483, 96, 44, "3c2730")
			r(50, 485, 92, 31, "ac6342")
			r(54, 488, 84, 23, "44333b")
			for j in 8:
				var high := 7 if playing and j == beat else 0
				r(61 + j * 9, 491 - high, 6, 18 + high, AMBER if cargo == Cargo.PLACED else "997262")
			r(50, 518, 92, 4, "dfa86b")
			l(68, 489, 60, 468, INK, 10)
			l(68, 489, 60, 468, "da9037", 6)
			poly([[58, 478], [41, 447], [92, 447], [67, 478]], "bd7339")
			e(66, 454, 28, 11, "ffcb72")
			e(66, 454, 24, 8, "7d4733")
			e(66, 456, 15, 5, "412937")
			var lid := roundi(21.0*(1.0-clampf((lamp_age-0.99)*5,0,1))) if cargo==Cargo.PLACED else 21
			r(52,486,88,lid,"60382d")
			if lid>6:
				r(54,488,84,2,"c48953")
				r(90,485+lid,11,5,"eabb76")
			if reverse>1.0:
				r(122,485+int(4*sin(t*49)),3,11,AMBER)

func front() -> void:
	if cargo==Cargo.HAND and is_instance_valid(player):
		var pos := to_local(player.global_position)
		_cube(clampi(roundi(pos.x)+22,18,461),roundi(pos.y)-24,0.97)
	if mode==Mode.GLASS:
		r(44,255,202,102,INK)
		r(46,257,198,98,"52727e")
		r(48,259,194,94,"152432")
		for i in 2:
			var cx: int = 99+i*90
			r(cx-41,267,82,54,"2a4250")
			r(cx-37,273,74,45,"243844")
			r(cx-39,271,2,44,"638796")
			if i==1:
				_cube(cx,295,1.0)
				l(cx-17,277,cx+17,277,WHITE,2)
			var selected: bool = (i==1)==right
			e(cx,318,35,8,CYAN if selected else "61727a")
			e(cx,318,30,5,INK)
			if selected:
				r(cx-14,317,28,2,ICE)
				halo(cx,318,54,18,"31c5ff80")
			label_at(cx-17,344,"I" if i==0 else "II",14,ICE)
			e(cx+14,339,4,4,CYAN if selected else "475966")
			if i==1:
				e(cx+14,339,2,2,INK)
	elif mode==Mode.TUNE:
		r(172,402,262,119,INK)
		r(174,404,258,115,"bd884c")
		r(177,407,252,109,"603935")
		r(183,414,240,67,"202f37")
		for i in range(186,422,8):
			r(i,416,1,7 if (i-186)%32 else 12,"d9b579")
		for peak in [278,328]:
			r(peak-1,418,3,61,AMBER if dial==1 else "926042")
		for i in range(187,420,2):
			var wave := 452.0
			for k in [278,328]:
				var d: float = (i-k-(dial-1)*58)/10.0
				wave -= (21+sin(t*5.0)*2)*exp(-d*d)
			r(i,wave,2,466-wave,"435f5d")
			r(i,wave,2,3,ICE if dial==1 else "88c8d2")
		for i in 3:
			var center: int = 245+i*58
			r(center-24,487,48,24,AMBER if dial==i else "362632")
			label_at(center-7,505,["低","中","高"][i],14,INK if dial==i else "bbad81")
