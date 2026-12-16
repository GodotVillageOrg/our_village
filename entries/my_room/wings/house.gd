extends "res://entries/my_room/wings/exhibit.gd"
## Public rooms, shared joinery and stair flights. All furniture uses a separate sort point.
var walls: Array[Rect2i] = []
var level: Dictionary
const INK := "282232"
const GOLD := "e3b176"
const OAK := "905e4c"


func paint() -> void:
	if level.id != "level_1f":
		r(-180,-160,bounds.x+360,bounds.y+320,"0f151f")
		for i in 340:
			r((i*359)%1600-120,(i*i*13+49*i)%1141-80,2,2,"566379")
		for area: Dictionary in level.rooms:
			_floor(area)
		for wall in walls:
			_wall(wall.position.x*48,wall.position.y*48,wall.size.x*48)
	for s: Dictionary in level.stairs:
		_stairs(s.rect[0]*48, s.rect[1]*48, s.to in ["level_2f"] or (s.to=="level_1f" and level.id=="level_b1") or level.id=="level_b2")


func _wall(x: int,y: int,w: int) -> void:
	r(x,y,w,48,INK)
	if w == 48:
		var flip := x in [528,1296]
		var left := x+18 if flip else x+2
		r(x+2,y,44,48,"5b4144")
		r(left,y,28,48,"825c50")
		r(left+2,y,2,48,"a37a61")
		r(left+25,y,2,48,"bd916e")
		r(left+6,y+8,1,13,"704c46")
		r(left+9,y+25,1,18,"99705c")
		if y%144==48:
			l(left,y+12,left+26,y+18,"543d45",1)
		return
	r(x+2,y+2,w-4,11,"825e54")
	r(x+3,y+2,w-6,2,"b28865")
	r(x+2,y+11,w-4,2,"c29670")
	r(x+2,y+15,w-4,26,"5a4144")
	r(x+3,y+19,w-6,16,"735048")
	for k in range(x+3,x+w-9,96):
		r(k,y+14,8,26,"3f3039")
		r(k+1,y+15,5,24,"8f6150")
		r(k+2,y+18,2,2,GOLD)
		r(k+14,y+7,mini(14,x+w-k-16),1,"704e46")
	r(x+1,y+40,w-2,2,"b58c6c")
	r(x+2,y+42,w-4,4,"66443e")


func _floor(room: Dictionary) -> void:
	var box: Array = room.rect
	var x := int(box[0])*48
	var y := int(box[1])*48
	var w := int(box[2])*48
	var h := int(box[3])*48
	var hall: bool = room.id == "stair"
	var bath: bool = room.id in ["bath","storage"]
	r(x,y,w,h,"503e43")
	var step := 24 if bath else 16
	var length := 24 if bath else 96
	for j in range(0,h,step):
		var offset := 0 if bath else (j/step%3)*32
		for k in range(-offset,w,length):
			var pos := x+maxi(k,0)
			var span := mini(k+length,w)-maxi(0,k)
			var v := posmod(j/step+k/length,3)
			var shade: String = ["805c50","966b52","8c6653"][v] if hall else ["996d58","ab7c5f","bb906c"][v]
			if bath:
				shade = ["708a89","869890","7c9391"][v]
			r(pos+1,y+j+1,span-1,step-1,shade)
			r(pos+2,y+j+1,span-3,2,"ffdb921f")
			r(pos+4,y+j+step-4,span-8,1,"37293738")
			if not bath:
				r(pos+4,y+j+6,mini(22+v*5,span-6),1,"6c514a64")
	if hall:
		var color: String = {"level_2f":"674152","level_b1":"40564e","level_b2":"394b60"}[level.id]
		var mid := x+w/2
		r(mid-66,y+98,132,h-110,INK)
		r(mid-64,y+100,128,h-114,color)
		for k in [-60,58]:
			r(mid+k,y+104,2,h-122,"cfaa74")
			r(mid+k-3,y+104,1,h-122,"997a5c")
		for j in range(y+127,y+h-26,48):
			for k in [-44,0,44]:
				var rad := 14 if k==0 else 5
				for d in [-1,1]:
					l(mid+k,j-rad,mid+k+d*rad,j,"ac8d65",2)
					l(mid+k+d*rad,j,mid+k,j+rad,"ac8d65",2)
			r(mid-2,j-2,4,4,"ac8d65")
		for j in range(y+242,y+h-36,264):
			for side in [x+10, x+w-12]:
				halo(side,j,69,90,"ffc37b54")
				r(side-6,j-12,14,24,INK)
				r(side-4,j-10,10,17,"b67349")
				r(side-2,j-6,6,11,"ffdf91")
	r(x,y,w,9,"15162c48")
	r(x,y,6,h,"13152635")
	if room.id=="bedroom":
		r(x+190,y+52,134,138,"573947")
		r(x+193,y+55,128,132,"bd916a")
		r(x+197,y+59,120,124,"7a4756")
		for dx in range(0,120,8):
			r(x+198+dx,y+49,2,3,GOLD)
			r(x+198+dx,y+189,2,4,GOLD)
		for side in [-1,1]:
			l(x+256,y+71,x+256+side*42,y+121,"c79275",3)
			l(x+256+side*42,y+121,x+256,y+171,"c79275",3)


