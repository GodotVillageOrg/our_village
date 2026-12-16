extends "res://entries/my_room/scripts/expedition/pixels.gd"
## All moving instruments report live measurements from the same assisted flight.
const Course := preload("res://entries/my_room/scripts/expedition/course.gd")
const BRASS := "d49756"
const HONEY := "ffe1a0"
var course: Course
var field := Vector2(576,324)
var pulse := 0.0
var roll := 0.0
var age := 0.0
var tuned := false


func _draw() -> void:
	if not course:
		return
	var left := roundi((576-field.x)*0.5)
	var low := roundi((field.y-324)*0.5)
	var end := 576-left
	var bottom := 324+low
	# Segmented laminated timber around a very broad window. Keep the opening
	# clear even on a taller display, and keep the horizon in the same place.
	for side: int in [-1,1]:
		var x := 288+side*(288-left)
		var edge := PackedVector2Array([Vector2(x-side*118,-low-12),Vector2(x-side*35,21-low),Vector2(x-side*5,80-low),Vector2(x-side*4,219+low),Vector2(x-side*65,275+low)])
		for i in range(1,edge.size()):
			var a:=edge[i-1]
			var b:=edge[i]
			beam(a,b,26,"0f1320")
			beam(a,b,21,"513132")
			beam(a,b,15,"9c5434")
			beam(a,b,8,"633735")
			beam(a-side*Vector2(7,0),b-side*Vector2(7,0),2,"cf8851")
		for pt: Vector2 in edge:
			var px := int(pt.x)
			var py := int(pt.y)
			rect(px-12,py-9,24,20,INK)
			rect(px-10,py-8,20,16,"465160")
			rect(px-10,py-8,20,2,"89827a")
			rect(px-10,py+3,20,3,"263143")
			stud(px-6,py-4)
			stud(px+3,py-4)
		# A cabin brace at either quarter, foreshortened into the dash.
		var foot := Vector2(x-side*103,256+low)
		var port := Vector2(x-side*32,205+low)
		beam(port,foot,11,INK)
		beam(port,foot,6,"493539")
		beam(port-Vector2(0,2),foot-Vector2(0,2),2,BRASS)
		beam(Vector2(x-side*50,90-low),Vector2(x-side*93,55-low),3,"b0fffd14")
		beam(Vector2(x-side*46,85-low),Vector2(x-side*109,35-low),8,"9cdef815")
	var y := 240+low
	rect(left,-low,field.x,7,"150f1a")
	plank(left,-low-1,int(field.x),6,"604237","ca8a49")
	# Fine azimuth marks disappear under the large dial, never over a body.
	for i in range(-24,25):
		var x := roundi(288+i*7.0-fposmod(course.yaw*68,7.0))
		var large := posmod(i+floori(course.yaw*68/7.0),6)==0
		rect(x,7-low,1,6 if large else 2,"edce9466" if large else "c8ecdf47")
	rect(287,5-low,3,6,"ffc479")
	rect(288,10-low,1,3,HONEY)
	# A small pine charm swings from a leather tie as the cabin banks.
	var root := Vector2(left+81,2-low)
	var leaf := root+Vector2(sin(roll)*37,cos(roll)*37)
	beam(root,leaf,2,"271e28")
	beam(root+Vector2(1,0),leaf+Vector2(1,0),1,"bc8254")
	draw_set_transform(leaf,roll)
	rect(-2,1,4,18,"673727")
	rect(-1,6,2,13,BRASS)
	for layer in 3:
		for j in 4:
			var w := 1+j+layer*2
			rect(-w-1,layer*4+j*2-2,2*w+2,4,"1b2430")
			rect(-w,layer*4+j*2-1,w*2,2,"427768" if j<2 else "2e574f")
			rect(-w,layer*4+j*2-1,2,1,"a2c97c")
	draw_set_transform(Vector2.ZERO)
	# A brass-tipped range marker, no quest icons or text on the window.
	if course.turn_time<=0.0:
		var r := clampf(263.0*float(course.catalog[course.station].radius)/(course.range_left+course.reach)+14,24,112)
		if course.station=="ember":
			r = clampf(263.0*420.0/(course.range_left+course.reach)+14,24,198)
		for sign_x: int in [-1,1]:
			var x := roundi(288+sign_x*r)
			rect(x-3,139,7,1,"ffdd9fbb")
			rect(x,135,1,9,"ffdd9f90")
	# Wood and metal dashboard, a central Bakelite label and two round meters.
	for i in 48:
		var pad := maxi(0,86-2*i)
		rect(left+pad,y+2*i,field.x-2*pad,2,INK)
	rect(left,y+44,field.x,bottom-y-44,"171a26")
	plank(left,y+28,int(field.x),19,"66392e","d68a48")
	plank(left,y+48,int(field.x),40,"462b2a","7e4636")
	plank(left+52,y+11,int(field.x)-104,20,"835032",BRASS)
	plank(left+72,y+5,int(field.x)-144,11,"aa6238","f7be69")
	for x in [left+78,171,401,end-86]:
		rect(x,y+5,10,48,"232333")
		rect(x+1,y+6,8,46,"525361")
		stud(x+3,y+8)
		stud(x+3,y+42)
	# Cabin radio and analogue flight gauges.
	_receiver(288,y+29)
	_meter(137,y+31,clampf(course.speed/7100.0,0,1),false)
	_meter(439,y+31,course.signal_strength,true)
	for x in [left+31,end-64]:
		rect(x-2,y+29,37,24,INK)
		rect(x,y+31,33,19,"362730")
		for i in 5:
			rect(x+3+6*i,y+33,3,15,"100f1a")
			rect(x+4+6*i,y+34,1,12,"64504a")
	glow(287,y+30,128,30,Color("ed803816"))
	rect(left,bottom-27,field.x,27,"10141fe8")
	rect(left,bottom-26,field.x,1,"9d6c4e")
	for x in [left+12,end-16]:
		stud(x,bottom-15)


