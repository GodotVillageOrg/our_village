@tool
extends "res://entries/my_room/scripts/expedition/launch/builder.gd"
## Original courier hull. The cabin is carried between two timber longerons.
## All component coordinates are in model space, including the three feet,
## the receiver opening and both nozzles used by the launch animation.
const HATCH := Vector3(-9,66,15)
const FEET := [Vector3(65,0,-61),Vector3(-86,0,-14),Vector3(44,0,81)]
const JOINTS := [Vector3(38,79,-31),Vector3(-39,79,-6),Vector3(19,79,39)]
const BELLS := [Vector3(-45,63,-2),Vector3(20,55,54)]
const RECEIVER := Vector3(-0.61,0.72,0.24)
const DISH := Vector3(8.0,184.21,-10.76)
const GLASS_ORIGIN := 81.6
const CABIN := Vector3(0,122,0)


func fuselage() -> ArrayMesh:
	_chassis()
	_forward()
	_stores()
	_manifold()
	_upperworks()
	return mesh()


func _chassis() -> void:
	# The truss sits behind a continuous, copper-faced service line. Keep
	# exposed ties dark so they read as a single plane in the hatch shadow.
	for side: int in [-1,1]:
		var z := 27*side
		box(Vector3(15,85,z),Vector3(142,8,7),"503438")
		box(Vector3(15,89,z),Vector3(139,2,7),BEAM)
		for x in [-43,-12,19,49,73]:
			box(Vector3(x,86,z),Vector3(6,11,9),GUNMETAL)
	for x in [-49,-27,13,44,71]:
		box(Vector3(x,82,0),Vector3(8,6,66),"503438")
	for i in 5:
		box(Vector3(2+i*11,94,0),Vector3(10,5,66),BEAM if i%2==0 else STRAP)
	box(Vector3(-5,82,8),Vector3(54,8,47),GUNMETAL)
	var rail := Vector3(-70,99,55)
	box(rail+Vector3(37,-1,-4),Vector3(76,11,7),"!212039")
	tube(rail,rail+X*76,3.8,BRONZE,16)
	# Raise a thin glint on the upper face, with two iron pipe clamps.
	var edge := rail + Vector3(0,2.8,1.8)
	tube(edge+X*6,edge+X*66,0.85,"!e8a150",8)
	for x: int in [0,76]:
		var hub := rail + X*x
		var cap := Vector3(-0.35,0.28,1).normalized()
		tube(hub-Z*11,hub,6.4,GUNMETAL,12)
		tube(hub,hub+cap*4,7.8,"!212039",16)
		tube(hub+cap*4,hub+cap*6,5.6,"!c88b56",16)
		tube(hub+cap*6,hub+cap*7,2.8,"!4c2e36",12)
	for x in [14,58]:
		tube(rail+X*x,rail+X*(x+4),5.3,SLATE,12)
	# Thrust mount behind the hatch, closing the daylight around the right knee.
	box(Vector3(11,74,39),Vector3(22,20,15),GUNMETAL)
	tube(HATCH,HATCH+Y*15,19.5,DEEP,24)
	tube(HATCH+Y*6,HATCH+Y*10,19.5,GUNMETAL,12)
	# Open hatch lip. The field originates here, not in an exterior ladder.
	lathe(HATCH,-Y,[Vector2(-4,21),Vector2(0,22),Vector2(4,21),Vector2(6,20),Vector2(7,16)],[DEEP,SLATE,DEEP,"!8789c9"],28)
	# The twin downward-facing bells sit clear of the pickup column.
	for nozzle in BELLS:
		tube(nozzle+Y*11,nozzle+Y*34,8,DEEP,14)
		_jet(nozzle+Y*22,-Y,22,0.94)
		tube(nozzle+Y*11,nozzle+Y*16,8,RUST)


