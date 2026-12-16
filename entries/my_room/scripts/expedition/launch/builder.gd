@tool
extends RefCounted
## The model axes are fore/aft X, vertical Y and port/starboard Z.
## Flat colours are baked per face. A fixed twilight key and a dim lamp
## under the belly give the low-resolution render deliberate colour clusters.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const KEY := Vector3(-0.57,0.78,0.27)
const EDGE := Vector3(0.40,0.62,-0.66)
const GUNMETAL := "374453"
const DEEP := "222536"
const BRACKET := "6a7072"
const CREAM := "eee1b9"
const IVORY := "fff1cf"
const RUST := "c26a32"
const STRAP := "874d34"
const SLATE := "535866"
const BRONZE := "cc8a46"
const COPPER := "f0a54e"
const BEAM := "965335"
const WOOD := "b87945"
const LEAF := "538372"
const SAGE := "a9b067"
const GLASS := "258070"
const LAMP := "!fff09a"
const CYAN := "!87f6ed"

# Shared dusk tones, with a full roll-off from warm ivory to cold iron.
const INKS := [
	"19192d","212039","242a3f","30394b","3c445b","484e62","596379","6b7683","8993a0","a3b4bc",
	"352338","4c2e36","633732","763d34","8e4d36","a35a36","b66e39","ce823e","e8a150","ffc779",
	"4c3741","6a4541","81533f","956146","af7747","c88b56","e1a66b",
	"7b6063","8e7770","a48e80","bea58c","d6bb97","ead0a4","f8e4b9","fff6ce",
	"1d343e","28494e","38615c","497b70","619986","8bc4a0","a1e1c9",
	"714133","943d2e","bb512c","d66e39","ee883d","ff9f49","ffcf75",
]
var shade_cache := {}
var swatches: Array[Color] = []
var points := PackedVector3Array()
var colors := PackedColorArray()


func _shade(c: String, normal: Vector3) -> Color:
	if c.begins_with("!"):
		return Color(c.substr(1))
	var base := Color(c)
	var n := normal.normalized()
	# Anchor darks to indigo instead of multiplying them to black.
	var incidence := clampf(n.dot(KEY),-0.66,1.0)
	var fill := maxf(0.0,n.dot(EDGE))
	var tone := snappedf(0.61+0.49*incidence,0.085)
	var value := Color(base.r*tone,base.g*(0.92*tone+0.055),base.b*(0.8*tone+0.14))
	var blue := pow(fill,5.0)*0.39
	var dark := maxf(0.0,-n.y)
	value.r += 0.018+0.045*dark
	value.g += 0.022+blue*0.66
	value.b += 0.050+blue+dark*0.065
	var key := value.to_rgba32()
	if shade_cache.has(key):
		return shade_cache[key]
	if swatches.is_empty():
		for hex in INKS:
			swatches.append(Color(hex))
	var nearest := Color.BLACK
	var score := INF
	for paint in swatches:
		var gap := Vector3(paint.r-value.r,paint.g-value.g,paint.b-value.b).length_squared()
		if gap < score:
			score = gap
			nearest = paint
	shade_cache[key] = nearest
	return nearest


func tri(a: Vector3, b: Vector3, c: Vector3, ink: String, outward := Vector3.ZERO) -> void:
	var n := (b-a).cross(c-a)
	if n.length_squared()<0.00001:
		return
	if n.dot(outward)<0.0:
		n = -n
	var light := _shade(ink,n)
	points.append(a)
	points.append(b)
	points.append(c)
	for i in 3: colors.append(light)


func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: String, out: Vector3) -> void:
	tri(a,b,c,ink,out)
	tri(a,c,d,ink,out)


func box(center: Vector3, size: Vector3, ink: String, frame := Basis.IDENTITY) -> void:
	var side := [frame.x*size.x*0.5,frame.y*size.y*0.5,frame.z*size.z*0.5]
	for i in 3:
		var u: Vector3 = side[(i+1)%3]
		var v: Vector3 = side[(i+2)%3]
		for sign_n: int in [-1,1]:
			var n: Vector3 = side[i]*sign_n
			var q := center+n
			face(q-u-v,q+u-v,q+u+v,q-u+v,ink,n)


func axes(axis: Vector3) -> Basis:
	var n := axis.normalized()
	var b := (Z if absf(n.dot(Y))>0.9 else Y).cross(n).normalized()
	return Basis(n,n.cross(b),b)


func strut(a: Vector3,b: Vector3,w: float,h: float,ink: String) -> void:
	var frame := axes(b-a)
	box((a+b)*0.5,Vector3(a.distance_to(b),h,w),ink,frame)


func frustum(a: Vector3, b: Vector3, a_size: Vector2, b_size: Vector2, ink: String,
		sides := 12, closed := true, inside := false) -> void:
	var frame := axes(b-a)
	var prev := Vector2(1,0)
	for i in range(1,sides+1):
		var r := Vector2.from_angle(TAU*i/sides)
		var a0 := a+frame.y*prev.x*a_size.x+frame.z*prev.y*a_size.y
		var a1 := a+frame.y*r.x*a_size.x+frame.z*r.y*a_size.y
		var b0 := b+frame.y*prev.x*b_size.x+frame.z*prev.y*b_size.y
		var b1 := b+frame.y*r.x*b_size.x+frame.z*r.y*b_size.y
		var out := (a0+b0+a1+b1-(a+b)*2.0)*(-1.0 if inside else 1.0)
		face(a0,a1,b1,b0,ink,out)
		if closed:
			tri(a,a0,a1,ink,-frame.x)
			tri(b,b0,b1,ink, frame.x)
		prev = r


func tube(a: Vector3,b: Vector3,r: float,ink: String,segments := 8) -> void:
	frustum(a,b,Vector2.ONE*r,Vector2.ONE*r,ink,segments)


func lathe(start: Vector3,axis: Vector3,profile: Array,swatches: Array,sides:=12,closed:=true) -> void:
	for j in range(1,profile.size()):
		var l: Vector2 = profile[j-1]
		var r: Vector2 = profile[j]
		frustum(start+axis*l.x,start+axis*r.x,Vector2.ONE*l.y,Vector2.ONE*r.y,
			swatches[(j-1)%swatches.size()],sides,closed)


func bead(center: Vector3, radius: Vector3, ink: String, sides:=12, bands:=8) -> void:
	for j in bands:
		var a := j*PI/bands-PI/2.0
		var b := (j+1)*PI/bands-PI/2.0
		frustum(center+X*radius.x*sin(a),center+X*radius.x*sin(b),Vector2(radius.y,radius.z)*cos(a),Vector2(radius.y,radius.z)*cos(b),ink,sides,false)


func pipe(paths: Array, r: float, ink: String) -> void:
	for i in range(1,paths.size()):
		tube(paths[i-1],paths[i],r,ink,5)


func mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_COLOR] = colors
	var output := ArrayMesh.new()
	output.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var paint := StandardMaterial3D.new()
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	output.surface_set_material(0,paint)
	return output
