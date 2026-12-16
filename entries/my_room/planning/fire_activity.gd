extends CanvasLayer
## The stove is an ordinary room prop. These views exist only while the player uses it.
@export var close_view: Texture2D
@export var atlas: Texture2D
@export var spots := PackedVector2Array()
@export var bodies: Array
@export var sounds: Dictionary

const FRAME := Vector2(576,324)
const CHART_CENTER := Vector2(288, 161)
const CHART_SCALE := 0.0098
@onready var shell := get_node("/root/GameShell")
var state := "room"
var surface := Control.new()
var panel := VBoxContainer.new()
var buttons := HBoxContainer.new()
var stations := HBoxContainer.new()
var hint := Label.new()
var sound := AudioStreamPlayer.new()
var stars := PackedVector3Array()
var targets: Array[Dictionary] = []
var last_pick_time: int = -2000
var last_pick_point := Vector2.ZERO
var selected := ""
var follow := ""
var seconds := 0.0
var intro := 0.0
var rate := 1.0
var yaw := 0.18
var pitch := 0.73
var zoom := 1.0
var heat := 0.0
var sweet := "fresh"
var notice := ""
var dragging := false
var travel := 0.0


@export var visual: Dictionary
const FLIGHT_TIME := 8.4
const REST := Vector2(409,250)
const CORE := Vector2(288,193)
var tip := REST
var destination := REST
var held := false
var action := ""
var action_time := 0.0
var roast_time := 0.0
var last_sizzle := -2.0
var cue_player := AudioStreamPlayer.new()
var cues := {}
var cam_goal := Vector3.ZERO
var travelling := false
var anchor := Vector3.ZERO
var hand_button: Button
var taste_button: Button
var first_frame: Texture2D
var target_picker: OptionButton

@export var roast_stage: Dictionary
const GRIP := [
	[Vector2(23,75),Vector2(14,71),Vector2(24,65)],
	[Vector2(57,75),Vector2(66,71),Vector2(56,65)],
	[Vector2(54,72),Vector2(58,66),Vector2(54,64)],
	[Vector2(29,80),Vector2(26,86),Vector2(34,70)]]
const MOUTHS := [Vector2(27,62),Vector2(53,62),Vector2(48,62),Vector2(40,65)]
var feet:=Vector2.ZERO
var cook_dir:=0
var core:=CORE
var rest:=REST
var burn_age:=0.0

func _grip(pose: int) -> Vector2:
	return feet-Vector2(40,96)+Vector2(GRIP[cook_dir][pose])


func _prepare_roast() -> void:
	core=CORE
	rest=REST
	burn_age=0
	if roast_stage.is_empty(): return
	var player:=get_tree().get_first_node_in_group("player") as Node2D
	core=roast_stage.core
	feet=(player.global_position if player!=null else (spots[0]+Vector2(.5,.5))*48.0)-Vector2(roast_stage.origin)
	var offset:=core-feet+Vector2(0,8)
	if absf(offset.x)>.85*absf(offset.y):cook_dir=0 if offset.x<0 else 1
	else:cook_dir=2 if offset.y<0 else 3
	var radii:=Vector2(10,11)*float(roast_stage.unit)
	var to_hand:=(_grip(0)-Vector2(0,25)-core)/radii
	rest=core+to_hand.normalized()*maxf(3.10,to_hand.length())*radii


func _edge_point() -> Vector2:
	if roast_stage.is_empty():return Vector2(314,177)
	var a:float=( _grip(1)-core).angle()-.23
	return core+Vector2(cos(a)*10,sin(a)*11)*float(roast_stage.unit)*1.10


func _camera_pose() -> Transform2D:
	if roast_stage.is_empty():return Transform2D.IDENTITY
	var u:=smoothstep(0,.72,roast_time)
	var scale_:=lerpf(.5,1.0,u)
	var centre:=feet.lerp(FRAME*.5,u)
	return Transform2D(0,Vector2.ONE*scale_,0,FRAME*.5-centre*scale_)


func _aim_screen(point: Vector2) -> void:
	_aim(_camera_pose().affine_inverse()*_virtual(point))


