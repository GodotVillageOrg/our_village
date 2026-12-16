extends "res://entries/my_room/wings/exhibit.gd"
## 沙城正午。中门街景、两轮账本、门环听辨练习。
## 北面展柜中的街景分三层，以 Valve 的 Dust II 门、A 大门外和 B 区阳光为色光参照。
## https://www.counter-strike.net/cs2
const ROOM_EDITION := 3
const INK := "292539"
const METAL := "45404a"
const TIN := "a1aba9"
const HONEY := "ffe099"
const SEA := "65d7d1"
const MISS := "ea7553"
enum Mode { WALK, SHUTTER, LEDGER, LISTEN, INTERVAL, TOTAL }
enum SignalState { WAITING, VISIBLE, RELEASE }
const FALSE_RING := -3
const TOO_SOON := -1
const LATE := -2
const WRONG := -4
var mode := Mode.WALK
var signal_state := SignalState.WAITING
var aperture := 1
var preview := 1
var gap := 1.0
var reserved := 0
var saved_split := 0
var credit := 0
var round_no := 1
var rounds := 1
var beats: Array[bool] = []
var results: Array[int] = []
var previous: Array[int] = []
var shown_at := 0
var timer := 0.0
var predicted := false
var echo := 0.0
var dust_age := 0.0
var response := ""
var bump := 0.0
var shake := 0.0
var swing := 0.0


func use(id: String) -> void:
	if active:
		key(KEY_SPACE)
		return
	begin()
	match id:
		"shutter":
			mode = Mode.SHUTTER
			preview = aperture
			sound("metal",270,0.18)
			note("← 窄缝　→ 敞开　空格留在此档　Esc 还原",0)
		"budget":
			mode = Mode.LEDGER
			reserved = saved_split if credit>0 else 0
			_ledger_hint()
		_:
			round_no = 1
			rounds = 2 if credit>0 else 1
			previous.clear()
			_start_round()


func _ledger_hint() -> void:
	note("两轮各五响　← → 首轮预听 %d 次，次轮留 %d 次　空格登记" % [reserved,2-reserved],0)


func _start_round() -> void:
	mode = Mode.LISTEN
	results.clear()
	beats.assign([false,true,true,false,true])
	beats.shuffle()
	_arm()


func _arm() -> void:
	timer = randf_range(1.05,1.90)
	signal_state = SignalState.WAITING
	shown_at = 0
	predicted = rounds==2 and credit>0 and (round_no==2 or reserved>0)
	if predicted:
		credit -= 1
		if round_no==1:
			reserved -= 1
		var next := beats[results.size()]
		sound("wood",620 if next else 270,0.17,0.32)
		note("预听 · 下一声是%s　等门环动了再判断　余 %d 枚" % ["实响" if next else "回音",credit],0)
	else:
		note("第 %d 轮　%d / 5　实心菱形按空格，空环别按　Esc 退出" % [round_no,results.size()+1],0)


func _summary(values: Array[int]) -> String:
	var times := values.filter(func(a):return a>=0)
	times.sort()
	var stat := "—"
	var n := times.size()
	if n>0:
		stat = "%d ms" % int((times[n/2]+times[(n-1)/2])*0.5)
	return "正确 %d / 5　中位 %s" % [n+values.count(FALSE_RING),stat]


func _record(value: int) -> void:
	results.append(value)
	timer = 0.48
	signal_state = SignalState.RELEASE
	echo = 0
	var ok := value>=0 or value==FALSE_RING
	response = "%d ms" % value if value>=0 else {TOO_SOON:"抢按",LATE:"超时",FALSE_RING:"听出回音",WRONG:"空环误按"}.get(value,"")
	sound("bell" if ok else "wood",726 if ok else 153,0.20)
	if not ok:
		shake = 0.25
	note(response + "　·　" + _summary(results),0)
	refresh()


func _leave() -> void:
	cancel()
	finish()


func cancel() -> void:
	if mode==Mode.LEDGER:
		reserved=saved_split
	if mode in [Mode.LISTEN,Mode.INTERVAL,Mode.TOTAL]:
		credit = 0
		reserved = 0
	preview = aperture
	mode = Mode.WALK
	timer = 0.0
	echo = 0.0
	predicted = false
	signal_state = SignalState.WAITING