func _forward() -> void:
	# Riveted windscreen. Generate one continuous faceted skin, with separate
	# sky, tree-line and lantern reflections under the curved laminate.
	var shape := []
	for ring in 17:
		var t := ring*PI/32.0
		shape.append(Vector2(-GLASS_ORIGIN-36.0*cos(t),36.0*sin(t)))
	shape.append(Vector2(-71,35.8))
	lathe(CABIN,X,shape,["!008060"],48,false)
	lathe(CABIN,X,[Vector2(-73,36.2),Vector2(-69,37.5),Vector2(-66,37.5),Vector2(-61,36),
		Vector2(-37,34),Vector2(-33,35),Vector2(-28,33),Vector2(-20,28)],
		[DEEP,BRONZE,STRAP,IVORY,STRAP,GUNMETAL,BRACKET],32)
	# A shock mount around the navigator's station.
	for u: Vector3 in [Vector3(-0.14,0.29,0.95),Vector3(-0.1,-0.36,0.93)]:
		var pivot := CABIN - X*46 + u*34
		tube(pivot-u*3,pivot+u,8.1,STRAP,12)
		tube(pivot+u,pivot+u*2,6.7,DEEP,12)
		tube(pivot+u*2,pivot+u*3,4.7,"!e6a550" if u.y<0 else "!91cfc3",10)
	for i in 12:
		var radial := Vector3(0,cos(i*TAU/12),sin(i*TAU/12))
		tube(CABIN-X*35+radial*33,CABIN-X*35+radial*35,1.5,GUNMETAL,4)
	# Tie rods anchored at a single broad cheek washer.
	var hub := Vector3(-87,115,35)
	tube(hub-Z*5,hub+Z*2,6,GUNMETAL)
	tube(hub+Z*2,hub+Z*4,3.2,BRONZE)
	for end in [Vector3(-19,155,33),Vector3(-26,97,31)]:
		strut(hub+Z*3,end,1.75,1.75,STRAP)
		bead(end,Vector3.ONE*2.4,BRACKET,6,4)
	box(Vector3(-47,155,0),Vector3(15,5,13),STRAP)
	box(Vector3(-49,159,0),Vector3(11,3,10),LAMP)


func _stores() -> void:
	# Squared survey cabin and a patched rain fly over the timber truss.
	lathe(CABIN,X,[Vector2(-28,28),Vector2(-23,36),Vector2(6,36),
		Vector2(12,37),Vector2(43,35),Vector2(52,31)], [BRONZE,CREAM,RUST,CREAM,STRAP],10)
	for x in [-19,11,38]:
		tube(CABIN+X*x,CABIN+X*(x+3),37.5,BEAM if x!=11 else BRONZE,10)
	for side: int in [-1,1]:
		var z := 31*side
		var rack := Vector3(66,123,z*0.61)
		box(rack,Vector3(42,52,35),STRAP)
		box(rack+Y*2,Vector3(44,44,37),GUNMETAL)
		for x in [45,78]:
			box(Vector3(x,125,z+6*side),Vector3(5,49 if side<0 else 62,6),WOOD)
		# A pair of horizontal oxygen flasks in differently repaired cradles.
		var cap := Vector3(61,132 if side>0 else 128,z+10*side)
		lathe(cap,X,[Vector2(-23,5),Vector2(-21,13),Vector2(-14,19),Vector2(14,19),
			Vector2(24,15),Vector2(28,8),Vector2(29,1)],[BRACKET,LEAF,LEAF,"46716a",GUNMETAL,DEEP] if side>0 else [DEEP],16)
		for x in [-11,14]:
			tube(cap+X*x,cap+X*(x+4),20.3,BRONZE if x==-11 else STRAP,10)
		box(Vector3(64,113,z+14*side),Vector3(46,6,32),BEAM)
		box(Vector3(64,116,z+16*side),Vector3(47,2,28),WOOD)
		strut(Vector3(43,94,z),Vector3(80,114,z+24*side),5,6,BRONZE)
	# Small stowed reel with a cream securing strap on the upper rack.
	var roll := Vector3(66,156,-1)
	lathe(roll,X,[Vector2(-19,0),Vector2(-17,9),Vector2(-12,13),Vector2(15,13),
		Vector2(22,10),Vector2(25,0)],[BRACKET,BRONZE,RUST,COPPER,STRAP],10)
	tube(roll-X*9,roll-X*5,13.8,STRAP,16)
	tube(roll+X*9,roll+X*13,13.8,STRAP,16)
	box(Vector3(64,147,0),Vector3(57,6,41),BEAM)
	pipe([Vector3(86,150,11),Vector3(87,160,0),Vector3(75,165,0),Vector3(66,165,0)],2.6,SLATE)
	# Long aft exhaust brake with copper hardware.
	_jet(Vector3(69,143,19),Vector3(0.81,0.55,0.20).normalized(),42,1.31)

