extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Shadows stay on the ground when a visitor walks through the pools of light.
var walker:=Vector2.ZERO
var resident:=Vector2.ZERO


func place(feet:Vector2,neighbour:Vector2) -> void:
	if feet==walker and neighbour==resident:return
	walker=feet
	resident=neighbour
	queue_redraw()


func _draw() -> void:
	for p: Vector2 in [walker,resident]:
		if not Rect2(34,518,514,250).has_point(p):continue
		var v:=(p-Vector2(144,630)).normalized()
		var cast:=p+v*6-Vector2(0,2)
		oval(roundi(cast.x),roundi(cast.y),22,7,"11122254")
		oval(roundi(p.x),roundi(p.y-2),15,4,"0d131ea8")