func _set_target(point: Vector2) -> void:
	if roast_stage.is_empty():
		destination=point.clamp(Vector2(155,117),Vector2(460,269))
		return
	var grip:=_grip(1)
	destination=grip+(point-grip).limit_length(maxf(72,grip.distance_to(core)+22))


func _edible() -> bool:
	return sweet=="charred" or (sweet=="fresh" and heat>.2)


func _taste_label() -> String:
	match sweet:
		"shriveling": return "正在烧尽"
		"empty": return "再串一颗"
		"burning": return "吹灭"
	return "吃掉" if _edible() else "还没烤熟"


func _draw_pose(pose: int, fingers: bool=false) -> void:
	var row:=pose+3 if fingers else pose
	surface.draw_texture_rect_region(visual.poses,Rect2(feet.round()-Vector2(40,96),Vector2(80,96)),Rect2(cook_dir*80,row*96,80,96))


func _draw_room_roast() -> void:
	var camera:=_camera_pose()
	var factor:=_screen_scale()
	var offset:=(surface.size-FRAME*factor)*.5
	surface.draw_set_transform(offset+camera.origin*factor,0,camera.get_scale()*factor)
	if roast_time<.73 and first_frame!=null:
		surface.draw_texture_rect(first_frame,Rect2(feet-FRAME,FRAME*2),false)
	surface.draw_texture(roast_stage.plate,Vector2.ZERO)
	var t:=clampf(action_time/_action_length(),0,1) if action!="" else 0.0
	var lift:=sin(PI*t) if action=="bite" else (.65*sin(PI*t) if action=="blow" else 0.0)
	var pose:=2 if lift>.25 else (1 if held or tip.distance_to(rest)>10 else 0)
	var placed:=false
	for item:Dictionary in roast_stage.layers:
		if not placed and feet.y<item.depth:
			_draw_pose(pose)
			placed=true
		if item.id!=roast_stage.fire or not roast_stage.live:
			surface.draw_texture(item.texture,item.position)
		if item.id==roast_stage.fire:
			var target:=Rect2(roast_stage.tile, Vector2.ONE*48*float(roast_stage.unit))
			if roast_stage.live:surface.draw_texture_rect_region(visual.embers,target,Rect2(0,0,48,48))
			surface.draw_texture_rect_region(visual.embers,target,Rect2((1+floori(roast_time*8)%6)*48,0,48,48))
	if not placed:_draw_pose(pose)
	var hand:=_grip(pose)
	var mouth:=feet-Vector2(40,96)+Vector2(MOUTHS[cook_dir])
	var pos:=(tip.lerp(mouth,lift)+Vector2(0,sin(t*PI)*10 if action=="replace" else 0.0)).round()
	var end:=(hand+pos.direction_to(hand)*7).round()
	surface.draw_line(pos+Vector2(.5,.5),end+Vector2(.5,.5),Color("705441"),2.5,true)
	surface.draw_line(pos+Vector2(.5,.5),end+Vector2(.5,.5),Color("c8a079"),1,true)
	_draw_pose(pose,true)
	var shrink:=clampf((burn_age-5)/2,0,1) if sweet=="shriveling" else 0.0
	if (sweet!="empty" and not (action=="bite" and t>.72)) or (action=="replace" and t>.48):
		var col:=4 if sweet!="fresh" or heat>=1 else (3 if heat>.82 else (2 if heat>=.50 else (1 if heat>.20 else 0)))
		if action=="replace":col=0
		if action=="bite" and t>.45:col=5
		var size_:=maxf(1,roundf(16*(1-shrink)))
		surface.draw_texture_rect_region(visual.sugar,Rect2(pos-Vector2.ONE*floorf(size_/2),Vector2.ONE*size_),Rect2(col*16,0,16,16))
		if (sweet=="burning" and (action!="blow" or t<.3)) or (sweet=="shriveling" and shrink<.5):
			var cel:=1+floori(roast_time*10)%6
			surface.draw_texture_rect_region(visual.embers,Rect2(pos-Vector2(8,17),Vector2(16,19)),Rect2(cel*48+11,8,26,31))
	if action=="blow" or sweet=="shriveling":
		for i in 4:
			var u:=fmod(roast_time*.95+i*.24,1)
			surface.draw_rect(Rect2(pos+Vector2(roundf(sin(u*5+i)*3)-1,-6-roundf(u*18)),Vector2(2,2)),Color(.79,.78,.72,(1-u)*.62))
	if action=="bite" and t>.46 and t<.86:
		var u:=(t-.46)*2
		for i in 3:surface.draw_rect(Rect2((mouth+Vector2(i-1+u*i,u*u*9+i)).round(),Vector2.ONE),Color("d4a67b"))


