@tool
extends "res://entries/my_room/scripts/expedition/cabin/outcrop.gd"
## Two sky openings in a rocky, wooded rim. Only the trail gate, survey line
## and local instrument shelves carry timber. No continuous enclosure.
var lit := true


func _draw() -> void:
	_horizon(0,1)
	_horizon(336,2)
	_shoulders()
	_arch()
	_rigging()


func _horizon(x:int,side:int) -> void:
	# Lower edges of the existing glass disappear into successive silhouettes.
	for i in 16:
		var a:=x+i*15
		var y:=508+roundi(sin(i*0.77+side)*6+cos(i*1.7)*5)
		var h:=535-y
		rect(a,y,15,h,"263857")
		rect(a+2,y+2,5,h-2,"334e68")
		rect(a,y+9,15,h-8,"182a44")
	for k in 10:
		var u:=x+8+k*24
		var v:=518+(k*67)%8
		crag(u-8,v,24,26,k+3)
	for j in 11:
		var u:=x+16+j*21
		var h:=18+(j*13)%24
		if (side==1 and u<114) or (side==2 and u>476):
			h+=16
		spruce(u,526,h,7+h/10,false,j)


func _shoulders() -> void:
	# Keep the existing collision along the vertical cliff edges.
	for side in [0,1]:
		var x:int=0 if side==0 else 528
		var end:int=672 if side==0 else 624
		rect(x,519,48,end-519,"152337")
		for y in range(530,end-24,31):
			var lower:=mini(end-y,43)
			crag(x,y,46,lower,y/7,false)
			crag(x+14,y+7,25,mini(29,lower),y/3)
		crag(x,end-31,45,30,6)
		herbs(x+2,end-25,35,side+17)
	rect(528,720,48,49,"172638")
	crag(528,723,46,42,2,false)
	crag(538,719,32,32,4)
	herbs(543,725,23,970)
	# Pine trunks and ledges frame the orbit table. Their needles stay on
	# the camp side of the connection to the launch tower.
	spruce(29,565,126,20,false,3)
	spruce(64,552,111,18,true,1)
	spruce(40,610,160,33,true,2)
	spruce(17,631,96,15,true,2)
	spruce(548,581,141,22,false,2)
	spruce(523,561,97,20,true)
	spruce(552,606,151,20,true,2)
	crag(11,605,42,32,4)
	crag(534,580,37,36,5)
	herbs(11,606,32,2131)
	herbs(533,585,30,3123)
	for k in [1,3,4,6]:
		herbs(48+k*22,532,30,k*71)
	# A short steel-strapped timber is all that remains of the dock abutment.
	for x in [4,30]:
		post(x,646,15,24)
		band(x-1,656,17,9)
	timber(0,666,48,6,"905333","d58b4e")


func _arch() -> void:
	for x in [224,336]:
		post(x,435,16,99)
		band(x-1,455,18,9)
		band(x-1,504,18,10)
		crag(x-2,514,20,17,x%6)
		herbs(x-2,523,20,x)
	for side:int in [-1,1]:
		var x := 233 if side<0 else 343
		beam(Vector2(x,473),Vector2(x-side*26,442),9,SEAM)
		beam(Vector2(x,473),Vector2(x-side*26,442),5,"8c542e")
		beam(Vector2(x,470),Vector2(x-side*26,440),2,"cf985c")
		# Two isolated trail lanterns bracket the way home.
		var hook:=x+side*16
		timber(mini(x,hook)-4,453,24,7,"874525","d79b54")
		rect(hook-1,458,3,14,"864e30")
		if lit:
			lamp(hook,486)
			glow(hook,484,54,51,Color("ffaa3959"))
		else:
			slab(hook-7,475,14,24,"364654","82634d","332731")
			rect(hook-3,479,3,14,"6689a5")
	timber(240,521,96,7,"8b5432","df9c5b")
	for x in [248,319]:rivet(x,523)


func _rigging() -> void:
	# Survey negatives run between the tree and the near bridge upright.
	for p in [[Vector2(65,462),Vector2(105,454)],[Vector2(197,454),Vector2(229,450)]]:
		beam(p[0],p[1],3,"221920")
		beam(p[0],p[1],1,"ca9752")
	for n in 2:
		var pts:=PackedVector2Array()
		for i in range(0,96,3):
			var t:=i/93.0
			pts.append(Vector2(104+i,454+roundf((9+6*n)*sin(PI*t))+n*6))
		draw_polyline(pts,Color("231a24"),3)
		draw_polyline(pts,Color("bc8952"),1)
	for u in [104,197]:
		stud(u-1,454)
	for i in 3:
		var x:=120+26*i
		var y:=462+(4 if i==1 else 1)
		draw_set_transform(Vector2(x,y),[0.10,-0.12,0.08][i])
		rect(-11,-1,23,25,"130f1aac")
		rect(-10,0,20,22,"e4ca9e")
		rect(-8,2,16,15,"192238")
		if i==0:
			oval(1,10,6,6,"798eb8",1)
			oval(1,10,3,3,"151b30",1)
		elif i==1:
			oval(0,9,6,6,"3e9c8b",1)
			rect(-4,5,6,2,"cee39a")
			rect(0,10,6,2,"307166")
		else:
			oval(-4,7,4,4,"ce7839",1)
			oval(4,12,3,3,"edd39d",1)
		rect(-2,-3,4,6,"764f3b")
		rect(0,-3,2,6,"eaa15e")
	draw_set_transform(Vector2.ZERO)
