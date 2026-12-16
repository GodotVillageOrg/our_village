extends "res://entries/my_room/wings/exhibit.gd"
## 风雪的另一边。三扇门始终连通，运动只发生在 144×96 的镜面投影上。
## 旧址镜光 https://imgix.bustle.com/uploads/image/2023/1/24/7641c1bf-69c9-4e9d-87af-e84aaa47fbb9-badeline.jpg
## 星屑与追影 https://www.celestegame.com/images/screenshots/07.png
## 雪檐 https://www.celestegame.com/images/screenshots/00.png
const ROOM_EDITION := 3
const DARK := "182639"
const SNOW := "e6ffff"
const ICE := "a1ecf1"
const LILAC := "aa71c6"
const SUN := "ffcc98"
const START := Vector2(87,134)
const REST := Vector2(131,110)
const PEAK := 74.0
const DASH := 22.0
const FLIGHT := 0.20
enum Phase { ALIGN, RUNUP, THROUGH, WALL, ACROSS, LEDGE, RISE, WINDOW, LAST, LAND, FALL, HOME }
var phase := Phase.ALIGN
var won := false
var together := false
var rebuffed := false
var crystal := false
var sunrise := 0.0
var stamina := 1.0
var scarf := 0.0
var figure := 74.0
var reflection := 118.0
var still := 0.0
var age := 0.0
var runner := START
var origin := START
var target := START
var ghost := Vector2(158,105)
var _at_ledge := false
var _climbing := false
var _error := 0.0
var _speed := 0.0
var _sheet := CharacterSheet.new()


func use(_id: String) -> void:
	if active:
		if phase == Phase.HOME:
			finish()
			sound("cloth")
			note("天亮了。两双脚印一直延伸到窗下。")
		else:
			_guide()
		return
	begin()
	cancel()
	sound("glass",517,0.42)
	_guide()


func cancel() -> void:
	phase = Phase.ALIGN
	figure = 74.0
	reflection = 118.0
	still = 0.0
	together = false
	rebuffed = false
	_at_ledge = false
	_error = 0.0
	_reset_route()


func _reset_route() -> void:
	age = 0
	_speed = 0
	stamina = 1
	crystal = _at_ledge
	_climbing = false
	runner = REST if _at_ledge else START
	ghost = Vector2(143,110) if together else (Vector2(158,110) if _at_ledge else Vector2(65,132))


func _guide() -> void:
	match phase:
		Phase.ALIGN: note("← → 移动镜中人　两影碰到银线就松手，停半秒　Esc 收镜",0)
		Phase.RUNUP: note("按住 → 再按空格，冲过星砖。",0)
		Phase.WALL: note("按住 ↑ 攀墙，碰到绿晶后向右冲刺。" if not crystal else "绿晶补满了一冲！按住 → 再按空格，跃上雪台。",0)
		Phase.LEDGE:
			if together:
				note("两次冲刺！按住 ↑ 按空格，白圈亮起时再按一次空格。",0)
			elif rebuffed:
				note("退一步，给影子留个位置。向左走到脚印处，松手等它。",0)
			else:
				note("雪台上可以歇一会儿。准备好后，按住 ↑ 再按空格，冲向屋檐。",0)
		Phase.WINDOW: note("保持 ↑ 再按一次空格！",0)
		Phase.HOME: note("两个人一起到了。听一会儿风停下来的声音。　E 收镜",0)
		_: note("等脚边的雪屑落下，再继续。",0)


func _hint_error(message: String) -> void:
	_error = 0.65
	sound("glass",184,0.19,0.36)
	note(message,0)


func _launch(next: Phase, to: Vector2) -> void:
	phase = next
	age = 0
	_error = 0
	origin = runner
	target = to
	sound("wind",410,0.23,0.75)
	sound("bell",740 if next==Phase.LAST else 493,0.2,0.23)


func _fall(message: String) -> void:
	phase = Phase.FALL
	age = 0
	_error = 0
	_speed = 4.0
	sound("wind",156,0.46)
	note(message,0)


