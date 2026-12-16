extends Node2D
## Activities on the clearing. The launch controller shares its one
## prompt channel, audio mixer and exposure clock with this room.
const BODIES := {"giants":"深巨星","brittle":"碎空星","ember":"沙漏双星",
	"bramble":"黑棘星","attlerock":"废岩星"}
@onready var pool = $"投影石座"
var deck: Node
var orrery: Node2D
var lamp_switch: InteractiveComponent
var crank: InteractiveComponent
var tent: Node2D
var radio: Node2D
var receiver: Node2D
var destination := ""
var lit := true
var night := 0.0


func attach(owner_deck: Node) -> void:
	deck = owner_deck
	pool.attach(owner_deck)
	$"入夜".material.set_shader_parameter("receiver",pool.position)
	orrery = get_node("../篝火区/星轨仪/外观")
	crank = get_node("../篝火区/星轨仪/转动星轨")
	lamp_switch = get_node("../帐篷区/帐篷/帐灯")
	tent = get_node("../帐篷区/帐篷/外观")
	radio = get_node("../观星区/日志终端/外观")
	receiver = get_node("../观星区/信号镜/外观")
	crank.interacted.connect(_wind)
	lamp_switch.interacted.connect(_lamps)
	# Hang the kit back up before the player eats by the open fire.
	var fire := get_node("../篝火区/火塘/篝火/InteractiveComponent") as InteractiveComponent
	fire.interacted.connect(_unclip)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30,45)
	lamp_switch.get_node("CollisionShape2D").shape = shape


func _unclip(_player: Node2D) -> void:
	if deck.helmet:
		deck._set_helmet(false)


func _wind(_player: Node2D) -> void:
	if GameShell.is_busy():
		return
	destination = orrery.crank()
	var nameplate: String = BODIES[destination]
	crank.set_meta("wing_label","转动星轨仪　·　"+nameplate)
	deck.foley.cue("tuner")
	deck._note("下一站　"+nameplate,2.3)


func _lamps(_player: Node2D) -> void:
	if GameShell.is_busy():
		return
	lit = not lit
	lamp_switch.set_meta("wing_label","熄灯" if lit else "开灯")
	deck.foley.cue("latch")
	tent.lamp_on = lit
	tent.queue_redraw()
	$"松林与岩壁".lit = lit
	$"松林与岩壁".queue_redraw()


func advance(dt: float, clock: float, target: InteractiveComponent) -> void:
	night = move_toward(night,0.0 if lit else 1.0,dt*1.25)
	if tent.beckon!=(target==lamp_switch):
		tent.beckon = target==lamp_switch
		tent.queue_redraw()
	orrery.advance(dt,target==crank)
	radio.update_scope(clock,deck.received,target==deck.logbook)
	receiver.update_scope(clock,deck.received or target==deck.chart.scope)
	$"观测桌".tick(clock,deck.received)
	$"萤火与星尘".tick(clock,night)
	pool.advance(dt,clock,target)
	var view:=0.0
	var pos:=Vector2(-900,-900)
	var dir:=Vector2.ZERO
	if not deck.exposure and is_instance_valid(deck.visitor):
		pos=deck.visitor.global_position
		# The stone powers only the view beyond the trees. Preserve the real doors.
		view=pool.power*smoothstep(491.0,557.0,pos.y)*(1.0-smoothstep(496.0,557.0,pos.x))
		if deck.helmet and deck.flight.state=="ground":
			dir=[Vector2.RIGHT,Vector2.UP,Vector2.LEFT,Vector2.DOWN][deck.visor.facing]
	var feet := pos if deck.flight.state=="ground" else Vector2.ZERO
	var resident:Node2D = deck.get_node_or_null("../住户")
	var neighbour := Vector2.ZERO
	if is_instance_valid(resident) and resident.visible and not deck.exposure:
		neighbour=resident.global_position
	$"脚影".place(feet.round(),neighbour.round())
	$"入夜".expose(night,clock,pos,dir)
	for n in [$"绳桥",$"远山小径"]:
		n.visible=view>0.41
		n.modulate.a=smoothstep(0.41,0.92,view)
	pool.expose(view)
	$"远天".tick(clock,view,night)
	$"林梢星空".tick(clock,view,night)


func leave_view() -> void:
	pool.expose(0.0)
	$"远天".tick(0.0,0.0,night)
	$"林梢星空".tick(0.0,0.0,night)
	$"绳桥".hide()
	$"远山小径".hide()


func hold_pose() -> void:
	orrery.phase = 0.0
	orrery.queue_redraw()
	advance(0.0,0.0,null)
