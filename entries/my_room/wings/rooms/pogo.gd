extends "res://entries/my_room/wings/exhibit.gd"
## 雨落第三声。进门循纸片到北柜取图、另取笔。南椅坐下，才把走过的路添回纸上。
## 窗椅光影参考 https://www.grouvee.com/status/75093/
## 地图的线段由本层足迹产生。三铃只在选择练习后显现。

const ROOM_EDITION := 3
const INK := "080c1d"
const DARK := "151d36"
const SLATE := "324972"
const FROST := "c0e3ff"
const PEARL := "f7fcff"
const GOLD := "ffdfa3"
const CENTERS := [Vector2(120,194),Vector2(194,170),Vector2(270,144)]
const HIT_FROM := 0.88
const HIT_UNTIL := 1.35
const HUM := [293.66,349.23,392.0,329.63]

var seated := false
var practicing := false
var choice := 0
var has_chart := false
var has_pen := false
var visited: Array[Vector4i] = []
var inked := 0
var _known := {}
var _last := Vector2i(-1,-1)
var _progress := 0.0
var _rest := 0.0
var _phrase := 0
var _next_hum := 0.0
var strikes := 0
var phase := 0.0
var splash := 0.0
var ringing := 0.0
var _guest: Sprite2D
var _sheet := CharacterSheet.new()


func use(id: String) -> void:
	if seated:
		cancel()
		finish()
		sound("cloth")
		note("你从长椅上起身。")
	elif practicing:
		_strike()
	elif active:
		_choose()
	elif id == "bench":
		begin()
		seated = true
		_progress = 0.0
		_rest = 0.0
		# Keep the physical player on the approach tile so E and Esc stay usable.
		# Display its own seated animation at the cushion instead of moving into a collider.
		if not is_instance_valid(_guest):
			_guest = Sprite2D.new()
			_guest.name = "RestingVisitor"
			_guest.position = Vector2(379,323)
			_guest.offset = Vector2(0,-48)
			_guest.z_index = 1
			_guest.hframes = CharacterSheet.SHEET_COLS
			_guest.vframes = CharacterSheet.SHEET_ROWS
			add_child(_guest)
		_guest.texture = player.sheet
		_guest.frame = _sheet.frame_index("sit", CharacterSheet.DIR_LEFT,0)
		_guest.show()
		player.get_node("Sprite").hide()
		sound("wood",196,0.58,0.36)
		if not has_chart:
			note("听一会儿雨。循散页去北柜取底图。　E 起身",0)
		elif not has_pen:
			note("纸面上留着空白。北柜还有一支羽毛笔。　E 起身",0)
		elif inked == visited.size():
			note("雨渐渐远了。再走一段，回来补图。　E 起身",0)
		else:
			note("窗外雨声渐远，笔尖落在纸上。　E 起身",0)
	else:
		begin()
		choice = 0 if not has_chart else (1 if not has_pen else 2)
		sound("leaf")
		_hint()


func _hint() -> void:
	var held := "底图已收好" if has_chart else "取一张底图"
	if choice == 1:
		held = "笔已收好" if has_pen else "领一支羽毛笔"
	if choice == 2:
		held = "展开三只雨铃"
	note("← → 挑选　E / 空格 " + held + "　Esc 合上",0)


func _choose() -> void:
	if choice==2:
		practicing = true
		strikes = 0
		phase = 0.0
		splash = 0.0
		ringing = 0.0
		sound("bell",329.63)
		note("等白环与铃沿重合，按 ↓ 让水珠回弹。　Esc 离开",0)
		return
	if (choice==0 and has_chart) or (choice==1 and has_pen):
		sound("wood",170)
		note("已经收在图袋里了。　← → 换一格　Esc 合上",0)
		return
	has_chart = has_chart or choice==0
	has_pen = has_pen or choice==1
	sound("leaf")
	if has_chart and has_pen:
		note("走一段路，在右下的长椅上补图。　Esc 合上　%s 练铃" % ("→" if choice==1 else "←"),0)
	else:
		note("底图已收好。　→ 领笔　Esc 先去歇脚" if has_chart else "收下羽毛笔。　← 取底图　Esc 合上",0)