func key(code: Key) -> void:
	if code != KEY_SPACE:
		return
	var up := Input.is_action_pressed("move_up")
	var right := Input.is_action_pressed("move_right")
	match phase:
		Phase.ALIGN:
			_hint_error("先把两道身影移到银线上。")
		Phase.RUNUP:
			if right:
				_launch(Phase.THROUGH,START+Vector2.RIGHT*DASH)
			else:
				_hint_error("星砖在右侧。按住 → 再按空格。")
		Phase.WALL:
			if not crystal:
				_fall("还差一点才够到绿晶。")
			elif right:
				_launch(Phase.ACROSS,REST)
			else:
				_hint_error("右侧有落脚处。按住 → 再按空格。")
		Phase.LEDGE:
			if not up:
				_hint_error("雪檐在上方。按住 ↑ 再按空格。")
			elif rebuffed and not together:
				_hint_error("一个人够不到。向左退一步，松手等影子。")
			else:
				_launch(Phase.RISE,runner+Vector2.UP*DASH)
		Phase.WINDOW:
			if up:
				_launch(Phase.LAST,runner+Vector2.UP*DASH)
			else:
				_fall("要一起向上。按住 ↑ 不松手。")
		Phase.HOME: _guide()
		_: _hint_error("冲刺还没结束，等白环出现。")


func _align(dt: float, axis: float) -> void:
	var before := figure
	figure = clampf(figure+axis*44*dt,71,121)
	reflection = lerpf(reflection,192-figure,1.0-exp(-10*dt))
	scarf = lerpf(scarf,(figure-before)/maxf(0.001,dt)*0.14,1.0-exp(-12*dt))
	if absf(figure-96)<=5 and absf(reflection-96)<=5 and is_zero_approx(axis):
		still += dt
		if still>=0.5:
			phase=Phase.RUNUP
			_reset_route()
			sound("glass",680,0.53)
			_guide()
	else:
		still=0
		if absf(figure-96)>5 and absf(before-96)<=5:
			_hint_error("两行脚印错开了。退回银线，停半秒。")


func _move_dash(dt: float) -> void:
	runner = origin.lerp(target,clampf(age/FLIGHT,0.0,1.0))
	if together:
		ghost = runner+Vector2(12,0)
	elif phase==Phase.RISE:
		ghost = ghost.move_toward(Vector2(runner.x,PEAK+3),dt*200)
	if age<FLIGHT:
		return
	age = 0
	_error = 0
	match phase:
		Phase.THROUGH:
			phase = Phase.WALL
			sound("stone",210)
		Phase.ACROSS:
			phase = Phase.LEDGE
			_at_ledge = true
			stamina = 1
			sound("cloth",390,0.5)
		Phase.RISE:
			if not together:
				rebuffed = true
				_fall("影子挡住了屋檐。一个人飞不到那里。")
				return
			phase = Phase.WINDOW
			sound("glass",988,0.13)
		Phase.LAST:
			phase = Phase.LAND
			origin = runner
	_guide()


func _climb(dt: float) -> void:
	var held := Input.is_action_pressed("move_up")
	if held:
		_climbing = true
		runner.y = maxf(106,runner.y-32*dt)
	elif _climbing and not crystal:
		_fall("松手太早了。抓到绿晶再换方向。")
		return
	stamina -= dt*(0.38 if held else 0.28)
	if runner.y<=REST.y and not crystal:
		crystal = true
		_error = 0
		sound("glass",916,0.44)
		_guide()
	if stamina<=0:
		_fall("围巾缩短了。回到雪地喘口气。")


func _ledge(dt: float, axis: float) -> void:
	if together:
		ghost = ghost.move_toward(runner+Vector2(12,0),dt*84)
		return
	if not rebuffed:
		ghost = ghost.move_toward(Vector2(145,110),dt*60)
		return
	runner.x = clampf(runner.x+axis*35*dt,122,REST.x)
	if runner.x<=125 and is_zero_approx(axis):
		ghost = ghost.move_toward(runner+Vector2(12,0),dt*75)
		still += dt
		if still>=0.66:
			together=true
			_error=0
			sound("chord",392,0.62)
			_guide()
	else:
		still=0
		ghost = ghost.move_toward(Vector2(158,110),dt*60)


