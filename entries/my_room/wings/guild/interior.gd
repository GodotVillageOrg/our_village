extends "res://entries/my_room/wings/guild/timber.gd"
## Only the floor, walls and cast shadows share a backdrop. Every object with
## a footprint is drawn at its own depth by Exhibit.add_piece().
const Book := preload("res://entries/my_room/wings/guild/company.gd")
const FURNITURE := preload("res://entries/my_room/wings/guild/art/fixtures.png")
const OBJECTS := preload("res://entries/my_room/wings/guild/art/keepsakes.png")
const SPRITES := {
	"horn": Rect2(118,503,155,128),
	"board": Rect2(384,574,340,281)
}
const ICO := {
	"key": Rect2(25,54,469,434), "ledger": Rect2(502,0,531,504),
	"bell": Rect2(1068,55,443,416), "letter": Rect2(12,570,492,385),
	"ribbon": Rect2(531,553,464,460), "candle": Rect2(1110,510,389,503)
}
const IVORY := "f8edcf"
const OLD_GOLD := "c3aa73"
const Cast := preload("res://entries/my_room/wings/guild/guild_cast.gd")
enum Mode { FREE, TALK, BOARD_VIEW, SIT }

var cast := Cast.new()
var mode := Mode.FREE
var playing := false
var elapsed := 0.0
var beat := 0
var selected_song := 0
var lodged := false
var letter_open := false
var _notice := 0
var _page: Array = []
var _printed := 0
var _page_age := 0.0
var _choice := 0
var _station := ""
var _chime := 0.0
var _title_time := 0.0
var _song_hint := 0.0
var _sitter: Sprite2D
var _seat_direction := CharacterSheet.DIR_LEFT
var _waypoint := ""
var _surprised := false
var _panel_shift := Vector2.ZERO
var _props := {}


func _ready() -> void:
	super._ready()
	# Use the existing two atlases at the village's pixel density. The originals
	# remain untouched and are still available for the side-view edition.
	if DisplayServer.get_name()!="headless":
		_cache_art(FURNITURE,SPRITES,{"horn":47,"board":73})
		_cache_art(OBJECTS,ICO,{"key":22,"bell":27,"letter":35,"ledger":40,"candle":32,"ribbon":34})


func _cache_art(atlas: Texture2D, sources: Dictionary, sizes: Dictionary) -> void:
	var pixels:=atlas.get_image()
	if not pixels:
		return
	for key in sizes:
		var part:=pixels.get_region(Rect2i(sources[key]))
		var step:=float(sizes[key])/maxi(part.get_width(),part.get_height())
		var shape:Vector2i=(Vector2(part.get_size())*step).round()
		part.resize(shape.x,shape.y,Image.INTERPOLATE_LANCZOS)
		_props[key]=ImageTexture.create_from_image(part)



func label_at(x, y, text: String, size: int, c) -> void:
	# Draw the captions at viewport resolution. Fractional camera zoom otherwise
	# resamples small Chinese glyphs twice, particularly in the two-choice menu.
	if _ink.name!=&"Foreground" and not _ink.has_meta(&"guild_trim"):
		super.label_at(x,y,text,size,c)
		return
	var tr:=_ink.get_global_transform_with_canvas()
	var at: Vector2=(tr*(Vector2(x,y)+_panel_shift)).round()
	var font: Font=hud.hint.get_theme_default_font()
	_ink.draw_set_transform_matrix(tr.affine_inverse())
	_ink.draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,maxi(1,roundi(size*tr.get_scale().x)),_col(c))
	_ink.draw_set_transform(_panel_shift)


func _sprite(id:String, dest:Rect2) -> void:
	if _props.has(id):
		_ink.draw_texture_rect(_props[id],dest,false)
	elif SPRITES.has(id):
		_ink.draw_texture_rect_region(FURNITURE,dest,SPRITES[id])
	else:
		_ink.draw_texture_rect_region(OBJECTS,dest,ICO[id])


func furniture(id: String, x: int, baseline: int, w: int, h: int) -> void:
	_sprite(id,Rect2(roundi(x-w*0.5),baseline-h,w,h))