func cancel() -> void:
	if seated:
		seated = false
		_guest.hide()
		if is_instance_valid(player):
			player.get_node("Sprite").show()
	else:
		practicing = false
		strikes = 0
		phase = 0.0
		splash = 0.0
		ringing = 0.0


func key(code: Key) -> void:
	if seated:
		if code in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			use("bench")
		else:
			note("按 E 起身，才能继续走动。",0)
	elif not practicing:
		if code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
			choice = posmod(choice + (-1 if code in [KEY_LEFT,KEY_A] else 1),3)
			sound("leaf",410,0.14,0.34)
			_hint()
		elif code in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			_choose()
		else:
			_hint()
	elif code in [KEY_DOWN, KEY_S, KEY_SPACE]:
		_strike()
	else:
		note("看铃沿的白圈，重合时按 ↓。　Esc 离开",0)


func _miss(early: bool) -> void:
	splash = 0.40
	phase = 0.0
	sound("water",147.0,0.18)
	note(("太快了，等白环收紧。" if early else "水珠落空，再跟一次。") + "　↓ 回弹　Esc 离开",0)


func _strike() -> void:
	if not active or seated or splash > 0.0:
		return
	if phase < HIT_FROM or phase > HIT_UNTIL:
		_miss(phase < HIT_FROM)
		return
	sound("bell",[523.25,659.25,783.99][strikes],0.64)
	strikes += 1
	phase = 0.0
	ringing = 0.62
	if strikes == 3:
		practicing = false
		finish()
		note("三铃合唱了一声，又只剩下雨。")
	else:
		note("已点亮 %d / 3　等下一圈合拢，再按 ↓。　Esc 离开" % strikes,0)


func _trace(feet: Vector2) -> void:
	# Remember a crossing once in either direction. Never connect disjoint locations.
	var cell := Vector2i((feet/48.0).floor())
	var diff := (cell-_last).abs()
	if cell != _last and _last.x>=0 and maxi(diff.x,diff.y)==1:
		var edge := Vector4i(_last.x,_last.y,cell.x,cell.y)
		if not _known.has(edge):
			_known[edge] = true
			_known[Vector4i(cell.x,cell.y,_last.x,_last.y)] = true
			visited.append(edge)
	_last = cell


func tick(dt: float) -> void:
	if not is_instance_valid(player):
		return
	var feet := to_local(player.global_position)
	if not Rect2(0,0,480,384).has_point(feet):
		ambience("rain",0.0)
		_last = Vector2i(-1,-1)
		if not active:
			strikes = 0
		return
	_rest = move_toward(_rest,1.0 if seated else 0.0,dt*1.2)
	var near_window := 1.0-clampf(feet.distance_to(Vector2(355,260))/450.0,0.0,1.0)
	ambience("rain",(0.14+near_window*0.4)*(1.0-_rest*0.64))
	if not active:
		_trace(feet)
		var near_desk := 1.0-clampf(feet.distance_to(Vector2(190,44))/245.0,0.0,1.0)
		if not has_chart and near_desk>0.0 and t>=_next_hum:
			sound("chord",HUM[_phrase],0.51,0.27*near_desk)
			_phrase = (_phrase+1)%4
			_next_hum = t+(3.7 if _phrase==0 else 0.56)
	ringing = maxf(0.0,ringing-dt)
	if seated:
		_guest.frame = _sheet.frame_index("sit",CharacterSheet.DIR_LEFT,int(t*4.0)%6)
		if has_chart and has_pen and _rest>=0.7 and inked<visited.size():
			_progress += dt*clampf((visited.size()-inked)*0.5,5.0,18.0)
			if _progress>=1.0:
				inked += 1
				_progress = 0.0
				if inked==visited.size():
					sound("leaf",520,0.38)
					note("墨迹慢慢干了。路已添在底图上。　E 起身",0)
				elif inked%3==1:
					sound("cloth",250,0.16,0.23)
	elif practicing:
		if splash > 0.0:
			splash = maxf(0.0,splash-dt)
			return
		phase += dt
		if phase > HIT_UNTIL:
			_miss(false)