func _cue(name_: String) -> void:
	if not cues.has(name_):
		var duration: float = {"blow":.38,"bite":.14,"replace":.09,"toast":.14,"ignite":.22}.get(name_,.15)
		var rate_ := 16000
		var bytes := PackedByteArray()
		var n:=ceili(duration*rate_)
		bytes.resize(n*2)
		var rng:=RandomNumberGenerator.new()
		rng.seed=16927
		var filtered:=0.0
		for i in n:
			var u:=float(i)/n
			var noise:=rng.randf_range(-1,1)
			filtered+=(noise-filtered)*.13
			var wave:=noise*.03
			match name_:
				"bite": wave=noise*.095*pow(cos(u*9),6)
				"blow": wave=filtered*.4
				"replace": wave=.08*sin(TAU*190*i/rate_)*exp(-u*9)
				"ignite": wave=noise*.07
			bytes.encode_s16(i*2,roundi(32767*wave*minf(1,u*18)*pow(1-u,2)))
		var clip:=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate=rate_
		clip.data=bytes
		cues[name_]=clip
	cue_player.stream=cues[name_]
	cue_player.play()

func _aim(point: Vector2) -> void:
	if action!="" or sweet in ["empty","shriveling"]: return
	held=true
	_set_target(point)

func _release() -> void:
	held=false
	destination=rest

func _roast_tick(dt: float) -> void:
	roast_time+=dt
	if action!="":
		action_time+=dt
		if action_time>=_action_length():
			match action:
				"blow": sweet="charred"; notice="火苗熄了"
				"bite": sweet="empty"; notice="吃完了"
				"replace": sweet="fresh"; heat=0; burn_age=0; notice=""
			action=""
			action_time=0
	if not held and action=="" and sweet not in ["empty","shriveling"]:
		var move:=Input.get_vector("move_left","move_right","move_up","move_down")
		if move!=Vector2.ZERO:_set_target(destination+move*Vector2(100,95)*dt)
	tip=tip.lerp(destination,1-exp(-dt*(19 if held else 13)))
	if action!="":return
	if sweet in ["burning","shriveling"]:
		burn_age+=dt
		if burn_age>=7:
			sweet="empty"
			_release()
			notice="糖烧尽了"
		elif burn_age>=5:sweet="shriveling"
		return
	if sweet not in ["fresh","charred"]:return
	var radii:=Vector2(22,24) if roast_stage.is_empty() else Vector2(10,11)*float(roast_stage.unit)
	var distance:=((tip-core)/radii).length()
	var heating:=40*exp(-.52*distance*distance) if distance<3 else 0.0
	heat=clampf(heat+heating*dt/300,0,1)
	if heating>25:
		heat=1
		burn_age=0
		sweet="burning"
		_cue("ignite")
	elif heating>9 and roast_time-last_sizzle>.8:
		last_sizzle=roast_time
		_cue("toast")


func _action_length() -> float:
	return .84 if action=="blow" else (.65 if action=="replace" else .72)

func _flame(p: Vector2,t: float,size_: float) -> void:
	var colours:=[Color("d75832"),Color("fc9342"),Color("ffdc85")]
	for layer_i in 3:
		var w:int=[13,10,6][layer_i]
		var h:float=[24,17,10][layer_i]
		for i in range(-w,w,2):
			var u:=float(i)/w
			var body:=sqrt(maxf(0,1-u*u))
			var tongues:=.34+.60*pow(.5+.5*sin(u*8+t*7+layer_i*.45),2)
			var top:=maxf(2,roundf(h*body*tongues*size_))
			surface.draw_rect(Rect2(roundf(p.x+i*size_),roundf(p.y-top),ceilf(2*size_),top+1),colours[layer_i])