func tick(dt: float) -> void:
	if not is_instance_valid(player):
		return
	var feet := to_local(player.global_position)
	if won:
		sunrise = minf(1.0,sunrise+dt*1.65)
	var volume := 0.16 if not active else (0.09 if phase==Phase.LEDGE else 0.52)
	if phase==Phase.HOME or (not active and won):
		volume=0
	ambience("wind",volume)
	if not active:
		var aim := clampf(96-(feet.x-96)*0.55,73,119)
		reflection = lerpf(reflection,aim,1.0-exp(-7.0*dt))
		scarf = lerpf(scarf,clampf(aim-reflection,-9,9),1.0-exp(-12.0*dt))
		return
	age+=dt
	if _error>0:
		_error=maxf(0,_error-dt)
		if _error==0:
			_guide()
	var axis := Input.get_axis("move_left","move_right")
	match phase:
		Phase.ALIGN: _align(dt,axis)
		Phase.THROUGH,Phase.ACROSS,Phase.RISE,Phase.LAST: _move_dash(dt)
		Phase.WALL: _climb(dt)
		Phase.LEDGE: _ledge(dt,axis)
		Phase.WINDOW:
			if age>=0.3:
				_fall("白环散了。还可以一起试。")
		Phase.LAND:
			var f := clampf(age/0.38,0,1)
			runner = Vector2(lerpf(origin.x,157.0,f),lerpf(origin.y,PEAK,f*f))
			ghost = runner+Vector2(12+4*f,0)
			if f>=1.0:
				phase = Phase.HOME
				won = true
				sunrise = 0
				sound("chord",392.0,1.35)
				_guide()
		Phase.FALL:
			_speed += dt*229
			runner.y = minf(REST.y if _at_ledge else START.y,runner.y+_speed*dt)
			if age>=0.62:
				phase = Phase.LEDGE if _at_ledge else Phase.RUNUP
				still = 0
				_reset_route()
				sound("cloth",187)
				_guide()
	if phase in [Phase.THROUGH,Phase.ACROSS,Phase.RISE,Phase.LAST,Phase.WINDOW,Phase.LAND,Phase.FALL]:
		refresh()


func _star(x:int,y:int,rad:int,c:String) -> void:
	r(x-rad,y,rad*2+1,1,c)
	r(x,y-rad,1,rad*2+1,c)
	r(x-1,y-1,3,3,c)


func paint() -> void:
	# 青灰砖在门洞前止住，前台不遮住北门。
	r(0,0,288,240,DARK)
	for j in 15:
		var y := j*16
		for k in range(-32*(j%3),288,96):
			var x := maxi(0,k)
			var w := mini(288,k+96)-x
			r(x+1,y+1,w-1,15,["4b3b4b","574452","503d4e"][posmod(j+k/32,3)])
			r(x+2,y+1,w-3,1,"966672")
			r(x+w-19,y+10,10,1,"35243c")
	for x in [0,240]:
		r(x,-36,48,39,DARK)
		for j in 3:
			for k in 2:
				r(x+1+k*23,j*12-35,22,11,"26384a")
				r(x+3+k*23,j*12-35,16,1,"476077")
	r(0,-1,288,5,"0b1b353d")
	# 湿围巾、羊毛手套和从东门进来的鞋印。
	r(1,-30,46,5,DARK)
	for x in [9,27,40]:
		l(x,-30,x,-19,"dfa978",2)
		r(x-2,-21,6,3,"ffc880")
	r(4,-18,11,29,"6d3348")
	r(5,-18,8,26,"c0565b")
	r(5,2,8,3,"f4aa6b")
	for x in [22,34]:
		r(x,-14,9,15,"362e4c")
		r(x+1,-13,7,10,"7392a6")
		r(x-2,-11,3,6,"7392a6")
		r(x+1,-4,7,4,"f4d896")
	for j in 14:
		var x := 174+j*7
		var y := 84-j*2+(j%2)*8
		r(x,y,4,3,"afbade56")
		r(x+3,y-2,5,3,"d3edff50")
	halo(264,4,53,68,"ffad6e44")
	r(262,-35,3,10,"241c30")
	r(254,-26,21,25,DARK)
	r(256,-24,17,17,"de874f")
	r(259,-22,11,14,"ffcf8f")
	r(264,-21,2,16,"9d4d43")
	r(252,-6,25,3,"cca06a")
	poly([[251,0],[276,0],[246,93],[190,93]],"ffb37922")
	for x in range(43,200,6):
		r(x,40,3,114,"956e7d")
	r(41,42,158,110,DARK)
	r(43,44,154,106,"968194")
	r(45,46,150,102,"392f54")
	for y in range(50,145,4):
		r(48,y,144,1,"7c6885")
		for u in range(48+y%8,186,12):
			r(u,y,4,1,"b39aa8")
	for y in [51,142]:
		for x in range(54,189,12):
			for j in [-1,1]:
				l(x-4,y,x,y+j*2,"dfba98")
				l(x,y+j*2,x+4,y,"bd9a92")
	poly([[54,38],[138,38],[182,138],[37,138]],"95eaff17")
	halo(96,36,78,76,"74cafa53")
	if active and phase!=Phase.ALIGN:
		_mountain()
	elif won:
		halo(158,83,29,31,"ffb78455")
		_steps(152,87,6,SUN)


