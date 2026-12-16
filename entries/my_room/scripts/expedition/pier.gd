@tool
extends "res://entries/my_room/scripts/expedition/pixels.gd"
## A working deck carried by a timber tower. Floor x/y dimensions are in
## house units. Plank widths vary, but the rim and the transfer well line up.
const CENTER := Vector2(-136,650)
const RADIUS := Vector2(134,68)
const SIDE := 24
const OAK := ["956144","b4774b","916046","795143","95654c","aa7047","805344"]
const BRASS := "edaa57"


func _draw() -> void:
	_ravine()
	_supports()
	_bridge()
	_cradle()
	_rails()
	# Keep the blue spill at the bridge joint independent of the camp surface.
	glow(38,689,111,63,Color("6495cb20"))



func _ravine() -> void:
	# Fir tops and a rim of basalt keep the edge below the bridge open to the sky.
	for k in 8:
		var x := -287+36*k
		var y := 591+roundi(17*sin(k*3.7))
		rect(x,y,36,81,"122535")
		rect(x+3,y+2,21,64,"1c3343")
		rect(x+5,y+6,5,50,"304253")
		rect(x+3,y+42,8,25,"0e1a2c")
	for item in [[-53,470,122],[-17,437,176],[-267,535,106],[-294,494,184]]:
		var x: int = item[0]
		var top: int = item[1]
		var h: int = item[2]
		rect(x-2,top+3,4,h-30,"101d2c")
		for j in range(0,h-7,2):
			var q := float(j)/h
			var rise := fposmod(q*5.4,1.0)
			var w := 1.0+q*h*0.23*(0.42+0.67*rise)
			var fringe := q*(2.5+4.1*cos(j*1.33))
			var a := maxi(-335,roundi(x-w-fringe))
			var b := mini(-1,roundi(x+w+1-q*6*cos(1.2*j)))
			var fade := 1.0-smoothstep(0.73,0.97,q) if x< -290 else 1.0
			var green := Color("102733" if x>-40 or x< -290 else "173646")
			rect(a,top+j,b-a,3,Color(green,fade).to_html())
			rect(a+3,top+j,mini(4,b-a-4),2,Color(Color("295061"),fade).to_html())
			rect(x,top+j,maxi(0,b-x-3),2,Color(Color("0e202d"),fade).to_html())
			if j%8==2:
				rect(a+2,top+j,4,1,Color(Color("396068"),fade).to_html())
	glow(-287,624,42,73,Color("08172450"))

func _supports() -> void:
	# On the front elevation, the frame of the bridge is bolted to the
	# heavier yokes of the tower. A little of the dark ravine shows between.
	for x: int in [-260,-174,-88]:
		var left := Vector2(x,778)
		var right := left+Vector2(80,0)
		for d: int in [-1,1]:
			var a := left if d>0 else right
			var b := (right if d>0 else left)+Vector2(0,56)
			beam(a,b,13,INK)
			beam(a,b,9,"684139" if d<0 else "71483c")
			beam(a+Vector2(0,-3),b+Vector2(0,-3),2,"9d6646")
		oval(x+40,806,7,6,"352932")
		oval(x+40,805,4,4,"ae7852")
		stud(x+39,804)
	for x: int in [-266,-180,-94,-14]:
		rect(x-2,766,18,74,"151725")
		rect(x,768,12,69,"513437")
		rect(x+1,772,3,62,"976346")
		rect(x+6,788,2,42,"312439")
		for y: int in [784,823]:
			rect(x-4,y,21,10,"212531")
			rect(x-3,y+1,18,6,"4f4b53")
			stud(x+4,y+3)
		for i in 4:
			rect(x-5,828+i*5,23,5,["10162548","10162582","101625bc","101625e8"][i])
	rect(-288,765,288,18,"121827")
	plank(-288,765,287,16,"694437","b27c56")
	rect(-287,764,287,3,"d28c53")
	for x: int in [-271,-186,-100,-23]:
		rect(x,763,20,20,"262031")
		rect(x+2,764,16,16,"474153")
		rect(x+4,764,2,14,"8a7d71")
		stud(x+8,771)


func _bridge() -> void:
	# Open side walkway to the west door. Keep 96 px free of rails.
	for i in 7:
		var y := 668+i*14
		var x := -288
		while x<0:
			var end := mini(0,x+68+(i*21+absi(x))%57)
			if end>-30:
				end=0
			plank(x,y,end-x,15,["6d4943","865044","875f50","795248"][i%4],"b57b59")
			rect(x+4,y+6,2,2,"332735")
			rect(end-6,y+6,2,2,"372631")
			x=end
	for i in 7:
		plank(-23,672+i*14,72,15,"82584a","cb9266")
	for i in 3:
		plank(-22,695+i*15,82,16,"866050","db9864")
	for x: int in [0,42]:
		rect(x,672,6,96,INK)
		rect(x+1,672,4,96,"976541")
		rect(x+2,672,1,96,"dfa262")
		for i in 4:
			rect(x+1,679+24*i,3,3,"453448")
	for i in 3:
		rect(48+6*i,672,6,96,["62413560","74493c3c","754c3420"][i])
	# A few boards point back to the cabin from between the two front feet.
	for i in 3:
		plank(-104+i*30,702-i*7,29,48,"8c624e","dda366")
	glow(-202,661,236,127,Color("327bc13f"))
	glow(-6,707,137,83,Color("7dc9ea21"))
	glow(-88,733,109,43,Color("ed863f1e"))