func token(id: String, at: Vector2, size: int) -> void:
	var region: Rect2 = ICO[id]
	var shape := (region.size*(float(size)/maxf(region.size.x,region.size.y))).round()
	_sprite(id,Rect2((at-shape*0.5).round(),shape))


func visitor_feet() -> Vector2:
	return to_local(player.global_position)


func room_shell() -> void:
	_static_room()
	furniture("board",Plan.NOTICE_X,-8,75,63)
	halo(Plan.NOTICE_X,-36,62,61,"efb5572b")


func _phonograph() -> void:
	var box:=Plan.floor_box("record")
	var x:=int(box.position.x)
	var y:=int(box.position.y)
	_panel(x+4,y+9,88,36)
	for i in [x+7,x+50]:
		_panel(i,y+10,39,26)
		r(i+14,y+17,12,4,BRASS)
		r(i+15,y+18,8,1,SHINE)
	_flat_top(x,y-30,96,43,3)
	# The horn is a cutout from the existing instrument. Its cabinet and the
	# turntable below it have distinct horizontal and vertical faces.
	e(x+29,y-6,22,14,INK)
	e(x+29,y-7,20,12,"363041")
	e(x+29,y-7,16,9,"201d2a")
	e(x+29,y-7,6,4,"dba958")
	r(x+41,y-29,6,17,INK)
	r(x+43,y-30,3,16,BRASS)
	furniture("horn",x+61,y-26,47,38)
	l(x+55,y-16,x+38,y-5,INK,4)
	l(x+55,y-17,x+38,y-6,"ffcc72",2)
	if playing:
		var at:=Vector2(x+29+cos(elapsed*5)*14,y-7+sin(elapsed*5)*8)
		r(at.x,at.y,4,2,SHINE)
		halo(x+70,y-45,37,38,"ffca6940")
		for j in 3:
			var u:=fposmod(elapsed*0.64+j*0.333,1.0)
			var xx:=x+73+roundi(u*48)
			var yy:=y-54-roundi(u*30)+roundi(5*sin(7*u+j))
			var col:=Color(1.0,0.9,0.63,sin(PI*u))
			e(xx,yy,3,2,col)
			r(xx+1,yy-9,2,9,col)
			r(xx+3,yy-9,4,2,col)


func _letter_table() -> void:
	var x:=Plan.TABLE.position.x*48
	var y:=Plan.TABLE.position.y*48
	for dx in [x+5,x+80]:
		r(dx,y+61,12,34,INK)
		r(dx+2,y+63,8,27,"815039")
		r(dx+3,y+65,2,22,"d38d51")
		r(dx+2,y+84,8,4,BRASS)
	_panel(x+2,y+58,92,22)
	_flat_top(x-2,y-17,100,85,5)
	# A cloth hangs over the front rail. The letter and drinks occupy
	# different depths of the same table and share its sorting origin.
	r(x+31,y-14,34,82,"633a37")
	r(x+33,y-14,30,78,"c9a273")
	r(x+35,y-14,26,78,"e2be8a")
	for dx in [x+37,x+56]:
		r(dx,y-14,2,78,"956049")
	r(x+33,y+66,30,14,"916348")
	for dx in range(x+35,x+64,5):
		r(dx,y+79,2,5,"c8975b")
	_diamond(x+48,y+43,9,8,"a36d4c")
	token("candle",Vector2(x+17,y-3),31)
	halo(x+16,y-15,59,63,Color(1,0.68,0.29,0.30+0.04*sin(t*7)))
	_cup(x+16,y+42)
	_cup(x+76,y+9)
	e(x+78,y+37,13,10,INK)
	e(x+78,y+36,12,9,"d4bc90")
	e(x+78,y+36,9,7,"8c694b")
	e(x+78,y+35,9,5,"da8d3a")
	for ix in [73,77,81]:
		l(x+ix,y+32,x+ix+2,y+36,"f7c87c",2)
	token("ribbon" if letter_open else "letter",Vector2(x+47,y+18),34)
	if _waypoint=="letter" and mode==Mode.FREE:
		halo(x+47,y+18,29,25,"fff1af50")


