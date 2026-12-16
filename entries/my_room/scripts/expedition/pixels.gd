@tool
extends Node2D
## Common drawing units for the wooden deck, brass instruments and portable receiver.
const INK := "171824"
var _bloom: GradientTexture2D


func rect(x: float, y: float, w: float, h: float, c: String) -> void:
	if w > 0 and h > 0:
		draw_rect(Rect2(roundf(x), roundf(y), roundf(w), roundf(h)), Color(c))


func beam(a: Vector2, b: Vector2, width: float, c: String) -> void:
	draw_line(a.round(), b.round(), Color(c), width)


func oval(x: int, y: int, rx: int, ry: int, c: String, step := 2) -> void:
	for row in range(-ry, ry, step):
		var u := (float(row) + 0.5 * step) / ry
		var w := step * roundi(rx * sqrt(maxf(0.0, 1.0 - u * u)) / step)
		rect(x-w, y+row, w*2, step, c)


func glow(x: float, y: float, rx: float, ry: float, color: Color) -> void:
	if _bloom == null:
		_bloom = GradientTexture2D.new()
		_bloom.fill = GradientTexture2D.FILL_RADIAL
		_bloom.fill_from = Vector2(0.5,0.5)
		_bloom.fill_to = Vector2(1,0.5)
		_bloom.gradient = Gradient.new()
		_bloom.gradient.offsets = PackedFloat32Array([0.0,0.22,0.55,1.0])
		_bloom.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,0.68),Color(1,1,1,0.21),Color(1,1,1,0)])
	draw_texture_rect(_bloom,Rect2(x-rx,y-ry,2.0*rx,2.0*ry),false,color)


func stud(x: int, y: int) -> void:
	rect(x,y,4,4,"2d2331")
	rect(x,y,3,2,"cb9153")


func plank(x: int, y: int, w: int, h: int, hue: String, lip: String) -> void:
	rect(x,y,w,h,"261e2b")
	rect(x+1,y+1,w-2,h-3,hue)
	rect(x+2,y+1,w-4,1,lip)
	rect(x+2,y+h-4,w-3,2,"291e304e")
	var seed_x := absi(61*x + 11*y)
	if w>30:
		rect(x+6+seed_x%(w-20),y+4,10,1,"e9a57442")
		rect(x+4+seed_x%(w-25),y+h-5,18,1,"27152167")
