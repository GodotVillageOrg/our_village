extends "res://entries/my_room/wings/exhibit.gd"
## 未班巡夜灯 · 地下二层东翼，北厅和南间共享本层账目。
## 南台 E 领罐 → 北灯 E 交罐 → 奇物窗 E，空格点收，→、空格可选提示 → Esc 合账。
## 回南台 E、右、空格派菱片，跟车向北，到灯下 E 试装。初访亦可先听四拍。
## 街区、线路及灵魂参考 https://www.playdeadlock.com/cityneversleeps/
## 蓝线送铃片为本屋玩法。黄短划和绿圆点仅标转换方向，不对应零件。

const ROOM_EDITION := 3
const INK := "171c29"
const COPPER := "985637"
const OXIDE := "355957"
const GOLD := "eca859"
const IVORY := "ffe9b0"
const SOUL := "8ce8c1"
const GLASS := "143639"
const BLUE := "6099d6"
const PART := ["圆片","菱片","方片"]
const FLIGHT := 2.4
enum Parcel { AT_DESK, CARRIED, DELIVERED }
var urn := Parcel.AT_DESK
var claimed := false
var balance := 0
var hint_paid := false
var ledger := false
var buy := false
var paper := 0.0
var snag := 0.0
var choice := 0
var cargo := -1
var travel := 0.0
var reject := 0.0
var part_ready := false
var rejected_shape := 0
var lit := false
var pulse := 0.0
var chime := -1
var striking := -1
var beat_time := 0.0

func use(id: String) -> void:
	if active:
		key(KEY_SPACE)
	elif reject > 0:
		sound("wood",140)
		note("铃片正在退回，等车厢落在南台再试。")
	elif cargo >= 0:
		sound("metal",330)
		note("吊车还在路上。沿蓝色双轨去北屋。")
	elif urn == Parcel.CARRIED:
		if id != "main":
			sound("glass",220)
			note("罐子要亲手交给北厅四足灯。　Esc 退回南台")
			return
		urn = Parcel.DELIVERED
		_test_steps()
		note("罐已交付。左上奇物铺可领 3 点，也可直接回南台派件。",4.5)
	elif id == "shop":
		if urn == Parcel.AT_DESK:
			sound("wood",220)
			note("没有待收款。去南间取罐，再送到北厅的巡灯脚下。")
			return
		ledger = true
		buy = false
		begin()
		sound("leaf")
		note("← 点收　→ 换提示　空格确认　Esc 合账",0)
	elif lit:
		_test_steps()
		note("四拍齐了！唱片街的灯一盏盏亮起来。")
	elif id == "main":
		if part_ready:
			part_ready = false
			lit = true
			note("魂火归位。听，第三足也有声音了。",4.5)
		elif urn == Parcel.AT_DESK:
			note("第三拍空了。去南屋取罐，亲手送到灯下。",4)
		else:
			note("缺了一枚铃片。记下前排左脚的空槽，去南台派件。",4)
		_test_steps()
	elif urn == Parcel.AT_DESK:
		urn = Parcel.CARRIED
		sound("glass",392,0.45)
		note("沿地面双轨往北走。在四足灯前按 E 交罐。　Esc 退回",5)
	elif part_ready:
		note("铃片已经到站。去北厅灯下按 E 试装。")
		sound("wood",392)
	else:
		choice = 0
		begin()
		_select_part()

func _unhandled_input(event: InputEvent) -> void:
	# Hands full, feet free. Do not intercept inputs belonging to another activity.
	if urn == Parcel.CARRIED and not GameShell.is_busy() and event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			urn = Parcel.AT_DESK
			sound("glass",196)
			note("罐子已送回南台。")
			refresh()
			get_viewport().set_input_as_handled()

func cancel() -> void:
	ledger = false
	buy = false
	paper = 0
	snag = 0
	sound("leaf" if urn == Parcel.DELIVERED else "wood",245)

func _test_steps() -> void:
	pulse = 2.5
	chime = 0
	striking = -1
	beat_time = 0.0

