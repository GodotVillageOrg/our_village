extends "res://entries/my_room/wings/exhibit.gd"
## B1 瀑布下的金箱。地下木屋实机 https://note.com/rupi_tea/n/n63e572aca4da
## 岩口与薄瀑参考 https://terraria.wiki.gg/wiki/Liquidfalls
## 北板与南龛只管石轨。箱中的干木和一次返程为两份独立的纪念品。

const ROOM_EDITION := 3
const NORTH := Rect2(96,144,96,96)
const SOUTH := Rect2(288,288,96,96)
const ROOM := Rect2(0,0,480,528)
const FALL := Vector2(168,374)
const LANDING := Vector2(168,72)
const DARK := "1c161d"
const GOLD := "f3bf4b"
const LIGHT := "fff3ad"
const GREEN := "98eeac"
const SOIL := ["503832","604137","543830","523732","60413b"]
const STONE := ["443d42","625552","524951","4c4344"]
const CUES := [0.0,0.44,0.76]

enum Trial { SLEEP, RUNNING, STOPPED }
enum Menu { NONE, RETURN, JOIN }
var stage := Trial.SLEEP
var menu := Menu.NONE
var cycle := 0.0
var dust := 0.0
var hit_at := Vector2.ZERO
var on_plate := false
var inspected := false
var found := false
var opened := false
var can_return := false
var wood := false
var repaired := false
var slot := 0
var shimmer := 0.0
var knock := 0.0
var curtain := 1.0
var reveal := 0.0


func _ready() -> void:
	super._ready()
	# Static rock strata have their own canvas. Only the water, lighting and game
	# pieces participate in exhibit.refresh().
	var stone := Node2D.new()
	stone.name = "Strata"
	stone.z_index = -6
	stone.draw.connect(_draw_part.bind(stone,_ground))
	add_child(stone)


func use(id:String) -> void:
	if active:
		key(KEY_SPACE)
		return
	match id:
		"chest":
			if not opened:
				opened = true
				found = true
				wood = true
				can_return = true
				shimmer = 1.4
				sound("metal",825,0.54)
			elif not can_return:
				sound("wood",132)
				note("空箱盖上留着一道水痕。木梁已修好。" if repaired else "空箱。带着干木，到北边工作台修梁。")
				return
			_reset_rail()
			menu = Menu.RETURN
			begin()
			note(("干木已收好。" if wood else "")+"空格 用一次镜光回北侧工作台　Esc 留下，稍后再用",0)
		"workbench":
			if repaired:
				sound("wood",294)
				note("新梁严丝合缝。雨季来了，屋里也能留一块干地。")
			elif not wood:
				sound("wood",124)
				note("断梁少一截干木。沿左下方的水声去找旧矿屋。")
			else:
				slot = 0
				menu = Menu.JOIN
				begin()
				sound("wood",330)
				note("← → 移动干木，拼合缺口　空格 敲钉　Esc 收起",0)
		"main":
			inspected = true
			sound("stone",493)
			note("矿青石下藏着半颗旧木钉。循水声找左下方的横梁。",3.6)


func key(code:Key) -> void:
	if menu == Menu.RETURN:
		if code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
			_return_to_bench()
		else:
			note("按空格回北侧工作台，或 Esc 留在矿屋。",0)
	elif menu == Menu.JOIN:
		if code in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
			var direction := 1 if code in [KEY_RIGHT,KEY_D] else -1
			slot = clampi(slot+direction,0,2)
			sound("wood",285+slot*30)
			note("木纹对齐了。　空格 敲钉" if slot==1 else "两端还没接上。　← → 挪动干木",0)
		elif code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] and slot==1:
			wood = false
			repaired = true
			menu = Menu.NONE
			knock = 0.45
			finish()
			sound("wood",196,0.48)
			note("干木补好了断梁。从矿坑回来，认准浅色横木。")
		else:
			knock = 0.28
			sound("wood",98)
			note("钉子落空了。　← → 让浅木两端的钉眼对齐",0)


