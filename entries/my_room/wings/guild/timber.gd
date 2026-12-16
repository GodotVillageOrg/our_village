extends "res://entries/my_room/wings/exhibit.gd"
## Village projection: in this cutaway a floor cell is 48 px in BOTH axes.
## Horizontal surfaces are drawn above their footprints by the height of the object.
@export var on_house_floor:=false
const Plan := preload("res://entries/my_room/wings/guild/floorplan.gd")
const LAMP := preload("res://entries/my_room/assets/lunar_outpost/props/lantern.png")
const FERN := preload("res://entries/my_room/assets/home/moss_fern.png")
const LAMPS := [16,164,312,450,783,846]
const FLOOR := ["71473c","81503e","895742","784939","83513e","79503f"]
const INK := "291d29"
const BRASS := "d8a35b"
const SHINE := "ffdc86"
const WINES := ["3f6461","7d3534","69724c","85503a","485276","8e5c38"]


func _shade_band(x: int, y: int, w: int, h: int, from: Color, to: Color) -> void:
	for j in range(0,h,2):
		r(x,y+j,w,mini(2,h-j),from.lerp(to,float(j)/maxi(1,h-2)))


func _shadow(x: int, y: int, rx: int, ry: int) -> void:
	e(x+7,y+4,rx+6,ry+3,"21192f34")
	e(x+3,y+2,rx+2,ry+1,"21192e50")
	e(x,y,rx-2,maxi(1,ry-2),"190e1c76")


func _throw(box: Rect2) -> void:
	var x:=roundi(box.position.x)
	var y:=roundi(box.position.y)
	var w:=roundi(box.size.x)
	var h:=roundi(box.size.y)
	r(x+7,y+8,w-1,h-2,"1d142449")
	r(x+3,y+3,w-2,h-1,"25142663")
	r(x+2,y+4,w-6,h-6,"1c122173")


func _boards() -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=2177
	r(0,0,864,384,"402833")
	for j in 16:
		var start:=-2*rng.randi_range(9,62)
		var y:=j*24
		while start<864:
			var span:=2*rng.randi_range(50,91)
			var x:=maxi(0,start)
			var w:=mini(start+span,864)-x
			if w>3:
				var tint: String=FLOOR[rng.randi_range(0,FLOOR.size()-1)]
				r(x,y,w-2,22,tint)
				r(x,y,w-2,2,"eebb7a49")
				r(x,y+20,w-2,2,"431f293e")
				r(x+2,y+2,2,16,"d899611d")
				for k in 6:
					var len:=mini(w-8,2*rng.randi_range(4,31))
					if len<=0:
						continue
					var x0:=x+4+2*rng.randi_range(0,(w-8-len)/2)
					r(x0,y+4+2*rng.randi_range(0,7),len,2,"3e22322c" if k%3 else "e8aa6623")
				if w>=20:
					for edge in [x+4,x+w-8]:
						r(edge,y+9,2,2,"40232ca8")
						r(edge,y+11,2,1,"ce945061")
			start+=span
	_shade_band(0,0,864,56,Color("1c102380"),Color("220f2000"))
	_shade_band(0,264,864,120,Color("2c142400"),Color("21112766"))
	for x in [0,864]:
		halo(x,180,132,320,"1c112280")
		halo(x,382,192,86,"160d2093")
	halo(205,217,160,150,"ffb45528")
	halo(602,210,183,168,"ffae5336")
	halo(522,324,162,123,"42153832")
	for x in [103,243,421]:
		halo(x+27,60,79,136,"cde8ff49")
		var half:=12 if x==421 else 36
		for start in [x-half,x+2]:
			var end:int=start+half-3
			_shaft(start,end,0,79,Color("fff7c74a"),Color("fff6d434"))
			_shaft(start,end,84,189,Color("f9f7d734"),Color("c2f4f400"))


