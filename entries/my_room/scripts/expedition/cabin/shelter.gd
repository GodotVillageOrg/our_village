@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## The lit canvas is a floor prop. All fabric, guy ropes and stakes share
## this transform and move with the bed when it is repositioned in the room.
var lamp_on := true
var warmth := 1.0
var beckon := false


func _draw() -> void:
	oval(0,-3,58,10,"17142284")
	# Left door and deep triangular vestibule.
	var peak := Vector2(-20,-66)
	var heel := Vector2(-51,-6)
	var flap := Vector2(9,1)
	quad(peak,Vector2(-17,-65),flap,heel,INK)
	quad(Vector2(-20,-61),Vector2(-17,-59),Vector2(4,-4),Vector2(-48,-7),"4f2924")
	for i in 8:
		var w := 18-i*2
		rect(-20-w,-11-i*4,2*w,5,"7a3b25" if lamp_on else "392431")
	# A rolled quilt seen through the open front flap.
	mitre(-43,-20,31,11,4,"372029")
	mitre(-40,-18,27,7,3,"dca877" if lamp_on else "785d52")
	quad(Vector2(-38,-12),Vector2(-13,-12),Vector2(1,-4),Vector2(-44,-7),"335452")
	beam(Vector2(-36,-11),Vector2(-9,-10),3,"85a070")
	beam(Vector2(-43,-5),Vector2(0,-3),3,"cc7640")
	# Ridge beam recedes upward on the projected floor.
	var rear := Vector2(26,-72)
	var toe := Vector2(57,-11)
	quad(peak,rear,toe,flap,INK)
	quad(peak+Vector2(2,1),rear+Vector2(-2,2),toe+Vector2(-3,0),flap-Vector2(0,3),"c6612c")
	for i in 3:
		var a:=peak.lerp(rear,i/3.0)
		var b:=peak.lerp(rear,(i+1)/3.0)
		var c:=flap.lerp(toe,(i+1)/3.0)
		var d:=flap.lerp(toe,i/3.0)
		quad(a+Vector2(0,2),b+Vector2(-1,2),c-Vector2(2,5),d+Vector2(0,-6),["e98331","ce622b","b6502a"][i])
		beam(a+Vector2(0,2),d+Vector2(0,-3),2,"8a4027")
		beam(a+Vector2(2,3),d+Vector2(2,-6),1,"ffa447")
	beam(peak,rear,5,SEAM)
	beam(peak,rear,3,"ffe088")
	beam(heel,peak,6,"733522")
	beam(heel,peak,3,"ffb956")
	beam(peak,flap,6,"66312a")
	beam(peak,flap,3,"ffb856")
	beam(flap-Vector2(0,2),toe-Vector2(1,1),3,"733a28")
	beam(flap-Vector2(1,4),toe-Vector2(1,3),2,"e28b41")
	# Amber skylight flap.
	quad(Vector2(9,-56),Vector2(23,-58),Vector2(32,-42),Vector2(16,-40),SEAM)
	quad(Vector2(12,-54),Vector2(22,-56),Vector2(28,-44),Vector2(17,-42),"ed9334" if lamp_on else "583338")
	rect(18,-52,5,6,"ffd46a" if lamp_on else "b65034")
	# Pegs sunk into the plinth, kept clear of the west walkway.
	for pos in [heel,flap,toe]:
		rect(pos.x-2,pos.y-6,5,9,IRON)
		rect(pos.x-1,pos.y-5,2,4,"d5b378")
	beam(Vector2(-59,-2),peak,1,"ebc580")
	rect(-62,-6,6,8,SEAM)
	rect(-60,-5,3,3,GOLD)
	# Small storm lantern on a wooden block, used to change the room light.
	timber(-53,-12,22,13,"8f5630","cf8845")
	if beckon:
		glow(-42,-23,30,35,Color("ffdd7a6a" if lamp_on else "93eadf79"))
		rect(-45,-42,7,2,"ffec9f")
	if lamp_on:
		lamp(-42,-23)
		glow(-26,-22,54,46,Color(1,0.51,0.09,0.36*warmth))
		glow(21,-46,26,21,Color(1,0.58,0.12,0.26*warmth))
	else:
		rect(-49,-34,14,20,INK)
		rect(-47,-30,10,13,"405568")
		rect(-46,-28,2,9,"71a3b2")
		for y in [-34,-14]:rect(-50,y,16,3,"856242")
		draw_arc(Vector2(-42,-35),5,PI,TAU,10,Color("9c7458"),2)