func _return_to_bench() -> void:
	var destination := to_global(LANDING)
	var test := PhysicsShapeQueryParameters2D.new()
	test.shape = player.get_node("CollisionShape2D").shape
	test.transform = Transform2D(0.0,destination+player.get_node("CollisionShape2D").position)
	test.collision_mask = 1|2|4
	test.exclude = [player.get_rid()]
	if not get_world_2d().direct_space_state.intersect_shape(test,1).is_empty():
		sound("stone",135)
		note("工作台前有人。镜光还在，空格重试或按 Esc 离开。",0)
		return
	can_return = false
	menu = Menu.NONE
	shimmer = 1.0
	player.velocity = Vector2.ZERO
	player.global_position = destination
	player.get_node("Camera2D").reset_smoothing()
	finish()
	sound("glass",698,0.65)
	note("镜光消散。　E 在工作台修梁" if wood else "镜光消散。新梁就在脚边。")


func cancel() -> void:
	menu = Menu.NONE
	sound("cloth",220)


func _unhandled_input(event: InputEvent) -> void:
	if not active and event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.echo:
		if stage == Trial.RUNNING:
			_reset_rail()
			sound("stone",196)
			note("滚石停在沟口。",1.6)
			get_viewport().set_input_as_handled()


func _reset_rail() -> void:
	stage = Trial.SLEEP
	cycle = 0.0
	dust = 0.0


func _rock_x() -> float:
	return 24.0+432.0*clampf((cycle-1.05)/2.0,0.0,1.0)


func tick(dt:float) -> void:
	dust = maxf(0,dust-dt)
	shimmer = maxf(0,shimmer-dt)
	knock = maxf(0,knock-dt)
	if not is_instance_valid(player):
		return
	var feet := to_local(player.global_position)
	if not ROOM.has_point(feet):
		ambience("stream",0.0)
		_reset_rail()
		on_plate = false
		return
	var distance := feet.distance_to(FALL)
	var near_fall := smoothstep(0.0,82.0,absf(feet.x-FALL.x)) if feet.y>287 else 1.0
	curtain = move_toward(curtain,0.20+0.8*near_fall,dt*4.8)
	reveal = move_toward(reveal,1.0-smoothstep(65.0,194.0,feet.distance_to(Vector2(96,411))),dt*3.3)
	var sheltered := feet.y>=342 and feet.x<159
	ambience("stream",(0.13+0.68*(1.0-smoothstep(20,385,distance)))*(0.28 if sheltered else 1.0))
	if not found and (sheltered or distance < 38.0):
		found = true
		sound("water",736,0.3)
		note("水幕后面有间木屋。箱扣没有上锁。",2.1)
	var stepping := NORTH.has_point(feet)
	if stepping and not on_plate and stage == Trial.SLEEP:
		stage = Trial.RUNNING
		cycle = 0.0
		note("三响后滚石向右。等它过去再走，右下踏板可停车。　Esc 停止",3.0)
	on_plate = stepping
	if stage != Trial.RUNNING:
		return
	if SOUTH.has_point(feet):
		stage = Trial.STOPPED
		sound("wood",345)
		note("滚石停了。沿水痕去左边的矿屋。",2.2)
		return
	var before := cycle
	cycle = fmod(cycle+dt,4.4)
	for i in 3:
		if (before <= CUES[i] and cycle > CUES[i]) or (i==0 and cycle<before):
			sound("stone",158+i*56,0.20)
	if cycle>=1.05 and cycle<=3.05 and feet.y>=240 and feet.y<288 and absf(feet.x-_rock_x())<35:
		hit_at = feet
		dust = 0.56
		player.global_position = to_global(Vector2(168,208))
		cycle = 0.0
		sound("stone",108,0.39)
		note("退回木板。先等石头经过。",2.0)