func rim(angle: float, f: float, lift := 0) -> Vector2:
	return (CENTER+Vector2.from_angle(angle)*RADIUS*f-Vector2(0,lift)).round()


func _piece(a: Vector2,b: Vector2,c: Vector2,d: Vector2,tint: String) -> void:
	draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color(tint))


func _plank(angle: float,width: float,inside: float,outside: float,color: String,offset: int) -> void:
	var a := rim(angle-width,inside,offset)
	var b := rim(angle-width,outside,offset)
	var c := rim(angle+width,outside,offset)
	var d := rim(angle+width,inside,offset)
	_piece(a+Vector2(0,5),b+Vector2(0,5),c+Vector2(0,5),d+Vector2(0,5),"30242c")
	_piece(a,b,c,d,color)
	beam(a,b,2,"b0835b")
	beam(b,c,1,"e0a66e")
	beam(c,d,2,"442f32")
	var fragment := (0.55+0.2*sin(angle*8.0))
	var start := a.lerp(d,0.4)
	var end := b.lerp(c,0.4)
	beam(start.lerp(end,0.14),start.lerp(end,fragment),1,"4226317d")
	beam(start.lerp(end,0.61)+Vector2(2,-2),start.lerp(end,0.93)+Vector2(2,-2),1,"efb88075")
	var pin := start.lerp(end,0.83)
	rect(pin.x-1,pin.y-1,3,3,"473032")
	rect(pin.x-1,pin.y-1,2,1,"ffc17a")


func _cradle() -> void:
	# The vintage wheel consists of short sections, open joints and overlying
	# diagonal spokes. Only the small ring at the boarding point is metal.
	oval(-136,658,135,69,"191c2a")
	for j in SIDE:
		var a := TAU*j/SIDE
		var b := TAU*(j+1)/SIDE
		_piece(rim(a,1),rim(b,1),rim(b,1,-10),rim(a,1,-10),"674136" if j%3 else "80523c")
		if j%2==0:
			beam(rim(a,0.08),rim(a,1.02),9,"382a32")
		beam(rim(a,0.7),rim(b,0.7),8,"463237")
	for j in SIDE:
		var a := (j+0.5)*TAU/SIDE
		_plank(a,PI/SIDE-0.011,0.45+(j%3)*0.02,1+0.012*sin(j*7.0),OAK[(j*5)%OAK.size()],j%2)
		if j%3!=1:
			_plank(a+0.024,PI/SIDE,0.14,0.51,"6b4640" if j%2==0 else "78503e",1)
	# Span the last gap with loose, star-shaped ties under a pipe hoop.
	oval(-136,651,47,23,"26222e")
	for j in 6:
		var a := j*PI/6.0+0.15
		beam(rim(a,-0.38),rim(a,0.38),8,"553733")
		beam(rim(a,-0.38,1),rim(a,0.38,1),5,OAK[j])
	for j in 28:
		var a := TAU*j/28
		var b := TAU*(j+1)/28
		beam(rim(a,0.34,1),rim(b,0.34,1),8,"1a1c29")
		beam(rim(a,0.34,2),rim(b,0.34,2),5,"53606c")
		beam(rim(a,0.34,4),rim(b,0.34,4),2,"9c9b8c")
	oval(-136,649,13,8,"252638")
	oval(-136,648,11,6,"666878")
	rect(-140,646,8,4,"d2b57a")
	glow(-205,585,163,80,Color("4793c438"))


func _rails() -> void:
	# Low bent safety rails in short spans. Gaps in front are the gangway.
	for group in [[-2.92,-2.29],[-2.08,-1.45],[-1.29,-0.58],[-0.44,-0.14]]:
		var last := Vector2.ZERO
		for i in 5:
			var angle := lerpf(group[0],group[1],i/4.0)
			var p := rim(angle,0.99)
			if i%2==0:
				rect(p.x-4,p.y-2,9,4,INK)
				rect(p.x-2,p.y-21,4,22,"593429")
				rect(p.x-1,p.y-21,2,22,BRASS)
			if i!=0:
				for h: int in [11,21]:
					var up := Vector2(0,h)
					beam(last-up,p-up,5,"252333")
					beam(last-up-Vector2(0,1),p-up-Vector2(0,1),2,"cb8044")
			last=p
	for angle: float in [-3.1,-2.17,-1.36,-0.50]:
		var p := rim(angle,0.96)
		_work_light(int(p.x),int(p.y))
	# The quiet seat at the western edge is carried on a separate landing.
	for x: int in [-284,-265]:
		rect(x-3,660,7,97,INK)
		rect(x-1,662,3,96,"985c3d")
	for y: int in [673,716,752]:
		rect(-287,y-4,25,6,"342731")
		rect(-287,y-3,25,3,"a67349")
	_work_light(-279,727)
	for x: int in [-19,-24]:
		rect(x,557,5,112,"332637")
		rect(x+1,560,2,103,"9c6747")
	for y: int in [582,600,618,636,654]:
		rect(-28,y,15,3,"a36b42")
	plank(-36,664,35,8,"83513c","e5a164")
	_work_light(-14,667)


func _work_light(x: int,y: int) -> void:
	oval(x,y,9,4,"201a2c")
	rect(x-6,y-21,12,21,INK)
	rect(x-4,y-19,8,15,"f6a83c")
	rect(x-3,y-18,5,13,"fffbd0")
	rect(x-6,y-12,12,1,"b76330")
	rect(x-7,y-22,14,3,"9d6a46")
	rect(x-6,y-23,11,1,"f0b571")
	glow(x,y-11,34,36,Color("ff993b70"))
