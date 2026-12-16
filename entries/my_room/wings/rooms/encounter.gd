extends "res://entries/my_room/wings/exhibit.gd"
## 等你喝完这杯。酒馆的双凳与坏唱机是观察依据，漏水、擦座与守夜人都是小屋原创。
## https://undertale.wiki/w/Grillby's
## https://store.steampowered.com/app/391540/Undertale/
## 先检查南边唱机底板，再擦右凳；客人旁按 E、空格陪坐，选择邀请，避雨后主动宽恕。

const ROOM_EDITION := 3
const DialogueTheme := preload("res://entries/my_room/wings/guild/guild_theme.gd")
const INK := "311d29"
const WHITE := "ffffff"
const BLACK := "000000"
const AMBER := "ff9737"
const CREAM := "ffe6ba"
const DEW := "a9dcf1"
const GAPS := [-34.0, 0.0, 32.0, -26.0]
const SEAM := 0.36
enum Phase { IDLE, LISTEN, INSPECT, DRIP, SEAT, WIPE, ACT, RAIN, RETRY, MERCY }
var phase := Phase.IDLE
var found_leak := false
var wet := true
var invited := false
var forgiven := false
var warmth := 3
var leaf := Vector2.ZERO
var elapsed := 0.0
var soak := 0.0
var hit_wave := -1
var choice := 0
var lint := 0.0
var jam := 0.0
var answer := ""
var glow_time := 0.0
var _theme: DialogueTheme
var _border: StyleBoxFlat


func use(id: String) -> void:
	if active:
		key(KEY_SPACE)
		return
	if forgiven:
		sound("glass",523,0.32)
		match id:
			"seat": GameShell.say("「坐我旁边吧。那边是干的。」")
			"jukebox": note("唱针还是卡着。有人用两只茶杯打起了拍子。")
			_: note("第二杯刚添了热茶。守夜人在右边的凳子上等你。")
		return
	if id=="seat" and not wet:
		sound("cloth")
		note("座面摸起来暖烘烘的。去茶台请守夜人入座吧。")
		return
	begin()
	choice = 0
	elapsed = 0.0
	sound("wood",247)
	match id:
		"jukebox":
			phase = Phase.INSPECT
			_hint()
		"seat":
			phase = Phase.SEAT
			_hint()
		_:
			phase = Phase.LISTEN
			var remark := "唱机不响了，怎么还在滴答？" if wet else "你也在等雨停吗？"
			_prompt("「"+remark+"」　空格 陪坐　Esc 先去看看")


# Keep the village's Panel and Label. Only their theme and placement change
# while the player is choosing a response. The game board owns no dialogue.
func _prompt(text: String) -> void:
	if _theme == null:
		var ui := get_node("/root/DialogueUI") as DialogueUI
		_theme = DialogueTheme.new()
		_theme.attach(ui)
		_border = StyleBoxFlat.new()
		_border.bg_color = Color.BLACK
		_border.border_color = Color.WHITE
		_border.set_content_margin_all(0)
		_theme.panel.add_theme_stylebox_override("panel", _border)
		_theme.label.add_theme_color_override("font_color", Color.WHITE)
		_theme.label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		ui.closed.connect(_confirm_prompt)
	GameShell.say(text)
	_theme.ui.skip_typing()
	_layout_prompt()


func _layout_prompt() -> void:
	if phase == Phase.LISTEN:
		var viewport := get_viewport_rect().size
		var bottom := Transform2D(0, Vector2(viewport.x / 2, viewport.y))
		if _border.border_width_left != 2:
			_border.set_border_width_all(2)
		_theme.arrange(bottom, Rect2(-280,-70,560,52), Vector2(22,32), 24, 18)
	else:
		var view := get_global_transform_with_canvas().translated_local(focal().round())
		var width := maxi(1, roundi(3 * view.get_scale().x))
		if _border.border_width_left != width:
			_border.set_border_width_all(width)
		# Grow upward for the extra reply, keeping the controls clear below.
		var extra := 31 * maxi(0, _theme.label.text.count("\n") - 1)
		_theme.arrange(view, Rect2(-220,-16-extra,440,92+extra), Vector2(24,35), 31, 17)