func _settle() -> void:
	if not claimed and not buy:
		claimed = true
		balance = 3
		paper = 0.72
		sound("chord",523,0.60)
		note("已收 3 点。→ 可选提示，空格兑换。　Esc 合账",0)
	elif buy and balance >= 2 and not hint_paid and not lit:
		balance -= 2
		hint_paid = true
		sound("bell",659,0.42)
		_test_steps()
		note("第三足缺菱片。到南台选中间一格。　Esc 合账",0)
	else:
		snag = 0.28
		sound("wood",124)
		var text := "收据已盖章，不重复发放。"
		if buy:
			text = "巡灯已修好，免收费用。" if lit else ("提示已领。余额不足两点。" if hint_paid else "先向左点收三点灵魂。")
		note(text+"　Esc 合账",0)

func _select_part() -> void:
	sound("metal",294+choice*70,0.12)
	var help := "第三足要菱片。" if hint_paid else "按脚上的空槽选片。"
	note(help+"　← → "+PART[choice]+"　空格发车　Esc 离开",0)

func key(code: Key) -> void:
	var confirm := code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
	var right := code in [KEY_RIGHT,KEY_D]
	if ledger:
		if confirm:
			_settle()
		elif right or code in [KEY_LEFT,KEY_A]:
			buy = right
			sound("leaf")
			note("← 点收　→ 换提示　空格确认　Esc 合账",0)
	elif right or code in [KEY_LEFT,KEY_A]:
		choice = posmod(choice + (1 if right else -1),3)
		_select_part()
	elif confirm:
		cargo = choice
		travel = 0.0
		reject = 0.0
		finish()
		sound("metal",440,0.32)
		note("挂上了%s。车厢会沿蓝线越过隔墙。" % PART[cargo])

func tick(dt: float) -> void:
	var here := to_local(player.global_position)
	var near_shop := clampf(1.0-here.distance_to(Vector2(125,70))/400.0,0,1)
	ambience("street",0.12+0.4*near_shop if Rect2(Vector2.ZERO,Vector2(bounds)).has_point(here) else 0)
	snag = maxf(0,snag-dt)
	paper = maxf(0,paper-dt)
	reject = maxf(0,reject-dt)
	pulse = maxf(0,pulse-dt)
	beat_time = maxf(0,beat_time-dt)
	if beat_time == 0:
		striking = chime
		if chime >= 0:
			if chime != 2 or lit:
				sound("bell",[261.63,329.63,392.0,523.25][chime],0.47)
			beat_time = 0.42
			chime = chime + 1 if chime < 3 else -1
	if cargo < 0:
		return
	var last := travel
	travel += dt
	if last < 0.65 and travel >= 0.65:
		sound("metal",346,0.20)
	if travel < FLIGHT:
		return
	if cargo == 1:
		part_ready = true
		sound("glass",784,0.5)
		note("菱片已经到站。北厅灯下按 E 试装。",4)
	else:
		reject = 1.6
		rejected_shape = cargo
		sound("wood",130.81,0.36)
		note("%s卡不住，已退件。再看一次前排左脚的槽形。" % PART[cargo],4)
	cargo = -1

func _seal(x:int,y:int,k:int,c:String) -> void:
	match k:
		0:
			e(x,y,7,7,c)
			e(x,y,4,4,INK)
		1:
			poly([[x-8,y],[x,y-9],[x+8,y],[x,y+9]],c)
			poly([[x-4,y],[x,y-5],[x+4,y],[x,y+5]],INK)
		2:
			r(x-6,y-6,13,13,c)
			r(x-3,y-3,7,7,INK)

func _swivel(x:int,y:int,rad:int,hot:bool) -> void:
	e(x,y,rad+2,rad+2,INK)
	e(x,y,rad,rad,COPPER)
	e(x,y-1,rad-1,rad-2,GOLD)
	e(x,y,rad-2,rad-2,OXIDE)
	e(x,y,rad/2,rad/2,SOUL if hot else INK)
	r(x-2,y-2,3,2,IVORY)

