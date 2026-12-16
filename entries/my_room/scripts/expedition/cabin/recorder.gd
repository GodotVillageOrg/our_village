@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## A field radio set on the west end of the workbench. Origin at its feet.
var heard := false
var awake := false
var phase := 0.0


func update_scope(t: float, logged: bool, focus: bool) -> void:
	phase=t
	heard=logged
	awake=focus
	queue_redraw()


func _draw() -> void:
	oval(-3,-32,35,10,"29182394")
	# Moulded timber case, folded metal handle, clipped corners.
	rect(-18,-79,35,9,INK)
	rect(-14,-77,28,6,"716f68")
	rect(-10,-75,20,6,"32252a")
	mitre(-33,-74,60,45,6,INK)
	mitre(-31,-72,56,40,5,"864132")
	mitre(-29,-71,52,7,3,"cb8953")
	mitre(-29,-66,52,31,4,"503432")
	mitre(-27,-64,43,27,4,"d5aa72")
	mitre(-25,-62,39,24,3,"24252e")
	mitre(-23,-60,35,20,3,"123637")
	rect(-21,-59,30,2,"295a53")
	# Phosphor dial and trace, lit from within the case.
	var phosphor := "a8ffe1" if heard else "76d5bd"
	for i in 15:
		var a := 1+roundi((4.0 if heard else 1.0)*absf(sin(phase*6+0.86*i)))
		rect(-20+2*i,-50-a,2 if i%2==0 else 1,2*a,phosphor)
	rect(-20,-43,11,1,"a6e6be")
	for y in [-58,-48]:
		oval(20,y,4,4,INK,1)
		oval(20,y-1,3,3,"c1864b",1)
		rect(19,y-3,2,3,PAPER)
	rect(17,-40,6,3,"97ffd1" if heard else "ffaf44")
	for x in [-29,20]:
		rect(x,-71,4,7,"41343a")
		rect(x,-36,4,6,"342831")
	glow(-6,-49,42,36,Color(0.21,0.96,0.82,0.24 if heard else 0.14))
	if awake:
		glow(-6,-49,47,38,Color("8fe6ca3c"))
	# A compact keyboard on a hinged tray.
	mitre(-31,-35,55,12,3,SEAM)
	rect(-28,-34,49,8,"685048")
	for i in 8:
		rect(-26+6*i,-33,4,3,"d3b37c" if i!=6 else "c67642")
	rect(-14,-29,19,2,"dab581")
