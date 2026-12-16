extends RefCounted
## Assisted flight through the same moving system used by the camp telescope.
## The flight computer matches the target's velocity only at orbital insertion.
const BANDS := ["giants","brittle","ember","bramble","attlerock"]
const UP := Vector3(0,0,1)
const FOCAL := 263.0
const CENTER := Vector2(288,139)
const ACCEL := 2720.0
const TURN := 0.88
var clock := 0.0
var age := 0.0
var dial := 0
var station: String:
	get: return BANDS[dial]
var catalog := {}
var ephemeris: Node
var locations := {}
var ship := Vector3.ZERO
var ahead := Vector3.ZERO
var right := Vector3.ZERO
var down := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var bank := 0.0
var speed := 0.0
var push := 0.0
var distance := 0.0
var signal_strength := 0.0
var orbit := false
var cruise := true
var reach := 0.0
var turn_time := 0.0
var range_left := 0.0
var arc := 0.0
var _radius := 0.0
var _length := 0.0
var _sweep := Vector3.ZERO
var _approach := Vector3.ZERO
var _orbit_time := 0.0
var _start := Vector3.ZERO
var _brake_end := Vector3.ZERO
var _turn_yaw := 0.0
var _turn_pitch := 0.0
var _initial_distance := 0.0
var _pace := 0.0


func start(chart: Node) -> void:
	ephemeris = chart
	for body: Dictionary in chart.bodies:
		catalog[body.id] = body
	clock = chart._observation_time()
	locations = chart._positions(clock)
	age = 0.0
	dial = 0
	var outward: Vector3 = (locations[station]-locations.timber).normalized()
	ship = locations.timber + UP*326 - outward*436 - outward.cross(UP)*255
	select(0)
	turn_time = 0.0
	_turn(0.0)


func _center() -> Vector3:
	return locations.bary if station=="ember" else locations[station]


func _berth() -> Vector3:
	var arm := _approach.rotated(UP,_orbit_time*0.082)
	var other: Vector3
	match station:
		"ember":
			# Keep the sand column broadside while the two worlds revolve.
			other = (locations.ash-locations.ember).normalized()
			arm = (other.cross(UP)+UP*0.52+other*sin(_orbit_time*0.21)*0.17).normalized()
		"brittle","attlerock":
			other = (locations["lantern" if station=="brittle" else "timber"]-_center()).normalized()
			arm = (other.cross(UP)*0.92-other*0.38+UP*0.33).normalized()
			arm = arm.rotated(UP,sin(_orbit_time*0.18)*0.18)
	return _center()+arm*reach


func select(step: int) -> void:
	dial = posmod(dial+step,BANDS.size())
	turn_time = TURN
	_turn_yaw = yaw
	_turn_pitch = pitch
	_orbit_time = 0.0
	_radius = float(catalog[station].radius)
	reach = _radius*float({"giants":3.14,"brittle":3.12,"bramble":3.68,"attlerock":3.7}.get(station,3.0))
	if station=="ember":
		reach = 662.0
	_initial_distance = ship.distance_to(_center())
	orbit = false
	signal_strength = 0.0
	_plot()
	_range()


func _plot() -> void:
	_start = ship
	var delta := ship-_center()
	var dir := Vector3(delta.x,delta.y,0.0).normalized()
	if dir.length()<0.1:
		dir = Vector3.RIGHT
	_approach = (dir + UP*0.38).normalized()
	_sweep = dir.cross(UP)
	_length = maxf(1.0,ship.distance_to(_berth()))
	arc = 0.0
	_pace = 0.0
	speed = 0.0
	cruise = true
	push = 0.0


func set_throttle(enabled: bool) -> void:
	if orbit or enabled==cruise:
		return
	if enabled:
		_plot()
	else:
		# S freezes the old intercept. A later W plots a fresh leg from here,
		# never pulling a stopped ship along with the moving planet.
		_brake_end = _berth()
		cruise = false


func _range() -> void:
	var range_now := ship.distance_to(_center())
	range_left = maxf(0.0,range_now-reach)
	distance = maxf(0.0,ship.distance_to(locations[station])-_radius)
	var proportion := range_left / maxf(_initial_distance-reach,1.0)
	signal_strength = (1.0-smoothstep(0.0,0.94,proportion))*(1.0-turn_time/TURN)


func _turn(dt: float) -> void:
	turn_time = maxf(0.0,turn_time-dt)
	var look := (_center()-ship).normalized()
	var desired := atan2(look.y,look.x)
	var turn := smoothstep(0.0,TURN,turn_time)
	bank = sin(PI*turn)*clampf(angle_difference(_turn_yaw,desired),-1.0,1.0)*0.16
	yaw = lerp_angle(desired,_turn_yaw,turn)
	pitch = lerpf(asin(clampf(look.z,-1.0,1.0)),_turn_pitch,turn)
	ahead = Vector3(cos(pitch)*cos(yaw),cos(pitch)*sin(yaw),sin(pitch))
	right = Vector3(sin(yaw),-cos(yaw),0).rotated(ahead,bank)
	down = ahead.cross(right)


func _fly(dt: float) -> float:
	var thrust := ACCEL*clampf(_length/9240.0,0.18,1.0)
	var braking_speed := sqrt(maxf(0.0,2.0*thrust*(1.0-arc)*_length))
	var desired := minf(_length/3.4,braking_speed) if cruise else 0.0
	var previous := _pace
	_pace = move_toward(_pace,desired,dt*thrust)
	arc = minf(1.0,arc+dt*(previous+_pace)/(2.0*_length))
	var finish := _berth() if cruise else _brake_end
	# Clear the orbital plane near the central star and descend on the approach.
	var rise := minf(_length*0.34,6900.0)
	var before := ship
	ship = _start.lerp(finish,arc) + (UP+_sweep*0.29)*rise*sin(PI*arc)
	speed = before.distance_to(ship)/maxf(dt,0.00001)
	if arc>=1.0 or (1.0-arc)*_length<0.75:
		ship = finish
		orbit = cruise
		speed = 0.0
		_pace = 0.0
		arc = 1.0
	return (_pace-previous)/maxf(1.0,dt*thrust)


func tick(dt: float) -> void:
	clock += dt
	age += dt
	locations = ephemeris._positions(clock)
	var impulse := 0.0
	if orbit:
		_orbit_time += dt
		ship = _berth()
	elif turn_time<=0.0 and age>1.56 and (cruise or _pace>0.0):
		impulse = _fly(dt)
	else:
		speed = 0.0
	push = move_toward(push,impulse,dt*3.2)
	_range()
	_turn(dt)


func project(axis: Vector3) -> Vector2:
	var z := axis.dot(ahead)
	return CENTER+Vector2(axis.dot(right),axis.dot(down))*(FOCAL/z) if z>0.0001 else Vector2.INF


func title() -> String:
	return "沙漏双星" if station=="ember" else catalog[station].name


func melody() -> String:
	return catalog[station].track