func _ground() -> void:
	# Half a tile of coarse rock winding around a granular, open earthen path.
	r(0,-36,480,564,"3e2c2e")
	for row in range(-2,33):
		var left := 1+int(2+1.8*sin(row*0.49)+sin(row*1.5))
		var right := 28-int(2+1.9*cos(row*0.38)+sin(row*2.5))
		if row>=6 and row<12:
			right=30
		for col in 30:
			var seed_n := posmod(col*79+row*37+row*col*13+row*row*7,113)
			var x := col*16
			var y := row*16
			var seam := col-left<0 or col>=right or row<0 or row>30+(col%3)
			var face := col==left-1 or col==right or row==-1
			if seam:
				var ore := ((col<5 and row>=5 and row<9) or (col>=25 and row>20 and row<27) or (row<1 and col>14 and col<19)) and seed_n%4 != 0
				r(x,y,16,16,"261e24")
				r(x+1,y+2,15,12,STONE[seed_n%4])
				r(x+3,y,10,15,STONE[seed_n%4])
				r(x+3,y+1,9,2,"90817b" if face else "6c6262")
				r(x+2,y+4,2,5,"837474")
				r(x+7,y+10,7,3,"302931")
				if ore:
					for k in 3:
						var u := x+2+(seed_n+5*k)%10
						var v := y+3+(seed_n*3+k*3)%10
						r(u,v,4,3,"bf7349" if col<25 else "8cc1bf")
						r(u,v,2,1,"ffdda1" if col<25 else "dcf5ea")
				if not face:
					r(x,y,16,16,"100e197a")
			else:
				r(x,y,16,16,SOIL[seed_n%5])
				r(x+seed_n%12,y+seed_n%14,4,2,"372731")
				r(x+seed_n%12,y+seed_n%14+2,3,1,"8a5c44")
				if seed_n%3==0:
					r(x+2,y+4,7,3,"6c4c3e")
	for j in range(16):
		var x := 250+j*13
		for i in range(3+(j*19)%8):
			var y := -30+i*6
			var k := x+roundi(sin(i+j)*3)
			r(k,y,2,7,"5d7a3f")
			r(k-3 if i%2 else k,y+3,5,3,"6d9852" if i%3 else "3c642d")
	halo(370,86,108,95,"77ce8b32")
	# Broken seams framing the eastern outcrop, and turquoise copper along the bank.
	for origin:Vector2i in [Vector2i(322,59),Vector2i(257,474)]:
		for i in 10:
			var x:=origin.x+i*12
			var y:=origin.y+int(sin(i*0.57)*12)+i*2
			r(x-2,y-6,16,16,"27212b")
			r(x,y-4,13,12,"46545b")
			r(x+1,y-3,8,7,"659999")
			r(x+3,y-2,4,2,"b7ddd0")
			r(x+7,y+5,4,3,"407275")
	# Timber doorway is level with the approach floor, so only the uprights have relief.
	r(16,357,178,145,"22181d")
	for j in range(11):
		var y:=362+12*j
		r(22,y,164,11,["754732","573128","62372b"][j%3])
		r(23,y,161,2,"9e6844")
		r(34+j*43%132,y,2,10,"47302b")
		r(42+j*21%121,y+6,17,1,"39202b7a")
	for x in [24,181]:
		r(x-6,355,12,143,DARK)
		r(x-4,356,8,140,"72402f")
		r(x-4,356,2,140,"b27c48")
	r(132,368,47,43,DARK)
	for x in [135,156]:
		for y in [371,390]:
			r(x,y,18,16,"2c4550")
			r(x+1,y+1,16,2,"456b74")
			l(x+3,y+10,x+9,y+4,"729b9e")
	r(131,410,49,4,"b5783e")
	_cobweb(132,362,-1)
	_cobweb(0,-24,1)
	for x in [246,430]:
		for y in range(-31,43,7):
			r(x,y,5,8,DARK)
			r(x+1,y+1,2,5,"867978")
	# Eroded stone on 16 px joints. The timber jamb ends at the bank and reappears
	# on dry ground. Only the actual narrow sheet of water is in front of the actor.
	r(173,372,24,96,"2f2134a4")
	for row in 7:
		var py := 400 + 16*row
		var start: int = [181,150,138,154,170,202,218][row]
		var end: int = [245,281,313,297,265,249,233][row]
		for px in range(start,end,16):
			_bank_block(px,py,px/16+row)
	# Each lower row breaks at a different stone, with one dark undercut below the rim.
	for row in 4:
		var x: int = [181,153,162,194][row]
		var right: int = [248,275,286,248][row]
		var py := 413+row*13
		r(x-2,py-3,right-x+5,17,"221e29")
		r(x,py,right-x,13,["193143","254253","305464","244152"][row])
		r(x+2,py+1,right-x-3,2,"5092a4")
		r(x+2,py+5,right-x-5,2,"427687")
		r(x+8+row*3,py+10,19,1,"95c1c6")
	r(175,405,12,8,"483032")
	r(176,405,9,3,"c79664")
	r(175,466,12,17,"593832")
	r(175,466,12,3,"bd8a56")
	r(180,472,2,9,"bd8a56")
	# Spring above the lintel. A recessed seam between two rock courses feeds the lip.
	for row in 4:
		var count: int = [6,9,7,4][row]
		for j in count:
			var cx := 128+16*j+8*(row%2)
			_bank_block(cx,287+row*16,j+row*5)
	r(144,301,80,12,"172337")
	r(147,304,74,6,"325567")
	r(152,305,64,2,"5d9ca7")
	r(214,300,10,10,"223440")
	r(191,305,17,1,"b5d9ce")
	for col in [144,176,192]:
		_bank_block(col,311,col/16)
	r(160,306,16,6,"bedfe2")


