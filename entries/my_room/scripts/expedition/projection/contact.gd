@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Shadows on the original grass and a short halo around the actual socket.
@export var radiance := false
var center := Vector2(14,-44)
var strength := 0.0
var movement := 0.0
var clock := 0.0


func _draw() -> void:
	if not radiance:
		for x in [-15,17]:
			oval(x+4,2,21,8,"0e111e71",1)
			oval(x,-1,16,6,"16121cb8",1)
		return
	if strength<=0.0:
		return
	glow(center.x,center.y,21,14,Color(0.78,0.76,1.0,strength*0.5))
	glow(center.x,center.y-1,10,6,Color(1.0,0.91,0.59,strength*0.44))
	if movement<=0.0:
		return
	for i in 9:
		var age := fposmod(clock*0.57+i*0.41,1.0)
		var bit := center+Vector2(10*sin(i*7.3+age),-age*35)
		var intensity := sin(age*PI)*0.93*movement
		rect(bit.x,bit.y,1+i%2,2,Color(1,0.87,0.55,intensity).to_html())
	glow(center.x,center.y-9,31,32,Color(0.57,0.67,1.0,movement*0.22))