func _counter_face(x:int, bottom:int, width:int) -> void:
	r(x,bottom-30,width,30,INK)
	r(x+3,bottom-29,width-6,25,"64312c")
	for dx in range(x,x+width,48):
		_panel(dx+2,bottom-28,44,22)
		_diamond(dx+24,bottom-17,6,4,"da9d5b")
	r(x+3,bottom-8,width-6,4,INK)
	r(x+3,bottom-7,width-6,2,"c48a43")
	r(x+4,bottom-4,width-8,2,"60372e")
	for xx in range(x+10,x+width,92):
		r(xx,bottom-9,4,7,"b4783e")
		r(xx,bottom-9,4,2,"f2cb71")


func _counter() -> void:
	var box:=Plan.floor_box("bar")
	var x:=int(box.position.x)
	var y:=int(box.end.y)
	var w:=int(box.size.x)
	_counter_face(x,y,w-48)
	_flat_top(x-2,y-70,w+4,44,3)
	r(x+3,y-31,w-6,3,"edb967")
	# Keep the tallest props on the near side. A visitor behind the counter
	# should still have a visible face when right up against the wood.
	y+=11
	# A felt strip identifies the public register across the broad oak top.
	r(613,y-80,73,38,"513032")
	r(615,y-78,69,34,"3e5853")
	r(618,y-75,63,28,"536e5b")
	for dx in [618,678]:
		for dy in [y-75,y-50]:
			r(dx,dy,3,3,"cfb978")
	token("ledger",Vector2(Plan.BOOK_X,y-60),39)
	if lodged:
		e(656,y-52,4,4,"702222")
		e(656,y-53,3,3,"b33e25")
		r(654,y-55,2,1,"ffad62")
	e(Plan.BELL_X+5,y-50,15,6,"30162861")
	token("bell",Vector2(Plan.BELL_X+4,y-63+int(_chime*5)),26)
	if mode==Mode.TALK and not lodged and not _page.is_empty() and _page[0]=="milu" and _page[1]==Book.KEY[0][1]:
		token("key",Vector2(x+57,y-60),22)
	if _chime>0:
		halo(Plan.BELL_X+4,y-63,48,34,Color(1.0,0.89,0.55,_chime))
		var arc:=roundi(12+(.43-_chime)*24)
		for d in [-1,1]:
			var px:int=Plan.BELL_X+4+d*arc
			l(px,y-77,px+d*4,y-81,Color(1.0,0.84,0.42,_chime*2),2)
			l(px,y-70,px+d*6,y-71,Color(1.0,0.9,0.59,_chime*2),2)
	_bottle(542,y-52,27,4)
	_bottle(555,y-57,22,2)
	_cup(570,y-50)
	for i in 3:
		e(709,y-54-3*i,12,6,"352333")
		e(709,y-56-3*i,11,5,"dcc69c")
		e(709,y-56-3*i,8,3,"a78368")
	token("candle",Vector2(747,y-60),34)
	halo(744,y-74,66,65,Color(1,0.7,0.24,0.28+0.05*sin(t*6.5)))
	if mode==Mode.FREE and _waypoint in ["counter","register"]:
		var cx:=Plan.BELL_X if _waypoint=="counter" else Plan.BOOK_X
		halo(cx,y-56,34,29,Color(1,0.85,0.41,0.16+0.07*sin(t*5)))


func _return_bar() -> void:
	var box:=Plan.floor_box("return_bar")
	var x:=int(box.position.x)
	var y:=int(box.end.y)
	_counter_face(x,y,48)
	_flat_top(x-2,y-80,52,54,3)
	# Miter the corner where the front and side segments meet. Only its
	# north lip touches the long slab. The lower front sorts independently.
	r(x,y-80,48,7,"bd794b")
	r(x+2,y-80,2,9,"f4bd66")
	r(x+45,y-80,2,9,"f4bd66")
	l(x+1,y-80,x+46,y-67,"90532f",2)
	_bottle(x+32,y-48,28,1)
	_cup(x+15,y-36)


