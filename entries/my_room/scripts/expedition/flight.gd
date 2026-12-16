extends CanvasLayer
## A single continuous round trip. The house and its walking player stay alive.
const FlightPath := preload("res://entries/my_room/scripts/expedition/course.gd")
const Panorama := preload("res://entries/my_room/scripts/expedition/firmament.gd")
const Dash := preload("res://entries/my_room/scripts/expedition/dashboard.gd")
const ASCEND := 3.38
const DESCEND := 2.20
const FRAME := Vector2(576,324)

var deck: Node2D
var course := FlightPath.new()
var firmament := Panorama.new()
var instruments := Dash.new()
var view := Node2D.new()
var plate := Label.new()
var detail := Label.new()
var prompt := Label.new()
var reminder := Label.new()
var echo := Label.new()
var haze := ColorRect.new()
var state := "ground"
var time := 0.0
var heard := 0.0
var locked := false
var notice := 0.0
var chart: Node
var field := FRAME
var unit := 1.0
var recalled := false
var _launch_from := Vector2.ZERO
var _knob := 0.0
var _thrust := 0.0
var _return_light := 0.0


func _ready() -> void:
	deck = get_parent()
	chart = deck.chart
	layer = 13
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(view)
	view.add_child(firmament)
	view.add_child(instruments)
	instruments.z_index = 20
	firmament.route = course
	instruments.course = course
	for item in [plate,detail,prompt,reminder,echo]:
		add_child(item)
		item.z_index = 23
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		item.add_theme_constant_override("outline_size",3)
		item.add_theme_color_override("font_outline_color",Color("0d1221"))
		# A Label is sized in native window pixels to preserve Chinese strokes.
		item.add_theme_color_override("font_color",Color("fff0cc"))
	var caption := StyleBoxFlat.new()
	caption.bg_color = Color("0f1521e3")
	caption.corner_radius_top_left = 4
	caption.corner_radius_top_right = 4
	caption.corner_radius_bottom_left = 4
	caption.corner_radius_bottom_right = 4
	reminder.add_theme_stylebox_override("normal",caption)
	detail.add_theme_color_override("font_color",Color("90dacc"))
	echo.add_theme_color_override("font_color",Color("a6ffe0"))
	add_child(haze)
	haze.z_index = 30
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	haze.hide()
	get_viewport().size_changed.connect(_resize)
	_resize()
	_cockpit(false)
	hide()
	set_process(false)
	set_process_input(false)


func _label(node: Label, center: Vector2, size: Vector2, height: float) -> void:
	node.add_theme_font_size_override("font_size",maxi(11,roundi(unit*height)))
	node.size = (size*unit).round()
	node.position = (view.position+center*unit-node.size*0.5).round()


func _resize() -> void:
	var window := get_viewport().get_visible_rect().size
	unit = minf(window.x/FRAME.x,window.y/FRAME.y)
	if unit<=0.0:
		return
	view.scale = Vector2.ONE*unit
	view.position = ((window-FRAME*unit)*0.5).round()
	field = (window/unit).ceil()
	firmament.resize(field)
	instruments.field = field
	var margin := (field.y-FRAME.y)*0.5
	_label(plate,Vector2(271,260+margin),Vector2(126,17),11)
	_label(detail,Vector2(271,277+margin),Vector2(126,16),8)
	_label(prompt,Vector2(288,310+margin),Vector2(540,22),9)
	_label(echo,Vector2(288,29-margin),Vector2(440,27),10)
	_label(reminder,Vector2(288,308+margin),Vector2(155,21),9)


func _cockpit(active: bool) -> void:
	for node in [view,plate,detail,prompt,echo]:
		node.visible = active
	reminder.visible = not active


func start() -> void:
	if state!="ground" or GameShell.is_busy() or deck.seated or chart.state!="room":
		return
	state = "launch"
	time = 0.0
	_launch_from = deck.visitor.global_position
	_thrust = 0.0
	_knob = 0.0
	notice = 0.0
	heard = 0.0
	locked = false
	recalled = false
	GameShell.set_controls_locked(self,true)
	if deck.hud:
		deck.hud.clear_message()
	deck.ground.guiding = false
	deck.pose(true)
	deck.foley.cue("latch")
	reminder.text = "引力束接驳　·　Esc  取消"
	_cockpit(false)
	show()
	set_process_input(true)
	set_process(true)
	_takeoff(0)