func _receiver(x: int,y: int) -> void:
	rect(x-97,y-25,194,49,"131420")
	rect(x-95,y-23,190,45,"684a42")
	rect(x-93,y-22,186,42,"2e2731")
	rect(x-87,y-19,174,37,"101b25")
	rect(x-85,y-18,170,1,"728270")
	for i in [-1,1]:
		stud(x+90*i-2,y-18)
		stud(x+90*i-2,y+13)
	var ink := "92ffcf" if tuned else "e8b679"
	for i in 10:
		var f := course.signal_strength
		var w := roundi(1+(2.2+13.0*f)*absf(sin(age*9.0+i*0.47)*cos(i*1.41+age*3.7)))
		rect(x+48+i*3,y-w,2,2*w,ink)
	glow(x+64,y,25,20,Color("64ffd234") if tuned else Color("ffc56a1e"))
	for i in 3:
		rect(x-82,y+9-i*7,3,4,"66f3d0" if course.signal_strength>0.1+i*0.35 else "516161")


func _meter(x: int, y: int, value: float, signal_dial: bool) -> void:
	oval(x,y,32,32,"101321",1)
	oval(x,y,30,30,"966138",1)
	oval(x,y-2,29,28,BRASS,1)
	oval(x,y,27,27,"312737",1)
	oval(x,y+1,24,24,"182630",1)
	var needle := -3.55+value*3.95
	for i in 19:
		var dir := Vector2.from_angle(-3.55+i*3.95/18.0)
		var tone := HONEY
		if i>14:
			tone="5cf4c1" if signal_dial else "fb7534"
		beam(Vector2(x,y)+dir*22,Vector2(x,y)+dir*(17 if i%3==0 else 20),1,tone)
	var origin := Vector2(x,y)
	beam(origin,origin+Vector2.from_angle(needle)*18,2,"ff6935")
	oval(x,y,4,4,INK,1)
	oval(x,y,2,2,HONEY,1)
	if signal_dial:
		for k in 3:
			rect(x-5+4*k,y+14-k*3,2,3+k*3,"6dd8b3")
	else:
		rect(x-7,y+12,14,2,"ca8954")
		rect(x-4,y+15,9,2,"fbb668")
	if pulse>0.0:
		glow(x,y,45,44,Color(0.20,1.0,0.72,pulse*0.24))