func _shaft(x1:int, x2:int, top:int, bottom:int, a:Color, b:Color) -> void:
	_ink.draw_polygon(PackedVector2Array([
		Vector2(x1+top*0.48,top),Vector2(x2+top*0.53,top),
		Vector2(x2+bottom*0.53,bottom),Vector2(x1+bottom*0.48,bottom)]),
		PackedColorArray([a,a,b,b]))


func _diamond(x:int, y:int, w:int, h:int, color) -> void:
	for k in [-1,1]:
		l(x,y-h,x+k*w,y,color,2)
		l(x+k*w,y,x,y+h,color,2)


func _window(x:int, w:int, variant:int) -> void:
	# One uninterrupted outdoor view behind all four panes. Two blue
	# upper panes, tree canopies at the horizon, sunlight on the meadow.
	var y:=-83
	r(x-8,y-5,w+16,81,"432b30")
	r(x-6,y-3,w+12,74,"a17655")
	r(x-4,y-1,w+8,70,INK)
	_shade_band(x,y+3,w,48,Color("519ddb"),Color("dbf3ff"))
	var cloud:=13+variant*17
	for i in range(4,w-4,2):
		var u:float=float(x+i)
		var dist:=absf(i-cloud)
		if dist<15.0:
			var thick:=roundi(6.0*(1.0-dist/15.0)+2.0*sin(u*0.37))
			r(x+i,y+16-thick,2,thick+2,"f9fcfa")
		if i>w-30 and variant!=2:
			var edge:=roundi(2.0+3.0*sin(u*0.28))
			r(x+i,y+26-edge,2,edge+2,"d7ebff")
		var height:=20+roundi(4*sin(u*0.094)+3*cos(u*0.17))
		r(x+i,y+64-height,2,height,"679691")
		var crown:=16+roundi(3.0*cos(u*0.4)+4.0*sin(u*0.103))
		r(x+i,y+64-crown,2,crown,"345948")
		r(x+i,y+64-crown,2,3,"548453")
		if i%6==0:
			r(x+i,y+65-crown,2,2,"92b561")
	r(x,y+54,w,10,"799c4e")
	r(x,y+54,w,2,"b0c967")
	for i in range(4,w-3,4):
		r(x+i,y+57+int(cos(i)*2),3,1,"dfdf85" if i%3 else "456d3d")
	r(x,y+61,w,3,"34533a")
	for dx in [x-1,x+w/2-2,x+w-3]:
		r(dx,y,5,67,"332332")
		r(dx+1,y+3,1,60,"b68253")
	r(x,y+31,w,5,"362333")
	r(x,y+33,w,1,"956341")
	for dy in [y-3,y+64]:
		r(x-10,dy,w+20,7,INK)
		r(x-8,dy+1,w+16,4,"84513a")
		r(x-8,dy+1,w+16,1,"e2a567")
	r(x-6,y+71,w+12,4,"47303a")
	halo(x+w*0.5,y+28,w*0.93,55,"d4f3ff24")


func _wall() -> void:
	# Low plaster band, timber baseboard and the exposed wall cap.
	r(-36,-104,936,110,INK)
	r(0,-93,864,94,"865843")
	r(0,-88,864,66,"ac7851")
	_shade_band(0,-90,864,66,Color("25142168"),Color("b48a5e1c"))
	for x in range(10,864,32):
		r(x,-87,2,63,"4b2b312b")
	for y in [-24,-8]:
		r(0,y,864,9,"402633")
		r(0,y+2,864,4,"80513d")
		r(0,y+2,864,1,"bb8760")
	for x in range(1,860,12):
		r(x,-15,2,7,"4c2c2b95")
	_window(65,77,0)
	_window(202,82,1)
	_window(407,28,2)
	for x in LAMPS:
		r(x-11,-97,22,100,"321e26")
		r(x-8,-94,16,93,"704538")
		r(x-5,-93,3,89,"9b6040")
		r(x+5,-92,2,88,"553338")
		for yy in [-88,-16]:
			r(x-10,yy,20,7,"382732")
			r(x-8,yy+2,16,2,BRASS)
	r(-36,-108,936,17,INK)
	r(-34,-106,932,10,"926048")
	r(-34,-106,932,2,"d39a65")
	r(-34,-97,932,2,"603b39")
	r(-32,-93,928,2,"b38154")
	for x in range(6,884,152):
		r(x,-106,2,11,"492931")
		r(x+5,-102,2,2,"4e3133")
		r(x+21,-104,27,2,"ba8356")
	for x in LAMPS:
		_lamp(x,-52)