func _show_choice() -> void:
	match phase:
		Phase.MERCY:
			_prompt(answer + "\n「对不起，淋湿了你的袖口。」\n他把唯一的干毛巾递给你。")
		Phase.RETRY:
			_prompt("茶凉了。守夜人替你挡住了雨。\n他又端来一杯热茶。")
		Phase.ACT:
			if not answer.is_empty():
				_prompt(answer + ("\n按 Esc 离席，去看看右凳。" if wet else "\n他还在等一句邀请。"))
			elif wet:
				_prompt("「我的灯漏雨了。」\n他一直望着右边的凳子。")
			else:
				_prompt("「你愿意跟我坐一会儿吗？」\n两张凳子都干了。")


# E and Enter reach us only through the shared player's dialogue handling.
func _confirm_prompt() -> void:
	key(KEY_SPACE)
	refresh()


func _release_prompt() -> void:
	if _theme == null:
		return
	var ui := _theme.ui
	if is_instance_valid(ui):
		ui.closed.disconnect(_confirm_prompt)
		ui.close()
	_theme.detach()
	_theme = null
	_border = null


func _exit_tree() -> void:
	_release_prompt()
	super._exit_tree()


func _hint() -> void:
	if phase == Phase.SEAT:
		note("← → 挑选　空格 擦%s凳　Esc 离开" % ("左" if choice==0 else "右"),0)
	else:
		note("← → 挑选　空格 检查%s　Esc 离开" % ("扬声口" if choice==0 else "底板"),0)


func key(code: Key) -> void:
	var confirm := code in [KEY_SPACE,KEY_Z,KEY_KP_ENTER]
	if phase in [Phase.DRIP,Phase.WIPE,Phase.RAIN,Phase.LISTEN]:
		if phase == Phase.LISTEN and confirm:
			hud.clear_message()
			phase = Phase.ACT
			warmth = 3
			answer = ""
			_show_choice()
			sound("glass",329)
		elif confirm:
			sound("water",198,0.09,0.25)
		return
	if code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		choice = 0 if code in [KEY_LEFT,KEY_A] else 1
		sound("wood",294+choice*55,0.1)
		if phase in [Phase.INSPECT,Phase.SEAT]:
			_hint()
		return
	if not confirm:
		return
	elapsed = 0.0
	match phase:
		Phase.INSPECT:
			if choice==0:
				jam = 0.45
				sound("metal",124)
				note("唱针咔哒一声，卡住了。　→ 换到底板　空格 检查",0)
			else:
				phase = Phase.DRIP
				note("底板挂着一排水珠，顺着柜沿滚了下去……",0)
		Phase.SEAT:
			if choice==0:
				lint = 0.48
				sound("cloth",293)
				note("只擦出了一点绒毛。　→ 换到右凳　空格 擦拭",0)
			else:
				phase = Phase.WIPE
				sound("cloth",294,0.29)
				note("把桌布翻过来，用干的一角再擦一次。",0)
		Phase.ACT:
			invited = choice==0 and not wet
			if wet:
				answer = "「右边那张凳子还在滴水……」"
				if choice==0:
					sound("water",184)
					_show_choice()
					return
			elif not invited:
				answer = "「谢谢。可是，我坐哪儿呢？」"
			else:
				answer = "「你把座位留给我了？」"
			_start_rain()
		Phase.RETRY, Phase.MERCY:
			if choice==1:
				_end("守夜人站在茶台旁，替你留着空杯。")
			elif phase==Phase.RETRY:
				_start_rain()
			elif invited and warmth>0 and not wet:
				forgiven = true
				glow_time = 0.0
				cancel()
				finish()
				GameShell.say("「谢谢。等你喝完这杯，我们再走。」")
				sound("chord",392,0.72)


func _start_rain() -> void:
	_release_prompt()
	phase = Phase.RAIN
	choice = 0
	soak = 0.0
	hit_wave = -1
	warmth = 3
	leaf = Vector2.ZERO
	sound("water",293)


func cancel() -> void:
	_release_prompt()
	phase = Phase.IDLE
	elapsed = 0
	invited = false
	soak = 0
	jam = 0
	lint = 0


func _end(message: String) -> void:
	cancel()
	finish()
	note(message)


func _rain_y(wave: int) -> float:
	return -55.0 + (elapsed - SEAM - wave * 1.02) * 94.0


