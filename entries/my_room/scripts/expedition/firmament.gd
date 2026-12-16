extends "res://entries/my_room/scripts/expedition/pixels.gd"
## Perspective projection of the live star catalogue. The painted rim of the cabin
## stays in a different layer from these rays and rotating spherical surfaces.
const Course := preload("res://entries/my_room/scripts/expedition/course.gd")
const SKY := preload("res://entries/my_room/scripts/expedition/deep_field.gdshader")
const WORLD := preload("res://entries/my_room/scripts/expedition/world.gdshader")
const SPHERES := ["sun","timber","ember","ash","attlerock","brittle","lantern","giants","bramble","comet","whitehole"]
var route: Course
var field := Vector2(576,324)
var _bounds := Rect2()
var _sky: ShaderMaterial
var _stars := PackedVector4Array()
var _bodies := {}
var _positions := {}
var _speed := 0.0
var _age := 0.0


func _quad(shader: Shader, order: int) -> ColorRect:
	var node := ColorRect.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ink := ShaderMaterial.new()
	ink.shader = shader
	node.material = ink
	node.z_index = order
	add_child(node)
	return node


func _ready() -> void:
	var background := _quad(SKY,-1)
	background.name = "StarClouds"
	_sky = background.material
	for item: String in SPHERES:
		var sphere := _quad(WORLD,1)
		sphere.name = item
		_bodies[item] = sphere
	var rng := RandomNumberGenerator.new()
	rng.seed = 4282
	for i in 3200:
		var az := rng.randf()*TAU
		var h := rng.randf_range(-1.0,1.0)
		var d := sqrt(1.0-h*h)
		_stars.append(Vector4(cos(az)*d,sin(az)*d,h,pow(rng.randf(),5)))
	resize(field)


func resize(extent: Vector2) -> void:
	field = extent
	_bounds = Rect2((Vector2(576,324)-extent)/2.0,extent)
	$StarClouds.position = _bounds.position
	$StarClouds.size = field
	_sky.set_shader_parameter("field",field)


func refresh(launch: float) -> void:
	_speed = maxf(launch,clampf(route.speed/5100.0,0,1))
	_age = route.age
	_sky.set_shader_parameter("ahead",route.ahead)
	_sky.set_shader_parameter("down",route.down)
	_sky.set_shader_parameter("right",route.right)
	_sky.set_shader_parameter("travel",_speed)
	_positions.clear()
	var order: Array[Dictionary] = []
	for id: String in SPHERES:
		var body: Dictionary = route.catalog[id]
		var axis: Vector3 = route.locations[id]-route.ship
		var node: ColorRect = _bodies[id]
		var range_z := axis.dot(route.ahead)
		var r := float(body.radius) if id!="sun" else 1660.0
		var screen := route.project(axis)
		if range_z<r*0.36 or not screen.is_finite():
			node.hide()
			continue
		var range_ratio := minf(0.96,r/axis.length())
		var radius := maxf(1.4,Course.FOCAL*r/(range_z*sqrt(1.0-range_ratio*range_ratio)))
		# Off-axis close worlds are clipped against the edge of the viewport.
		radius = minf(radius,field.y*1.22)
		if not _bounds.grow(radius*1.5).has_point(screen):
			node.hide()
			continue
		order.append({"z":range_z,"node":node})
		node.size = Vector2.ONE*radius*3.0
		node.position = (screen-node.size*0.5).round()
		node.show()
		var light: Vector3 = -Vector3(route.locations[id]).normalized()
		var incidence := Vector3(light.dot(route.right),light.dot(route.down)-0.27,clampf(-light.dot(route.ahead),-0.14,0.68)+0.33)
		var shader: ShaderMaterial = node.material
		shader.set_shader_parameter("body",int(body.row))
		shader.set_shader_parameter("r_px",radius)
		shader.set_shader_parameter("spin",_age*(0.022+float(body.spin)))
		shader.set_shader_parameter("tick",_age)
		shader.set_shader_parameter("sun",incidence.normalized())
		shader.set_shader_parameter("seed",float(body.row)*1.05)
		_positions[id] = Vector3(screen.x,screen.y,radius)
	order.sort_custom(func(a,b):return a.z>b.z)
	for j in order.size():
		order[j].node.z_index = j+1
	queue_redraw()