func item(id: String) -> void:
	var foot:=Plan.sort_point(id)
	match id:
		"record": _phonograph()
		"cabinet": _backbar()
		"bar": _counter()
		"return_bar": _return_bar()
		"letter": _letter_table()
		"fern": _ink.draw_texture_rect(FERN,Rect2(0,-39,45,87),false)
		"casks":
			_barrel(795,35,true)
			_barrel(830,41,true)
			_bottle(792,-1,20,0)
		"supplies":
			_barrel(790,367,false)
			_barrel(819,378,true)
			_ink.draw_texture_rect(FERN,Rect2(823,291,43,86),false)
		_:
			if Plan.SEATS.has(id):
				_stool(id)
				if mode==Mode.FREE and _waypoint==id:
					halo(foot.x,foot.y-33,28,24,"ffd67a61")
					l(foot.x-8,foot.y-40,foot.x+8,foot.y-40,SHINE,2)


func paint() -> void:
	if is_instance_valid(player) and mode!=Mode.SIT:
		_shadow(roundi(visitor_feet().x),roundi(visitor_feet().y)-3,22,7)
	if not cast.sprites.is_empty():
		for id:String in cast.PEOPLE:
			var pos:=cast.point(id)
			if id=="karon":
				e(pos.x-6,pos.y,11,3,"140e2370")
			else:
				_shadow(roundi(pos.x),roundi(pos.y)-3,16,6)
	for x in LAMPS:
		var strength:=0.17+0.04*sin(t*3.6+x)+0.02*sin(t*8.1+x*4)
		halo(x,-51,41,54,Color(1,0.75,0.31,strength))
		halo(x,15,70,92,Color(1,0.63,0.24,strength*0.7))
	for i in 26:
		var xx:=fposmod(i*162.7+7.0*sin(i*6+t*0.31),838.0)+12.0
		var yy:=159.0-fposmod(79*i+t*(3+i%4),221.0)
		r(xx,yy,1.5,1.5,Color(1.0,0.88,0.56,0.13+0.12*sin(t+i)))
	if mode==Mode.FREE:
		if _waypoint=="notices":
			halo(Plan.NOTICE_X,-32,53,45,"ffe67750")
		elif _waypoint=="record":
			halo(108,-21,48,53,"ffb33547")


func _frame(x: int, y: int, w: int, h: int, colour: Color) -> void:
	r(x,y,w,1,colour)
	r(x,y+1,1,h-2,colour)
	r(x+w-1,y+1,1,h-2,colour)
	r(x,y+h-1,w,1,colour)


func _flourish(x: int, y: int, direction: int, colour: Color) -> void:
	for pos in [[0,24],[0,13],[0,0],[13,0],[22,0]]:
		var px: int=x+direction*pos[0]
		var py: int=y+direction*pos[1]
		e(px,py,1,1,colour)
	for side in [false,true]:
		var last:=Vector2i(x,y)
		for j in 30:
			var a:=j*0.19
			var rad:float=8.0-j*0.22
			var dx:=roundi(10-rad*cos(a))
			var dy:=roundi(15-rad*sin(a))
			var p:=Vector2i(x+direction*(dy if side else dx),y+direction*(dx if side else dy))
			if j:
				l(last.x,last.y,p.x,p.y,colour,1.25)
			last=p
	l(x,y,x+direction*10,y+direction*10,colour,1.5)
	l(x+direction*4,y,x+direction*20,y,colour)
	l(x,y+direction*4,x,y+direction*20,colour)


func _glass(x: int, y: int, w: int, h: int) -> void:
	r(x+2,y+5,w,h,"07050880")
	r(x-2,y-2,w+4,h+4,"110e0df2")
	for i in range(0,w,3):
		var f:=float(i)/w
		var c:=Color("443c29f4").lerp(Color("100f0df5"),f)
		r(x+i,y,mini(3,w-i),h,c)
	_frame(x,y,w,h,Color("c8b38766"))
	_frame(x+2,y+2,w-4,h-4,Color("87776242"))
	_flourish(x+7,y+7,1,Color("d5c79b52"))
	_flourish(x+w-7,y+h-7,-1,Color("d5c79b42"))


