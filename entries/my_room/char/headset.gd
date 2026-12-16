@tool
extends "res://entries/my_room/char/console_art.gd"
## A local outfit for the original VillageNpc. The sheet still drives its
## direction, walking cadence, shorts and shoes. No additional input handler.
const SHOES := preload("res://entries/my_room/char/sneakers.gdshader")
const FLAME_PATH := "房间/月夜营地/篝火区/火塘/篝火/Flame"
const BREAKS := ["blink", "paddle", "adjust", "trail", "stretch", "heart",
	"yawn", "nap", "pad", "static"]
const NEAR := 92.0
const FAR := 115.0

@onready var actor: Sprite2D = $"../Sprite"
@onready var contact := get_node_or_null("../InteractiveComponent")
var _fit: ShaderMaterial
var _fire: AnimatedSprite2D
var _guest: Node2D
var _shell: Node
var _stopped := 0.0
var _stop_index := 0
var _walking := false
var _close := false
var _surprise := 0.0
var _redraw_in := 0.0


func _ready() -> void:
	if not is_instance_valid(actor):
		return
	if not actor.frame_changed.is_connected(queue_redraw):
		actor.frame_changed.connect(queue_redraw)
	_fit = ShaderMaterial.new()
	_fit.shader = SHOES
	# Override only this draw instance. Never save a material into the NPC scene.
	RenderingServer.canvas_item_set_material(actor.get_canvas_item(), _fit.get_rid())
	if Engine.is_editor_hint():
		set_process(false)
		return
	_shell = get_node_or_null("/root/GameShell")
	_fire = get_node_or_null("../../" + FLAME_PATH) as AnimatedSprite2D
	# Export keeps additions on the NPC instance root. Follow its sprite
	# after instantiation, including the projection bridge's Z and fade.
	reparent.call_deferred(actor, false)


func _exit_tree() -> void:
	# Reparenting also exits the tree once. Keep the instance material in
	# that transition and restore it when the outfit actually leaves.
	if is_instance_valid(actor) and (Engine.is_editor_hint() or get_parent()==actor):
		var old := actor.material.get_rid() if actor.material else RID()
		RenderingServer.canvas_item_set_material(actor.get_canvas_item(), old)


func _process(dt: float) -> void:
	if not is_instance_valid(actor):
		return
	clock += dt
	if not is_instance_valid(_guest):
		_guest = get_tree().get_first_node_in_group("player") as Node2D
	var distance := INF
	if is_instance_valid(_guest):
		distance = global_position.distance_to(_guest.global_position)
	var near := distance < (FAR if _close else NEAR)
	if near and not _close and face in [Face.PADDLE,Face.TRAIL,Face.SLEEP,Face.BATTERY]:
		_surprise = 0.32
	_close = near
	_surprise = maxf(0.0, _surprise - dt)
	var walking := actor.frame_coords.y == 2
	if _walking and not walking:
		_stop_index = (_stop_index + 1) % BREAKS.size()
	_stopped = 0.0 if walking else _stopped + dt
	_walking = walking
	_redraw_in -= dt
	if _redraw_in > 0.0:
		return
	_redraw_in = 1.0 / 24.0
	var talking := false
	if _shell and _shell.is_dialogue_open() and is_instance_valid(_guest):
		talking = contact != null and _guest.get("talk_target") == contact
	_perform(talking)
	_light_case()
	queue_redraw()


func _perform(talking: bool) -> void:
	face = Face.EYES
	phase = _stopped
	blink = fmod(clock + 0.7, 3.4) < 0.13
	gaze = 0
	stretch = 0.0
	adjust = 0.0
	if talking:
		face = Face.TALK
		blink = false
	elif _surprise > 0.0:
		face = Face.CAUGHT
	elif _close:
		face = Face.GREET
	elif clock < 0.84:
		face = Face.BOOT
		phase = clock
	elif not _walking:
		_idle(BREAKS[_stop_index])


func _idle(action: String) -> void:
	if _stopped < 0.36:
		return
	phase = _stopped - 0.36
	match action:
		"paddle", "trail":
			if phase < 3.3:
				face = Face.PADDLE if action=="paddle" else Face.TRAIL
		"adjust":
			adjust = smoothstep(0.2,0.62,phase)*(1.0-smoothstep(1.32,1.8,phase))
			gaze = roundi(adjust*2)
		"stretch":
			stretch = smoothstep(0.1,0.8,phase)*(1.0-smoothstep(1.6,2.25,phase))
			blink = stretch>0.7
		"yawn":
			if phase>0.6 and phase<2.0:
				face = Face.YAWN
			elif phase>=2.0:
				blink = true
		"nap":
			if phase<0.85:
				face = Face.BATTERY
			elif phase<2.6:
				face = Face.SLEEP
			elif phase<3.44:
				face = Face.BOOT
				phase -= 2.6
		"static":
			if phase>0.8 and phase<1.02:
				face = Face.STATIC
		"heart", "pad":
			if phase>0.4 and phase<2.05:
				face = Face.HEART if action=="heart" else Face.PAD
		_:
			if phase>1.3 and phase<2.4:
				gaze = 2


func _light_case() -> void:
	pulse = 0.62 + 0.38 * sin(clock*2.5)
	light = 0.84 + 0.16 * pulse
	if face == Face.SLEEP:
		light = 0.1
		pulse *= 0.18
	elif face == Face.BOOT:
		light *= smoothstep(0.0,0.6,phase)
	elif blink:
		light *= 0.56
	warmth = 0.0
	if is_instance_valid(_fire) and _fire.is_visible_in_tree():
		var delta := _fire.global_position - global_position
		fire_side = -1 if delta.x < 0.0 else 1
		var flame := 0.86 + 0.09 * sin(clock*9.5) + 0.05 * sin(_fire.frame*2.1)
		warmth = (1.0-smoothstep(72.0,246.0,delta.length()))*flame


func _draw() -> void:
	if not is_instance_valid(actor):
		return
	var frame := actor.frame_coords
	if frame.y > 2:
		return
	var dir := frame.x if frame.y == 0 else frame.x / 6
	var step := frame.x % 6
	var walking := frame.y == 2
	foot_phase = step if walking else -1
	stride = [2,3,0,-2,-3,0][step] if walking else 0
	sway = signi(stride) if dir in [CharacterSheet.DIR_UP,CharacterSheet.DIR_DOWN] else 0
	var raised := frame.y == 1 and step in [2,3]
	if walking:
		raised = step in [0,2,3,5] if dir == CharacterSheet.DIR_DOWN else step in [1,4]
	bounce = -2 if raised else 0
	draw_resident(dir)