func _stairs(x:int,y:int,up:bool) -> void:
	r(x,y,96,96,"221e2c")
	for j in 8:
		var k:int = 7-j if up else j
		var a := y+j*11+3
		r(x+10,a,76,11,"402f36")
		r(x+10,a,76,7,Color("bb8861").darkened(k*0.085))
		r(x+10,a,76,2,Color("eac089").darkened(k*0.085))
		r(x+25+j%3*12,a+4,17,1,"644341")
	for dx in [2,84]:
		r(x+dx,y+1,10,94,"684345")
		r(x+dx+2,y+1,4,93,"9c6f53")
		r(x+dx+1,y+2,2,88,"dcaa71")
		for dy in [2,82]:
			r(x+dx-1,y+dy,12,12,"402d33")
			r(x+dx,y+dy+1,10,8,"b28256")
			r(x+dx+2,y+dy+2,6,3,"e4b575")
	var v := -1 if up else 1
	halo(x+48,y+49,36,34,"ffbf5a39")
	for cy in [y+43,y+54]:
		for d in [-1,1]:
			l(x+48,cy+v*5+2,x+48+d*10,cy-v*3+2,INK,5)
			l(x+48,cy+v*5,x+48+d*10,cy-v*3,"ffdc8a",3)


func item(id:String) -> void:
	for prop: Dictionary in level.props:
		if prop.id != id:
			continue
		var x := int(prop.rect[0])*48
		var y := int(prop.rect[1])*48
		var w := int(prop.rect[2])*48
		var h := int(prop.rect[3])*48
		r(x+4,y+5,w,h,"15162755")
		match id:
			"bed":
				r(x,y-18,w,h+16,INK)
				r(x+3,y-15,w-6,31,OAK)
				r(x+5,y-13,w-10,4,GOLD)
				r(x+6,y+6,w-12,h-28,"e4c19a")
				for j in [x+10,x+76]:
					r(j,y+13,57,36,"ad8775")
					r(j+2,y+12,53,32,"f1d5ad")
					r(j+4,y+13,49,3,"ffedcf")
				r(x+4,y+52,w-8,h-68,"7a3443")
				r(x+5,y+55,w-10,h-81,"ac5051")
				r(x+6,y+54,w-12,12,"e09e72")
				for j in range(10,w-4,12):
					r(x+j,y+72,3,84,"923c4f")
					r(x+j-1,y+h-43,6,7,GOLD)
				r(x+4,y+h-18,w-8,10,OAK)
			"washbasin","wash","bathtub":
				r(x+2,y+2,w-4,h-5,"42545f")
				r(x+3,y,w-6,h-12,"d8d3bd")
				r(x+7,y+6,w-14,h-23,"5f7f84")
				r(x+10,y+10,w-20,h-29,"76a7ad")
				r(x+12,y+12,w/2-5,3,"add0c7")
				r(x+w/2-3,y-8,6,23,INK)
				r(x+w/2-1,y-7,3,19,GOLD)
			"landing_bench":
				r(x,y,w,h-4,INK)
				for dx in [3,49]:
					r(x+dx,y+4,44,30,"934650")
					r(x+dx+1,y+6,42,3,"c97963")
				r(x+2,y+36,w-4,5,OAK)
			_:
				r(x,y-8,w,h+7,INK)
				r(x+2,y-5,w-4,h+1,"6e4643")
				r(x+3,y-5,w-6,14,"aa7550")
				r(x+4,y-4,w-8,2,"e1b075")
				for j in range(x+4,x+w-4,48):
					r(j,y+10,40,h-19,"49303b")
					r(j+2,y+12,36,h-24,"915a48")
					r(j+17,y+17,6,3,GOLD)
				if id=="nightstand":
					halo(x+24,y,92,80,"ffbf6655")
					r(x+21,y-29,6,31,INK)
					poly([[x+14,y-39],[x+34,y-39],[x+41,y-17],[x+7,y-17]],"ffbb61")
					r(x+7,y-21,34,4,"ffe297")
		return