func _bank_block(x:int,y:int,index:int) -> void:
	var value := posmod(index*7+x/16,5)
	r(x,y+2,16,15,"271f28")
	r(x+1,y,14,14,["554047","574d51","6f6056","493a42","544846"][value])
	r(x+3,y,10,2,"938074")
	r(x+2,y+3,2,5,"846d5f")
	r(x+4+value,y+8,6,3,"412e39")
	r(x+9,y+4,3,2,"6f5b56")
	if value==2 or value==4:
		r(x+1,y-1,8,3,"536344")
		r(x+3,y-2,4,2,"899157")
		r(x+2,y+1,2,6,"677546")


func _torch(x:int,y:int,lit:bool=true) -> void:
	var h := roundi(2*sin(14*t+x)+2*cos(t*6+y))
	r(x-3,y-2,6,22,DARK)
	r(x-1,y,3,18,"be8041")
	r(x-5,y+1,10,4,"4e3533")
	if not lit:
		return
	halo(x,y-4,62+h,64+h,"ff992988")
	halo(x,y-6,26,26,"ffbe338f")
	r(x-5,y-9,10,11,"ee4d19")
	r(x-3,y-12-h,7,14+h,"ff9c15")
	r(x-1,y-18-h,3,8,"ffae1b")
	r(x-2,y-7-h,5,8+h,"fff09a")
	r(x-1,y-4,3,5,"ffffe4")
	r(x+h,y-23+int(t*12+x)%9,2,2,"ffc04c")


func _cobweb(x:int,y:int,dir:int) -> void:
	for i in range(1,5):
		l(x,y,x+dir*11*i,y+55-i*10,"cac6b765")
	for j in range(1,4):
		l(x+dir*18*j,y,x+dir*10*j,y+6*j,"ece1ce78")
		l(x+dir*10*j,y+6*j,x+dir*6*j,y+11*j,"ece1ce78")
		l(x+dir*6*j,y+11*j,x,y+17*j,"ece1ce78")


func _plate(x:int,y:int,enabled:bool,down:bool) -> void:
	var tint := GREEN if down else GOLD
	r(x+3,y+4,90,86,"291e21")
	for i in 6:
		r(x+5,y+6+i*13,86,12,"805638" if i%2 else "9c653d")
		r(x+6,y+6+i*13,84,2,"b48050")
		for k in [11,82]:
			r(x+k,y+10+i*13,3,3,"462f2b")
	if enabled:
		halo(x+48,y+43,44,38,"ffe29324")
		for i in range(8,87,14):
			r(x+i,y+7,8,3,tint)
			r(x+i,y+78,8,3,tint)
	var top := y+28 if down else y+22
	r(x+26,top,44,54-(top-y-22),DARK)
	r(x+29,top+2,38,43,"604b48")
	r(x+32,top+4,32,37,"a08b73" if enabled else "716566")
	for dir in [-1,1]:
		l(x+48,top+30,x+48+dir*12,top+19,tint if enabled else "514345",4)


func _rail() -> void:
	r(0,240,480,48,"241921")
	for i in range(0,480,24):
		r(i+5,242,11,44,"795138")
		r(i+6,242,3,44,"b48155")
	for y in [248,276]:
		r(0,y,480,7,"373544")
		r(0,y,480,2,"a7a09a")
		for x in range(8,480,24):
			r(x,y+1,4,3,"57474a")
	var run := stage == Trial.RUNNING
	var x := roundi(_rock_x()) if run else 24
	e(x,274,23,11,"100c1abb")
	e(x,262,22,22,DARK)
	e(x,260,20,19,"534952")
	e(x-3,256,17,15,"85797a")
	for i in 7:
		var a := i*TAU/7 + x/20.0
		r(x-4+12*cos(a),258+13*sin(a),7,4,"524b50" if i%2 else "b2a79d")
	r(x-12,247,12,3,"d4c4b2")
	if run and cycle>1.05 and cycle<3.05:
		for i in 6:
			r(maxi(1,x-28-i*7),276-posmod(i*13+int(cycle*60),13),4,3,"ceaa76")
	for i in 3:
		var x_lamp:=206+i*18
		var lit:bool=run and cycle>=CUES[i]
		r(x_lamp-5,225,11,15,DARK)
		r(x_lamp-3,227,7,8,GOLD if lit else "6d5a49")
		if lit:
			halo(x_lamp,230,21,18,"ffae486e")
			r(x_lamp-1,227,3,6,LIGHT)