func key(code: Key) -> void:
	var left := code in [KEY_LEFT,KEY_A]
	var right := code in [KEY_RIGHT,KEY_D]
	var confirm := code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
	match mode:
		Mode.SHUTTER:
			if left or right:
				var to := 0 if left else 1
				sound("wood",190 if to==preview else 354,0.15)
				swing = 0.42
				preview = to
				note(("窄缝" if preview==0 else "敞开") + "　左右调节　空格确认　Esc 复原",0)
			elif confirm:
				aperture=preview
				_leave()
				note("百叶扣紧了。" if aperture==0 else "风和街声涌了进来。")
		Mode.LEDGER:
			if left or right:
				var value := clampi(reserved+(1 if right else -1),0,2)
				if value==reserved:
					bump=0.28
					sound("wood",130)
				else:
					reserved=value
					sound("wood",393+51*reserved,0.15)
				_ledger_hint()
			elif confirm:
				credit=2
				saved_split=reserved
				mode=Mode.WALK
				finish()
				note("两枚筹码已登记。去右上方的圆盘按 E 开始。",4)
		Mode.LISTEN:
			if not confirm:
				note("实心菱形按空格。空心圆环等它消失。",0)
			elif signal_state==SignalState.WAITING:
				_record(TOO_SOON)
			elif signal_state==SignalState.VISIBLE:
				if not shown_at:
					_record(TOO_SOON)
				elif not beats[results.size()]:
					_record(WRONG)
				else:
					var ms := Time.get_ticks_msec()-shown_at
					_record(ms if ms<=2000 else LATE)
			else:
				sound("wood",120,0.07,0.2)
		Mode.INTERVAL:
			if confirm:
				previous.assign(results)
				round_no=2
				_start_round()
		Mode.TOTAL:
			if confirm:
				_leave()
				note("成绩已记在柜台。可在南桌重新登记。")


func tick(dt: float) -> void:
	gap = move_toward(gap,float(preview),dt*3.5)
	bump = maxf(0,bump-dt)
	shake = maxf(0,shake-dt)
	swing = maxf(0,swing-dt)
	dust_age += dt
	ambience("street",0.21+gap*0.33 if not active else 0.10)
	if mode!=Mode.LISTEN:
		return
	if echo>0.0:
		echo -= dt
		if echo<=0.0:
			sound("metal",341,0.18,0.31)
	timer-=dt
	if timer>0:
		return
	match signal_state:
		SignalState.WAITING:
			var solid := beats[results.size()]
			signal_state=SignalState.VISIBLE
			predicted=false
			swing=0.37
			timer=2.0 if solid else 0.96
			sound("metal",747 if solid else 366,0.19,0.6)
			if not solid:
				echo=0.16
			note("菱形按空格　圆环不按",0)
			refresh()
			if DisplayServer.get_name()=="headless":
				_signal_frame()
			else:
				RenderingServer.frame_post_draw.connect(_signal_frame,CONNECT_ONE_SHOT)
		SignalState.VISIBLE:
			_record(LATE if beats[results.size()] else FALSE_RING)
		SignalState.RELEASE:
			if results.size()<5:
				_arm()
			else:
				mode=Mode.INTERVAL if round_no<rounds else Mode.TOTAL
				if mode==Mode.TOTAL:
					credit=0
				note("首轮结束，空格继续下一轮。" if mode==Mode.INTERVAL else "空格合上成绩册　Esc 离开",0)
				sound("chord",293,0.5)

func _signal_frame() -> void:
	# Start at the rendered cue, not at the request for the next draw.
	if mode==Mode.LISTEN and signal_state==SignalState.VISIBLE:
		shown_at=Time.get_ticks_msec()