func _draw_roast() -> void:
	if not roast_stage.is_empty():
		_draw_room_roast()
		return
	surface.draw_texture_rect(close_view,Rect2(Vector2.ZERO,FRAME),false)
	_flame(Vector2(288,209),roast_time,1.23)
	for i in 9:
		var u:=fmod(roast_time*.48+i*.137,1)
		surface.draw_rect(Rect2(Vector2(288+sin(i*7+u*5)*(6+u*13),196-u*38).round(),Vector2(2,2)),Color(.98,.76,.48,(1-u)*.8))
	var t:=clampf(action_time/_action_length(),0,1) if action!="" else 0.0
	var lift:=sin(PI*t) if action in ["bite","replace"] else 0.0
	var p:=tip.lerp(Vector2(485,326),lift)
	var hand:=Vector2(491,292)+(p-REST)*Vector2(.19,.15)
	surface.draw_line(p,hand+Vector2(30,16),Color("523c31"),4)
	surface.draw_line(p+Vector2.UP,hand+Vector2(30,15),Color("b3875a"),2)
	surface.draw_colored_polygon(PackedVector2Array([hand+Vector2(7,24),hand+Vector2(26,6),hand+Vector2(52,21),Vector2(590,346),Vector2(505,346)]),Color("435e5b"))
	if visual.has("parts"):
		surface.draw_texture_rect_region(visual.parts,Rect2(hand+Vector2(14,7)-Vector2(34,34),Vector2(68,68)),Rect2(0,48,48,48))
	if (sweet!="empty" and not (action=="bite" and t>.7)) or (action=="replace" and t>.45):
		var col:=4 if sweet in ["burning","charred","shriveling"] or heat>=1 else (3 if heat>.82 else (2 if heat>=.50 else (1 if heat>.20 else 0)))
		if action=="bite" and t>.45:col=5
		if action=="replace":col=0
		var size_:Vector2=Vector2.ONE*(35+(23*lift if action=="bite" else 0))*(1+.07*minf(heat,1))
		if sweet=="shriveling":size_*=clampf(1.0-(burn_age-5)/2,0,1)
		if visual.has("parts"):surface.draw_texture_rect_region(visual.parts,Rect2(p-size_*.5,size_),Rect2(col*48,0,48,48))
		else:surface.draw_rect(Rect2(p-Vector2(9,10),Vector2(18,18)),Color("f2d4a3"))
		if (sweet=="burning" and (action!="blow" or t<.48)) or (sweet=="shriveling" and burn_age<6):_flame(p+Vector2(0,-8),roast_time*1.4,.62)
	if action=="blow":
		for i in 7:
			var u:=fmod(t+i*.1,1)
			var a:=p+Vector2(63-90*u,-3-i*2)
			surface.draw_line(a,a+Vector2(-16,-4),Color(.85,.87,.81,sin(PI*u)*.7),1)
	if action=="bite" and t>.46:
		for i in 5:
			surface.draw_rect(Rect2(482+i*3-(t-.46)*30,293+pow((t-.46)*2,2)*20+i%3,2,2),Color("d9aa78"))

func _camera_tick(dt: float) -> void:
	var k:=1-exp(-dt*6)
	if travelling:
		yaw=lerp_angle(yaw,cam_goal.x,k)
		pitch=lerpf(pitch,cam_goal.y,k)
		zoom=exp(lerpf(log(zoom),log(cam_goal.z),k))
		if absf(pitch-cam_goal.y)+absf(log(zoom/cam_goal.z))+absf(sin(yaw-cam_goal.x))<.001:travelling=false
	var loc:=_positions(seconds) if follow!="" else {}
	anchor=anchor.lerp(loc.get(follow,Vector3.ZERO),k)