func paint() -> void:
	# A weathered north sill is also the full-size preview of the repair.
	r(54,108,196,17,"301c20")
	for side in [56,193]:
		r(side,110,55,11,"895338")
		r(side,110,55,2,"ad7345")
		r(side+6,113,3,3,"d9a05b")
		r(side+41,113,3,3,"d9a05b")
	if repaired:
		r(111,109,82,14,"ca9055")
		r(111,109,82,3,"ffd69a")
		r(136,118,38,1,"ac6838")
		for x in [118,183]:
			r(x,114,4,4,DARK)
			r(x,114,2,2,"ffe7ab")
	else:
		for x in [118,183]:
			r(x,114,4,4,"89736b")
	_plate(96,144,stage==Trial.RUNNING,stage==Trial.RUNNING)
	_plate(288,288,stage==Trial.RUNNING,stage==Trial.STOPPED)
	_rail()
	_torch(42,137)
	_torch(248,45)
	_torch(432,45)
	_torch(39,402)
	_torch(418,406)
	# Needle-like geode at rest. Three fresh chips disappear after inspection.
	var y := 96+roundi(3*sin(t*2.2))
	var gap := 7 if inspected else 2
	e(336,129,31,4,"19172580")
	halo(336,y,44,40,"77ffb845")
	for d in [-1,1]:
		for j in 6:
			var w := 54-j*8
			r(336-w/2,y+d*(gap+3*j),w,3,"263031" if j%2 else "375248")
			r(338-w/2,y+d*(gap+3*j),w/4,2,"57705c")
		r(311,y+d*gap,50,2,GREEN)
	e(336,y,7,gap+1,LIGHT)
	e(336,y,3,gap+1,"243d38")
	for i in 3:
		var x:=362+i*6
		r(x,76+i,5,8,DARK if inspected else GREEN)
	if inspected:
		halo(316,133,34,32,"ffd88351")
		l(312,128,322,137,"bd7444",3)
		l(309,131,315,125,"ffdb8b",3)
	if dust>0:
		for i in 14:
			r(hit_at.x+cos(i*4.0)*(1-dust)*42,hit_at.y-14+sin(i*3.0)*(1-dust)*18,5,4,"ebbd77")
	# Pool reflection. No extra collision or water simulation.
	for n in 10:
		var x:=183+(n*37+int(t*9))%66
		r(x,425+n*3,9+n%3*4,1,"94c7cc80")
	for k in 5:
		r(204+int(sin(t*4+k)*3),426+k*4,14-k*2,2,"ffc66480")
	if repaired:
		for j in 6:
			r(112+j*11,347,9,3,"e2b876")


