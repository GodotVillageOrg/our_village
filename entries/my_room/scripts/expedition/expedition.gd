extends Node2D
## Attached to manual_1f. This shares the house camera, player and navigation layer.
const HOME := Vector2(-136,644)
const PAD := Vector2(-136,650)
const HIDE_Y := 580.0
var _dish_at_launch := 0.0
var _dish_phase := 0.0
var _dock_zoom := Vector2.ONE
const VIEW := Vector2(928,522)
const ORIGIN := Vector2(128,608)
const CAMP := "../房间/月夜营地/"
@onready var cabin = get_node(CAMP+"林间营地")
@onready var chart = get_node(CAMP+"观星区/信号镜/Stargazing")
@onready var logbook: InteractiveComponent = get_node(CAMP+"观星区/日志终端/查看日志")
@onready var board: InteractiveComponent = $"登船"
@onready var seat: InteractiveComponent = $"听风"
@onready var suit: InteractiveComponent = $"试音"
@onready var craft = $"探险船"
@onready var ground := $"地灯"
@onready var air := $"火星与电波"

const LogFace := preload("res://entries/my_room/scripts/expedition/log_face.gd")
const Chorus := preload("res://entries/my_room/scripts/expedition/voices.gd")
const Helmet := preload("res://entries/my_room/scripts/expedition/helmet.gd")
const Cabin := preload("res://entries/my_room/scripts/expedition/flight.gd")
const Sound := preload("res://entries/my_room/scripts/expedition/foley.gd")
var flight := Cabin.new()
var foley := Sound.new()
var double := Sprite2D.new()
var animator := SheetAnimator.new()
var _old_sprite_visible := true
var _camera_offset := Vector2.ZERO
var visitor: VillagePlayer
var camera: Camera2D
var time := 0.0
var framing := false
var exposure := false
var received := false
var seated := false
var helmet := false
var _body_tint := Color.WHITE
@onready var locker = $"舱外服/服装"
var visor := Helmet.new()
var duet := AudioStreamPlayer.new()
var voices := Chorus.new()
var sources := {}
var _chair_time := 0.0
var _duet_fade: Tween
var _last_recorded := false
var faceplate: Node2D
var _log_preview := 0.0
var _note_text := ""
var _note_near: InteractiveComponent
var _note_origin := Vector2.ZERO
var hud: Node
const RECORD := &"my_room_signalscope_d48"


func _ready() -> void:
	hud = get_node_or_null("../Wing/Feedback")
	# Clear berth at (-170,624)..(-94,672). The shared nav cell below
	# the hull connects to the bridge. No additional portal or map.
	var nav := get_node_or_null("../NavLayer") as TileMapLayer
	if nav != null:
		nav.set_cell(Vector2i(-3,13),0,Vector2i.ZERO)
	# Upward and downward reach both need to work at the pickup point.
	var target := board.get_node("CollisionShape2D") as CollisionShape2D
	var reach := RectangleShape2D.new()
	reach.size = Vector2(68,164)
	target.position.y = -35
	target.shape = reach
	cabin.attach(self)
	chart.station_received.connect(_heard)
	add_child(foley)
	flight.name = "舷窗"
	add_child(flight)
	board.interacted.connect(func(_player): flight.start())
	seat.interacted.connect(_rest)
	suit.interacted.connect(_wear)
	logbook.interacted.connect(_replay)
	add_child(duet)
	add_child(voices)
	duet.stream = chart.sounds.attlerock
	set_process_input(false)
	double.z_index = 2
	double.hframes = CharacterSheet.SHEET_COLS
	double.vframes = CharacterSheet.SHEET_ROWS
	double.offset = Vector2(0,-48)
	double.hide()
	add_child(double)
	sources = get_tree().get_meta(RECORD,{}).duplicate()
	received = sources.has("brittle")
	_sync_log()


func _heard(id: String) -> void:
	if id not in chart.TRAVELERS or sources.has(id):
		return
	sources[id] = true
	get_tree().set_meta(RECORD,sources.duplicate())
	if id!="brittle":
		return
	received = true
	_last_recorded = true
	_sync_log()


func _sync_log() -> void:
	if received:
		logbook.set_meta("wing_label","翻阅日志与新录音")
		seat.set_meta("wing_label","坐下听两处篝火")
		logbook.say_text += "\n\n我的收听记录　碎空星的班卓琴还在响。去摇椅那边，能听见有人和着它吹口哨。"