func paint() -> void:
	r(0,-36,480,324,"66534e")
	for j in 9:
		for k in range(-1,10):
			var offset := k*48+(j%2)*24
			var x := maxi(offset,0)
			var w := mini(480,offset+48)-x
			if w<2:
				continue
			var y := j*32
			var variety := posmod(j*5+k*11+j*k,4)
			r(x+1,y+1,w-1,31,["a08b79","aa9481","ae9982","a38e78"][variety])
			r(x+3,y+1,w-4,1,"dbb993")
			r(x+3,y+30,w-4,1,"74635e")
			r(x+5+variety,y+8+variety*3,6,2,"e9d2b329")
			if variety==0:
				l(x+3,y+2,x+6,y+9,"7760586b")
				r(x+7,y+9,4,1,"876f6055")
	r(0,0,480,14,"473f4e55")
	r(0,-36,480,36,"d6b897")
	for j in 75:
		var x := j*67%476
		r(x,-34+j*j%33,3+j%3,1+j%2,"ad857461")
	for k in [0,303,449]:
		r(k,-36,26,43,"aa7859")
		for j in 4:
			r(k+1,-35+j*11,24,9,"d7ab7d")
	r(330,-36,114,44,"764f46")
	for y in range(-33,6,4):
		r(332,y,110,3,"b6a591")
		r(333,y,108,1,"e5c298")
	r(318,-36,137,5,"805745")
	poly([[324,-32],[448,-32],[459,-12],[314,-12]],"b95136")
	r(314,-13,145,6,"883e35")
	r(318,-12,136,2,"e5784c")
	l(333,-8,349,6,INK,2)
	l(441,-8,424,6,INK,2)
	# The moving shadow is cast by the same louvres that frame the street.
	var sun_left := 151-26*gap
	var sun_right := 194+25*gap
	poly([[sun_left,12],[sun_right,12],[386,256],[sun_left+121,256]],"ffda8e9c")
	poly([[sun_left,12],[sun_right,12],[sun_right+132,222],[sun_left+109,222]],"ffe7a844")
	for i in 5:
		var x := lerpf(sun_left,sun_right,i/5.0)
		l(x,25,x+120+i*5,240,"79563e55",roundi(6-4*gap))
	for n in 27:
		var v := fposmod(n*0.618+dust_age*(0.035+0.003*(n%5)),1.0)
		var u := float(n*23%27)/27.0
		r(lerpf(sun_left,sun_right,u)+v*127,48+v*171,1+n%2,1,"fff8cbbb")
	for j in 29:
		var x := 6+(43*j)%459
		var y := 5+posmod(17*j*j+9*j,39)
		r(x,y,2+j%7,2,"5e47443f")
		r(x+3,y+2,5,1,"ebcc9b64")
	e(420,224,27,15,"766662")
	e(420,223,24,13,"524d51")
	e(420,223,21,11,"827469")
	for k in range(-2,3):
		var extent := 15-absi(k)*3
		r(420-extent,222+k*4,2*extent,2,"413c40")
	# Worn area paint and the cool shade hug the edge, away from the door.
	for k in 59:
		if k%7!=3:
			var a := k*TAU/59.0
			l(282+cos(a)*62,180+sin(a)*28,282+cos(a+0.11)*62,180+sin(a+0.11)*28,"b44d3199",4)
	for d in [-1,1]:
		l(282+d*30,163,282-d*30,196,"b54e319c",6)
	r(0,272,480,16,"46394732")
	r(0,284,480,4,"44303a7d")