func _steps(x:int,y:int,count:int,c:String) -> void:
	for i in count:
		r(x+4*i,y-2*(i%2),2,2,c)


func _shelf(x: int, y: int, w: int) -> void:
	r(x,y,w,144-y,"1c253e")
	for j in range(1,w-1,6):
		var depth := mini(141-y,2+(j*5)%11)
		r(x+j,y+2,5,depth,"415783")
		r(x+j+2,y+4,2,depth-1,"6881ad")
	r(x,y,w,2,SNOW)
	r(x,y+2,w,1,ICE)


func _mountain() -> void:
	r(48,48,144,96,DARK)
	for i in 12:
		r(48,48+i*8,144,8,Color("182139").lerp(Color("566395"),i/12.0))
	for j in 46:
		var x := 49+posmod(j*71-int(6*t),142)
		var y := 49+posmod(j*j*29+int(11*t),92)
		r(x,y,1 if j%4 else 2,1,"f5ffffac")
	poly([[48,106],[64,72],[79,89],[93,65],[125,106],[165,82],[192,107],[192,144],[48,144]],"535483")
	poly([[57,87],[64,72],[76,86],[66,82],[64,85],[61,83]],"96b2e4")
	poly([[81,85],[93,65],[109,86],[95,77],[92,82],[88,78]],"b0cfff")
	poly([[48,109],[66,95],[103,119],[136,91],[191,109],[192,144],[48,144]],"363762")
	if phase==Phase.HOME:
		halo(165,65,25,17,Color(1,0.68,0.5,0.8*sunrise))
		e(163,65-6*sunrise,6,6,SUN)
	# 绿晶仅在触及时熄灭。檐口和台缘始终有独立的雪线。
	_shelf(57,134,39)
	_shelf(116,110,36)
	_shelf(145,74,43)
	r(113,94,4,50,DARK)
	for j in 9:
		r(113,94+j*5,2,3,"7595c2")
	# 旧址星砖与发光的半空补给。
	r(96,115,8,26,"241834")
	r(96,115,1,26,LILAC)
	r(103,115,1,26,LILAC)
	for j in 5:
		_star(100,118+j*5,1,ICE if (j+int(6*t))%3 else LILAC)
	var tint := "8679ac" if crystal else "86ffd4"
	poly([[109,87],[115,94],[109,101],[103,94]],tint)
	poly([[109,90],[112,94],[109,98],[106,94]],DARK if crystal else SNOW)
	if not crystal:
		halo(109,94,13,15,"7cfaae66")
	if rebuffed:
		_steps(119,108,3,"f7d6c6")
	if phase==Phase.FALL:
		_steps(70,132,4,ICE)
	if phase==Phase.HOME:
		_steps(146,72,4,SUN)
		_steps(172,72,4,SUN)
		r(176,60,13,14,"8f4856")
		r(180,65,5,7,SUN)
		poly([[173,62],[182,53],[191,62]],SNOW)


func _echo(x:int,feet:int,face:int,moving:bool,tint:Color,small:bool) -> void:
	if not is_instance_valid(player):
		return
	var sprite := player.get_node("Sprite") as Sprite2D
	if not sprite.texture:
		return
	var step := int(t*19.0)%6 if moving else sprite.frame_coords.x%6
	var src := _sheet.frame_rect("walk" if moving else "idle",face,step)
	var dim := Vector2(14,28) if small else Vector2(32,64)
	var dst := Rect2(Vector2(x,feet)-dim*Vector2(0.5,1),dim)
	_ink.draw_texture_rect_region(sprite.texture,dst,Rect2(src),tint)


func _ribbon(x:int,y:int,dir:int,length:int,c:String) -> void:
	var previous_y := y
	for i in length:
		var yy := y+roundi((1+0.4*i)*sin(t*5-i*0.63)-scarf*0.1*i)
		var xx := x+dir*i*3
		var thick := maxi(1,5-i*5/length)
		l(xx,previous_y,xx+dir*3,yy,DARK,thick+2)
		l(xx,previous_y,xx+dir*3,yy,c,thick)
		previous_y = yy