func _label(spot: InteractiveComponent, title: String) -> void:
	spot.prompt_text = ""
	spot.set_meta("wing_label",title)
	spot.set_meta("wing_room",name)
	spot.get_node("Prompt").hide()


func configure_player(who: VillagePlayer) -> void:
	visitor = who
	_body_tint = who.get_node("Sprite").self_modulate
	visor.name = "旅行头盔"
	visitor.get_node("Sprite").add_child(visor)
	visor.hide()
	hud = get_node_or_null("../Wing/Feedback")
	if hud:
		_label(get_node("../住户/InteractiveComponent"),"和泉水叮咚聊聊")
		_label(get_node(CAMP+"篝火区/火塘/篝火/InteractiveComponent"),"烤棉花糖")
	else:
		for spot in [board,suit,seat,logbook,chart.scope,cabin.crank,cabin.lamp_switch]:
			spot.prompt_text = "按 E "+spot.get_meta("wing_label")
			spot.get_node("Prompt").text = spot.prompt_text
	camera = who.get_node("Camera2D")
	_frame()
	camera.force_update_scroll()


func _frame() -> void:
	if not is_instance_valid(camera) or chart.state!="room" or not camera.enabled:
		return
	var pos := visitor.global_position
	# The northern guild has its own camera. Restoring the normal follow pose
	# when the blend reaches zero leaves it entirely in control thereafter.
	var blend := (1.0-smoothstep(350.0,682.0,pos.x))*smoothstep(319.0,607.0,pos.y)
	if blend<=0.0 and not framing:
		return
	framing = blend>0.0
	var window := get_viewport_rect().size
	var near := 1.0-smoothstep(-72.0,190.0,pos.x)
	var look := ORIGIN.lerp(Vector2(-50,594),near)
	var field := VIEW.lerp(Vector2(716,516),near)
	var inside := smoothstep(243.0,390.0,pos.x)*(1.0-smoothstep(490.0,640.0,pos.x))
	look = look.lerp(Vector2(290,601),inside)
	field = field.lerp(Vector2(735,478),inside)
	var base := clampf(minf(window.x/736.0,window.y/448.0),1.0,3.0)
	var zoom := minf(window.x/field.x,window.y/field.y)
	camera.zoom = Vector2.ONE*lerpf(base,zoom,blend)
	camera.limit_left = roundi(lerpf(-36.0,-444.0,blend))
	camera.position = (look-pos)*blend


func _physics_process(_dt: float) -> void:
	if not exposure and flight.state=="ground" and not seated:
		_frame()


func _process(dt: float) -> void:
	if not is_instance_valid(visitor):
		return
	_refresh_gear()
	var air_level := 0.42 if helmet else 1.0
	if seated:
		air_level = 0.27
	if chart.state!="room" or flight.state!="ground":
		air_level = 0.0
	foley.environment(visitor.global_position,air_level,dt)
	if hud and not _note_text.is_empty():
		if hud.hint.text!=_note_text:
			_note_text = ""
		elif GameShell.is_busy() or visitor.global_position.distance_to(_note_origin)>72.0 or (visitor.talk_target and visitor.talk_target!=_note_near):
			hud.clear_message()
			_note_text = ""
	if seated:
		_listen(dt)
	if _log_preview>0.0:
		_log_preview -= dt
		if not GameShell.is_dialogue_open() or _log_preview<=0.0:
			_log_preview = 0.0
			if chart.state=="room" and flight.state=="ground" and not seated:
				chart._stop_music()
	if _last_recorded and not GameShell.is_busy():
		_last_recorded = false
		_note("班卓琴声收进了日志。去摇椅边听听吧。",3.1)
	if visitor.global_position.y<80 or visitor.global_position.x>1120:
		if air.gaze>0.0 or cabin.get_node("远天").visible:
			cabin.leave_view()
			air.gaze=0.0
			air.queue_redraw()
		return
	var feet := visitor.global_position
	locker.update_rack(helmet, visitor.talk_target==suit and not GameShell.is_busy(),feet)
	time += dt
	var walking := flight.state=="ground" and not seated
	var feet_on_deck := feet if walking else double.position
	ground.feet = feet_on_deck
	ground.draw_feet = feet.x<0.0 and (walking or (double.visible and not seated))
	air.in_field = ground.draw_feet and absf(feet_on_deck.x-PAD.x)<34.0 and feet_on_deck.y<709
	ground.time = time
	ground.queue_redraw()
	cabin.advance(dt,time,visitor.talk_target)
	air.gaze = (1.0-smoothstep(424.0,589.0,feet.x))*smoothstep(490.0,609.0,feet.y)
	air.halo = 1.0+voices.mix if seated else 0.0
	if flight.state=="ground":
		# Pause the scanner together with the receiver during flight.
		_dish_phase = fposmod(_dish_phase + dt * 0.48, TAU)
		_dish_at_launch = 0.30 * sin(_dish_phase)
		craft.rig(_dish_at_launch,0.0,0.0)
		ground.guiding = visitor.talk_target==board and feet.y>668.0
		at_field(0.70+0.23*(1.0-smoothstep(55.0,136.0,feet.distance_to(PAD))))
	air.time = time
	air.queue_redraw()