func _flash(amount: float) -> void:
	haze.visible = amount>0.0
	haze.color = Color(0.78,0.93,1.0,amount)


func _deck_path(t: float) -> Vector2:
	# Clear the two skids before travelling north. The same path in reverse
	# returns to the actual spot from which the player entered.
	if _launch_from.x>=-155 and _launch_from.x<=-109:
		return _launch_from.lerp(deck.PAD,t)
	var turn := Vector2(deck.PAD.x,maxf(691.0,_launch_from.y-12.0))
	var divide := _launch_from.distance_to(turn)/(_launch_from.distance_to(turn)+turn.distance_to(deck.PAD))
	if t<divide:
		return _launch_from.lerp(turn,t/divide)
	return turn.lerp(deck.PAD,(t-divide)/(1.0-divide))


func _takeoff(dt: float) -> void:
	var top := Vector2(deck.PAD.x,deck.HIDE_Y)
	if time<0.53:
		var t := smoothstep(0.0,0.53,time)
		deck.walk_to(_deck_path(t),dt,1.0)
	else:
		var height := smoothstep(0.53,1.18,time)
		deck.enter_lift(deck.PAD.lerp(top,height),dt,true)
	if time>=0.45 and time-dt<0.45:
		deck.foley.cue("hoist")
	var beam := (0.92+smoothstep(0.21,0.56,time)*0.29)*(1.0-smoothstep(1.05,1.24,time))
	deck.at_field(beam)
	if time>=1.24:
		reminder.text = "点火　·　Esc  取消"
	_thrust = smoothstep(1.26,1.79,time)
	var elapsed := maxf(0.0,time-1.57)
	var lift := 72.0*elapsed*elapsed+19.0*elapsed*elapsed*elapsed
	var stroke := 3.6*smoothstep(1.22,1.50,time)-5.4*smoothstep(1.50,1.86,time)
	deck.takeoff(lift,_thrust,smoothstep(0.0,1.02,time),stroke)
	deck.foley.drive(_thrust,0.66+_thrust*0.70,dt)
	_flash(smoothstep(2.52,ASCEND-0.14,time))
	if time>=ASCEND:
		state = "orbit"
		time = 0.0
		course.start(chart)
		var first := FlightPath.BANDS.find(deck.cabin.destination)
		if first>0:
			course.select(first)
		_cockpit(true)
		_space(0.0)


func _space(dt: float) -> void:
	course.tick(dt)
	var exhaust := 1.0-smoothstep(0.0,1.48,time)
	instruments.age = course.age
	_knob = lerpf(_knob,course.bank*-2.9 + 0.068*sin(course.age*2.3),minf(1,dt*8))
	instruments.roll = _knob
	deck.foley.drive(maxf(exhaust,0.05+absf(course.push)*0.22+course.speed/52000.0),0.8+course.speed/17000.0,dt)
	_receive(dt)
	notice = maxf(0.0,notice-dt)
	instruments.pulse = minf(1.0,notice)
	instruments.tuned = locked
	instruments.queue_redraw()
	firmament.refresh(exhaust)
	var status := "环绕" if course.orbit else ("巡航" if course.cruise else "制动" if course.speed>0.1 else "悬停")
	plate.text = course.title()+"   ·   "+status
	detail.text = "%.1f km    %d m/s" % [course.distance*0.001,roundi(course.speed)]
	if course.orbit:
		detail.text = "%.1f km  ·  %s" % [course.distance*0.001, "信号清晰" if locked else "正在收听"]
	prompt.text = "A / D  换航向　　 W  巡航　　 S  制动　　 Q  返航"
	if course.orbit:
		prompt.text = "A / D  换目标　　 Q  返回营地"
	echo.text = ""
	if notice>0.0 and recalled:
		echo.text = "琴声录下来了。带回去，给火边的人听。"
	elif course.signal_strength>0.41:
		echo.text = ("♫   " if locked else "⋯   ")+course.melody()
	elif course.turn_time>0.0:
		echo.text = "正在转向　"+course.title()
	elif not course.cruise:
		echo.text = "推进器关闭" if course.speed<=0.1 else "正在减速"
	elif time<3.1:
		echo.text = "穿出大气层了　·　正在搜索旅行者信号"
	_flash(1.0-smoothstep(0.0,0.77,time))