func _street() -> void:
	# A shallow model built inside the 5-cell display. Different depths shift with the visitor.
	var parallax := 0
	if is_instance_valid(player):
		parallax = clampi(roundi((to_local(player.global_position).x-168)*0.08),-12,12)
	var x := 168 + parallax
	r(48,-35,240,80,INK)
	r(78,-31,180,64,"9ed5ed")
	for j in 6:
		var height := 16+(j*13)%16
		var bx := x-78+j*27
		r(bx,15-height,28,height,"e2b781")
		r(bx,12-height,28,3,"ffe0ac")
		r(bx+24,15-height,4,height,"be8b64")
		r(bx+4,6-height,5,7,"f1d19c")
		r(bx+6,17-height,4,8,"765343")
		r(bx+13,17-height,6,8,"996956")
		r(bx+2,11-height,5,2,"b18155")
	l(84,-26,x+18,-14,"624a49")
	l(x+18,-14,249,-28,"624a49")
	r(78,13,180,18,"ffdb99")
	poly([[128,17],[152,13],[181,14],[193,23],[150,24]],"d6a66b")
	for i in 3:
		r(x-18+i*11,21+i,7,1,"c69060")
	# Palm and sunlit truck, kept behind the ironwork.
	l(x+24,11,x+22,-16,"754d35",3)
	for d in [-1,1]:
		var palm := x+22
		for j in 3:
			var a:int = -24+j*5
			poly([[palm,-15],[palm+9*d,a],[palm+18*d,a+5],[palm+7*d,a+4]],"577041" if j%2 else "698648")
	var truck := 146 + parallax/2
	r(truck,5,35,11,"a48b78")
	r(truck+1,3,12,13,"adc5bf")
	r(truck+3,4,7,5,"60717a")
	r(truck+13,7,23,6,"c5ccc3")
	r(truck+11,7,2,8,"8c9d94")
	for j in [5,29]:
		e(truck+j,16,4,4,"493940")
		e(truck+j,16,2,2,"b3aa99")
	var open := 18+int(gap*30)
	for d: int in [-1,1]:
		var side := 168+open*d
		var xx := side if d>0 else 60
		var w := 276-side if d>0 else side-60
		r(xx,-31,w,66,"482d2e")
		for i in range(2,w-1,10):
			r(xx+i,-30,mini(w-i-1,9),63,"704837" if i%3 else "81553e")
			r(xx+i+2,-23,1,14+i%17,"a96e49")
			r(xx+i+4,4,1,20,"533036")
			r(xx+i+1,-21,1,36,"bd885442")
			r(xx+i+3,10+i%5,2,6,"bd885451")
		l(xx+4,22,xx+w-3,-16,"392f32",5)
		l(xx+4,20,xx+w-3,-18,"ad7d53",2)
		for yy in [-23,7,23]:
			r(xx,yy,w,5,INK)
			r(xx+2,yy,w-4,1,"947764")
			for k in range(5,w-2,13):
				r(xx+k,yy+1,2,2,"bb9767")
		r(side-3,-33,6,67,METAL)
		r(side-d*3,-31,2,65,"ffcf80")
		var ax := side + d*12
		var sx := ax+roundi(swing*10*sin(t*27))
		e(sx,7,9,10,INK)
		e(sx,7,7,8,"be9868" if gap>0.4 else "847167")
		e(sx,7,5,6,"432d2d")
		r(ax-3,-6,6,8,INK)
		r(ax-2,-5,4,4,TIN)
	l(10,-32,39,-25,METAL,2)
	l(39,-25,80,-31,METAL,1)
	r(7,-25,35,6,"714434")
	r(10,-19,28,32,"72533b")
	for i in 6:
		r(10,-18+5*i,28,4,"af714b")
	r(301,-25,18,4,INK)
	r(314,-22,3,9,INK)
	e(315,-12,9,4,METAL)
	e(315,-10,6,2,"e4c99c")
	# Ribbed blue shutter at the edge of the opening.
	for z in [46,260]:
		r(z,-35,30,78,"47383e")
		r(z+2,-32,26,67,"426079" if z==46 else "917058")
		for k in 3:
			r(z+5+8*k,-31,2,66,"6e8ea3" if z==46 else "c89864")
			r(z+7+8*k,-31,1,66,"302d39")
		r(z,-34,30,3,"e1b584")
	r(43,31,250,14,"51383b")
	r(44,31,248,3,"e0ab71")
	r(44,35,248,3,"ab7151")
	for i in 5:
		var u := 102+i*31
		r(u,36,22,7,INK)
		if i<results.size():
			var value := results[i]
			r(u+2,38,18,3,SEA if value>=0 or value==FALSE_RING else MISS)
			if value<0 and value!=FALSE_RING:
				l(u+6,35,u+16,43,HONEY,2)
	e(162,37,60,14,"ffe4a024")


