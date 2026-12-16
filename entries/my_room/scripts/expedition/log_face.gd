extends "res://entries/my_room/scripts/expedition/pixels.gd"
## A removable radio bezel behind the actual GameShell text. This owns no input,
## typewriter state or timer and never changes the shared panel's style.
var replay := false
var age := 0.0


func reveal(panel: PanelContainer, has_recording: bool) -> void:
	panel.add_child(self)
	panel.move_child(self,0)
	replay = has_recording
	panel.resized.connect(queue_redraw)
	var window := panel.get_parent() as DialogueUI
	window.closed.connect(dismiss,CONNECT_ONE_SHOT)
	queue_redraw()


func dismiss() -> void:
	hide()
	queue_free()


func _process(dt: float) -> void:
	age += dt
	if replay:
		queue_redraw()


func _draw() -> void:
	var box := get_parent() as PanelContainer
	if not box:
		return
	var w := roundi(box.size.x)
	var h := roundi(box.size.y)
	rect(-5,-5,w+10,h+12,"0a0e18")
	rect(-3,-3,w+6,h+7,"6b4937")
	rect(0,0,w,h,"1b1a23")
	rect(2,1,w-4,2,"efac5f")
	rect(4,4,w-8,h-10,"714b35")
	rect(6,6,w-12,h-14,"191c26")
	rect(11,10,w-22,h-24,"10242c")
	for i in range(13,h-15,5):
		rect(12,i,w-24,1,"5ea7930c")
	var light := "6cffe3" if replay else "ffc86d"
	rect(13,12,4,h-28,light)
	for x in [4,w-9]:
		for y in [4,h-10]:
			stud(x,y)
	for i in 5:
		rect(w-90+11*i,h-25,6,4,"c5824a")
	if w<690:
		return
	var dial_x := w-156
	var mid := 40
	rect(dial_x-10,mid-16,138,34,"07141b")
	rect(dial_x-8,mid-15,134,1,"597469")
	for i in 32:
		var amplitude := 1.0 if not replay else 1.0+absf(sin(i*0.52+age*5.2)*cos(i*0.32-age*3))*10
		rect(dial_x+i*3,mid-amplitude,2,2*amplitude,light)
	glow(dial_x+110,mid,14,14,Color("67fca559" if replay else "ed893043"))
	oval(dial_x+110,mid,4,4,light,1)