func _sky(gtime: float) -> void:
	var fly:=smoothstep(.45,.96,gtime)
	for s in stars:
		var factor:=1+fly*(.06+s.z*.32)
		var xy:=Vector2(fposmod(288+(s.x-288)*factor-yaw*s.z*12,576),fposmod(162+(s.y-162)*factor-pitch*s.z*8,324)).floor()
		var tail:=sin(PI*(gtime-.51)/.43)*s.z*9 if gtime>.51 and gtime<.94 else 0.0
		if tail>1:surface.draw_line(xy,xy+(Vector2(s.x,s.y)-FRAME*.5)*tail/200,Color("92acb1"))
		else:surface.draw_rect(Rect2(xy,Vector2(2 if s.z>.94 else 1,1)),Color("9aadae") if s.z>.72 else Color("546b74"))


func _ready() -> void:
	layer = 12
	add_child(surface)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	surface.draw.connect(_draw_scene)
	add_child(panel)
	panel.position = Vector2(16,12)
	panel.add_child(hint)
	panel.add_child(buttons)
	panel.add_child(stations)
	hint.add_theme_constant_override("outline_size", 5)
	add_child(sound)
	add_child(cue_player)
	sound.volume_db = -5.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 176538
	for i in 220:
		stars.append(Vector3(rng.randf()*FRAME.x,rng.randf()*FRAME.y,rng.randf()))
	_controls()


func _near() -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	return player != null and spots.has((player.global_position/48.0).floor())