func _lamp(x:int,y:int) -> void:
	halo(x,y,61,74,"f3913856")
	halo(x,y,32,35,"ffb43d74")
	r(x-9,y-12,20,34,"3c1d2480")
	_ink.draw_texture_rect(LAMP,Rect2(x-11,y-18,22,33),false)
	halo(x,y+1,16,21,"fff2ab66")


func _cutaway_edge(x:int, flip:bool) -> void:
	r(x,-108,36,504,INK)
	r(x+2,-104,32,493,"604037")
	r(x+5,-101,25,490,"875940")
	r(x+(4 if flip else 29),-100,3,485,"b97c4d")
	r(x+12,-80,2,439,"4f30344d")
	r(x+23,-41,2,300,"d3965a36")
	for y in [-102,16,192,367]:
		r(x+1,y,34,11,INK)
		r(x+2,y+2,32,6,"593a38")
		for dx in [5,26]:
			r(x+dx,y+3,3,3,BRASS)
	for y in [96,292]:
		var ix:=x+(6 if flip else 27)
		r(ix-8,y-10,16,24,"392430")
		r(ix-5,y-7,10,18,"a86439")
		r(ix-4,y-5,8,14,"ffcf70")
		r(ix-2,y-3,4,9,"fff7b1")
		halo(ix,y,55,72,"ffb54770")


func _front_edge(x:int,w:int) -> void:
	r(x,384,w,34,INK)
	r(x+1,385,w-2,12,"986548")
	r(x+2,385,w-4,2,"dfaa6d")
	r(x+2,396,w-4,2,"b9885d")
	r(x+2,400,w-4,13,"543139")
	r(x+2,400,w-4,2,"794337")
	r(x+3,413,w-6,2,"7d5443")
	for px in range(x+31,x+w-5,92):
		r(px,386,2,12,"563037")
		r(px+6,390,2,2,"462d31")
		r(px+10,388,mini(31,x+w-px-10),2,"cd8e542d")
		r(px-3,400,8,14,"352638")
		r(px-1,402,4,3,"a87247")


func _door() -> void:
	r(329,377,110,46,"1e141e")
	for i in 4:
		r(336,378+i*11,96,10,["997254","815a41","704634","4c302c"][i])
		r(336,378+i*11,96,2,"cda369")
	for px in [328,432]:
		r(px,376,8,46,INK)
		r(px+2,378,4,41,"a67646")
	r(338,374,92,3,"d9a363")



func _bottle(x:int, y:int, h:int, n:int) -> void:
	var color:=Color(WINES[posmod(n,WINES.size())])
	var w:=4 if n%3 else 5
	var depth:=roundi(h*0.62)
	e(x+2,y-1,w+1,3,"2316297a")
	r(x-3,y-h,6,h,INK)
	r(x-w,y-depth,2*w,depth,INK)
	r(x-w+2,y-depth-2,2*w-4,depth+2,INK)
	r(x-w+1,y-depth+1,2*w-2,depth-3,color)
	r(x-1,y-h+2,2,h-depth+2,color)
	r(x-2,y-h,4,2,"c69561")
	r(x-w+2,y-depth+1,2,depth-5,"ffd68c72")
	r(x-w+1,y-depth/2-2,2*w-2,4,"d2aa6d" if n%4 else "8c4934")
	r(x-1,y-depth/2-1,3,1,"8d4738")