func _jet(hub: Vector3, axis: Vector3, length: float, scale_factor: float) -> void:
	var v := axis.normalized()
	var s := scale_factor
	var throat := hub+v*length
	lathe(hub,v,[Vector2(-2,6*s),Vector2(length*0.27,7*s),Vector2(length*0.38,6*s),
		Vector2(length*0.77,10*s),Vector2(length*0.84,11*s),Vector2(length,12*s)],
		[BRONZE,DEEP,BRACKET,SLATE if v.y < -0.95 else CREAM,SLATE],10,false)
	frustum(throat,throat+v*2,Vector2.ONE*12*s,Vector2.ONE*11*s,GUNMETAL,10,false)
	tube(throat+v*1.5,throat+v*2.1,9.5*s,"171b29",10)
	tube(throat+v*2.1,throat+v*2.6,3.9*s,"834135",10)


func _manifold() -> void:
	for side: int in [-1,1]:
		var hub := Vector3(21,126,side*55)
		tube(hub,hub-Z*22*side,12,SLATE)
		# The near and far clusters have different fittings.
		bead(hub,Vector3.ONE*16.7,CREAM,10,6)
		_jet(hub+Y*12,Y,23,1.08)
		_jet(hub-X*12,-X,24,1.05)
		_jet(hub+Z*11*side,Z*side,23,1.14)
		pipe([hub+Vector3(-14,-3,0),hub+Vector3(-23,-11,0),hub+Vector3(-20,-21,-5),hub+Vector3(-5,-26,-4)],2.6,BRONZE)
		var stem := hub+Vector3(4,-14,0)
		tube(stem,stem-Y*7,7,BRACKET)
		tube(stem-Y*2,stem-Y*6,8,COPPER)
	pipe([Vector3(-31,134,24),Vector3(-21,164,0),Vector3(28,166,5),Vector3(43,144,12)],2.2,BRONZE)
	pipe([Vector3(16,152,2),Vector3(23,165,15),Vector3(54,162,19),Vector3(52,127,43)],2.6,GUNMETAL)


func _upperworks() -> void:
	var base := Vector3(-21,154,-3)
	strut(base,DISH-Y*3,5,5,BEAM)
	strut(Vector3(16,155,-4),DISH-Y*3,4,4,BRACKET)
	tube(DISH-Y*7,DISH-Y*3,5.5,DEEP)
	# Bearing block at the foot of the fork.
	tube(Vector3(15,159,-8),Vector3(15,174,-8),7.2,GUNMETAL,16)
	tube(Vector3(15,161,-8),Vector3(15,165,-8),7.6,BRONZE,16)
	# Warm service lamp under the little aft bench.
	box(Vector3(47,92,41),Vector3(21,5,11),GUNMETAL)
	box(Vector3(62,88,27),Vector3(27,12,20),SLATE)
	for i in 4:
		box(Vector3(52+5*i,88,38),Vector3(3,8,3),DEEP)
	tube(Vector3(49,81,41),Vector3(49,96,41),6.6,DEEP)
	box(Vector3(49,84,41),Vector3(13,9,10),STRAP)
	for x in [-11,4]:
		box(Vector3(x,133,33),Vector3(7,4,3),GUNMETAL)


