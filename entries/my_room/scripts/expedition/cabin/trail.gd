@tool
extends "res://entries/my_room/scripts/expedition/cabin/outcrop.gd"
## The entrance extends into the distance while the camera is in the
## clearing. Approaching the trail reveals the real, continuous hall.
@export var far_side:=false


func _draw() -> void:
	if far_side:
		_ridge()
	else:
		_crossing()


func _crossing() -> void:
	# A narrow rope bridge in the distance. Treads spread apart as they
	# reach the two trail lamps and then give way to pine needles.
	var a:=Vector2(288,434)
	var b:=Vector2(288,525)
	for j in 3:
		var c:=Vector2((j-1)*21,0)
		beam(a+c*0.55,b+c*1.51,5,SEAM)
	for i in 10:
		var t:=i/10.0
		var y:=432+roundi(91*pow(t,1.34))
		var h:=roundi(91*pow(t+0.1,1.34))+432-y
		var w:=roundi(20+23*t)
		var offset:=i%3-1
		rect(288-w+offset,y,2*w,h-1,SEAM)
		rect(288-w+1+offset,y,2*w-2,h-3,CEDAR[i%7])
		rect(288-w+2+offset,y,2*w-4,1,"cb8b4e")
		for side in [-1,1]:
			rect(287+side*(w-5),y+1,2,2,"462631")
	for s:int in [-1,1]:
		var last:=Vector2(288+20*s,432)
		for i in 4:
			var pos:=Vector2(288+(21+i*8)*s,450+i*24)
			rect(pos.x-3,pos.y-21,6,24,SEAM)
			rect(pos.x-1,pos.y-19,3,20,"a3653c")
			rect(pos.x-3,pos.y-20,6,3,"c9945d")
			var end:=pos-Vector2(0,17)
			var mid:=(last+end)*0.5+Vector2(0,5)
			beam(last,mid,3,"392329")
			beam(mid,end,3,"392329")
			beam(last,mid,1,"cea570")
			beam(mid,end,1,"cea570")
			last=end
	for side:int in [-1,1]:
		for i in 4:
			var u:=288+side*(roundi(22+i*3.8))
			var p:=Vector2(u,464+14*i)
			rect(p.x,p.y,2,3,"edd4a2")


func _ridge() -> void:
	# A modest distant roof and path supply a destination at the far end.
	for i in range(-9,10):
		var x:=288+i*13
		var y:=412+roundi(7*cos(i*0.77)+i*i*0.29)
		var h:=maxi(4,433-y)
		if y<429:
			rect(x-7,y,16,h,"1d3442")
			rect(x-7,y+4,16,h-4,"102538")
			rect(x-7,y,16,2,"47745b")
		if absi(i)>1:
			spruce(x,y+1,22+(i+9)*23%32,7+(i+9)%4,false,i)
	for i in 7:
		var n:=i*3
		rect(282-i*2,414+n,11+i*4,3,"76513c")
		rect(282-i*2,414+n,11+i*4,1,"bf8a54")
	rect(267,402,32,14,"4c3231")
	rect(269,402,28,12,"925938")
	for n in range(0,14,2):
		rect(282-n,390+n,4+n*2,2,"273743")
	rect(265,403,36,2,"ac6845")
	rect(275,405,5,6,"ffd871")
	rect(285,405,6,10,"3c2728")
	rect(271,392,4,9,"65463d")
	glow(277,408,16,14,Color("f19e4d7a"))
	for i in 7:
		var x:=324+i*32
		var y:=412+roundi(sin(1.2*i)*3)
		if i>=2:break
		rect(x,y,4,3,"fbad53")
		glow(x,y,8,7,Color("fd9f3566"))
	# Continue the east door as a slatted span over the valley.
	rect(576,635,248,76,"0e1726")
	for i in 16:
		var h:=38-i
		var x:=576+i*15
		rect(x,673-h,14,h*2,"482f33")
		rect(x+1,674-h,11,h*2-4,CEDAR[(i+3)%7])
		rect(x+3,680-h,1,h,"bf8058")
		rect(x,673-h,14,2,"da945d")
		rect(x,673-h,14,h*2,Color(0.04,0.09,0.16,0.064*i).to_html())
	for y in [642,706]:
		beam(Vector2(573,y),Vector2(750,y+11 if y<672 else y-11),3,"b67e50")
		for x in [594,641,688,735]:
			post(x,y-11,7,19)
			rect(x,y-11,7,3,"cb975d")
