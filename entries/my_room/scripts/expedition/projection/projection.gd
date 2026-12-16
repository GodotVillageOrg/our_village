extends Node2D
## The pedestal is real. Only the landscape behind the camp is projected.
const SESSION := &"my_room_projection_stone"
const HAND := 0.64
const SPIN := 71.0/24.0
const DURATION := HAND+SPIN
@onready var socket := $"放置" as InteractiveComponent
@onready var columns = $"双柱"
@onready var halo = $"投影微光"
@onready var sound = $"共鸣"
@onready var iris := $"视野/暗角" as ColorRect
var _resident: Sprite2D
var _room_z := 0
var _room_alpha := 1.0
var _crossing := false
var deck: Node
var mounted := false
var power := 0.0
var _goal := false
var _cursor := 0.0
var _hand := Vector2.ZERO
var _hand_visible := false
var _busy_hint := false
var _tick := -1


func _ready() -> void:
	mounted = get_tree().get_meta(SESSION,false)
	_goal = mounted
	_cursor = DURATION if mounted else 0.0
	power = 1.0 if mounted else 0.0
	var area := socket.get_node("CollisionShape2D") as CollisionShape2D
	var reach := RectangleShape2D.new()
	reach.size = Vector2(76,86)
	area.position = Vector2(0,-25)
	area.shape = reach
	socket.interacted.connect(_operate)
	socket.enabled = false
	socket.monitorable = false
	_label.call_deferred()
	_pose(0.0,false)


func attach(owner_deck: Node) -> void:
	deck = owner_deck
	_resident = deck.get_node_or_null("../住户/Sprite") as Sprite2D
	if _resident:
		_room_z = _resident.z_index
		_room_alpha = _resident.modulate.a
	# One grid square is occupied by the two feet, whether powered or not.
	var nav := deck.get_node("../NavLayer") as TileMapLayer
	var cell := nav.local_to_map(nav.to_local($"柱脚".global_position))
	nav.erase_cell(cell)


func _physics_process(_dt: float) -> void:
	if not deck or not is_instance_valid(deck.visitor):
		return
	# The forward-facing detector alone could reach the pedestal from
	# behind the tent. Feet must also be within reach of the socket.
	var delta: Vector2 = columns.to_local(deck.visitor.global_position)
	var near := (delta/Vector2(82,74)).length_squared()<=1.0
	if near!=socket.enabled:
		socket.enabled = near
		socket.set_deferred("monitorable",near)


func _label() -> void:
	var prompt := "取下投影石" if mounted else "插入投影石"
	_busy_hint = _cursor!=(DURATION if _goal else 0.0)
	if _busy_hint:
		prompt = "取消插入" if _goal else "取消取下"
	socket.set_meta("wing_label",prompt)
	if deck and not deck.hud and is_instance_valid(deck.visitor):
		socket.prompt_text = "按 E "+prompt
		socket.get_node("Prompt").text = socket.prompt_text


func _operate(who: Node2D) -> void:
	if GameShell.is_busy() or not deck or who!=deck.visitor:
		return
	_goal = not _goal
	_label()
	_hand_visible = true
	_follow_hand()
	deck.foley.cue("tuner" if _goal else "latch")
	get_tree().set_meta(SESSION,_goal and mounted)


func _follow_hand() -> void:
	if not _hand_visible:
		return
	var delta: Vector2 = columns.to_local(deck.visitor.global_position)
	_hand_visible = absf(delta.x)<83 and absf(delta.y)<76 and not GameShell.is_busy()
	if _hand_visible:
		_hand = delta-Vector2(16.0*signf(delta.x),33.0)


func advance(dt: float, clock: float, target: InteractiveComponent) -> void:
	# The same track runs back from its current position if E is pressed again.
	# Never capture player input or switch any other station off.
	var old := _cursor
	_cursor = move_toward(_cursor,DURATION if _goal else 0.0,dt)
	if _cursor<HAND and _cursor>0.0:
		_follow_hand()
	if old<HAND and _cursor>=HAND:
		mounted = true
		get_tree().set_meta(SESSION,true)
		deck.foley.cue("latch")
	if old>=HAND and _cursor<HAND:
		mounted = false
		get_tree().set_meta(SESSION,false)
	if old<DURATION and _cursor==DURATION:
		deck.foley.cue("reply")
	if old>0.0 and _cursor==0.0:
		deck.foley.cue("tuner")
	if _busy_hint and _cursor==(DURATION if _goal else 0.0):
		_label()
	power = smoothstep(HAND+0.22,DURATION,_cursor)
	sound.track(clampf((_cursor-HAND)/SPIN,0.0,1.0),dt)
	var focused := target==socket and not GameShell.is_busy()
	var tick := floori(clock*24.0)
	if tick!=_tick or old!=_cursor or deck.exposure:
		_pose(clock,focused)
		_tick = tick


func expose(coverage: float) -> void:
	# The projected horizon covers y<432. Fade the resident at the far end
	# of the projected bridge instead of slicing through the sprite's head.
	if _resident:
		var y := _resident.global_position.y
		var bridge := coverage>0.0 and y<518.0
		if bridge:
			_resident.z_index = 8
			var distance_fade := 1.0-smoothstep(435.0,503.0,y)
			_resident.modulate.a = _room_alpha*(1.0-distance_fade*smoothstep(0.0,0.59,coverage))
		elif _crossing:
			_resident.z_index = _room_z
			_resident.modulate.a = _room_alpha
		_crossing = bridge
	# Limit the effect to an active changeover in this room. The old
	# thresholds remain responsible for revealing the two actual doors.
	iris.visible = power>0.0 and power<1.0 and coverage>0.0 and not deck.exposure and deck.flight.state=="ground" and deck.chart.state=="room"
	if iris.visible:
		var center := get_global_transform_with_canvas().origin/get_viewport_rect().size
		iris.material.set_shader_parameter("center",Vector2(0.5,0.5).lerp(center,0.65))
		iris.material.set_shader_parameter("weight",sin(PI*power)*minf(coverage/power,1.0))


func _pose(clock: float, focused: bool) -> void:
	var spin := maxf(_cursor-HAND,0.0)
	var held := clampf(_cursor/HAND,0.0,1.0)
	var moving := maxf(0.0,sin(PI*spin/SPIN))
	# If the player has walked away, the light recedes into the socket.
	# A loose plate must never return to an empty position on the grass.
	if not _hand_visible and held<1.0:
		held = 0.0
	var charge := (0.72+0.22*sin(3.0*clock)) if mounted else (0.64 if focused else 0.12)
	columns.pose(spin,held,_hand,charge)
	halo.center = columns.seal
	halo.clock = clock
	halo.strength = charge
	halo.movement = moving
	halo.queue_redraw()
