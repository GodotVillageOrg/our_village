@tool
extends RefCounted
## Cross sections expressed on the supplied 780 x 580 oblique reference.
## Each slab is extruded into real facets. The two moving ends share one axis.
const UNIT := 0.136
const PITCH := deg_to_rad(25.0)
const HEIGHT := 328.0*UNIT/cos(PITCH)
const LEFT := [142,167, 157,160, 177,154, 196,150, 192,144, 212,131, 220,132,
	225,121, 244,109, 286,99, 370,113, 352,145, 342,153, 302,161,
	281,166, 252,168, 227,164, 211,168, 191,166, 184,170]
const RIGHT := [406,139, 421,119, 442,113, 496,100, 523,100, 533,104,
	529,84, 548,84, 560,87, 577,85, 637,85, 625,96, 614,100, 615,110,
	591,114, 590,119, 571,123, 565,126, 562,150, 494,167, 452,157, 430,157]
const RECESS := [422,129, 435,115, 494,100, 524,101, 556,111, 561,148,
	495,164, 459,156, 453,148, 437,144]
const SAND := 0
const BRONZE := 1
const EDGE := 2
const SOCKET := 3
const PLATE := 4
const GLASS := 5
const GOLD := 6

var _points := PackedVector3Array()
var _zones := PackedVector2Array()


static func on_face(x: float, y: float) -> Vector2:
	return Vector2((x-390)*UNIT,(y-127)*UNIT/sin(PITCH))


static func project(point: Vector3) -> Vector2:
	return Vector2(point.x,point.z*sin(PITCH)-point.y*cos(PITCH))


static func axis(right: bool) -> Vector2:
	return on_face(495,119) if right else on_face(283,134)


static func seat() -> Vector2:
	return on_face(494,132)


func _profile(xy: Array) -> PackedVector2Array:
	var outline := PackedVector2Array()
	for i in range(0,xy.size(),2):
		outline.append(on_face(xy[i],xy[i+1]))
	return outline


func _ring(plan: PackedVector2Array,h: float,center: Vector2,ratio:=1.0) -> PackedVector3Array:
	var path := PackedVector3Array()
	for p in plan:
		var q := center.lerp(p,ratio)
		path.append(Vector3(q.x,h,q.y))
	return path


func _triangle(a: Vector3,b: Vector3,c: Vector3,id: int) -> void:
	for p: Vector3 in [a,b,c]:
		_points.append(p)
		_zones.append(Vector2(clampf((p.y-1.8)/(HEIGHT-1.8),0.0,1.0),id))


func _face(plan: PackedVector2Array,layer: PackedVector3Array,id: int) -> void:
	var ids := Geometry2D.triangulate_polygon(plan)
	assert(ids.size()==(plan.size()-2)*3)
	for i in range(0,ids.size(),3):
		_triangle(layer[ids[i]],layer[ids[i+1]],layer[ids[i+2]],id)


func _sides(a: PackedVector3Array,b: PackedVector3Array,id: int) -> void:
	for i in a.size():
		var j := (i+1)%a.size()
		_triangle(a[i],a[j],b[i],id)
		_triangle(a[j],b[j],b[i],id)


func _slab(right: bool) -> void:
	var path := _profile(RIGHT if right else LEFT)
	var center := axis(right)
	var bottom := _ring(path,0.0,center,0.98)
	var trim := _ring(path,2.0,center)
	var shoulder := _ring(path,HEIGHT-0.65,center)
	var top := _ring(path,HEIGHT,center,0.966)
	_sides(bottom,trim,BRONZE)
	# More than one span keeps the facets continuous when the head leads.
	var ring := trim
	for i in range(1,20):
		var between := _ring(path,lerpf(2.0,HEIGHT-0.65,i/20.0),center)
		_sides(ring,between,SAND)
		ring = between
	_sides(ring,shoulder,SAND)
	_sides(shoulder,top,SAND)
	_face(path,top,SAND)


func _inset() -> void:
	var plan := _profile(RECESS)
	var center := seat()
	var trim := _ring(plan,HEIGHT+0.08,center,0.98)
	var lip := _ring(plan,HEIGHT+0.14,center,0.93)
	var inner := _ring(plan,HEIGHT+0.18,center,0.8)
	_sides(trim,lip,BRONZE)
	_sides(lip,inner,EDGE)
	_face(plan,inner,SOCKET)
	# Thin removable inlay. It seats flat in the right recess.
	var rim := _ring(plan,HEIGHT+0.24,center,0.87)
	var seam := _ring(plan,HEIGHT+0.77,center,0.895)
	var stripe := _ring(plan,HEIGHT+1.78,center,0.88)
	var face := _ring(plan,HEIGHT+2.28,center,0.82)
	_face(plan,rim,PLATE)
	_sides(rim,seam,PLATE)
	_sides(seam,stripe,GLASS)
	_sides(stripe,face,PLATE)
	_face(plan,face,PLATE)
	# At this scale the emblem is a tiny gold world split by a dark fissure.
	# Give the channel a full pixel so it survives the tilt into the socket.
	for region in [
		[0,-5, -3,-5, -5,-3, -6,0, -5,3, -2,5, 0,5, 1,2, -2,0],
		[1,-5, 4,-4, 5,-2, 6,1, 4,4, 1,5, 3,2, 0,0],
	]:
		var piece := PackedVector2Array()
		for i in range(0,region.size(),2):
			piece.append(center+Vector2(region[i],region[i+1]))
		_face(piece,_ring(piece,HEIGHT+2.39,center),GOLD)


func build(right: bool) -> ArrayMesh:
	_slab(right)
	if right:
		_inset()
	var buffers := []
	buffers.resize(Mesh.ARRAY_MAX)
	buffers[Mesh.ARRAY_VERTEX] = _points
	buffers[Mesh.ARRAY_TEX_UV] = _zones
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,buffers)
	return mesh