func _arc(x: float, y: float, rx: float, ry: float, start: float, stop: float, c: String, weight := 1) -> void:
	var prev := Vector2(x + cos(start)*rx, y + sin(start)*ry)
	var steps := maxi(5,ceili(absf(stop-start)*maxf(rx,ry)*0.44))
	for i in range(1,steps+1):
		var a := lerpf(start,stop,float(i)/steps)
		var at := Vector2(x+cos(a)*rx,y+sin(a)*ry)
		l(prev.x,prev.y,at.x,at.y,c,weight)
		prev = at


func _tower(x:int, bottom:int, high:int, c:String) -> void:
	r(x-5,bottom-high,10,high,c)
	poly([[x-7,bottom-high],[x,bottom-high-14],[x+7,bottom-high]],c)
	r(x,bottom-high-18,1,10,c)
	r(x-2,bottom-high+2,1,4,"bbdcf99a")


func _arch(x:int) -> void:
	poly([[x-40,8],[x-34,-10],[x-20,-22],[x,-34],[x+20,-22],[x+34,-10],[x+40,8],[x+40,40],[x-40,40]],"50689b")
	halo(x,26,42,56,"d0e3ff6f")
	for k in range(-2,3):
		_tower(x+k*14,40,11+posmod(x/6+k*23,21),"3f55818c")
	for j in 13:
		var dx := posmod(j*31+x,72)-36
		var dy := int(fposmod(t*(53+j*3)+13*j,44.0))-10
		l(x+dx,dy,x+dx-1,dy+5,"dbefff85")
	for signum in [-1,1]:
		var d: int = signum
		for offset in [0,5]:
			var h: int = -32 + offset
			l(x,h,x+d*22,h+14,DARK,2)
			l(x+d*22,h+14,x+d*33,h+28,DARK,2)
			l(x+d*33,h+28,x+d*38,h+46,DARK,2)
		l(x+d*15,-15,x+d*15,39,"26365a",2)
		for sy in [1,25]:
			l(x+d*36,sy-8,x,sy+3,"28395d",2)
			l(x+d*34,sy-6,x,sy+5,"a3b8e1")
	r(x-1,-30,2,70,DARK)
	poly([[x,-25],[x+5,-15],[x,-9],[x-5,-15]],INK)
	r(x-1,-20,2,5,FROST)
	# The staggered ribbons wind around each column.
	r(x-48,-35,11,78,INK)
	for row in range(-29,32,10):
		l(x-47,row+8,x-39,row,SLATE,3)
		l(x-46,row+9,x-38,row+1,"7b86ac")


func _east_glass() -> void:
	# The window turns down the east edge. Its other two bays are a floor reflection.
	poly([[268,171],[460,61],[478,61],[478,301],[268,301]],"18203c87")
	for bay in 3:
		var x := 295+bay*73
		var y := 145-bay*21
		var base := 295
		var glass := "697da05c" if bay<2 else "5d7191b0"
		poly([[x-33,base],[x-33,y+39],[x-23,y+18],[x,y],[x+23,y+18],[x+33,y+39],[x+33,base]],glass)
		for j in 5:
			var u := x-28+j*13
			var ty := 218+posmod(j*19+bay*11,26)
			_tower(u,ty,18+(j*11+bay*13)%19,"32345d83")
		for j in 16:
			var u := x+posmod(j*43,58)-29
			var v := y+42+int(fposmod(t*(52+j*3)+j*29,base-y-50))
			l(u,v,u-1,v+7,"d7e8ff69")
		for d: int in [-1,1]:
			for off: int in [0,5]:
				var tone_c := "171933b5" if off==0 else "38467297"
				l(x,y+off,x+d*22,y+17+off,tone_c,2)
				l(x+d*22,y+17+off,x+d*33,y+39+off,tone_c,2)
				l(x+d*33,y+39+off,x+d*33,base,tone_c,2)
			l(x+d*16,y+18,x+d*16,base,"293256ab",2)
			for v in [y+56,y+80]:
				l(x+d*29,v-10,x,v,"384770",2)
				l(x+d*29,v-9,x,v+1,"93aadb66")
		var sx := x+32
		r(sx,y+39,7,base-y-39,"1a213eaa")
		for q in range(y+42,base-7,10):
			l(sx,q+5,sx+6,q,"6a7db372",2)
	halo(361,263,114,83,"d2cdffb8")
	halo(353,273,73,43,"f5e6ffc4")
	for k in range(18):
		var u := 209+(k*43)%258
		var y := 289+(k*19)%46
		r(u,y,9+k%6,1,"aac6ed44")
	# High, offset pendants. The quiet rest animation damps their motion.
	for j in 2:
		var x := 334+j*79
		var y := 212-j*32
		var sway := roundi((1.0-_rest)*sin(t*1.6+j*1.3)*3)
		l(x,y-57,x+sway,y-12,"1a2239",2)
		x += sway
		halo(x,y,28,35,"eee7ffac")
		_arc(x,y-10,7,7,0,TAU,INK,2)
		e(x,y,8,10,INK)
		e(x,y,6,8,"aabedf")
		e(x,y,4,6,PEARL)
		r(x-8,y-5,17,2,INK)
		poly([[x-3,y+10],[x+3,y+10],[x,y+18]],INK)


