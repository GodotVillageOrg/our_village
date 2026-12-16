@tool
extends Node2D
## The far sky and the rear clearing share one coordinate space. The
## approach to either house door opens a view into the adjoining rooms.
const SKY := preload("res://entries/my_room/scripts/expedition/cabin/skyline.gdshader")
@export var backdrop:=false
var _clock:=-1
var _opacity:=-1.0


func _ready() -> void:
	var paint:=ShaderMaterial.new()
	paint.shader=SKY
	paint.set_shader_parameter("inside",backdrop)
	material=paint
	tick(0.0,0.0,0.0)


func _draw() -> void:
	if backdrop:
		draw_rect(Rect2(0,432,576,96),Color.WHITE)
	else:
		draw_rect(Rect2(0,-32,1344,464),Color.WHITE)
		draw_rect(Rect2(576,432,768,505),Color.WHITE)


func tick(t:float,coverage:float,dark:float) -> void:
	var frame:=floori(t*14.0)
	if _opacity!=coverage:
		_opacity=coverage
		visible=coverage>0
		material.set_shader_parameter("amount",coverage)
	if frame!=_clock and coverage>0:
		_clock=frame
		material.set_shader_parameter("phase",t)
		material.set_shader_parameter("clear",dark)