func _advance_mark(x: int,y: int) -> void:
	var yy:=y+roundi(sin(5*t)*1.5)
	var c:=Color("f6edd6")
	poly([[x-17,yy],[x+17,yy],[x,yy+18]],"191814")
	for i in [0,4]:
		var w:int=16-i
		l(x-w,yy+i/2,x+w,yy+i/2,c)
		l(x-w,yy+i/2,x,yy+w,c)
		l(x+w,yy+i/2,x,yy+w,c)
	e(x,yy+6,2,2,OLD_GOLD)


func _measured(line: String, px: int) -> float:
	var font: Font=hud.hint.get_theme_default_font()
	return font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x


func _centred(cx: int,y: int,words: String,size: int,c) -> void:
	label_at(cx-roundi(_measured(words,size)/2),y,words,size,c)


func _portrait(face: Texture2D) -> void:
	var x:=193
	var y:=-218
	_frame(x-2,y-2,78,90,Color("f3e8cb"))
	_frame(x,y,74,86,Color("bca876"))
	r(x+1,y+1,72,84,"201912")
	_shade_band(x+3,y+3,68,80,Color("cfb98e"),Color("493521"))
	var image_size:=face.get_size()
	var scale_by:=minf(68.0/image_size.x,80.0/image_size.y)
	var s:=(image_size*scale_by).round()
	_ink.draw_texture_rect(face,Rect2(Vector2(x+37-s.x/2,y+83-s.y),s),false)
	for pin in [[x-1,y-1],[x+74,y+86]]:
		e(pin[0],pin[1],2,2,"6b573a")
		r(pin[0]-1,pin[1]-1,2,2,"ffeec4")


func _quiet_bubble(anchor: Vector2, a: float, lean:=0) -> void:
	var x:=roundi(anchor.x)
	var y:=roundi(anchor.y-5.0*sin(PI*a))
	var alpha:=clampf(minf(a*8,(1-a)*8),0,1)
	var shadow:=Color(0.08,0.05,0.04,alpha)
	var paper:=Color(0.99,0.97,0.91,alpha)
	e(x,y,18,11,shadow)
	poly([[x-5+lean,y+6],[x+lean*2,y+17],[x+5+lean,y+6]],shadow)
	e(x,y-1,17,10,paper)
	poly([[x-4+lean,y+5],[x+lean*2,y+14],[x+4+lean,y+5]],paper)
	if _surprised:
		poly([[x-1,y-8],[x+4,y-8],[x+1,y+1],[x-1,y+1]],Color(0.7,0.07,0.05,alpha))
		e(x-1,y+4,1,1,Color(0.7,0.07,0.05,alpha))
		return
	var count:=clampi(1+floori(a*4.3),1,3)
	for j in count:
		e(x+6*j-6,y,1,1,shadow)


func _paint_ornaments() -> void:
	if _page.is_empty():
		return
	match _page[0]:
		Book.PAUSE:
			var f:=clampf(_page_age/(1.52 if _page.size()>1 else 1.08),0,1)
			var head:=cast.point("hero")+Vector2(-3,-96)
			_quiet_bubble(head,f)
			if _page.size()>1:
				_quiet_bubble(cast.point("karon")+Vector2(2,-99),f)
		Book.CHOICE:
			_glass(283,-220,298,128)
			for j in 2:
				var y:=-183+34*j
				if _choice==j:
					r(302,y-21,257,29,"ceb1672b")
					l(307,y-22,555,y-22,"ae946155")
					l(307,y+8,555,y+8,"ae946155")
					poly([[312,y-13],[321,y-6],[312,y+1]],"ffe2a0")
			r(307,-120,246,1,"b7996452")
			_centred(432,-101,"↑ ↓　选择　　　 E　确定　　　 Esc　离开",12,"e0d4b7")
		Book.RECEIPT:
			# A system message interrupts the conversation. No speaker or item card.
			r(132,-129,602,118,"04030996")
			_shade_band(134,-127,598,112,Color("0a101eee"),Color("101932e8"))
			_frame(133,-128,600,114,Color("070612"))
			_frame(135,-126,596,110,Color("bcbcaf"))
			_frame(137,-124,592,106,Color("686d8747"))
			_advance_mark(651,-31)
		_:
			_glass(133,-231,598,113)
			var who:String=_page[0]
			var live:bool=who=="karon" and _printed<_page[1].length()
			var variant:bool=_page[2]=="laugh" or (int(_page_age*7)%2==0 if live else _page[2]=="open")
			_portrait(cast.portrait(who,variant))
			if _printed>=_page[1].length():
				_advance_mark(650,-135)


