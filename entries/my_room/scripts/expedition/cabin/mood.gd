@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Airborne pollen, fireflies and signal lamps. Source pixels stay sharp.
var dark:=0.0
var time:=0.0
var _frame:=-1


func tick(clock: float, night: float) -> void:
	var step:=floori(clock*15)
	if step==_frame and is_equal_approx(dark,night):return
	time=clock
	dark=night
	_frame=step
	queue_redraw()


func _draw() -> void:
	for i in 28:
		var t:=0.17*time+i*9.22
		var pos:=Vector2(54+i*97%439+12*cos(t),527+i*71%220+8*sin(t*1.5))
		var flare:=pow(maxf(0,cos(t*2.21)),5)
		var strength:=flare*(0.47+0.38*dark)
		if strength>0.08:
			var c:=Color("9deedb") if i%3 else Color("ffe179")
			rect(pos.x,pos.y,2,2,Color(c,strength).to_html())
			glow(pos.x,pos.y,10,9,Color(c,strength*0.49))
	var flicker:=sin(time*6.03+cos(time*3.7))*0.027
	glow(144,635,135,93,Color(1,0.39,0.05,0.096+flicker+0.066*dark))
	glow(110,525,39,33,Color(1,0.77,0.20,0.1))
	glow(378,544,56,38,Color(0.06,0.93,0.84,0.08+0.06*dark))
	if dark<0.99:
		glow(289,731,63,56,Color(1.0,0.64,0.22,(1.0-dark)*0.12))