func tick(dt: float) -> void:
	jam = maxf(0,jam-dt)
	lint = maxf(0,lint-dt)
	soak = maxf(0,soak-dt)
	if forgiven:
		glow_time += dt
	if is_instance_valid(player):
		var distance := to_local(player.global_position).distance_to(Vector2(268,208))
		ambience("hearth",0.0 if phase>=Phase.ACT else 0.42*clampf(1-distance/350,0,1))
	if not active:
		return
	if _theme != null:
		_layout_prompt()
	var prev := elapsed
	elapsed += dt
	if phase == Phase.DRIP:
		for i in 3:
			var at := 0.37+i*0.38
			if prev<at and elapsed>=at:
				sound("water",405-i*77,0.24)
		if elapsed>=1.4:
			found_leak = true
			_end("最后一滴落在右凳上。靠近空凳，按 E 查看。" if wet else "凳子已经擦干了。去茶台请他坐吧。")
	elif phase == Phase.WIPE:
		if prev<0.36 and elapsed>=0.36:
			sound("cloth",247,0.29)
		if elapsed>=0.75:
			wet = false
			_end("茶台后的客人抬起了头。去请他坐下吧。")
	elif phase == Phase.RAIN and elapsed>=SEAM:
		_rain(dt)


func _rain(dt: float) -> void:
	var travel := Input.get_vector("move_left","move_right","move_up","move_down")
	leaf = (leaf+travel*dt*112.0).clamp(Vector2(-65,-48),Vector2(65,48))
	for wave in GAPS.size():
		if hit_wave>=wave or absf(_rain_y(wave)-leaf.y)>6.0:
			continue
		if absf(leaf.x-GAPS[wave])>22.0:
			hit_wave = wave
			warmth -= 1
			soak = 0.36
			sound("water",98,0.22)
			if warmth==0:
				phase = Phase.RETRY
				choice = 0
				_show_choice()
				return
	if elapsed>=4.85:
		phase = Phase.MERCY if invited else Phase.ACT
		choice = 0
		_show_choice()
		sound("bell",659 if invited else 293,0.32)


func paint() -> void:
	r(0,0,480,432,"492730")
	for j in 24:
		var y := j*18
		for i in range(-((j*47)%104),480,104):
			var x := maxi(i,0)
			var span := mini(480,i+104)-x
			r(x,y,span-2,16,["8e4936","854331","713729","904937"][posmod(i+j,4)])
			r(x,y,span-2,2,"b27049")
			r(x+5,y+10,mini(span-9,26),2,"35182344")
			r(x+11,y+7,mini(span-15,12),1,"f7b37422")
	r(0,-36,480,36,"532933")
	for x in range(0,480,32):
		r(x,-35,30,26,"6c3833")
		r(x+1,-35,2,26,"995943")
	r(0,-8,480,8,INK)
	r(0,-7,480,2,"bd714e")
	for x in [8,348]:
		r(x,-36,124,35,INK)
		for i in 14:
			var high := 17+(i*7)%12
			var bx: int = x+6+i*8
			r(bx,-6-high,7,high,["997046","8c4944","4c595a","784533"][i%4])
			r(bx,-11,7,2,"b38a55")
		r(x,-6,124,4,"915540")
	r(151,-36,178,37,"53262a")
	for row in 3:
		for col in 7:
			r(154+col*25,-34+row*11,23,9,"824739" if (col+row)%3 else "a2543b")
	r(197,-30,87,30,INK)
	r(202,-27,77,26,"221023")
	for i in 6:
		var h := 8+roundi(sin(t*7+i*4)*4)
		var x := 207+i*11
		poly([[x,-3],[x+2,-h],[x+6,-h-4],[x+12,-3]],"f87735")
		r(x+3,-h+4,6,h-7,"ffcd76")
	halo(242,9,134,100,"f69d4b55")
	# Low-contrast runner, dark in the middle so the cup rims stay legible.
	r(104,74,302,294,"381c2988")
	r(100,71,302,292,"421e30")
	r(104,74,294,285,"a65448")
	r(107,77,288,279,"702d41")
	r(118,89,266,254,"ac5d4c")
	r(120,91,262,250,"572239")
	for y in [82,348]:
		for x in range(113,391,14):
			r(x-2,y,5,2,"d49962")
			r(x,y-2,1,6,"d49962")
			r(x, y+(-10 if y==82 else 10),2,6,"ba7856")
	for y in range(94,344,16):
		for x in [112,388]:
			poly([[x,y-5],[x+3,y],[x,y+5],[x-3,y]],"bf805c")
	for i in 8:
		var a := i*TAU/8
		var b := Vector2(cos(a),sin(a))
		var v := Vector2(250,217)
		poly([v+b*8,v+b*23+b.orthogonal()*8,v+b*40,v+b*23-b.orthogonal()*8],"793445")
	e(250,217,6,6,"a45a4e")
	r(0,0,480,11,"160e2341")
	if forgiven:
		halo(346,227,124,154,"ffbc5042")


