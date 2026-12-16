@tool
extends Node2D
## The north link is a real stretch of 1F. The stair flights flank it.
## No scene switch, interaction node, doormat or landing teleport is needed.
const LAMP := preload("res://entries/my_room/assets/lunar_outpost/props/lantern.png")
const GLOW := preload("res://entries/my_room/assets/lunar_outpost/lighting/lantern_glow.png")
const INK := "292232"
const WALK := [Rect2i(624,-384,96,144), Rect2i(528,-240,288,192), Rect2i(624,-48,96,96)]
const WALLS := [Rect2i(480,-336,144,96),Rect2i(720,-336,144,96),
	Rect2i(480,-240,48,192),Rect2i(816,-240,48,192)]


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var beam:=Node2D.new()
	beam.name="公会横匾"
	beam.z_as_relative=false
	beam.z_index=4
	beam.draw.connect(_sign.bind(beam))
	add_child(beam)
	for i in WALLS.size():
		var rect:Rect2i=WALLS[i]
		var side:=StaticBody2D.new()
		side.name="GalleryWall"+str(i)
		side.position=rect.get_center()
		var col:=CollisionShape2D.new()
		col.shape=RectangleShape2D.new()
		col.shape.size=rect.size
		side.add_child(col)
		add_child(side)


func _sign(beam:Node2D) -> void:
	beam.draw_rect(Rect2(602,-304,140,11),Color("271b22"))
	beam.draw_rect(Rect2(603,-303,138,5),Color("9b714e"))
	for x in [615,727]:
		beam.draw_line(Vector2(x,-298),Vector2(x,-276),Color("291d23"),4)
		beam.draw_line(Vector2(x,-298),Vector2(x,-276),Color("ddb869"),1)
	for j in 4:
		beam.draw_rect(Rect2(608+2*j,-281+2*j,128-4*j,33-4*j),
			Color(["291c28","d69f58","773a24","4c2c26"][j]))
	for x in [619,715]:
		beam.draw_rect(Rect2(x,-268,5,5),Color("d3a055"))
	beam.draw_string(ThemeDB.fallback_font,Vector2(635,-259),"三只小猪",HORIZONTAL_ALIGNMENT_CENTER,74,16,Color("ffe0a2"))


func _process(_dt:float) -> void:
	if Engine.is_editor_hint():return
	var guest:=get_tree().get_first_node_in_group("player") as Node2D
	if guest:
		var y:=absf(guest.global_position.y+241.0)
		$公会横匾.modulate.a=0.13+0.87*smoothstep(38,85,y)


func r(x:int,y:int,w:int,h:int,c:String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(c))


func _planks(box:Rect2i) -> void:
	r(box.position.x,box.position.y,box.size.x,box.size.y,"422f35")
	for y in range(box.position.y,box.end.y,16):
		for x in range(box.position.x,box.end.x,48):
			var i:=posmod(x/48-y/16,4)
			r(x,y,48,15,["875841","956349","815540","936046"][i])
			r(x,y,48,2,"d7a36864")
			r(x+6+i*3,y+8,14,2,"4827313c")
			if posmod(x/48+y/16,3)==0 or x==box.position.x:
				r(x,y,2,16,"392333ac")
				r(x+5,y+4,2,2,"4b3031")
			r(x,y+13,48,2,"512b2835")
	for x in [box.position.x,box.end.x-6]:
		r(x,box.position.y,6,box.size.y,"20152155")


func _rail(x:int,y:int,h:int) -> void:
	r(x,y,48,h,INK)
	r(x+2,y,44,h,"533944")
	r(x+5,y,38,h-2,"835a49")
	r(x+6,y,2,h-2,"b78e6d")
	r(x+36,y,3,h-2,"543237")
	r(x+38,y,4,h-2,"6e4840")
	for off in range(12,h-20,42):
		r(x+14,y+off,2,18,"643f3c")
		r(x+27,y+off+7,2,14,"9c6c56")
	for yy in [y+2,y+h-12]:
		r(x+2,yy,44,10,INK)
		r(x+4,yy+2,40,5,"644840")
		for dx in [8,39]:r(x+dx,yy+3,3,3,"d6a572")


func _alcove(x:int) -> void:
	r(x,-336,96,96,INK)
	r(x+2,-333,92,88,"7c5442")
	for j in 6:
		r(x+4,-315+11*j,88,10,["9d7352","926246"][j%2])
	r(x+4,-331,88,3,"d8af78")
	r(x+2,-320,92,5,"482e2b")
	r(x+2,-250,92,4,"452e35")


func _lamp(x:int,y:int) -> void:
	draw_texture_rect(GLOW,Rect2(x-53,y-49,106,98),false)
	draw_texture_rect(LAMP,Rect2(x-13,y-20,26,39),false)


func _draw() -> void:
	for rect in WALK:_planks(rect)
	for x in [480,816]:_rail(x,-336,288)
	for x in [576,720]:_rail(x,-384,48)
	for x in [528,720]:_alcove(x)
	for x in [576,768]:
		r(x-34,-315,68,61,INK)
		r(x-32,-313,64,57,"b28753")
		r(x-29,-311,58,53,"533032")
		r(x-26,-308,52,46,"91c8f6")
		r(x-26,-302,17,4,"e6faff")
		r(x-23,-305,7,4,"e6faff")
		r(x-26,-280,52,18,"609264")
		r(x-26,-271,52,9,"aac778")
		r(x-26,-287,52,4,"472635")
		r(x-2,-308,4,46,"472635")
		r(x-38,-259,76,5,"603435")
		r(x-36,-259,72,2,"d09055")
	_lamp(840,-114)
	for x in [599,745]:_lamp(x,-360)
	# Flush timber joints across the two open spans.
	for y in [-380,-240,-48,41]:
		r(624,y,96,5,"533535")
		r(625,y+1,94,2,"c79763")