func item(id: String) -> void:
	if id=="display":
		_street()
	elif id=="reflex":
		var dx := int(sin(97*t)*shake*13)
		r(338,49,95,48,"34243680")
		r(339+dx,14,90,76,INK)
		r(342+dx,17,84,66,"567282")
		r(342+dx,17,84,3,"b7bebe")
		r(345+dx,24,78,53,"273746")
		e(384+dx,49,25,24,"ba8556")
		e(384+dx,49,23,22,"182537")
		for j in range(5):
			r(352+j*14,80,9,3,SEA if j<results.size() else INK)
		_cue(384+dx,49)
	elif id=="bookdesk":
		r(49,188,146,50,"34223470")
		r(48,179,144,56,INK)
		r(50,182,140,41,"b77b4b")
		r(50,183,140,3,"e9b972")
		for x in [85,121]:
			r(x,188,35,29,"ffddac")
			for j in 4:
				r(x+6,193+5*j,21-j,2,"967453")
		for j in 2:
			e(165+j*13,211,6,5,INK)
			if credit>j:
				e(165+j*13,209,5,4,HONEY)
		r(62,197,8,17,"273d54")
		l(67,202,59,179,"e0d19c",3)


func _cue(x: int,y: int) -> void:
	if mode==Mode.LISTEN and signal_state==SignalState.VISIBLE:
		if beats[results.size()]:
			halo(x,y,53,48,"ffd38d84")
			poly([[x,y-19],[x+17,y],[x,y+19],[x-17,y]],"fff4b4")
		else:
			for radius in [18,10]:
				e(x,y,radius,radius,SEA)
				e(x,y,radius-2,radius-2,"192735")
	elif shake>0:
		l(x-10,y-10,x+10,y+10,MISS,4)
		l(x-10,y+10,x+10,y-10,MISS,4)
	else:
		for j in range(-1,2):
			r(x-8+j*9,y-2,4,4,"90a2a4")


func front() -> void:
	if not active or mode in [Mode.WALK,Mode.SHUTTER]:
		return
	var c := focal()
	if mode==Mode.LISTEN:
		var px := int(c.x)+21
		var py := int(c.y)+94
		r(px-76,py-16,152,33,INK)
		for i in 5:
			var x := px-60+i*26
			r(x,py-9,20,17,METAL)
			if i<results.size():
				var v := results[i]
				if v==FALSE_RING:
					e(x+10,py,6,6,SEA)
					e(x+10,py,3,3,METAL)
				elif v<0:
					l(x+5,py-5,x+15,py+4,MISS,3)
					l(x+5,py+4,x+15,py-5,MISS,3)
				else:
					poly([[x+10,py-6],[x+16,py],[x+10,py+6],[x+4,py]],HONEY)
			elif i==results.size():
				r(x,py+10,20,2,HONEY)
		return
	var x := int(c.x)-138
	var y := int(c.y)-60
	r(x-3,y+3,282,129,"211524a8")
	r(x,y,276,124,INK)
	r(x+2,y+2,272,119,"cc9264")
	r(x+5,y+5,266,113,"ead3a9")
	r(x+8,y+33,260,1,"b48466")
	var book := mode==Mode.LEDGER
	label_at(x+17,y+25,"预听账本　/　两轮各五响" if book else "听辨记录　/　沙城正午",16,INK)
	for i in 2:
		var yy := y+56+i*26
		if book:
			label_at(x+18,yy,"首轮" if i==0 else "次轮",14,INK)
			for j in 2:
				var u := x+126+j*28+int(sin(t*64)*bump*10)
				e(u,yy-6,10,10,"a67852")
				if (i==0 and j<reserved) or (i==1 and j>=reserved):
					e(u,yy-7,8,8,"ffe08a")
					r(u-1,yy-10,3,7,"a55f3b")
		else:
			var line := ""
			if not previous.is_empty():
				line = _summary(previous) if i==0 else _summary(results)
			elif i==0:
				line = _summary(results)
			elif mode==Mode.INTERVAL:
				line = "次轮保留 %d 枚预听筹码" % credit
			else:
				line = "空心回音不计入反应中位数"
			label_at(x+15,yy,line,14,INK)
	label_at(x+16,y+108,"每枚在一响前给出一次提示" if book else "仅记录实心菱形的有效按键",12,"704237")