func _cup(x: int,y: int,filled: bool) -> void:
	e(x,y+11,13,4,"3f1828")
	e(x,y+10,11,3,"e7ae79")
	e(x+9,y+5,5,5,CREAM)
	e(x+9,y+5,3,3,"713729")
	r(x-8,y,16,10,"e8bb96")
	r(x-6,y+1,8,8,CREAM)
	e(x,y,9,4,CREAM)
	e(x,y,7,2,"74382a" if filled else "a7857e")
	if filled:
		for i in 3:
			var dx := sin(t*3+i*2)*2
			var rise := fmod(t*9+i*7,21)
			l(x+dx-2,y-4-rise,x-dx+1,y-9-rise,"fffcebbb",2)


func _chair() -> void:
	e(188,331,48,8,"2c17238a")
	r(150,264,73,64,INK)
	r(155,257,63,65,INK)
	r(159,262,55,44,"883543")
	r(164,265,44,3,"be6754")
	for x in [159,207]:
		r(x,320,9,14,INK)
		r(x+2,323,5,6,"985543")
	for x in [144,212]:
		r(x,277,16,45,INK)
		r(x+3,280,10,36,"a34c46")
		r(x+4,280,8,4,"d88161")
	r(160,299,52,18,"a84848")
	r(162,299,48,4,"d47c58")
	for x in [176,195]:
		r(x,281,4,4,"542535")
	# An open, worn paperback on the armrest.
	r(147,284,31,20,INK)
	for x in [149,163]:
		r(x,282,13,19,"e2b477")
		r(x+1,282,11,16,"f5daa1")
		for row in 3:
			r(x+2,285+row*4,8-row,1,"805449")
	r(162,294,2,11,"c75f4b")


func _stool(x:int,right:bool) -> void:
	e(x,332,22,6,"24162490")
	for offset in [-12,8]:
		r(x+offset,307,5,26,INK)
		r(x+offset+1,309,2,19,"9b5742")
	r(x-11,322,23,4,"472535")
	e(x,305,20,10,INK)
	e(x,302,19,10,"753339")
	e(x,299,19,9,INK)
	e(x,298,17,8,"b6574e")
	e(x,295,13,3,"da7959")
	if right and wet:
		var count := 6 if phase==Phase.WIPE and elapsed>=0.36 else 13
		e(x,298,10,5,"71334b")
		for i in count:
			var a := 0.46*i
			r(x+10*cos(a),298+5*sin(a),3,2,DEW if i%3 else WHITE)
	if phase==Phase.WIPE and right:
		var u := x-14+roundi(23*absf(sin(elapsed*8.5)))
		r(u-6,288,17,13,"ffe6ba")
		r(u+3,288,2,13,"da8452")
	if not right and lint>0:
		for i in 7:
			r(x-10+3*i,294-i%3*4-(0.48-lint)*29,2,2,"f8c0a8")


