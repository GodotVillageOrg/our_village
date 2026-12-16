@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Crank, swivel, warm metal ferrules and a shallow dish with a feed horn.
var homing := false
var signal_time := 0.0


func update_scope(t: float, ready: bool) -> void:
	homing = ready
	signal_time = t
	queue_redraw()


func _draw() -> void:
	oval(5,-36,32,9,"321c2295")
	oval(5,-32,24,8,INK,1)
	oval(5,-34,22,7,"bd8148",1)
	oval(5,-35,19,6,"635241",1)
	oval(5,-36,14,4,"343a3c",1)
	for leg in [Vector2(-14,-32),Vector2(23,-31),Vector2(10,-44)]:
		beam(Vector2(5,-56),leg,6,INK)
		beam(Vector2(5,-56),leg-Vector2(0,1),3,"ad7747")
		rect(leg.x-4,leg.y-1,8,4,IRON)
		rect(leg.x-3,leg.y-1,6,2,"c79560")
	oval(5,-52,11,6,INK)
	oval(5,-53,8,4,"c78440")
	# Rock the long tube up toward the storm world above the window.
	draw_set_transform(Vector2(6,-61),-0.46)
	slab(-40,-6,19,14,"4f5356","878474","292634")
	rect(-42,-6,5,13,SEAM)
	slab(-29,-10,41,21,"be8450","ffc765","734334")
	mitre(-22,-9,31,18,3,"c6b48b")
	rect(-17,-7,22,6,"fff2ce")
	rect(-17,4,26,4,"726158")
	slab(6,-11,24,22,"cfb68b","ffebbc","786859")
	for u in [-22,3,23]:
		rect(u,-11,6,23,"2e2b31")
		rect(u+1,-8,3,14,"586066")
		rect(u+1,-8,3,4,"91a3a2")
	# Separate straps hold the receiver head, with its face in three-quarter view.
	mitre(24,-15,15,30,4,"382c2f")
	rect(28,-14,6,28,"ce8945")
	oval(35,0,9,16,"121827",1)
	oval(36,0,7,14,"93c0bb",1)
	oval(37,0,6,12,"204456",1)
	oval(38,0,4,10,"37657a",1)
	rect(36,-7,3,6,"a8e9df")
	rect(28,-13,6,4,PAPER)
	rect(-17,5,14,6,SEAM)
	rect(-15,6,8,3,"bb5730")
	draw_set_transform(Vector2.ZERO)
	oval(2,-53,8,8,SEAM,1)
	oval(2,-54,6,6,"956139",1)
	oval(2,-54,3,3,GOLD,1)
	# The tiny acoustic scoop sets the direction of the signal.
	beam(Vector2(-13,-79),Vector2(-4,-61),8,INK)
	beam(Vector2(-13,-79),Vector2(-4,-61),4,"c08e53")
	oval(-8,-68,5,4,"393035",1)
	oval(-8,-69,3,3,"c07037",1)
	draw_set_transform(Vector2(-11,-77),-0.46)
	rect(-2,0,4,17,"613a2c")
	rect(0,0,2,14,GOLD)
	oval(0,-1,14,7,"343037",1)
	oval(0,-3,13,6,"e6cf9e",1)
	oval(0,-4,9,4,"a9855d",1)
	rect(-1,-12,2,10,INK)
	oval(0,-12,3,3,"ffe994",1)
	draw_set_transform(Vector2.ZERO)
	glow(35,-76,32,26,Color("79dcfc27"))
	if homing:
		for i in 3:
			var t := fposmod(signal_time*0.9+i/3.0,1.0)
			draw_arc(Vector2(-10,-85),7+t*20,-1.72,-0.36,12,Color(0.62,1.0,0.83,1.0-t),1.6)