func paint() -> void:
	# 北屋石板、南屋陶砖，过道与南门保持平齐。
	for j in 28:
		if j in [16,17]:
			continue
		var y := j*24
		var shades := ["474450","4e4b54","514c55","464855"] if j < 16 else ["754f49","714c46","77574d","78544a"]
		r(0,y,480,24,"312d36")
		for i in range(-1,10):
			var x := i*48 + (j%2)*24
			var a := maxi(x,0)
			var w := mini(x+48,480)-a
			if w <= 0:
				continue
			r(a+1,y+1,w-2,22,shades[posmod(i*5+j*j+j/3,4)])
			r(a+2,y+1,w-4,2,"ffddac1a")
			r(a+6,y+14,9,2,"21182420")
	for y in [0,432]:
		r(0,y,480,13,"130e2066")
		r(0,y+13,480,8,"19122633")
	for x in [206,271]:
		r(x,260,4,124,INK)
		r(x,260,1,124,GOLD)
		r(x,432,4,146,INK)
		r(x,432,1,146,GOLD)
		for y in [308,342,470,504,538]:
			r(x-2,y,9,4,"a98059")
			r(x,y+1,3,2,IVORY)
	# 圆形电车转台和铸铜道钉。
	for i in 56:
		var angle := TAU*i/56.0
		var x := 264 + roundi(cos(angle)*127)
		var y := 149 + roundi(sin(angle)*114)
		var x2 := 264 + roundi(cos(angle+TAU/56)*127)
		var y2 := 149 + roundi(sin(angle+TAU/56)*114)
		l(x,y,x2,y2,INK,8)
		l(x,y-1,x2,y2-1,"ba8f63",2)
		if i%2==0:
			r(x-2,y-2,5,5,SOUL if lit else "e9b779")
	for x in [14,106,326,432]:
		r(x,268,32,52,"262736")
		for n in 8:
			r(x+2,270+n*6,28,2,"806455")
	for i in 3:
		var x := 105+i*53
		r(x,542,48,18,"332431")
		for j in 4:
			r(x+j*12,543,7,16,"ca9755")
	# 唱片街的天际线、老砖窗和纵向珐琅招牌。
	r(0,-36,480,36,"bf8463")
	for j in 20:
		var h := 9+posmod(j*j*17,27)
		r(j*24,-h,23,h,"6a4b4b")
		r(j*24,-h,23,2,"443341")
		for i in 3:
			r(j*24+3+i*6,5-h,3,4,IVORY if lit and i==j%3 else "382a3b")
	# 弧形铁站牌和悬空魂珠。
	for i in 20:
		var a := PI*i/20
		var b := PI*(i+1)/20
		l(264+141*cos(a),37-68*sin(a),264+141*cos(b),37-68*sin(b),INK,6)
	for x in [123,405]:
		l(x,37,80 if x==123 else 466,-7,INK,4)
		_swivel(x,37,6,lit)
	# The post and its brace pass behind the hanging enamel letters.
	_records(408)
	r(211,-23,106,25,INK)
	r(214,-20,100,18,"e7c992")
	label_at(218,-5,"百老汇 · 蓝线",14,INK)
	# A bridge pier by the west door with a two-direction enamel transfer board.
	r(0,37,48,55,INK)
	for j in 5:
		r(2,39+j*10,44,9,"7b4c40")
		r(12+(j%2)*17,39+j*10,2,9,"4a3434")
	r(1,42,46,42,GLASS)
	for j in 5:
		r(6+j*8,48,5,3,"efc15c")
		e(8+j*8,76,2,2,"85ca84")
	label_at(7,68,"换 乘",13,IVORY)
	r(60,53,119,4,"d69d55")
	for x in [60,176]:
		r(x,54,4,26,"d69d55")
	# City shadows and a few worn tramway stripes stay on the floor.
	poly([[0,98],[459,46],[459,114],[0,196]],"14152630")
	for j in 5:
		poly([[18,144+19*j],[82,136+19*j],[80,144+19*j],[16,152+19*j]],"ead4a927")
	# An overhead girder and lamp place the southerly loading desk in its own brick bay.
	r(292,432,183,6,INK)
	for j in 8:
		l(293+22*j,433,302+22*j,446,"a17458",3)
		l(302+22*j,446,313+22*j,433,"614544",3)
	r(292,445,183,4,INK)
	poly([[310,446],[324,446],[339,527],[275,527]],"ffb35e28")
	r(303,445,24,5,IVORY)
	halo(315,455,32,35,"ffc4794b")
	# 导向箭头只在缺拍后短暂亮起。
	if urn == Parcel.CARRIED:
		for j in 3:
			var py := 375-24*j-int(fmod(t*29,23))
			l(230,py,240,py-7,SOUL,3)
			l(240,py-7,250,py,SOUL,3)
	elif pulse>0.0 and not lit:
		for j in 3:
			var y := 282+22*j+int(fmod(t*32,22))
			l(229,y,239,y+7,SOUL,3)
			l(239,y+7,249,y,SOUL,3)