func _page(x:int,y:int,curl:int) -> void:
	r(x+2,y+3,17,10,"131931a8")
	poly([[x,y],[x+16,y-2],[x+17,y+8],[x+1,y+11]],"c1b799")
	poly([[x+11,y-1],[x+16,y-2-curl],[x+18,y+3]],"f1e4c0")
	l(x+3,y+2,x+10,y+1,"75666a")
	l(x+3,y+5,x+14,y+4,"77616a")


func _quill(x:int,y:int) -> void:
	poly([[x,y],[x+3,y-14],[x+11,y-23],[x+17,y-25],[x+16,y-15],[x+9,y-10],[x+13,y-10]],"5b4c61")
	poly([[x+2,y-4],[x+6,y-17],[x+17,y-25],[x+13,y-16]],"edead8")
	l(x,y,x+14,y-20,"cca570",2)


func paint() -> void:
	r(0,0,480,384,"10162b")
	for j in range(14):
		for i in range(9):
			var left := i*60 - (j%2)*30
			var x := maxi(0,left)
			var w := mini(480,left+59)-x
			var y := j*28
			var h := mini(27,384-y)
			if w<2:
				continue
			r(x,y,w,h,["202c46","24334d","273657","263553"][(i+3*j)%4])
			r(x+1,y+1,w-2,1,"58699288")
			r(x+3,y+h-3,w-6,3,"141b3266")
			r(x+w/4,y+8,w/3,1,"7d92b52f")
	r(0,-35,480,80,INK)
	for x in [48,144,240,336,432]:
		_arch(x)
		# Broken reflections on the floor, keeping the west aperture clear.
		halo(x,74,61,109,"799cd655")
		poly([[x-29,44],[x+30,44],[x+10,154],[x-43,205]],"99ceff10")
		for j in 9:
			r(x-28+(j*19)%35,54+j*10,6+j,1,"9abbee40")
	r(0,40,480,6,INK)
	r(0,40,480,2,"6478a4")
	r(475,-35,5,79,INK)
	for j in 5:
		r(0,367+j*3,480,3,["475d88",DARK,"283451",INK,"101528"][j])
	for j in 30:
		var x := 8+j*16
		l(x-8,369,x,374,INK,2)
		l(x+8,369,x,374,INK,2)
	poly([[392,40],[438,40],[338,283],[205,308]],"a7ccec15")
	poly([[449,40],[470,40],[395,293],[349,316]],"d8dcff16")
	_east_glass()
	for j in 3:
		_page(38+j*39,152-j*38,roundi(2*sin(t*2.8+j*1.7)))
	for i in 6:
		var x := 35+(i*97)%412
		var y := 219+(i*53)%119
		var wave := fposmod(t*0.62+i*0.43,1.0)
		if x < 282:
			_arc(x,y,16*wave,4*wave,0.0,TAU,"accffb55")
			l(x-9,y+5,x+4,y+5,"759be166")
	for j in 17:
		var px := 9+posmod(j*83,451)
		var py := 68+int(fposmod(j*31-t*8,277))
		r(px,py,2,2,"b4d8fda8")
	if practicing or (not active and strikes==3 and ringing>0):
		for i in 3:
			_rainbell(i)


