@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## The same field kit is used on the rail, on the walker and in the lift.
## All 2D part origins are in a shared 48-pixel character frame.
const CLOTH := "bc9962"
const LINING := "f0d49b"
const OLIVE := "868041"
const SHADE := "48482e"
const GLASS := "bc8337"
const BOOT := "774331"


func hood(x:int,y:int,side:=0,back:=false,loose:=false) -> void:
	# The lens sits in a broad rubber beading. No facial features on an empty helmet.
	var hx := x+side*3
	oval(x,y,26,22,INK,1)
	oval(x,y,24,20,"847765",1)
	oval(x-1,y-2,23,18,"e3d5ac",1)
	oval(x-3,y-4,19,16,"ffedc4",1)
	rect(x-11,y-17,12,2,"fffce1")
	rect(x-7,y+17,14,5,INK)
	if back:
		mitre(x-21,y-14,42,32,9,"b4a888")
		mitre(x-19,y-16,35,27,8,"e7d5ac")
		rect(x-11,y-13,13,3,"ffedc7")
		rect(x-18,y+4,32,2,"bfaa80")
		mitre(x-13,y-6,27,12,3,"847357")
		mitre(x-11,y-5,23,9,2,"4a5050")
		for i in 4:
			rect(x-8+i*5,y-3,3,5,"1e2831")
		rect(x-16,y+11,27,3,"8d5637")
		rect(x+7,y+10,5,4,"f49036")
	else:
		var width := 19 if side==0 else 16
		hx+=side*4
		oval(hx,y+1,width+2,17,"5b4435",1)
		oval(hx,y+2,width+1,16,"162630",1)
		oval(hx,y+2,width-1,14,"875329",1)
		oval(hx,y+1,width-2,13,"c38b32",1)
		oval(hx-1,y-2,width-4,10,"e1ae3b",1)
		oval(hx-2,y-4,width-6,7,"f5ca56",1)
		# Curved reflection of the dark ridge, below the eye line.
		for i in range(-width+5,width-4,2):
			var n := float(i)/width
			var horizon := roundi(7.5-6.0*n*n+0.8*cos(i*0.65))
			rect(hx+i,y+horizon,2,2,"8d662e")
			rect(hx+i,y+horizon+2,2,3,"49472b")
			if absi(i)<width-9:
				rect(hx+i,y+horizon+4,2,1,"747338")
		rect(hx-9,y-8,8,3,"fff5b6")
		rect(hx-12,y-5,5,3,"fffcd2")
		rect(hx-13,y-3,3,4,"fff4a3")
		rect(hx+7,y-5,2,2,"ffe699")
		rect(hx-7,y+12,9,1,"db892e")
	for s:int in [-1,1]:
		if not back and s*side>0: continue
		var u:=x+22*s
		mitre(u-5,y-6,10,16,3,INK)
		rect(u-3,y-4,6,11,"a0683e")
		rect(u-3,y-4,5,4,"f2bf6d")
		rect(u-2,y+1,4,5,"41515a")
		rect(u-1,y+1,2,3,"afdad0")
	rect(x-14,y+16,28,4,INK)
	rect(x-11,y+16,22,2,"c2a473")
	if not loose:
		# Offset headlamp and a short aerial, attached to the hard shell.
		var u:=x-14 if side>=0 else x+11
		rect(u-3,y-24,10,8,"343038")
		rect(u-2,y-23,8,5,"916544")
		rect(u-1,y-22,5,3,"fff597" if not back else "fa8430")
		rect(u-7,y-27,2,15,INK)
		rect(u-8,y-28,4,5,"f0953a")


func coat(x:int,y:int,side:=0,back:=false,fidget:=0) -> void:
	# y is the collar line, hem at +29, with two separate gauntlets.
	mitre(x-16,y,32,30,6,SEAM)
	mitre(x-14,y+2,28,25,5,"937044")
	mitre(x-12,y+2,21,22,4,CLOTH)
	rect(x-10,y+6,7,14,"d3b17b")
	rect(x-8,y+14,13,2,"84603d")
	rect(x+5,y+13,8,7,"956544")
	rect(x+6,y+13,6,2,LINING)
	rect(x-14,y+22,28,5,"593529")
	rect(x-12,y+22,24,2,"845338")
	buckle(x+side*5,y+24)
	for s:int in [-1,1]:
		if side*s<0: continue
		var u:=x+17*s if side==0 else x
		var high:=y+4+s*fidget
		mitre(u-6,high,13,22,4,SEAM)
		mitre(u-4,high+1,9,17,3,"a78153")
		rect(u-3,high+4,6,10,LINING)
		rect(u-4,high+8,10,3,"b79a65")
		rect(u-5,high+13,11,3,"684738")
		mitre(u-5,high+16,11,10,3,"3a2e2e")
		rect(u-3,high+17,7,6,"70432d")
		rect(u-3,high+18,3,4,"a7663e")
	# A coarse shawl in three folds, fastened at one shoulder.
	mitre(x-18,y-3,36,14,5,SHADE)
	mitre(x-16,y-2,32,9,4,"aaa360")
	mitre(x-12,y-3,26,6,3,"332b29")
	for i in range(0,12,2):
		var a := 15-i
		rect(x-a+side*3,y+3+i,2*a,3,"4d502d")
		rect(x-a+2+side*3,y+3+i,2*a-5,2,OLIVE if i%6 else "aaa259")
	if not back:
		beam(Vector2(x-13,y+3),Vector2(x+10,y+21),4,"704631")
		rect(x-11,y+11,7,7,INK)
		rect(x-9,y+12,3,3,"90ecce")


func boot(x:int,y:int,dir: int) -> void:
	rect(x-5,y-9,10,8,INK)
	rect(x-4,y-8,8,7,BOOT)
	rect(x-3,y-7,5,2,"e58c38")
	mitre(x-6+dir,y-5,13,7,2,INK)
	rect(x-4+dir,y-4,9,4,"824931")
	rect(x-3+dir,y-4,6,2,"bd7240")
	rect(x-5+dir,y,11,1,"3a3330")


func pack(x: int,y:int,small:=false) -> void:
	# Coloured flasks cinched to a common backplate. y is the top valve.
	mitre(x-16,y+4,32,31,4,"241f2b")
	for i in 3:
		var u := x-11+i*11
		var v := y+(2 if i!=1 else 0)
		rect(u-3,v,6,5,"343342")
		rect(u-2,v,4,3,"c0aba0")
		mitre(u-6,v+3,12,26,3,INK)
		mitre(u-5,v+4,10,23,3,["455744","858881","9a4c29"][i])
		rect(u-4,v+6,6,18,["89964b","e1d7b8","d87c2f"][i])
		rect(u-3,v+6,2,16,["b5bc75","fff4d4","f69e48"][i])
	rect(x-16,y+13,32,4,"58301f")
	rect(x-16,y+13,32,1,"bf7b3c")
	beam(Vector2(x-16,y+20),Vector2(x+16,y+12),4,"263554")
	beam(Vector2(x-16,y+19),Vector2(x+16,y+11),1,"6089a2")
	buckle(x,y+15)
	for s:int in [-1,1]:
		var u:=x+s*13
		oval(u,y+29,6,5,INK,1)
		oval(u,y+28,5,4,"676c6c",1)
		oval(u,y+29,3,3,"242938",1)
		rect(u-1,y+27,3,1,"bbcbce")
	if not small:
		rect(x-6,y+29,12,9,IRON)
		rect(x-8,y+34,16,5,"6d644b")
		rect(x-7,y+34,14,2,"e4ad57")
		rect(x-6,y+38,12,2,INK)
