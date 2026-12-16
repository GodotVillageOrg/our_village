@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## A clearing on the edge of the valley. Bare earth at the fire and crossings,
## hummocks and scree at the edges. Only the instrument racks need planking.
const ROCK := ["465668","4c5360","605b5c","31465c","72635d"]

func _draw() -> void:
	_traces()
	_stones()
	_crossings()
	_platforms()


func _traces() -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=8431
	for i in 330:
		var x:=rng.randi_range(51,523)
		var y:=rng.randi_range(530,763)
		rect(x,y,rng.randi_range(2,6),1,"0d152641" if i%2 else "fdd89c29")
	for i in 66:
		var x:=rng.randi_range(57,516)
		var y:=rng.randi_range(534,760)
		var size:=rng.randi_range(1,4)
		oval(x,y,size+1,size/2+1,"03102172",1)
		rect(x-size,y-2,size+1,2,["66605b","817364","39464e","616069"][i%4])
		rect(x-size,y-2,size,1,"c1a7778a")
	var tufts := [[60,605,23,56],[95,560,46,28],[180,555,55,23],[326,594,30,34],
		[91,747,44,16],[158,744,56,17],[338,717,69,25],[490,632,30,17],
		[469,715,44,15],[465,557,60,20],[220,549,16,26],[210,689,39,5]]
	for tuft in tufts:
		for j in 13:
			var v:=Vector2.from_angle(rng.randf()*TAU)*rng.randf()
			var px:=clampi(tuft[0]+roundi(tuft[2]*v.x),57,520)
			var py:=clampi(tuft[1]+roundi(tuft[3]*v.y),539,761)
			_grass(px,py,rng.randi_range(3,11),j)


func _grass(x:int,y:int,size:int,key:int) -> void:
	rect(x-5,y-2,12,3,"0c233372")
	var hue:String=["456643","497e59","32635a","648149"][key%4]
	for k in 3:
		var tip:=Vector2(x+5*(k-1),y-size+(key+k*3)%4)
		beam(Vector2(x+k-1,y),tip,2,hue)
		rect(tip.x,tip.y,2,2,"a1a34e" if key%3==0 else "6c9b6c")
	if key==6:
		rect(x-1,y-10,4,3,"ffc261")
		rect(x,y-12,2,2,"ffec9b")


func _stones() -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=162
	var center:=Vector2(143,639)
	oval(144,641,55,26,"2a1d2380")
	for i in 14:
		var a:=i*TAU/14
		var size:=rng.randi_range(5,10)
		var p:=(center+Vector2.from_angle(a)*Vector2(51+rng.randi_range(0,4),26+rng.randi_range(-1,2))).round()
		if i==3 or i==5:continue
		oval(p.x,p.y+2,size+2,size/2+2,"211c2a99",1)
		mitre(p.x-size,p.y-size/2-1,size*2,size+1,3,"483740")
		mitre(p.x-size+1,p.y-size/2-2,size*2-3,size-1,2,ROCK[i%5])
		rect(p.x-size/2,p.y-size/2-2,size,2,"d38145")
	oval(182,606,24,7,"17152199")
	for i in 13:
		var p := center+Vector2.from_angle(i*2.66)*Vector2(39,17)
		rect(p.x,p.y,4+i%4,3,"4a302d")
		rect(p.x,p.y,2,1,"da6336")


func _crossings() -> void:
	# Rough sleepers stop at the path. The soil remains continuous elsewhere.
	for k in 3:
		var y := 700+k*15
		var span :int = [11,24,16][k]
		rect(48,y,span,14,"34252c")
		rect(48,y+1,span-2,10,"92563c")
		rect(48,y+1,span-2,2,"d4955a")
		rivet(48+span-7,y+3)
	for y in [610,622,638,655,679,744]:
		glow(370,y,62,13,Color("20384d0f"))


func _platforms() -> void:
	# The tent stands in grass. Only the equipment has a small dry pallet.
	rect(389,719,135,43,"221f29")
	for i in 8:
		var x := 392+16*i
		rect(x,720,15,42,CEDAR[i%7])
		rect(x,721,3,40,"c48248")
	timber(387,757,139,10,"724631","d48946")
	oval(323,752,60,12,"080f21ae")
	oval(457,758,69,10,"14101fc3")
	for j in 8:
		var w:=j*3+1
		rect(48,528,w,144,"0c102010")
		rect(528-w,528,w,96,"0c102010")
		rect(48,528,192,w,"0c102010")
		rect(336,528,192,w,"0c102010")
		rect(48,768-w,480,w,"0c102010")