func _panel(x:int,y:int,w:int,h:int) -> void:
	r(x,y,w,h,INK)
	r(x+2,y+2,w-4,h-4,"925337")
	r(x+4,y+4,w-8,h-8,"442633")
	r(x+5,y+5,w-10,h-10,"66352d")
	r(x+5,y+h-7,w-10,2,"9c5b39")
	r(x+8,y+7,w-16,2,"814434")
	r(x+6,y+7,2,h-16,"8e4830")


func _backbar() -> void:
	r(474,-78,300,118,"241725a7")
	r(477,-82,294,123,INK)
	r(480,-80,288,116,"502932")
	for j in 4:
		var x:=484+70*j
		r(x,-71,66,66,"211721")
		for h in range(2):
			var y:=-43+30*h
			var gap:=posmod(j*5+h,5)
			for k in 5:
				var i:=j*11+k+7*h
				if (gap==k and h!=j%2) or (j==2 and h==1 and k<3):
					continue
				if (j==0 and k==2 and h==0) or (j==3 and k==1 and h==1):
					_cup(x+8+k*12,y-1)
				else:
					_bottle(x+9+k*12,y,13+posmod(5*i,13),i+j)
			if j==2 and h==1:
				for k in 6:
					e(x+20,y-3-3*k,15,4,INK)
					e(x+20,y-4-3*k,13,3,"baa981")
					e(x+20,y-5-3*k,11,2,"73635c")
			r(x,y,66,5,"9d5d38")
			r(x,y,66,2,"c9904d")
		r(x-4,-74,4,70,"945234")
		r(x-3,-73,1,64,"c68244")
	r(474,-87,300,13,INK)
	r(476,-85,296,6,"ac6841")
	r(476,-85,296,2,"d4924d")
	r(476,-78,296,2,"7e422f")
	r(475,-10,298,24,INK)
	r(477,-8,294,16,"80513b")
	r(479,-7,290,4,"ad7249")
	r(477,7,294,2,"d89654")
	for i in 5:
		var cx:=481+57*i
		_panel(cx,13,57,25)
		r(cx+24,19,10,4,"321820")
		r(cx+25,18,8,3,BRASS)
	for dx in [500,515,731,747]:
		_bottle(dx,4,18+(dx%3)*4,dx)
	for i in 4:
		e(697,3-3*i,14,5,"332335")
		e(697,2-3*i,12,4,"c3a983")
		e(697,1-3*i,9,3,"91745a")
	_cup(543,3)
	_cup(562,2)
	# Dried hops tied to the crown above the cellar end.
	for k in 2:
		var x:=761+k*6
		l(x,-83,x-3,-63,BRASS,2)
		for i in 5:
			var xi:=x-3+((i+k)%2)*4-2
			var yi:=-73+i*5+k*4
			e(xi,yi,4,5,"372435")
			e(xi,yi-1,3,4,"86743a" if k else "586034")
			r(xi-2,yi-3,2,3,"c7b35e")
	r(758,-80,13,4,"86422e")
	r(759,-80,9,2,BRASS)
	# The name board sits above the display, leaving the working surface clear.
	r(566,-97,117,28,INK)
	r(568,-95,113,24,"af774a")
	r(570,-93,109,20,"54312a")
	r(572,-91,105,16,"3d2327")
	for x in [579,669]:
		_diamond(x,-83,4,4,BRASS)
	label_at(595,-77,"三只小猪",14,"ffda89")


