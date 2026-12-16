@tool
extends Sprite2D
## A local orthographic render, just like the ship. The walking camera never
## changes during the effect. Both faces are true facets throughout the turn.
const Shape := preload("res://entries/my_room/scripts/expedition/projection/stone.gd")
const Surface := preload("res://entries/my_room/scripts/expedition/projection/sandstone.gdshader")
const Keyline := preload("res://entries/my_room/scripts/expedition/projection/outline.gdshader")
const SIZE := Vector2i(202,160)
const START := 23.0/24.0
const SPIN := 71.0/24.0
const SHIFT := 30.0
var stage: SubViewport
var sides: Array[ShaderMaterial] = []
var _last := []
var seal := Vector2.ZERO


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage = SubViewport.new()
	stage.name = "Orthographic"
	stage.size = SIZE
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.gui_disable_input = true
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(stage,false,Node.INTERNAL_MODE_BACK)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = SIZE.y
	camera.near = 0.1
	camera.far = 720
	var basis_3d := Basis(Vector3.RIGHT,-Shape.PITCH)
	camera.transform = Transform3D(basis_3d,basis_3d.z*340.0+basis_3d.y*SHIFT)
	stage.add_child(camera)
	camera.current = true
	for right: bool in [false,true]:
		var item := MeshInstance3D.new()
		item.mesh = Shape.new().build(right)
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var finish := ShaderMaterial.new()
		finish.shader = Surface
		finish.set_shader_parameter("pivot",Shape.axis(right))
		finish.set_shader_parameter("slot",Shape.seat())
		item.material_override = finish
		sides.append(finish)
		stage.add_child(item)
	material = ShaderMaterial.new()
	material.shader = Keyline
	offset = Vector2(0,-SHIFT)
	texture = stage.get_texture()
	pose(0,0,Vector2.ZERO,0)


func pose(spin: float, placement: float, hand: Vector2, brightness: float) -> void:
	if not is_instance_valid(stage) or sides.size()<2:
		return
	# Upper ends lead for about a second. Both upright bases follow a half
	# turn, catching up while the heads settle into their opposite stops.
	var base := PI*clampf((spin-START)/(SPIN-START),0.0,1.0)
	var cap := PI*0.5*clampf(spin/START,0.0,1.0)+minf(base,PI*0.5)
	var center := Shape.axis(true)
	var offset_xz := Vector2(0.55,-0.91)*(base/PI)
	var xz := center+(Shape.seat()-center).rotated(cap)+offset_xz
	seal = Shape.project(Vector3(xz.x,Shape.HEIGHT+2,xz.y))
	var visible_stone := placement>0.0
	var motion := Vector3.ZERO
	var tilt := 0.0
	if visible_stone and placement<1.0:
		var u := smoothstep(0.0,1.0,placement)
		var arc := sin(PI*placement)
		var delta := hand.lerp(seal,u)-Vector2(0,26*arc)-seal
		motion = Vector3(delta.x,-delta.y/cos(Shape.PITCH),0)
		tilt = -1.04*(1.0-smoothstep(0.36,0.96,placement))
	brightness = snappedf(brightness,0.08)
	var stamp := [base,cap,visible_stone,motion,tilt,brightness]
	if _last==stamp:
		return
	_last=stamp
	for finish in sides:
		finish.set_shader_parameter("turns",Vector2(-base,-cap))
		finish.set_shader_parameter("shift_xz",offset_xz)
		finish.set_shader_parameter("travel",motion)
		finish.set_shader_parameter("tilt",tilt)
		finish.set_shader_parameter("present",visible_stone)
		finish.set_shader_parameter("brightness",brightness)
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