func item(id: String) -> void:
	if id == "repair":
		_bench()
	elif id == "blade":
		e(192,47,94,6,"070c1f70")
		r(98,14,188,33,INK)
		r(101,16,182,5,"526b91")
		r(103,22,178,18,DARK)
		for i in 4:
			var x := 122+i*46
			r(x-18,25,38,13,"273859")
			r(x-16,26,34,9,"14192c")
			r(x-2,29,4,4,"cd9c55")
		for j in 6:
			var x := 105+j*13
			r(x,0+j%2*3,11,18,INK)
			r(x+2,1+j%2*3,8,15,["685066","745641","33485d"][j%3])
			r(x+3,5+j%2*3,6,2,"be9868")
		r(184,7,42,11,"27304a")
		r(236,10,38,4,"27304a")
		if not has_chart:
			_page(187,8,1)
			_page(204,7,0)
		if not has_pen:
			_quill(239,15)
		r(265,5,9,12,INK)
		r(267,7,5,4,"867496")
		r(98,42,188,2,"4e6285")


func _bench() -> void:
	e(363,333,74,9,"080a1b68")
	for side in [-1,1]:
		var d: int = side
		for front_leg in 2:
			var x := 360+d*(50+front_leg*8)
			var y := 325+front_leg*9
			e(x,y,10,3,"0c1026ce")
			l(x-d*4,304,x,y-2,INK,4)
			l(x-d*2,307,x+1,y-4,"3d486f")
			r(x-4,y-3,9,3,INK)
		var end_x := 360+d*61
		r(end_x-2,260,4,44,INK)
		e(end_x,260,4,4,INK)
		r(end_x-1,258,2,2,FROST)
	# The s-shaped ironwork is hollow, so rain-light shines between branches.
	r(298,260,124,5,INK)
	r(302,260,116,1,"9cafcf")
	for j in 4:
		var x := 315+j*30
		for side in [-1,1]:
			var d: int = side
			l(x-d*8,278,x+d*7,293,INK,2)
			l(x-d*8,278,x+d*7,265,INK,2)
			_arc(x+d*7,271,6,5,0.1,TAU-0.5,INK,2)
			_arc(x+d*7,287,6,5,0.5,TAU-0.1,INK,2)
			r(x+d*7-1,272,3,3,INK)
		r(x-1,277,3,3,"9badcc")
	for side in [-1,1]:
		var d: int = side
		var edge := 360+d*61
		l(edge,274,edge+d*6,288,INK,4)
		_arc(edge+d*5,290,6,7,-PI,PI,INK,3)
		l(edge+d*5,296,edge+d*2,306,INK,4)
		r(edge+d*5-2,284,4,1,FROST)
	r(296,294,129,17,INK)
	for row in 3:
		r(300,295+row*4,121,2,"536389" if row!=2 else "879ac0")
	r(304,309,113,1,"364666")
	for k in [306,414]:
		r(k,307,2,2,"c3a57d")
	# One side lamp, brass chain and a tapered crystal suspended over its foot.
	e(287,325,11,4,"080b1e88")
	r(284,205,5,118,INK)
	r(282,219,9,5,INK)
	r(286,225,1,92,"596886")
	_arc(269,206,18,14,PI,TAU,INK,4)
	r(250,204,3,18,INK)
	for k in [208,214,220]:
		e(251,k,2,2,"7785ae")
	halo(251,236,32,36,"d6ddffac")
	poly([[251,218],[260,233],[251,251],[242,233]],INK)
	poly([[251,222],[257,233],[251,246],[245,233]],GOLD if seated or strikes==3 else FROST)
	r(250,228,2,10,PEARL)
	r(244,222,14,3,"b99768")
	r(280,319,13,5,INK)