func _draw() -> void:
	if not route:
		return
	var dots := PackedVector2Array()
	var colors := PackedColorArray()
	for i in _stars.size():
		var star := _stars[i]
		var axis := Vector3(star.x,star.y,star.z)
		if axis.dot(route.ahead)<0.19:
			continue
		var pos := route.project(axis).round()
		if not _bounds.has_point(pos):
			continue
		var light := Color("639baa").lerp(Color("f4e6c6") if i%2==0 else Color("e5ffff"),star.w)
		light.a = 0.33+star.w*0.65
		var tail := (pos-Course.CENTER)*_speed*(0.013+0.072*star.w)
		dots.append(pos)
		dots.append(pos+tail.round()+Vector2.RIGHT)
		colors.append(light)
		if star.w>0.90:
			glow(pos.x,pos.y,6,6,Color(light,0.31+0.11*sin(_age*3.0+pos.y)))
			rect(pos.x-1,pos.y,3,1,light.to_html())
			rect(pos.x,pos.y-1,1,3,light.to_html())
	if not dots.is_empty():
		draw_multiline_colors(dots,colors,1.0)
	if _positions.has("sun"):
		var v: Vector3 = _positions.sun
		var reach := v.z*3.8
		glow(v.x,v.y,reach,reach,Color("ff842759"))
		glow(v.x,v.y,reach*1.8,reach*0.045,Color("ffeb9660"))
	if _positions.has("ember") and _positions.has("ash"):
		var a: Vector3 = _positions.ember
		var b: Vector3 = _positions.ash
		var width := minf(a.z,b.z)*0.26
		for i in 4:
			var c := Color(0.96,0.72,0.42,0.14+i*0.026)
			draw_line(Vector2(a.x,a.y),Vector2(b.x,b.y),c,maxf(1.0,width*(1.5-0.35*i)))
		for i in 35:
			var mote := a.lerp(b,fposmod(0.463*i+_age*0.47,1))
			rect(mote.x+cos(i)*width*0.38,mote.y+sin(i)*width*0.45,1,1,"ffd693b3")
	if _positions.has("brittle"):
		var p: Vector3 = _positions.brittle
		for i in 20:
			var angle := 0.1*_age+(i*0.68)
			var d := p.z*(1.14+0.18*cos(0.2*_age+i*2.9))
			var x := roundi(p.x+cos(angle)*d)
			var y := roundi(p.y+sin(angle)*d)
			var w := roundi(p.z*(0.018+i%5*0.009))
			rect(x,y,w+1,w,"554b7e")
			rect(x,y,w,1,"b1b6d7")
	if _positions.has("bramble"):
		var p: Vector3 = _positions.bramble
		if p.z>7.0:
			_briars(Vector2(p.x,p.y),p.z)
	if _positions.has("lantern"):
		var lava: Vector3 = _positions.lantern
		glow(lava.x,lava.y,lava.z*2.3,lava.z*2.3,Color("ff4a2e4a"))
		if lava.z>12.0:
			for i in 17:
				var t := fposmod(_age*0.36+i*0.37,1.0)
				var v := Vector2(lava.x,lava.y)+Vector2.from_angle(i*1.69+0.4*t)*lava.z*(0.95+t*0.64)
				rect(v.x,v.y,1+i%2,1+i%2,Color(1,0.59,0.18,1-t).to_html())


func _briars(center: Vector2, r: float) -> void:
	glow(center.x,center.y,r*2.4,r*2.4,Color("6698c149"))
	for i in 9:
		var dir := Vector2.from_angle(_age*0.018+TAU*i/9.0+0.26*cos(i*5.0))
		var point := center+dir*r*0.73
		var reach := 0.14+0.049*sin(i*17.0)
		for j in 6:
			var tilt := 0.49*cos(i*15+j*4)
			dir = dir.rotated(tilt)
			var end := point+dir*(reach*r)
			var thick := maxf(0.8,(6-j)*r*0.032)
			_spur(point,end,thick)
			if j in [2,3,4]:
				var off := dir.rotated(0.96 if (j+i)%2 else -0.79)
				var tip := point+off*r*(0.14+i%3*0.03)
				_spur(point,tip,thick*0.64)
				_spur(tip,tip+off.rotated(0.42)*0.092*r,thick*0.22)
			if j==5 and (i%3)==0:
				var size := 0.18*r
				glow(end.x,end.y,size,size,Color("a9fcffb3"))
				oval(roundi(end.x),roundi(end.y),maxi(1,roundi(size*0.24)),maxi(1,roundi(size*0.17)),"ceffff",1)
			point = end


func _spur(start: Vector2, end: Vector2, thick: float) -> void:
	var normal := (end-start).normalized().orthogonal()
	var arm := normal*thick*0.49
	var branch := PackedVector2Array([start+arm,end+arm*0.52,end-arm*0.52,start-arm])
	draw_colored_polygon(branch,Color("392c32"))
	beam(start-arm*0.71,end-arm*0.35,maxf(thick*0.21,1.0),"796055")
	beam(start+arm*0.45,end+arm*0.21,maxf(1.0,thick*0.48),"171725")
	if thick>4.0:
		var barb := start.lerp(end,0.32)-arm*1.64
		draw_colored_polygon(PackedVector2Array([start,end,barb]),Color("573e37"))
		beam(barb,end,1,"a28467")