func _button(row: HBoxContainer, title: String, action: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(action)
	row.add_child(b)


func _controls() -> void:
	for row in [buttons, stations]:
		for child in row.get_children():
			row.remove_child(child)
			child.queue_free()
	match state:
		"menu":
			_button(buttons,"烤棉花糖",_enter.bind("roast"))
			_button(buttons,"看看星空",_enter.bind("rise"))
		"roast":
			hand_button=Button.new()
			hand_button.text="按住慢烤"
			hand_button.button_down.connect(func(): _aim(_edge_point()))
			hand_button.button_up.connect(_release)
			buttons.add_child(hand_button)
			taste_button=Button.new()
			taste_button.text="吃掉"
			taste_button.pressed.connect(_taste)
			buttons.add_child(taste_button)
		"rise","sky":
			target_picker=OptionButton.new()
			stations.add_child(target_picker)
			target_picker.add_item("选择观测目标")
			for b: Dictionary in bodies:
				if b.row<0: continue
				target_picker.add_item(str(b.name)+(" ♫" if b.track!="" else ""))
				target_picker.set_item_metadata(target_picker.item_count-1,b.id)
				if selected==b.id:target_picker.select(target_picker.item_count-1)
			target_picker.item_selected.connect(func(i): if i>0:_tune(target_picker.get_item_metadata(i)))
			for preset in ["自由","俯瞰","侧望","跟随"]:
				_button(stations,preset,_view.bind(preset))
			_button(stations,"靠近",_magnify.bind(1.45))
			_button(stations,"拉远",_magnify.bind(1.0/1.45))
			_button(stations,"切换时速",_time_rate)
			if state=="rise":_button(buttons,"跳过抬头",_finish_rise)
	if state != "room":
		_button(buttons,"返回暖廊",_enter.bind("room"))


func _finish_rise() -> void:
	intro=FLIGHT_TIME
	state="sky"
	_controls()


func _enter(next: String) -> void:
	state = next
	shell.set_controls_locked(self, next!="room")
	dragging = false
	if next == "room":
		_release()
		action=""
		cue_player.stop()
		_stop_music()
		selected = ""
	if next == "roast":
		_prepare_roast()
		held=false
		action=""
		action_time=0
		burn_age=0
		last_sizzle=-2
		roast_time=0
		tip=rest
		destination=rest
		sweet = "fresh"
		heat = 0
		notice = ""
	if next == "menu":
		if DisplayServer.get_name()!="headless":
			var image:=get_viewport().get_texture().get_image()
			if image!=null and not image.is_empty():
				image.resize(576,324,Image.INTERPOLATE_NEAREST)
				first_frame=ImageTexture.create_from_image(image)
	if next=="rise":
		seconds = 0
		intro = 0
		rate = 1
		anchor=Vector3.ZERO
		follow=""
		travelling=false
		yaw=.18
		pitch=.73
		zoom=1
	_controls()
	surface.queue_redraw()


func _stop_music() -> void:
	sound.stop()


func _magnify(factor: float) -> void:
	travelling=false
	zoom = clampf(zoom*factor,.35,35)


func _time_rate() -> void:
	rate = 4 if rate == 1 else (16 if rate == 4 else 1)


func _view(preset: String) -> void:
	follow=""
	cam_goal=Vector3(.18,.73,1)
	match preset:
		"俯瞰": cam_goal=Vector3(0,1.54,zoom)
		"侧望": cam_goal=Vector3(0,.12,zoom)
		"跟随":
			if selected!="":
				follow=selected
				cam_goal=Vector3(yaw,pitch,maxf(zoom,4.8))
	travelling=true


func _colour_name() -> String:
	match sweet:
		"empty": return "烧尽 · 空签" if notice=="糖烧尽了" else "空签"
		"shriveling": return "烧过头了 · 正在缩小"
		"burning": return "着火了"
		"charred": return "焦黑"
	if heat>=1:return "焦黑"
	if heat>.82:return "深金"
	if heat>=.50:return "金黄"
	if heat>.20:return "微黄 · 可以吃了"
	return "雪白 · 还没烤熟"


func _taste() -> void:
	if action!="" or (not _edible() and sweet not in ["empty","burning"]):return
	_release()
	action="blow" if sweet=="burning" else ("replace" if sweet=="empty" else "bite")
	action_time=0
	notice={"blow":"吹灭火苗","replace":"串上新糖","bite":"送到嘴边"}[action]
	_cue(action)


func _tune(id: String) -> void:
	selected = id
	if follow != "": follow = id
	sound.stop()
	for b: Dictionary in bodies:
		if b.id == id:
			notice = str(b.name)+" · "+(str(b.track) if b.track!="" else "观测目标")
			if target_picker and is_instance_valid(target_picker):
				for i in range(1,target_picker.item_count):
					if target_picker.get_item_metadata(i)==id:target_picker.select(i)
			if b.track=="":return
	if not sounds.has(id):
		notice += "（此文件未含录音）"
		return
	sound.stream = sounds[id]
	var synced := id in ["ember","brittle","attlerock","giants","bramble"]
	sound.play(fmod(seconds,sound.stream.get_length()) if synced else 0.0)


func _process(dt: float) -> void:
	if state == "room":
		panel.visible = _near() and not shell.is_busy()
		panel.position = Vector2(14,surface.size.y-47)
		hint.text = "E 与火堆交互"
		return
	panel.position = Vector2(14,12)
	panel.show()
	match state:
		"menu":
			hint.text = "火堆旁"
		"roast":
			_roast_tick(dt)
			taste_button.disabled=action!="" or (not _edible() and sweet not in ["empty","burning"])
			taste_button.text=_taste_label()
			hint.text="按住火边烤，松手收杆　·　"+(_colour_name() if action=="" else notice)
		"rise","sky":
			seconds += dt*rate
			_camera_tick(dt)
			if state=="rise":
				intro += dt
				if intro>=FLIGHT_TIME:_finish_rise()
			yaw += Input.get_axis("move_left","move_right")*dt
			pitch = clampf(pitch+Input.get_axis("move_down","move_up")*dt,-1.54,1.54)
			hint.text = "拖动环顾 · 滚轮缩放 · 点击天体　%d×　%s" % [int(rate),notice if selected!="" else ""]
	surface.queue_redraw()


func _screen_scale() -> float:
	return minf(surface.size.x/FRAME.x,surface.size.y/FRAME.y)


func _virtual(p: Vector2) -> Vector2:
	return (p-(surface.size-FRAME*_screen_scale())*.5)/_screen_scale()


func player_interact(_player: Node2D) -> void:
	if state == "room" and _near() and not shell.is_busy():
		_enter("menu")
	elif state == "roast":
		_taste()


func _input(event: InputEvent) -> void:
	if state=="roast":
		if event is InputEventKey and event.keycode==KEY_SPACE:
			if event.pressed and not event.echo:_aim(_edge_point())
			elif not event.pressed:_release()
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
			if not event.pressed:_release()
			elif not panel.get_global_rect().has_point(event.position):_aim_screen(event.position)
		elif event is InputEventMouseMotion and held and event.button_mask&MOUSE_BUTTON_MASK_LEFT and not panel.get_global_rect().has_point(event.position):
			_aim_screen(event.position)
		elif event is InputEventScreenTouch and not panel.get_global_rect().has_point(event.position):
			if event.pressed:_aim_screen(event.position)
			else:_release()
		elif event is InputEventScreenDrag and held:_aim_screen(event.position)
	if event is InputEventKey and event.pressed and not event.echo:
		if state!="room" and (event.is_action_pressed("ui_cancel") or event.keycode==KEY_Q): _enter("room")
		elif state=="menu" and event.keycode==KEY_1: _enter("roast")
		elif state=="menu" and event.keycode==KEY_2: _enter("rise")
		else: return
		get_viewport().set_input_as_handled()
	if not state in ["sky","rise"]: return
	if event is InputEventMouseButton:
		if panel.get_global_rect().has_point(event.position): return
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:_magnify(1.15)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:_magnify(1.0/1.15)
			MOUSE_BUTTON_LEFT:
				if event.pressed:
					dragging = true
					travel = 0
				else:
					if dragging and travel<6:
						_pick_body(_virtual(event.position))
					dragging=false
	elif event is InputEventMouseMotion and dragging:
		travelling=false

		travel+=event.relative.length()
		yaw+=event.relative.x*.009
		pitch=clampf(pitch+event.relative.y*.009,-1.54,1.54)


func _pick_body(point: Vector2) -> void:
	var nearby: Array[Dictionary] = []
	for hit in targets:
		var distance := point.distance_to(hit.point)
		if distance <= maxf(8, hit.radius):
			nearby.append({"id": hit.id, "distance": distance})
	if nearby.is_empty():
		return
	nearby.sort_custom(func(a, b): return a.distance < b.distance)
	var index := 0
	var now := Time.get_ticks_msec()
	if now - last_pick_time < 1500 and point.distance_to(last_pick_point) < 6:
		for i in nearby.size():
			if nearby[i].id == selected:
				index = (i + 1) % nearby.size()
				break
	last_pick_time = now
	last_pick_point = point
	_tune(nearby[index].id)


func _orbit(b: Dictionary,t: float) -> Vector3:
	if b.has("fixed"):return Vector3(b.fixed[0],b.fixed[1],b.fixed[2])
	if b.period==0:return Vector3.ZERO
	var phase:=fmod(t,b.period)*TAU/float(b.period)
	if b.has("plane"):
		var a:Array=b.plane[0]
		var v:Array=b.plane[1]
		return b.axis*(Vector3(a[0],a[1],a[2])*cos(phase)+Vector3(v[0],v[1],v[2])*sin(phase))
	var m:=fposmod(float(b.m0)+phase+PI,TAU)-PI
	var anomaly:=m
	for i in 10:
		var step:float=(anomaly-b.e*sin(anomaly)-m)/(1.0-b.e*cos(anomaly))
		anomaly-=step
		if absf(step)<1e-10:break
	var pos:=Vector2(b.axis*(cos(anomaly)-b.e),b.sign*b.axis*sqrt(1-b.e*b.e)*sin(anomaly)).rotated(b.arg)
	return Vector3(pos.x,pos.y,0)


func _positions(t: float) -> Dictionary:
	var loc:={}
	for b: Dictionary in bodies:loc[b.id]=_orbit(b,t)+Vector3(loc.get(b.parent,Vector3.ZERO))
	return loc


func _project(p: Vector3, origin: Vector3, scale_: float) -> Vector3:
	var d:=p-origin
	var v:=Vector2(d.x,d.y).rotated(yaw)
	return Vector3(CHART_CENTER.x+v.x*scale_,CHART_CENTER.y+(v.y*sin(pitch)-d.z*cos(pitch))*scale_,v.y*cos(pitch)+d.z*sin(pitch))


func _marker_magnification(_depth: float, _view_scale: float) -> float:
	return 1.0


func _draw_chart(progress: float) -> void:
	var positions:=_positions(seconds)
	var origin:=anchor
	var k:=CHART_SCALE*zoom*(.025+.975*progress)
	var markers: Array[Dictionary] = []
	targets.clear()
	for b: Dictionary in bodies:
		if b.period>0 and (b.parent=="" or zoom>=2.4):
			var line:=PackedVector2Array()
			var line_color := Color("a89878") if b.id == selected else Color("364b56")
			for i in 121:
				var p:=_project(_orbit(b,i*b.period/120.0)+Vector3(positions.get(b.parent,Vector3.ZERO)),origin,k)
				if not p.is_finite():
					if line.size() > 1:
						surface.draw_polyline(line, line_color, 0.7)
					line.clear()
					continue
				line.append(Vector2(p.x,p.y))
			if line.size() > 1:
				surface.draw_polyline(line, line_color, 0.7)
		if b.row<0: continue
		var point:=_project(positions[b.id],origin,k)
		if not point.is_finite(): continue
		var radius:=maxf(11,2000*k) if b.id=="sun" else maxf(b.symbol*.57,b.radius*k)
		radius *= _marker_magnification(point.z, k)
		var hit:={"id":b.id,"point":Vector2(point.x,point.y).round(),"depth":point.z,"radius":maxf(1,roundf(radius*minf(1,progress*2+.08))),"body":b}
		markers.append(hit)
		targets.append(hit)
	markers.sort_custom(func(a,b):return a.depth<b.depth)
	for hit in markers:
		var b:Dictionary=hit.body
		var frame:=posmod(floori(seconds*b.spin/TAU*16),16)
		var r:float=hit.radius
		var box:=Rect2(hit.point-Vector2.ONE*r,Vector2.ONE*r*2)
		surface.draw_texture_rect_region(atlas,box,Rect2(frame*64,b.row*64,64,64))
		if b.id==selected: surface.draw_rect(box.grow(2),Color("e7c984"),false,1)


func _draw_scene() -> void:
	if state in ["room","menu"]: return
	var factor:=_screen_scale()
	surface.draw_rect(Rect2(Vector2.ZERO,surface.size),Color("0c1924"))
	surface.draw_set_transform((surface.size-FRAME*factor)*.5,0,Vector2.ONE*factor)
	if state=="roast":
		_draw_roast()
		return
	var t:=1.0 if state=="sky" else clampf(intro/FLIGHT_TIME,0,1)
	_sky(t)
	var progress:=smoothstep(.57,.99,t)
	if t<.83:
		var a:=smoothstep(.19,.58,t)*(1-smoothstep(.61,.83,t))
		var n:=1+roundi(2*smoothstep(.4,.67,t))
		surface.draw_rect(Rect2(288-n,160,2*n+1,1),Color(1,.90,.7,a))
		surface.draw_rect(Rect2(288,160-n,1,2*n+1),Color(1,.90,.7,a))
	if progress>.004:_draw_chart(progress)
	else:targets.clear()
	if t<.66:
		var lift:=smoothstep(.05,.46,t)*352
		var push:=smoothstep(.38,.655,t)
		var scale_:=1+push*8
		var pivot:=Vector2(288,lift-324+126)
		var base:=(surface.size-FRAME*factor)*.5
		surface.draw_set_transform(base+pivot*(1-scale_)*factor,0,Vector2.ONE*factor*scale_)
		surface.draw_texture_rect(close_view,Rect2(0,roundf(lift),576,324),false)
		_flame(Vector2(288,209+lift),intro,1.23)
		if visual.has("vent"):surface.draw_texture_rect(visual.vent,Rect2(0,roundf(lift)-324,576,326),false)
		surface.draw_set_transform(base,0,Vector2.ONE*factor)
		if t<.105 and first_frame!=null:
			var u:=smoothstep(0,.105,t)
			surface.draw_texture_rect(first_frame,Rect2(-52*u,-28*u,576+104*u,324+56*u),false,Color(1,1,1,1-u))
		var u:=smoothstep(.065,.53,t)
		if t>.05:
			var point:=Vector2(288+35*sin(PI*u),195-77*u)
			for i in 5:surface.draw_rect(Rect2((point+Vector2(-i*.9,i*2)).round(),Vector2(2,2)),Color(1,.80,.59,(1-i*.18)*(1-push)))
	surface.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