func _cabinet() -> void:
	e(432,331,47,7,"281a2480")
	r(384,287,94,47,INK)
	r(387,291,88,36,"764034")
	r(388,294,84,3,"bf7651")
	r(443,305,28,18,INK)
	r(446,307,22,14,"8a4944")
	r(454,311,6,4,"edb678")
	r(455,267,5,28,INK)
	r(446,294,23,4,INK)
	poly([[438,273],[448,247],[466,247],[476,273]],INK)
	poly([[442,270],[450,250],[464,250],[471,270]],"ffe386" if forgiven else "765159")
	if forgiven:
		halo(457,263,96,72,"ffbc4988")
	var x := 414+roundi(sin(jam*60)*jam*6)
	e(x,276,25,26,INK)
	e(x,276,22,23,"a06071")
	e(x,276,18,19,"472847")
	r(x-25,276,50,54,INK)
	r(x-22,276,44,51,"a06071")
	r(x-18,276,36,47,"492942")
	for i in range(-9,10,6):
		r(x+i,269,3,11,"80506d")
	r(x-17,281,34,2,"cb928a")
	for j in 5:
		r(x-14+j*6,287,4,5,"e2bda4")
	for i in range(-12,14,5):
		l(x+i,297,x-i,312,"975b70",2)
	r(x-17,315,34,4,"392337")
	r(x+21,298,8,4,INK)
	r(x+26,296,3,10,"e1a961")
	if phase == Phase.DRIP or found_leak:
		l(x-13,311,x-17,319,DEW,2)
		r(x-23,320,7,3,DEW)


func item(id: String) -> void:
	match id:
		"visitor":
			e(336,140,49,9,"220d1d92")
			if not forgiven:
				_keeper(336,74 if wet else 68,false)
			r(288,95,96,46,INK)
			r(291,98,90,28,"a95938")
			r(292,99,88,3,"dd9455")
			r(295,127,82,12,"622f30")
			r(302,130,68,2,"a25d48")
			r(313,98,48,28,"954445")
			r(316,98,42,28,"deaa72")
			r(322,98,30,28,"b57558")
			halo(336,94,112,76,"ffb84977")
			_cup(318,108,true)
			_cup(353,108,forgiven)
			if forgiven:
				for i in range(5):
					var x := 302+i*17
					r(x,124,3,4,"ffd483")
		"guest":
			_chair()
			_stool(264,false)
			_stool(312,true)
			if forgiven:
				_keeper(312,279,false)
				halo(312,248,66,54,"ffa54365")
				if glow_time<1.4:
					for i in range(5):
						var a := t*2 + i*TAU/5
						r(312+cos(a)*glow_time*34,258+sin(a)*glow_time*24,2,2,CREAM)
		"lamps":
			_cabinet()


func _keeper(x: int,y: int,mono: bool) -> void:
	# A shy bell pull tucked under a pleated paper lampshade.
	var edge := WHITE if mono else INK
	var lining := BLACK if mono else "a44e36"
	var head := y-28+roundi(sin(t*2)*2)
	for side in [-1,1]:
		var dx: int = side*13
		r(x+dx-6,y+12,12,9,edge)
		r(x+dx-4,y+14,8,4,lining)
		r(x+side*26-5,y-9,10,15,edge)
	r(x-22,y-22,44,38,edge)
	r(x-19,y-20,38,33,BLACK if mono else "3b3146")
	for j in 3:
		r(x-2,y-4+j*6,4,3,WHITE if mono else "ffb643")
	r(x-5,head-19,10,8,edge)
	for j in range(0,11):
		var half := 18+j*2
		r(x-half,head-13+j*2,half*2,2,edge)
		if j>0 and j<10:
			r(x-half+3,head-13+j*2,half*2-6,2,BLACK if mono else "ffbf58")
			for n in [-1,1]:
				r(x+n*(9+j)-1,head-13+j*2,2,2,edge)
	r(x-38,head+8,76,4,edge)
	for n in range(-3,4):
		r(x+n*10-2,head+12,4,4,WHITE if mono else "ffdd82")
	l(x+30,head+8,x+32,head+24,edge,2)
	e(x+32,head+25,3,3,edge)
	for dx in [-8,8]:
		r(x+dx-2,head+18,4,2 if soak>0 else 6,WHITE if mono else "fff2af")


func _game_border(x:int,y:int,w:int,h:int,tint:String,border:int) -> void:
	r(x,y,w,h,tint)
	r(x+border,y+border,w-2*border,h-2*border,BLACK)


func _point(x:int,y:int) -> void:
	var dy := roundi(3*sin(t*6))
	poly([[x-6,y-8+dy],[x+6,y-8+dy],[x,y+dy]],CREAM)
	r(x-3,y-6+dy,6,2,AMBER)