func item(id: String) -> void:
	if id!="mirror":
		return
	e(96,43,47,7,"21153297")
	r(48,-28,96,70,DARK)
	r(51,-31,90,71,"695276")
	r(54,-29,84,65,"9edcee")
	r(56,-27,80,61,"356695")
	for i in 10:
		r(57,-26+i*6,78,6,Color("406da5").lerp(Color("77e5ed") if not won else Color("ffbd9c"),i/10.0))
	if won:
		halo(84,-13,34,26,"ff966fa0")
		e(84,-13,9,9,"ffe1ad")
	for ridge in 3:
		var mx := 69+ridge*26
		var peak := -21+absi(1-ridge)*8
		poly([[mx-12,peak+21],[mx,peak],[mx+13,peak+20],[mx+13,26],[mx-12,26]],"43507a")
		poly([[mx-9,peak+16],[mx,peak],[mx+8,peak+13],[mx+1,peak+9],[mx-3,peak+13],[mx-4,peak+10]],"ffeacb" if won else SNOW)
		if ridge<2 and not won:
			l(mx+12,-24,mx+8,-9,ICE)
			l(mx+8,-9,mx+13,7,ICE)
			l(mx+8,-9,mx+3,-4,SNOW)
	r(57,26,78,7,"516198")
	poly([[57,-11],[73,-26],[87,-26],[57,4]],"ceffffaa")
	poly([[135,-24],[135,-12],[92,33],[80,33]],"ceffff50")
	for side: int in [-1,1]:
		var x := 96+side*43
		r(x-4,-31,7,75,DARK)
		r(x-2,-29,4,69,"7f82a8")
		r(x-2,-28,2,66,"afddfb")
		r(x-5,36,10,9,DARK)
		r(x-4,37,8,4,"ca935b")
	r(60,-35,72,6,DARK)
	r(62,-33,68,2,"92b7df")
	for x in [72,96,120]:
		_star(x,-30,3,"fff8c8" if won else ICE)
	r(55,34,82,6,DARK)
	r(57,34,78,2,"8acde6")
	if active and phase==Phase.ALIGN:
		r(95,-25,2,56,SNOW)
		r(83,28,26,3,DARK)
		r(83,28,52*still,3,SUN)
		_echo(roundi(figure),16,CharacterSheet.DIR_RIGHT,false,Color.WHITE,false)
		_echo(roundi(reflection),16,CharacterSheet.DIR_LEFT,false,Color("c79afa"),false)
		if _error>0:
			_steps(85,22,7,"ffe6c6")
	elif is_instance_valid(player) and Rect2(0,0,288,246).has_point(to_local(player.global_position)):
		var x := roundi(reflection)
		var facing := CharacterSheet.DIR_DOWN
		if absf(player.velocity.x)>0.1:
			facing = CharacterSheet.DIR_LEFT if player.velocity.x>0 else CharacterSheet.DIR_RIGHT
		var yy := 26+roundi(2*sin(t*2.8))
		e(x,yy,13,2,"29326091")
		_echo(x,yy,facing,player.velocity.length()>0.1,Color("ffeac4") if won else Color("c79afa"),false)
		_ribbon(x,yy-15,-1 if x>=96 else 1,6+int(absf(scarf)*0.3),"ff966e" if won else "cf7afe")


func front() -> void:
	if not active or phase==Phase.ALIGN:
		return
	var flying := phase in [Phase.THROUGH,Phase.ACROSS,Phase.RISE,Phase.LAST]
	var x := roundi(runner.x)
	var y := roundi(runner.y)
	if phase==Phase.WINDOW:
		halo(x,y-9,15,15,"a1ecf1ae")
		for j in 12:
			r(x+12*cos(TAU*j/12),y-9+12*sin(TAU*j/12),2,2,SNOW)
	if flying:
		for i in range(3,0,-1):
			var old := origin.lerp(runner,1.0-0.22*i)
			e(old.x,old.y-6,3,6,Color(0.41,0.91,1.0,0.53-0.12*i))
			if together:
				e(old.x+12,old.y-6,3,6,Color(0.82,0.46,0.97,0.53-0.12*i))
	if phase==Phase.FALL and rebuffed and not together:
		l(ghost.x,ghost.y-5,runner.x,runner.y-5,"ed776878",3)
	if _at_ledge or phase==Phase.RUNUP:
		_echo(roundi(ghost.x),roundi(ghost.y),CharacterSheet.DIR_LEFT,false,Color("cd8af8"),true)
	var moving_up := phase in [Phase.WALL,Phase.RISE,Phase.LAST,Phase.WINDOW]
	_echo(x,y,CharacterSheet.DIR_UP if moving_up else CharacterSheet.DIR_RIGHT,flying,Color.WHITE,true)
	for n in range(1+roundi(5*clampf(stamina,0,1))):
		r(x-4-2*n,y-9+sin(t*7-n),3,2,ICE if flying or stamina<0.4 else "ff9a85")
	if together:
		r(x-6,y-6,7,2,LILAC)
	if _error>0:
		_star(x,y-10,7,ICE)
