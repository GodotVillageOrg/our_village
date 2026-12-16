@tool
extends Node2D
const LIGHT := preload("res://entries/my_room/scripts/expedition/cabin/firelight.gdshader")


func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = LIGHT
	material = paint


func _draw() -> void:
	draw_rect(Rect2(0,477,576,364),Color.WHITE)


func expose(light:float,clock:float,actor: Vector2,dir: Vector2) -> void:
	material.set_shader_parameter("lights_out",light)
	material.set_shader_parameter("breath",cos(clock*4.0)+0.42*sin(clock*6.0))
	material.set_shader_parameter("player",actor)
	material.set_shader_parameter("facing",dir)