func _records(x:int) -> void:
	r(x,-35,72,118,INK)
	for j in 10:
		r(x+2,-34+j*11,68,10,"985444" if j%2 else "864e41")
		r(x+12+(j%2)*19,-34+j*11,2,10,"593746")
	for k in 2:
		r(x+6+k*32,-23,27,64,"d09366")
		r(x+8+k*32,-21,23,60,INK)
		for n in 3:
			r(x+11+k*32,-18+19*n,17,15,"dca25d" if lit else OXIDE)
			r(x+18+k*32,-18+19*n,2,15,INK)
	r(x,45,72,5,"d0a077")
	r(x+20,-30,32,106,INK)
	r(x+22,-28,28,100,"244142")
	for n in 4:
		label_at(x+29,-7+n*23,"唱片街口"[n],14,IVORY)
	halo(x+36,21,39,70,"ffbd5a37")

func _arm(x:int,y:int,u:int,v:int) -> void:
	l(x,y,u,v,INK,18)
	l(x,y,u,v,COPPER,13)
	l(x-3,y,u-3,v,GOLD,3)
	l(x+3,y,u+3,v,OXIDE,4)

func _leg(k:int,cy:int) -> void:
	var side := -1 if k%2==0 else 1
	var front_pair := k>=2
	var ax := 264+side*32
	var ay := cy+(23 if front_pair else -2)
	var bx := 264+side*(66 if front_pair else 96)
	var by := cy+(17 if front_pair else -24)
	var fx := 264+side*(54 if front_pair else 108)
	var fy := 184 if front_pair else 122
	e(fx+3,fy+3,20,7,"100f1b99")
	var press := striking==k and (lit or k!=2)
	if press:
		fy -= int(15.0*sin(PI*beat_time/0.42))
		halo(fx,fy,30,22,"80ffbc80")
	_arm(ax,ay,bx,by)
	_arm(bx,by,fx,fy-10)
	_swivel(bx,by,11,lit or press)
	r(fx-13,fy-15,26,16,INK)
	r(fx-10,fy-13,20,9,OXIDE)
	r(fx-10,fy-12,20,3,GOLD if front_pair else "835236")
	if not front_pair:
		l(bx,by,fx,fy-9,"1d233d4d",16)
	r(fx-16,fy-5,32,6,INK)
	r(fx-13,fy-4,26,3,SOUL if lit else COPPER)
	if k==2:
		if hint_paid and not lit:
			halo(fx,fy-12,25,22,"9dfbd26e")
		_seal(fx,fy-12,1,SOUL if part_ready or lit or hint_paid else IVORY)

func _guardian() -> void:
	var cy := 96 - (24 if lit else 0) + int(3*sin(t*2.1))
	e(264,154,69,27,"10112491")
	_leg(0,cy)
	_leg(1,cy)
	# 青铜钟壳下吊一束游动的魂焰，身架抬起后露出三层风箱。
	for i in 3:
		r(242+i*3,cy+32+i*6,44-i*6,8,INK)
		r(244+i*3,cy+33+i*6,40-i*6,3,GOLD)
	poly([[220,cy-33],[308,cy-33],[305,cy+26],[285,cy+39],[243,cy+39],[223,cy+26]],INK)
	r(225,cy-31,78,56,OXIDE)
	r(236,cy-30,56,62,GLASS)
	for i in [226,233,291,298]:
		r(i,cy-28,4,51,COPPER)
		r(i,cy-28,1,50,GOLD)
	for i in 7:
		r(229+i*10,cy+25,7,4,GOLD)
	_leg(2,cy)
	_leg(3,cy)
	var hot := lit or part_ready or urn==Parcel.CARRIED
	var rise := 15 if hot else 3
	halo(264,cy,75,80,"27fdbc88" if hot else "ff9c4e52")
	for n in 5:
		var x := 244+n*10
		var h := rise+int(11*sin(t*4.8+n*1.4))+16-absi(2-n)*5
		var dy := cy+14
		poly([[x-7,dy],[x-6,dy-h/2],[x+int(6*cos(t*4+n)),dy-h],[x+7,dy]],"37d59c" if hot else "ec8a48")
	e(264,cy+5,16,17,SOUL if hot else GOLD)
	e(265,cy+7,9,11,"feffdf")
	for x in [242,284]:
		r(x,cy-22,3,46,INK)
	for j in 3:
		var w := 55-j*11
		var y := cy-29-j*9
		poly([[264-w,y],[264-w+12,y-11],[264+w-12,y-11],[264+w,y]],INK)
		r(267-w,y-5,2*w-6,3,GOLD)
		r(270-w,y-8,2*w-12,3,COPPER)
	_swivel(264,cy-42,13,hot)
	for i in 6:
		var age := fmod(t*0.68+i*0.163,1.0)
		r(264+int(16*sin(t*1.7+i*4)),cy-14-int(age*43),3,3,SOUL if hot else IVORY)

