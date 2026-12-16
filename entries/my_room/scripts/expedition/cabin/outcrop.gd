@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Basalt, spruce and low herbs use the same colours on the far and near bank.
const BASALT := ["293047","29384b","2f384d","253549","313852","253046"]
const RIDGE := ["425669","53626a","415363","42545b","374d5d","505866"]
const MOSS := ["395342","355a4a","42583c","3a5945","406347","426048"]


func crag(x:int,y:int,w:int,h:int,kind:int,grass:=true) -> void:
	# Lower edge is deeply broken, keeping the illuminated walkable lip level.
	var q:=kind%6
	var cap:=clampi(w/5,4,13)
	var knee:=mini(h/3,8+kind%10)
	var l:=Vector2(x,y+cap)
	var r:=Vector2(x+w,y+cap-1)
	var m:=Vector2(x+w*0.54,y+cap+3)
	var foot:=Vector2(x+w*0.61,y+h)
	var a:=Vector2(x+w/8,y+h-knee)
	var b:=Vector2(x+w-3,y+h-2*knee/3)
	quad(l,r,b,a,"141c2e")
	quad(l,m,foot,a,BASALT[q])
	quad(m,r,b,foot,"182438" if kind%3 else "1e2739")
	if h>cap*2+6:
		quad(l,Vector2(x+w/5,y+cap+2),Vector2(x+w/4,y+0.68*h),a,"243049")
	quad(l+Vector2(2,-1),Vector2(x+cap,y-1),Vector2(x+w-cap,y),r,
		MOSS[q] if grass else RIDGE[q])
	quad(l,r,Vector2(x+w-6,y+cap+3),m,MOSS[q] if grass else RIDGE[q])
	beam(m,m.lerp(foot,0.42),1,"59657475")
	var line:=l.lerp(a,0.42)
	beam(line,line+Vector2(6,4),2,"121a29")
	beam(line+Vector2(6,4),line+Vector2(7,11),2,"161e34")
	if grass:
		for i in range(4,w-4,4):
			var u:=x+i
			var v:=y+cap-3+(i*3+kind)%5
			rect(u,v,4,2,"1f3942" if i%3 else "527048")
			if (i+kind)%3==0:
				rect(u,v-3,2,4,"568052")
				rect(u+1,v-4,2,2,"89974c")


func herbs(x:int,y:int,width:int,seed_number:int) -> void:
	var r:=RandomNumberGenerator.new()
	r.seed=seed_number
	for i in width/2:
		var u:=x+r.randi_range(0,width-4)
		var v:=y+r.randi_range(-4,4)
		var up:=r.randi_range(2,8)
		rect(u,v,5,3,"172732ad")
		rect(u+1,v-up,2,up+1,"36644a")
		rect(u,v-up,2,mini(up,4),"699149")
		rect(u+3,v-3,2,4,"51814a")
		if i%11==0:
			rect(u,v-up-3,4,3,"edbd57")
			rect(u+1,v-up-4,2,2,"ffde99")


func spruce(x:int,base:int,height:int,width:int,near:bool,parity:=0) -> void:
	var shade:="0a1b27" if near else "102037"
	var body:="123231" if near else "182e45"
	var blade:="275149" if near else "294257"
	var edge:="528164" if near else "43617d"
	var trunk:=maxi(height/18,3)
	rect(x-trunk/2,base-height+7,trunk,height-7,"231f26")
	rect(x-trunk/2,base-height+7,maxi(1,trunk/3),height-7,"734635" if near else "273343")
	var levels:=8 if height>100 else 6
	for layer in range(levels-1,-1,-1):
		var t:=float(layer+1)/levels
		var v:=base-height+roundi((height*0.69)*layer/levels)
		var lean:=roundi(sin(layer+parity)*2.0)
		var wide:=roundi((0.10+t*0.90)*width)
		var tall:=maxi(8,roundi(height/float(levels)*(1.2+t*0.9)))
		for i in range(0,tall,2):
			var f:=float(i)/tall
			var span:=roundi(wide*f*(0.94+0.16*sin(0.3*i+parity)))+1
			var u:=x+lean-span
			var tint:=shade if i>=tall-6 else body
			rect(u,v+i,span*2+1,3,tint)
			rect(x+lean,v+i,span,2,shade)
			if i<tall-3:
				rect(u,v+i,1+span/3,2,blade)
				if i%6!=0:rect(u,v+i,mini(5,span),1,edge)
			if i>tall*0.63 and i%4==0:
				rect(u+2,v+i+2,2,4,shade)
				rect(x+lean+span-3,v+i+2,2,3,shade)
	# The lowest needles sit in front of the trunk, clear of the ground.
	for i in 4:
		rect(x-3+i,base-height+i,4,6,blade)