func _note(line: String, seconds: float) -> void:
	if hud:
		_note_text = line
		_note_near = visitor.talk_target
		_note_origin = visitor.global_position
		hud.announce(line,seconds)
	else:
		GameShell.say(line)


func _replay(_player: Node2D) -> void:
	if not GameShell.is_dialogue_open():
		return
	var panel := get_tree().root.get_node_or_null("DialogueUI/Panel") as PanelContainer
	if panel and not is_instance_valid(faceplate):
		faceplate = LogFace.new()
		faceplate.reveal(panel,received)
	if received:
		chart._change_music("brittle")
		_log_preview = 8.0


func _wear(_player: Node2D) -> void:
	if GameShell.is_busy():
		return
	_set_helmet(not helmet)
	foley.cue("latch")
	if helmet:
		foley.cue("breath")


func _set_helmet(on: bool) -> void:
	helmet = on
	visor.visible = on
	suit.set_meta("wing_label","挂回舱外服" if on else "穿上舱外服")
	visitor.get_node("Sprite").self_modulate = Color(_body_tint,0.0) if on else _body_tint
	locker.update_rack(on,true,visitor.global_position)


func _refresh_gear() -> void:
	if not helmet or flight.state!="ground":
		return
	var pos := visitor.global_position
	if pos.x>558 or pos.y<497 or seated:
		_set_helmet(false)
		return
	var face: Vector2 = visitor.get_node("TalkArea/CollisionShape2D").position
	var dir := CharacterSheet.DIR_DOWN if face.y>-10 else CharacterSheet.DIR_UP
	if absf(face.x)>0:
		dir = CharacterSheet.DIR_RIGHT if face.x>0 else CharacterSheet.DIR_LEFT
	if dir!=visor.facing:
		visor.facing = dir
		visor.queue_redraw()


func _rest(_player: Node2D) -> void:
	# The same shared chair interaction owns both transitions, even while
	# movement is locked. Never take a second input path for this action.
	if seated:
		_rise()
		return
	if GameShell.is_busy():
		return
	if helmet:
		_set_helmet(false)
	seated = true
	_chair_time = 0.0
	GameShell.set_controls_locked(self,true)
	pose(true)
	animator.play("sit",CharacterSheet.DIR_RIGHT)
	double.position = Vector2(-238,741)
	double.frame = animator.index()
	if _duet_fade and _duet_fade.is_valid():
		_duet_fade.kill()
	duet.stop()
	foley.cue("tuner")
	var phase := fposmod(chart._observation_time(),duet.stream.get_length())
	if received:
		chart._change_music("brittle")
		# Start the two equal-length loops at one explicit sample offset, even
		# when standing up and sitting again during the previous fade.
		chart.sound.play(phase)
		duet.play(phase)
		duet.volume_linear = 0.0
		_duet_fade = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		_duet_fade.tween_property(duet,"volume_linear",0.50,1.4)
	else:
		chart._change_music("attlerock")
		chart.sound.play(phase)
	voices.cue(chart,sources,phase)
	_seat_hint()
	set_process_input(true)


func _seat_hint() -> void:
	if hud:
		var line := "废岩星的口哨  ·  碎空星的班卓琴" if received else "废岩星  ·  远处有个人在吹口哨"
		if not voices.available.is_empty():
			if voices.joined:
				line = voices.names()+"加入了合奏　　空格  收起"
			else:
				line += "　　空格  合奏"
		hud.announce(line+"　　Q  起身",0)


func _listen(dt: float) -> void:
	_chair_time += dt
	animator.advance(dt)
	double.frame = animator.index()
	var sway := sin(_chair_time*1.88)
	double.position = Vector2(-238+roundf(sway),741)
	var chair := get_node(CAMP+"篝火区/摇椅/外观") as Sprite2D
	chair.position.x = -38+roundf(sway)
	camera.offset = _camera_offset+Vector2(-8,-16)*smoothstep(0.0,1.3,_chair_time)