func _ambient_action() -> void:
	match phase:
		Phase.INSPECT:
			l(390,275+choice*47,380,275+choice*47,CREAM,2)
			poly([[393,275+choice*47],[384,270+choice*47],[384,280+choice*47]],AMBER)
		Phase.DRIP:
			# Draw each bead trailing along the leak toward the stool, even with sound off.
			for i in 3:
				var age := clampf((elapsed-i*0.38)/0.37,0,1)
				if age<=0:
					continue
				var x := 382-i*34
				var y := 286+roundi(16*age*age)
				if age<1:
					e(x,y,3,4,DEW)
					r(x-1,y-5,2,4,CREAM)
				else:
					e(x,y,6,2,DEW)
					e(x,y,4,1,"5c3645")
		Phase.SEAT:
			_point(264+48*choice,283)
		Phase.LISTEN:
			_point(336,12)


func front() -> void:
	if not active or not is_instance_valid(player):
		return
	if phase < Phase.ACT:
		_ambient_action()
		return
	var center := focal()
	var x := int(center.x)
	var y := int(center.y)
	r(x-1400,y-950,2800,1900,BLACK)
	var storm := phase==Phase.RAIN
	var amount := smoothstep(0.0,SEAM,elapsed) if storm else 0.0
	var w := roundi(lerpf(440,150,amount))
	var h := roundi(lerpf(92,116,amount))
	var ty := y+76-h
	_keeper(x,y-78,true)
	if wet:
		var drop := fmod(t*1.5,1)
		e(x+31,y-78+drop*29,2,3,DEW)
	if invited:
		l(x+39,y-86,x+45,y-81,AMBER,2)
		l(x+45,y-81,x+57,y-94,AMBER,2)
	if storm:
		_game_border(x-w/2,ty,w,h,WHITE,3)
		if elapsed >= SEAM:
			_storm(x,y+18)
			label_at(x+92,y+5,"方向键移动",13,WHITE)
			label_at(x+92,y+26,"躲开白雨",13,AMBER)
	label_at(x-219,y+98,"余温",14,WHITE)
	for i in 3:
		r(x-179+i*15,y+88,12,10,"ffdc33" if i<warmth else "b32431")
	label_at(x+133,y+98,"Esc  告辞",13,WHITE)
	var first := "请坐干凳"
	var second := "闲聊"
	if phase==Phase.MERCY or phase==Phase.RETRY:
		first = "宽 恕" if phase==Phase.MERCY else "再 试"
		second = "离 开"
	for j in 2:
		var bx := x-220+j*151
		var tint := "936347" if storm else ("fff35c" if j==choice else AMBER)
		_game_border(bx,y+109,129,32,tint,2)
		if not storm and j==choice:
			poly([[bx+9,y+119],[bx+18,y+125],[bx+9,y+131]],tint)
		if phase==Phase.MERCY and j==0:
			l(bx+94,y+124,bx+99,y+130,tint,3)
			l(bx+99,y+130,bx+110,y+118,tint,3)
		label_at(bx+(29 if j==0 else 44),y+131,first if j==0 else second,17,tint)
	label_at(x+78,y+131,"保持杯里的温度" if storm else "← →  选择   空格  确认",13,WHITE)


func _storm(cx:int,cy:int) -> void:
	for i in GAPS.size():
		var y := roundi(_rain_y(i))
		if y < -49 or y > 49:
			continue
		for x in range(-64,66,10):
			if absf(x - GAPS[i]) > 22.0:
				r(cx+x,cy+y-5,2,7,WHITE)
				r(cx+x-1,cy+y+1,4,3,WHITE)
	var u := cx+roundi(leaf.x)
	var v := cy+roundi(leaf.y)
	if soak > 0:
		var radius := roundi((0.36-soak)*36)
		for n in 8:
			var a := n*TAU/8.0
			r(clampi(u+roundi(cos(a)*radius),cx-69,cx+68),clampi(v+roundi(sin(a)*radius),cy-53,cy+51),2,2,WHITE)
	var tint := WHITE if soak>0.23 else "ff2238"
	r(u-5,v-3,8,6,tint)
	r(u-3,v-5,8,6,tint)
	r(u+3,v-6,3,4,tint)
	l(u-6,v+5,u+2,v-3,tint,2)
