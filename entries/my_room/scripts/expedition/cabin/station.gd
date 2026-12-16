@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Shared top and front apron behind the two operable instrument bodies.
var phase := -1.0


func tick(clock: float, active: bool) -> void:
	if not active and phase<0.0: return
	phase = fposmod(clock*2.9,7.8) if active else -1.0
	queue_redraw()


func _draw() -> void:
	var x := 340
	var y := 544
	glow(428,553,139,78,Color("628caa4a"))
	mitre(x-4,y-5,191,66,12,"19142280")
	mitre(x+3,y,179,55,9,"231d28")
	for u in [348,403,454,506]:
		post(u,566,13,33)
		band(u-1,588,15,10)
	timber(348,573,167,18,"7f432b","cc8245")
	for i in 4:
		var u := 349+41*i
		slab(u,574,40,16,"985331","c9874a","643525")
		rect(u+12,580,16,5,SEAM)
		rect(u+13,580,14,2,GOLD)
	# Chamfered top of a long, low desk.
	mitre(x,y-6,184,43,7,"2d232b")
	mitre(x+2,y-5,180,37,6,"c08042")
	for i in 3:
		timber(345,540+i*10,174,11,"975733" if i!=1 else "a86a40","da9656")
	rect(346,571,173,4,"5a342c")
	rect(347,570,172,2,"dd914d")
	for u in [345,512]:
		band(u-2,546,10,30)
	# A folded field chart, stowed behind the swivel.
	draw_set_transform(Vector2(425,551),0.16)
	rect(-16,-5,31,20,"31253296")
	rect(-17,-7,31,20,"cca56a")
	rect(-16,-6,26,18,"e3c58c")
	rect(-12,-4,1,15,"b17749")
	rect(-4,-6,1,17,"916749")
	rect(9,-7,4,20,"f8daa1")
	for i in 3:
		oval(-5+i*5,-3+i*5,2,2,"854338",1)
	draw_set_transform(Vector2.ZERO)
	# Conductor follows the lower lip. The moving point follows this same lead.
	draw_polyline(lead(),Color("231c28"),4)
	draw_polyline(lead(),Color("d89045"),2)
	for pos in [Vector2(415,571),Vector2(455,575)]:
		rect(pos.x-2,pos.y-4,4,8,IRON)
		rect(pos.x-1,pos.y-4,2,6,"b5926c")

	if phase>=0.0 and phase<6.0:
		var index:=floori(phase)
		var path:=lead()
		var p:=path[index].lerp(path[index+1],phase-index)
		rect(p.x-1,p.y-1,4,3,"a6ffdd")
		glow(p.x,p.y,15,13,Color("6dffcb65"))


static func lead() -> PackedVector2Array:
	return PackedVector2Array([Vector2(456,557),Vector2(455,575),Vector2(445,582),Vector2(427,582),Vector2(415,571),Vector2(414,558),Vector2(406,555)])