func _rise() -> void:
	if not seated:
		return
	seated = false
	get_node(CAMP+"篝火区/摇椅/外观").position.x = -38
	pose(false)
	if hud:
		hud.clear_sticky()
	chart._stop_music()
	voices.finish()
	if duet.playing:
		if _duet_fade and _duet_fade.is_valid():
			_duet_fade.kill()
		_duet_fade = create_tween()
		_duet_fade.tween_property(duet,"volume_linear",0.0,0.42)
		_duet_fade.tween_callback(duet.stop)
	GameShell.set_controls_locked(self,false)
	set_process_input(false)
	_frame()
	camera.force_update_scroll()


func _input(event: InputEvent) -> void:
	if seated and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_SPACE and not voices.available.is_empty():
			voices.toggle()
			_seat_hint()
		elif event.keycode in [KEY_Q,KEY_ESCAPE] or event.is_action_pressed("move_up") or event.is_action_pressed("move_left") or event.is_action_pressed("move_right") or event.is_action_pressed("move_down"):
			_rise()
		else:
			return
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if is_instance_valid(faceplate):
		faceplate.dismiss()
	var shell := get_node_or_null("/root/GameShell")
	if shell and seated:
		shell.set_controls_locked(self,false)


func pose(active: bool) -> void:
	var body := visitor.get_node("Sprite") as Sprite2D
	if active:
		_old_sprite_visible = body.visible
		_camera_offset = camera.offset
		_dock_zoom = camera.zoom
		double.z_index = 2 if seated else -1
		double.texture = body.texture
		double.position = visitor.global_position
		double.frame = body.frame
		double.modulate = Color.WHITE
		double.show()
		if helmet and not seated:
			visor.reparent(double,false)
			double.self_modulate = Color(1,1,1,0)
		body.hide()
	else:
		camera.offset = _camera_offset
		if visor.get_parent()==double:
			visor.reparent(body,false)
			double.self_modulate = Color.WHITE
		body.visible = _old_sprite_visible
		double.hide()


func walk_to(point: Vector2, dt: float, alpha: float) -> void:
	var delta := point-double.position
	if delta.length_squared()>0.001:
		var direction := CharacterSheet.dir_from_vector(delta)
		if helmet and visor.facing!=direction:
			visor.facing = direction
			visor.queue_redraw()
		animator.play("walk",direction)
		animator.advance(dt)
		double.frame = animator.index()
	double.position = point
	double.visible = true
	double.modulate = Color(1,1,1,alpha)


func enter_lift(at: Vector2, dt: float, entering: bool) -> void:
	# The walker changes to a floating idle pose. The real underside of the
	# ship occludes the head first, rather than fading the entire avatar.
	var dir := CharacterSheet.DIR_UP if entering else CharacterSheet.DIR_DOWN
	if helmet and visor.facing!=dir:
		visor.facing = dir
		visor.queue_redraw()
	animator.play("idle",dir)
	animator.advance(dt)
	double.frame = animator.index()
	double.position = at.round()
	double.modulate = Color(0.80,0.88,1.0)
	double.z_index = -1
	double.visible = at.y>HIDE_Y


func at_field(strength: float) -> void:
	ground.field = strength
	air.field = strength


func takeoff(lift: float, power: float, focus:=0.0, stroke:=0.0) -> void:
	var shake := Vector2(sin(time*61.0),cos(time*47.0))*power*1.35
	craft.position = (HOME+shake-Vector2(0,lift)).round()
	craft.rig(_dish_at_launch,stroke,power)
	for node in [ground,air]:
		node.craft_at = craft.position
		node.lift = lift
		node.stroke = stroke
		node.thrust = power
		node.queue_redraw()
	# Reframe only during boarding, without touching the normal near/far follow.
	camera.zoom = _dock_zoom * (1.0+0.08*focus+0.13*smoothstep(0.0,78.0,lift))
	camera.offset = _camera_offset + Vector2(-85,-8)*focus + Vector2(0,-minf(lift*0.67,156.0)) + shake
	camera.force_update_scroll()


func freeze_exposure() -> void:
	exposure = true
	craft.rig(0.0,0.0,0.0)
	at_field(0.70)
	ground.guiding = false
	ground.draw_feet = false
	locker.update_rack(false,false)
	cabin.hold_pose()
	air.in_field = false
	air.gaze = 0.0
	air.halo = 0.0
	set_process(false)
	for item in [ground,air]:
		item.time = 0.0
		item.queue_redraw()