func _bulletin() -> void:
	var paper:Array=Book.NOTICES[_notice]
	_glass(225,-221,414,189)
	for i in 3:
		r(538+21*i,-221,14,24,"9e3b25" if i==_notice else "725632")
		r(542+21*i,-210,6,1,IVORY)
	label_at(260,-177,paper[0],18,"f6dba2")
	r(260,-166,342,1,"e5ce985c")
	var y:=-140
	for line in paper[1].split("\n"):
		label_at(260,y,line,15,IVORY)
		y+=23
	label_at(261,-87,paper[2],12,"d2b985")
	label_at(257,-53,"← →  翻阅　   %d / 3　   E  放回　   Esc  合上" % (_notice+1),13,IVORY)


func panel_offset() -> Vector2:
	# Use the opposite side of the screen. Keep the visitor's response balloon
	# in world space, even when the desk is approached from the service side.
	var lower:=visitor_feet().y<115.0
	if mode==Mode.BOARD_VIEW:
		return Vector2(0,398 if lower else 119)
	if mode==Mode.TALK and not _page.is_empty():
		if _page[0]==Book.PAUSE:
			return Vector2.ZERO
		if _page[0]==Book.RECEIPT:
			return Vector2(0,366 if lower else 70)
		return Vector2(0,451 if lower else 139)
	return Vector2.ZERO


func front() -> void:
	if mode==Mode.FREE and cast.PEOPLE.has(_waypoint):
		var loc:=cast.point(_waypoint)
		var y:=loc.y-91 if _waypoint!="karon" else loc.y-88
		var x:=loc.x-(17 if _waypoint=="milu" else 0)
		var shift:=roundi(2.0*sin(t*4))
		poly([[x-9,y-7+shift],[x+9,y-7+shift],[x,y+5+shift]],"140f1a")
		poly([[x-5,y-5+shift],[x+5,y-5+shift],[x,y+2+shift]],SHINE)
	if mode in [Mode.TALK, Mode.BOARD_VIEW] and is_instance_valid(player):
		_panel_shift=panel_offset()
		_ink.draw_set_transform(_panel_shift)
		if mode==Mode.TALK:
			if not _page.is_empty() and _page[0]==Book.PAUSE:
				_paint_ornaments()
		else:
			_bulletin()
		_panel_shift=Vector2.ZERO
		_ink.draw_set_transform(Vector2.ZERO)
	elif _title_time>0:
		var f:=clampf(_title_time*1.7,0,1)
		var color:=Color(1.0,0.92,0.73,f)
		halo(384,-3,180,61,Color(0.09,0.045,0.05,0.88*f))
		_centred(384,-13,"力 斯 帕 达 尔",12,color)
		_centred(384,16,"借来的黄昏",21,color)
		for x in [270,444]:
			l(x,6,x+54,6,color)
			e(x+27,6,2,2,color)
	elif _song_hint>0:
		var col:=Color(1.0,0.92,0.72,minf(1.0,_song_hint*2))
		var name_:String=["雨过石桥","晚归的蓝鸟"][selected_song]
		var msg:="♫　"+name_ if playing else "唱针已抬起"
		halo(107,-76,102,29,"100e09f5")
		_centred(107,-71,msg,13,col)