func _barrel(x:int,y:int,large:bool) -> void:
	var w:=18 if large else 14
	var h:=34 if large else 27
	_shadow(x,y-1,w,7)
	e(x,y-7,w-2,7,INK)
	e(x,y-9,w-4,7,"704231")
	r(x-w,y-h+1,2*w,h-6,INK)
	r(x-w+2,y-h,2*w-4,h-7,"905136")
	for dx in range(-w+4,w-1,6):
		r(x+dx,y-h,2,h-6,"5d332e")
		r(x+dx+2,y-h,2,h-8,"ad7044")
	for yy in [y-h+8,y-11]:
		r(x-w,yy,2*w,5,INK)
		r(x-w+1,yy+1,2*w-2,3,"70625d")
		r(x-w+5,yy+1,6,2,"b29a7b")
	e(x,y-h,w,10,INK)
	e(x,y-h,w-2,8,"c89360")
	e(x,y-h,w-4,6,"6b3d30")
	e(x,y-h+1,w-5,5,"935e3a")
	r(x-w+6,y-h,2*w-12,1,"5d3429")
	r(x+4,y-h+2,4,2,"d8995a")


func _stool(id:String) -> void:
	var pos:=Plan.stool_top(id)
	var cx:=int(pos.x)
	var y:=int(pos.y)
	var bar:=not id in ["seat_window","seat_table"]
	var seat:="91433a" if bar else "476660"
	for dx in [-12,7]:
		r(cx+dx,y+4,6,25,INK)
		r(cx+dx+2,y+4,3,23,"8b5137")
		r(cx+dx+2,y+21,2,3,BRASS)
	r(cx-8,y+18,16,4,INK)
	r(cx-8,y+18,16,2,"c8894b")
	e(cx,y+5,19,13,INK)
	e(cx,y+4,17,11,"974d2e")
	e(cx,y+2,17,11,BRASS)
	e(cx,y+1,17,10,"47252b")
	e(cx,y,18,11,INK)
	e(cx,y,16,9,"b86e49" if bar else "779079")
	e(cx,y+1,15,8,seat)
	e(cx-4,y-2,9,3,"e8c07e40")
	r(cx-11,y-4,9,2,"eed59861")
	for dx in [-10,-3,4,11]:
		r(cx+dx,y+10-absf(dx)*0.2,2,2,"efd391")


func _cup(x:int,y:int) -> void:
	e(x+2,y,9,4,"24152580")
	e(x+6,y-6,5,4,INK)
	e(x+6,y-6,4,3,BRASS)
	e(x+6,y-6,2,2,"7f5337")
	r(x-6,y-11,12,12,INK)
	r(x-4,y-9,8,8,"d09551")
	r(x-3,y-9,2,8,"ffe293")
	e(x,y-10,6,4,INK)
	e(x,y-10,5,3,"edc680")
	e(x,y-10,4,2,"633527")


func _flat_top(x:int,y:int,width:int,depth:int,boards:int) -> void:
	r(x,y,width,depth,INK)
	r(x+2,y+2,width-4,depth-4,"cf8c53")
	var span:=(depth-6)/boards
	for i in boards:
		var yy:=y+3+i*span
		r(x+4,yy,width-8,span,"69362a")
		r(x+4,yy,width-8,span-2,["b26e43","be7d4d","ac673e"][i%3])
		r(x+6,yy,width-12,2,"ffd78186")
		for dx in range(x+9+(i%2)*12,x+width-8,48):
			r(dx,yy+4,mini(17+i,x+width-6-dx),2,"83433754")
			r(dx+4,yy+2,mini(10,x+width-6-dx),1,"ffd99543")
	r(x+3,y+depth-5,width-6,3,"e9a962")
	for px in [x+5,x+width-8]:
		for py in [y+5,y+depth-9]:
			r(px,py,3,3,"5d342b")
			r(px,py,2,1,SHINE)


func _room_edges() -> void:
	_cutaway_edge(-36,false)
	_cutaway_edge(864,true)
	_front_edge(-36,372)
	_front_edge(432,468)
	_door()


func _static_room() -> void:
	if not on_house_floor:
		r(-2048,-2048,4960,4096,"0d111b")
	_boards()
	_wall()
	for id: String in Plan.BODIES:
		var footprint:=Plan.solid(id)
		if Plan.SEATS.has(id):
			var centre:=footprint.get_center()
			_shadow(int(centre.x),int(centre.y+10),20,9)
		else:
			_throw(footprint)
	_room_edges()