func _receive(dt: float) -> void:
	if course.signal_strength<=0.41:
		if chart.music_id==course.station:
			chart._stop_music()
		heard = 0.0
		locked = false
		notice = 0.0
		return
	if locked:
		return
	if chart.music_id!=course.station:
		chart._change_music(course.station)
	var audio := chart.music_players.get(course.station) as AudioStreamPlayer
	if not is_instance_valid(audio) or not audio.playing or audio.stream_paused:
		heard = 0.0
		return
	heard += dt
	if heard>=chart.LOCK_TIME:
		locked = true
		recalled = course.station=="brittle" and not deck.received
		deck._heard(course.station)
		deck.foley.cue("reply")
		notice = 2.8


func _change_course(direction: int) -> void:
	chart._stop_music()
	deck.foley.cue("tuner")
	heard = 0.0
	notice = 0.0
	locked = false
	recalled = false
	course.select(direction)


func _return() -> void:
	_return_light = haze.color.a if haze.visible else 0.0
	state = "return"
	time = 0.0
	chart._stop_music()
	deck.foley.cue("latch")
	echo.text = "返航　·　木炉星"
	prompt.text = "Esc  回到发射台"


func _land(dt: float) -> void:
	if time<0.41:
		_flash(lerpf(_return_light,1.0,smoothstep(0.0,0.40,time)))
		return
	_cockpit(false)
	reminder.text = "着陆　·　Esc  回到发射台"
	_flash(1.0-smoothstep(0.45,0.94,time))
	var lift := 210.0*pow(1.0-smoothstep(0.22,1.21,time),1.64)
	var engine := 0.65*(1.0-smoothstep(0.86,1.27,time))
	var stroke := -1.8+6.3*smoothstep(0.94,1.16,time)-4.5*smoothstep(1.16,1.43,time)
	deck.takeoff(lift,engine,1.0-smoothstep(1.16,DESCEND,time),stroke)
	if time>=1.29 and time-dt<1.29:
		deck.foley.cue("lower")
	deck.at_field(smoothstep(1.29,1.50,time))
	deck.foley.drive(engine,0.87+engine*0.3,dt)
	if time<1.84:
		var top := Vector2(deck.PAD.x,deck.HIDE_Y)
		deck.enter_lift(top.lerp(deck.PAD,smoothstep(1.37,1.84,time)),dt,false)
	else:
		var t := smoothstep(1.84,DESCEND,time)
		deck.walk_to(_deck_path(1.0-t),dt,1.0)
	if time>=DESCEND:
		finish()


func _process(dt: float) -> void:
	time += dt
	match state:
		"launch": _takeoff(dt)
		"orbit": _space(dt)
		"return": _land(dt)


func _input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo:
		return
	var key := (event as InputEventKey).keycode
	if key==KEY_ESCAPE or (key==KEY_Q and state!="orbit"):
		finish()
	elif state=="orbit":
		match key:
			KEY_Q: _return()
			KEY_A,KEY_LEFT: _change_course(-1)
			KEY_D,KEY_RIGHT: _change_course(1)
			KEY_S,KEY_DOWN:
				if not course.orbit:
					course.set_throttle(false)
					deck.foley.cue("latch")
			KEY_W,KEY_UP:
				if not course.orbit:
					course.set_throttle(true)
					deck.foley.cue("latch")
	get_viewport().set_input_as_handled()


func finish() -> void:
	if state=="ground":
		return
	chart._stop_music()
	deck.foley.stop()
	deck.at_field(0.92)
	deck.takeoff(0,0)
	deck.pose(false)
	state = "ground"
	deck._frame()
	deck.camera.force_update_scroll()
	deck.foley.cue("latch")
	GameShell.set_controls_locked(self,false)
	_flash(0.0)
	_cockpit(false)
	hide()
	set_process(false)
	set_process_input(false)


func _exit_tree() -> void:
	if state!="ground":
		var shell := get_node_or_null("/root/GameShell")
		if shell:
			shell.set_controls_locked(self,false)