func receiver() -> ArrayMesh:
	# This dish turns on a fork. Its shallow bowl has ribs on the underside.
	var axis := RECEIVER.normalized()
	var basis := axes(axis)
	var rim := axis*13
	# The rolled lip has a continuous 31-unit radius. Terminate the spokes inside it.
	lathe(Vector3.ZERO,axis,[Vector2(8,29),Vector2(10,31),Vector2(14,31),
		Vector2(14,27.8)],[GUNMETAL,"!4b5367","!936e51"],56,false)
	for i in 56:
		var r0 := basis.y.rotated(axis,TAU*i/56)
		var r1 := basis.y.rotated(axis,TAU*(i+1)/56)
		var a := axis*4+r0*15.5
		var b := axis*4+r1*15.5
		tri(Vector3.ZERO,a,b,CREAM,axis)
		face(a,b,rim+r1*30,rim+r0*30,[IVORY,CREAM,"d2c4a5",CREAM][floori(i/4.0)%4],axis)
	tube(axis*3,axis*10,5.9,"!956146",16)
	tube(axis*10,axis*12,4.5,"!e1a66b",16)
	tube(axis*12,axis*29,2.1,"!906046",12)
	tube(axis*27,axis*32,5.2,"!987553",16)
	bead(axis*33,Vector3.ONE*3.1,"!91cfc3",10,6)
	return mesh()


func gear(index: int) -> ArrayMesh:
	var anchor: Vector3 = JOINTS[index]
	var foot: Vector3 = FEET[index]
	var knee := anchor.lerp(foot,0.52) + Vector3(0,3,0)
	var toe := foot+Y*7
	var spread := Vector3((foot.z-anchor.z),0,-(foot.x-anchor.x)).normalized()
	var rear := index==0
	var wood := BEAM if not rear else "563c37"
	# Two timber cheeks, brass sleeves and a diagonal brake link.
	for side: int in [-1,1]:
		var shift := spread*4*side
		strut(anchor+shift,knee+shift,4,6,wood)
	strut(knee,toe,6,7,GUNMETAL)
	strut(knee.lerp(toe,0.12),knee.lerp(toe,0.66),8,9,WOOD if not rear else STRAP)
	tube(knee.lerp(toe,0.54),knee.lerp(toe,0.68),6.1,STRAP,16)
	tube(knee.lerp(toe,0.54),knee.lerp(toe,0.62),6.3,"!c88b56" if not rear else STRAP,16)
	# Pin the brake link at the knee, so it cannot protrude below the pivot.
	strut(anchor+spread*7-Y*2,knee+spread*6,2.2,3.0,BRONZE)
	strut(anchor-Y*3,knee+Y*6,2.2,2.5,BRACKET)
	for node in [anchor,knee,toe]:
		tube(node-spread*7,node+spread*7,6.6,GUNMETAL,20)
		tube(node-spread*7.4,node+spread*7.4,4.8,"!503437",16)
		tube(node-spread*7.9,node+spread*7.9,3.6,"!c88b56",16)
		var pin: Vector3 = node + (spread if index==1 else -spread)*9.0
		bead(pin+Y*1.2,Vector3.ONE*1.9,"!efb66d",8,6)
	# Long tool-steel runner. The tapered, rolled ends are separate from the radial planks.
	var axis := (X+Z*0.21).normalized()
	strut(foot-axis*14+Y*2,foot+axis*14+Y*2,14,4,DEEP)
	strut(foot-axis*13+Y*4,foot+axis*13+Y*4,12,3,BRACKET)
	for sign_n: int in [-1,1]:
		strut(foot+axis*12*sign_n+Y*3,foot+axis*18*sign_n+Y*7,12,4,"879195")
	strut(foot-axis*9+Y*6,foot+axis*9+Y*6,6,3,COPPER if not rear else BEAM)
	return mesh()