func item(id:String) -> void:
	match id:
		"watcher":
			_guardian()
		"workbench":
			_shop()
		"spares":
			r(96,616,336,56,"19192899")
			r(96,598,336,67,INK)
			r(100,600,328,27,"875b42")
			r(99,628,330,4,GOLD)
			for j in 8:
				var x := 102+j*41
				r(x,634,37,25,"5d4036")
				r(x+10,641,17,4,"b59664")
				_swivel(x+18,611,11,false)
		"lamp":
			r(336,449,96,80,INK)
			r(339,452,90,58,"754535")
			r(339,451,90,4,GOLD)
			r(341,450,86,43,"372932")
			for k in 3:
				var x := 355+k*29
				if active and not ledger and choice==k:
					r(x-13,455,26,33,IVORY)
					halo(x,470,37,45,"fff5a987")
				r(x-11,457,22,29,INK)
				_seal(x,471,k,IVORY if urn==Parcel.DELIVERED else COPPER)
				r(x-9,498,19,3,SOUL if part_ready and k==1 else GOLD)
			r(339,507,90,3,"c88b54")
			r(356,514,56,6,OXIDE)
			if urn==Parcel.AT_DESK:
				_jar(357,494)

func _shop() -> void:
	# Brick piers and a canvas awning frame one amber service hatch under the bridge.
	r(52,-33,127,82,INK)
	r(56,-30,119,71,"643f3a")
	r(63,-21,107,51,"2c2732")
	r(65,7,103,4,COPPER)
	for j in 6:
		var x := 68+15*j
		r(x,14,10,14,"ab6952" if j%2 else OXIDE)
		r(x+2,10,6,6,GOLD)
		r(x+1,18,8,3,IVORY)
		r(x+2,16,2,2,"fff6ab")
	var opened := lit or ledger
	for j in range(1 if opened else 5):
		r(63,-13+6*j,106,5,"6b5148")
		r(63,-13+6*j,106,1,"ac7d58")
	if opened:
		halo(120,12,65,36,"ffb15b80")
	r(53,28,124,17,INK)
	r(54,27,122,5,GOLD)
	r(57,32,115,10,"734739")
	for j in 9:
		var x := 54+13*j
		poly([[x+4,-30],[x+15,-30],[x+13,-12],[x,-12]],"9d5143" if j%2 else "dfb982")
		r(x,-13,13,5,"713c3b" if j%2 else "b58360")
	# A single eye lantern and a folded receipt show that the booth is working.
	l(60,-25,31,-25,INK,4)
	r(31,-25,3,16,INK)
	halo(32,3,32,40,"f3a84480")
	e(32,5,16,19,INK)
	e(32,5,13,16,"b75738")
	poly([[20,5],[32,-1],[44,5],[32,11]],IVORY)
	e(32,5,4,6,GLASS)
	e(32,5,2,3,SOUL if opened else GOLD)
	r(26,20,13,4,GOLD)
	r(31,24,3,8,COPPER)
	if urn == Parcel.DELIVERED:
		r(72,25,21,16,"f8d99b")
		r(74,29,15,2,COPPER)
		if claimed:
			e(86,35,4,4,"9c3925")
		else:
			for i in 3:
				e(76+7*i,19+roundi(sin(t*3+i)*2),3,4,SOUL)
	for i in 4:
		r(183+i*26,14,25,28,"473332")
		r(190+i*26,23,12,4,GOLD)
	r(178,8,110,6,COPPER)