func item(id: String) -> void:
	if id=="mine_shelf":
		r(48,-20,96,65,DARK)
		for i in 5:
			r(50,-16+i*12,92,10,"633d2c")
		for x in [71,110]:
			e(x,17,13,14,"3c2e28")
			e(x,16,11,12,"996a4a")
			r(x-7,1,14,9,"92644e")
			r(x-10,-1,20,4,"cca36e")
			r(x-8,16,16,3,"604435")
		for y in [-19,30]:
			r(48,y,96,10,"926041")
			r(49,y+1,94,2,"db9d62")
		_cobweb(139,-15,-1)
		# The right half of the shelf serves as a workbench.
		e(191,43,49,7,"1d162185")
		for x in [150,220]:
			r(x,16,11,32,DARK)
			r(x+2,16,7,29,"ab653b")
		r(145,23,90,9,DARK)
		r(148,25,84,4,"a36c45")
		r(142,-1,98,21,DARK)
		r(144,2,94,10,"ba7f4d")
		r(144,2,94,2,"e7bc79")
		r(144,13,94,4,"72412f")
		r(163,-6,19,13,"523739")
		for n in 4:
			r(165+n*4,-11+n%2*3,2,10,"c3b095")
		for n in 3:
			r(193+n*3,2-n*5,31,4,"f3c184" if wood else "936343")
	elif id=="chest":
		var top:=409 if opened else 427
		halo(96,448,66,50,Color(1,0.73,0.21,0.15+reveal*0.33))
		r(53,467,87,14,"150f1aaa")
		r(58,447,76,31,DARK)
		r(61,448,70,26,"9e5e19")
		r(62,450,68,14,"e69930")
		r(61,471,70,4,GOLD)
		r(58,top,76,21,DARK)
		r(61,top+3,70,15,GOLD)
		r(63,top+4,66,3,LIGHT)
		if opened:
			r(60,428,72,21,"673a1e")
			r(62,430,68,11,"311b23")
			r(64,441,64,6,"fff398")
			if can_return:
				var cy:=410+roundi(3*sin(t*3))+int(shimmer*12)
				halo(102,cy,35,34,"77e1ec73")
				e(102,cy,10,13,"b98346")
				e(102,cy,8,11,"5ba7b6")
				l(98,cy,105,cy-8,"d7ffff",2)
				r(101,cy+11,3,7,GOLD)
		for x in [65,118]:
			r(x,top+3,9,472-top,"996629")
			r(x+2,top+3,5,472-top,LIGHT)
		r(89,441,15,17,DARK)
		r(91,443,11,12,GOLD)
		r(95,445,3,8,DARK)
		if not opened:
			r(54,421,83,60,Color(0.11,0.07,0.09,0.88*(1-reveal)))
			if fmod(t,2.7)<0.53:
				r(97,440,2,10,LIGHT)
				r(93,444,10,2,LIGHT)


func front() -> void:
	# Foreground lintel fades independently of the translucent sheet of water.
	var beam_alpha:=1.0-0.76*reveal
	r(13,349,172,16,Color(0.15,0.09,0.1,beam_alpha))
	r(15,351,169,10,Color(0.55,0.32,0.17,beam_alpha))
	r(16,351,164,2,Color(0.93,0.65,0.36,beam_alpha))
	for x in [19,135]:
		r(x,355,4,4,Color(0.17,0.12,0.15,beam_alpha))
	# Three streams share a half-brick lip but never reset at the same instant.
	halo(169,376,49,101,Color(0.26,0.73,0.89,0.4*curtain))
	r(158,306,20,127,Color(0.08,0.28,0.42,0.84*curtain))
	for k in 3:
		var x:=159+k*6
		r(x,307,6,125,Color(0.13+0.08*k,0.48+0.08*k,0.68+0.06*k,0.90*curtain))
		for j in 9:
			var h: int = 6+((k*7+j)%12)
			var row:=int(t*(110+k*27)+j*17+k*7)%122
			r(x+(j%3),307+row,2,mini(h,122-row),Color(0.67,0.95,1,0.89*curtain))
			r(x+3,307+row,2,2,Color(0.97,1,1,curtain))
	for n in 11:
		var f:=fmod(t*1.6+n*0.37,1.0)
		var px:=168+(1 if n%2 else -1)*roundi(f*(13+2*n))
		r(px,428-int(8*sin(PI*f)),2,3,Color(0.67,0.96,1,(1.0-f)*curtain))
	for i in 5:
		var cx:=157+i*7
		e(cx,429+int(2*sin(t*10+i)),7,3,Color(0.69,0.93,0.99,curtain))
		r(cx,435+i*3,10,1,Color(0.79,0.97,1,curtain))
	if menu==Menu.JOIN:
		var px:=111+(slot-1)*34+int(sin(t*66)*knock*9)
		r(px,109,82,14,DARK)
		r(px+1,110,80,10,"cc824b")
		r(px+1,110,80,2,"f7c692")
		for x in [px+7,px+72]:
			r(x-1,113,6,6,DARK)
			r(x,114,4,4,GREEN if slot==1 else "8d715f")
		for x in [118,183]:
			r(x,124,4,5,LIGHT)
	if knock>0 and repaired:
		for i in 8:
			r(123+i*9,113-int(23*sin(knock*6+i*0.1)),2,3,GOLD)
