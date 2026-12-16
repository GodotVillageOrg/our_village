@tool
extends Sprite2D
## A tiny orthographic 3D stage in the 2D world. Only the antenna and shock
## struts require a fresh render. Gameplay still has one 2D house camera.
const Frame := preload("res://entries/my_room/scripts/expedition/launch/airframe.gd")
const Rim := preload("res://entries/my_room/scripts/expedition/launch/rim.gdshader")
const Paint := preload("res://entries/my_room/scripts/expedition/launch/coachwork.gd")
const WIDTH := Paint.SIZE.x
const HEIGHT := Paint.SIZE.y
const PX := 2.0
const AZIMUTH := 0.54
const PITCH := 0.422
const FOCUS := Vector3(0.0,79.0,0.0)
var lens: SubViewport
var antenna: MeshInstance3D
var assembly: Node3D
var skids: Array[MeshInstance3D] = []
var _yaw := 0.0
var _compression := 0.0
var _finishes: Dictionary[int, Texture2D] = {}
var _stay_pivots := PackedVector3Array()


static func perspective() -> Basis:
	return Basis(Vector3.UP,-AZIMUTH) * Basis(Vector3.RIGHT,-PITCH)


static func projected(point: Vector3) -> Vector2:
	var frame := perspective()
	var relative := point-FOCUS
	return Vector2(relative.dot(frame.x),-relative.dot(frame.y)-72.0).round()


func _part(parent: Node, title: String, shape: ArrayMesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = shape
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	centered = true
	offset = Vector2(0,-36)
	scale = Vector2.ONE*PX
	lens = SubViewport.new()
	lens.name = "Orthographic"
	lens.size = Vector2i(WIDTH,HEIGHT)
	lens.transparent_bg = true
	lens.own_world_3d = true
	lens.gui_disable_input = true
	lens.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(lens,false,Node.INTERNAL_MODE_BACK)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.keep_aspect = Camera3D.KEEP_HEIGHT
	eye.size = HEIGHT*PX
	eye.near = 0.5
	eye.far = 1000.0
	eye.transform = Transform3D(perspective(),FOCUS+perspective().z*510)
	lens.add_child(eye)
	eye.current = true
	assembly = Node3D.new()
	lens.add_child(assembly)
	_part(assembly,"Cabin",Frame.new().fuselage())
	antenna = _part(assembly,"Dish",Frame.new().receiver())
	antenna.position = Frame.DISH
	for i in Frame.FEET.size():
		skids.append(_part(lens,"Skid%d"%i,Frame.new().gear(i)))
	var finish := ShaderMaterial.new()
	finish.shader = Rim
	finish.set_shader_parameter("glass_rest", Vector2(Paint.REST))
	material = finish
	texture = lens.get_texture()
	_build_pivots()
	_align_stays()
	_align_glass()


func _build_pivots() -> void:
	# Bake the three attachment positions once. Transform their projections,
	# rather than rebuilding or shading narrow tubes on each antenna click.
	var axis := Frame.RECEIVER.normalized()
	var side := Frame.new().axes(axis).y
	_stay_pivots.append(axis * 9.0)
	for i in [0,19,38]:
		_stay_pivots.append(axis*13.0 + side.rotated(axis,TAU*i/56.0)*28.0)


func _align_stays() -> void:
	var rods := PackedVector2Array()
	var basis := perspective()
	var pose := assembly.transform * antenna.transform
	for p in _stay_pivots:
		var u := pose * p - FOCUS
		rods.append(Vector2(WIDTH,HEIGHT)*0.5 + Vector2(u.dot(basis.x),-u.dot(basis.y)) / PX)
	material.set_shader_parameter("rods", rods)


func _align_glass() -> void:
	var at := projected(Frame.CABIN - Vector3(Frame.GLASS_ORIGIN,_compression,0))
	var center := (at/PX-offset+Vector2(WIDTH,HEIGHT)*0.5).round()
	material.set_shader_parameter("glass_center", center)
	var drop := roundi(center.y) - Paint.REST.y
	if not _finishes.has(drop):
		_finishes[drop] = Paint.new().paint(drop)
	material.set_shader_parameter("enamel", _finishes[drop])


func rig(turn: float, compression: float, power: float) -> void:
	if not is_instance_valid(lens):
		return
	material.set_shader_parameter("fire",power)
	var new_yaw := snappedf(turn,0.036)
	var stroke := snappedf(compression,PX / perspective().y.y)
	if is_equal_approx(new_yaw,_yaw) and is_equal_approx(stroke,_compression):
		return
	var moving := not is_equal_approx(stroke,_compression)
	_yaw = new_yaw
	_compression = stroke
	antenna.rotation.y = _yaw
	assembly.position.y = -stroke
	_align_stays()
	if moving:
		_align_glass()
	for i in skids.size():
		skids[i].scale.y = (Frame.JOINTS[i].y-stroke)/Frame.JOINTS[i].y
	lens.render_target_update_mode = SubViewport.UPDATE_ONCE