func _jar(x:int,y:int) -> void:
	e(x,y+2,13,4,"140f2688")
	e(x,y-11,10,12,INK)
	e(x,y-12,8,11,"245456")
	r(x-3,y-19,4,14,SOUL)
	r(x+3,y-15,2,10,"84a7a2")
	for d in [-1,1]:
		l(x+8*d,y-6,x+13*d,y-19,GOLD,2)
		l(x+13*d,y-19,x+5*d,y-16,GOLD,2)
	for h in [-23,-19,-3]:
		r(x-7,y+h,14,3,INK)
		r(x-6,y+h,12,2,GOLD)
	e(x,y-24,3,3,SOUL)
	halo(x,y-16,17,18,"82ffca65")

func _receipt() -> void:
	var center := focal()
	var x := roundi(center.x)-133
	var y := roundi(center.y)+15
	r(x-2,y-2,270,129,INK)
	r(x,y,266,125,"e4c79b")
	for j in range(5,265,10):
		e(x+j,y+124,2,2,INK)
	r(x+4,y+5,258,22,OXIDE)
	label_at(x+13,y+21,"奇物铺    /    夜班交接票",14,IVORY)
	label_at(x+12,y+48,"待收 %d        余额 %d" % [0 if claimed else 3,balance],14,INK)
	for j in 3:
		var lift := int(paper*45) if claimed else 0
		var px := x+186+j*24
		e(px,y+42,9,9,"bc9d76")
		if j<balance:
			e(px,y+42-lift,7,7,GLASS)
			e(px,y+41-lift,4,5,SOUL)
		elif buy and snag>0:
			e(px,y+42,6,6,"bd5a40")
	for j in 2:
		var left := x+10+j*125
		var selected := buy == (j==1)
		r(left,y+58,120,32,INK if selected else "c9ac7d")
		r(left+2,y+60,116,28,OXIDE if selected else "cfb583")
		var text := "已点收" if claimed else "点收三点"
		if j:
			text = "提示已领" if hint_paid else "听辨提示 −2"
		label_at(left+18,y+79,text,14,IVORY if selected else INK)
	label_at(x+13,y+110,"第三拍    菱形" if hint_paid else "点收独立结算，派件不收取灵魂",13,"713c36")
	if hint_paid:
		_seal(x+154,y+105,1,GLASS)

func _cable() -> void:
	# The blue line is doubled. The other routes only appear on the transfer board.
	for d in [-4,4]:
		var u: int = 391+d
		l(u,441,u,189,INK,5)
		l(u,189,294+d,22,INK,5)
		l(u,441,u,189,BLUE,2)
		l(u,189,294+d,22,BLUE,2)
	for y in [190,433]:
		_swivel(391,y,10,cargo>=0)
	if cargo>=0 or reject>0:
		var fraction := travel/FLIGHT if cargo>=0 else reject/1.6
		var point := Vector2(391,432).lerp(Vector2(391,189),minf(1.0,fraction/0.61))
		if fraction>0.61:
			point=Vector2(391,189).lerp(Vector2(294,22),(fraction-0.61)/0.39)
		var x := roundi(point.x)
		var y := roundi(point.y)
		var tint := IVORY if cargo>=0 else "f7905c"
		halo(x,y+24,28,28,"99d3ff88" if cargo>=0 else "ff654455")
		e(x+8,y+52,18,5,"14132366")
		_swivel(x,y,7,true)
		r(x-2,y+4,4,13,GOLD)
		r(x-18,y+13,36,28,INK)
		r(x-16,y+14,32,3,tint)
		r(x-16,y+37,32,3,tint)
		_seal(x,y+27,cargo if cargo>=0 else rejected_shape,tint)

func front() -> void:
	_cable()
	if urn == Parcel.CARRIED and is_instance_valid(player):
		var feet := to_local(player.global_position)
		if feet.x >= -40:
			var offset := -19 if feet.x>330 else 19
			_jar(roundi(feet.x)+offset,roundi(feet.y)-11+roundi(1.5*sin(t*6)))
	if part_ready or (lit and pulse>0):
		for i in range(3 if lit else 1):
			var angle := t*2.5+i*2.1
			var x := roundi(264+sin(angle)*(89 if lit else 18))
			var y := roundi(103+cos(angle)*(60 if lit else 9))
			halo(x,y,28,28,"3bffc681")
			e(x,y,10,10,GLASS)
			e(x,y,8,8,SOUL)
			e(x+2,y-2,4,4,"fffde5")
			l(x-14,y-8,x-8,y-5,SOUL,2)
			l(x+14,y-8,x+8,y-5,SOUL,2)
	if ledger:
		_receipt()