func _rainbell(i:int) -> void:
	var x := int(CENTERS[i].x)
	var y := int(CENTERS[i].y)
	var done := i < strikes
	var c := GOLD if done else FROST
	e(x,y+13,30,6,"0c142880")
	halo(x,y,48,46,"f1bf728a" if done else "8fc7f95d")
	for side in [-1,1]:
		var d: int = side
		var rise := 22 if done else 3
		poly([[x+d*8,y],[x+d*35,y-rise],[x+d*30,y+1],[x+d*19,y+6]],INK)
		l(x+d*17,y,x+d*32,y-rise+3,c,2)
		l(x+d*18,y+4,x+d*27,y,c)
	poly([[x-19,y],[x+19,y],[x,y+25]],INK)
	l(x-12,y+3,x,y+17,SLATE,2)
	l(x+12,y+3,x,y+17,SLATE,2)
	e(x,y,21,8,INK)
	e(x,y-1,19,6,c)
	e(x,y-2,16,4,"3b5279")
	e(x,y+16,2,4,c)
	if done and i==strikes-1 and ringing>0:
		_arc(x,y,29+12*(1-ringing),15+10*(1-ringing),0,TAU,GOLD)


func _journal() -> void:
	# This paper holds only edges actually crossed. A short sit can leave part of it blank.
	r(41,137,182,171,"070b1e7e")
	r(36,132,182,171,INK)
	r(39,135,176,165,"baa078")
	r(43,138,168,159,"dcc89f")
	r(125,138,4,159,"90754c24")
	label_at(55,155,"雨廊手记",14,"463742")
	label_at(141,155,"笔" if has_pen else "缺笔",12,"845841")
	r(55,160,142,2,"907657")
	r(56,168,142,116,"937c60")
	r(58,170,138,112,"cbb58c")
	for j in range(7):
		r(58,184+j*14,138,1,"714f4833")
	r(86,170,56,13,"927556")
	r(142,254,42,14,"927556")
	r(54,198,6,26,"dcc89f")
	for j in range(10):
		for k in range(8):
			r(63+j*14,175+k*14,2,2,"68484945")
	for j in mini(visited.size(),inked+1):
		var edge := visited[j]
		var a := Vector2(64+edge.x*14,176+edge.y*14)
		var b := Vector2(64+edge.z*14,176+edge.w*14)
		if j==inked:
			b = a.lerp(b,_progress)
		if a!=b:
			l(a.x,a.y,b.x,b.y,"41455a",3)
		if j==inked and has_pen:
			_quill(int(b.x),int(b.y))
	label_at(55,295,"足迹  %d / %d" % [inked,visited.size()],12,"493748")


func _drawer() -> void:
	r(30,113,275,87,INK)
	r(32,115,271,83,"807465")
	r(34,117,267,79,DARK)
	label_at(121,136,"绘 图 人 的 柜 子",13,"d8c7a5")
	for i in 3:
		var x := 41+86*i
		var owned := (i==0 and has_chart) or (i==1 and has_pen)
		r(x,144,80,45,GOLD if choice==i else SLATE)
		r(x+2,146,76,41,"354667" if choice==i else INK)
		label_at(x+15,162,["区域底图","羽毛笔","三铃练习"][i],13,PEARL)
		label_at(x+22,181,"已入袋" if owned else ("练习" if i==2 else "取走"),12,GOLD if choice==i else FROST)


func front() -> void:
	if not active:
		return
	if seated:
		if has_chart:
			_journal()
		return
	if not practicing:
		_drawer()
		return
	var target: Vector2 = CENTERS[strikes]
	var x := target.x
	var y := target.y
	if splash>0.0:
		var u := 1.0-splash/0.40
		for j in 7:
			e(x+(j-3)*11*u,y+6-(22+j%3*4)*sin(PI*u),2,3,FROST)
		return
	var u := clampf(phase/HIT_FROM,0.0,1.0)
	var h := 1.0-u
	var ready := phase >= HIT_FROM
	var previous: Vector2 = CENTERS[strikes-1] if strikes>0 else target-Vector2(58,0)
	var bead := previous.lerp(target,u)
	bead.y -= 8+52*sin(PI*u)
	_arc(x,y,19+31*h,7+21*h,0,TAU,PEARL,3 if ready else 1)
	if ready:
		halo(x,y,41,30,"ccffffaa")
		poly([[x-8,y-34],[x,y-27],[x+8,y-34],[x,y-21]],PEARL)
	halo(bead.x,bead.y,18,21,"a2f4ffff")
	e(bead.x,bead.y,5,6,PEARL)
	r(bead.x-3,bead.y,3,3,"70c3ec")
