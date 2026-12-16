@tool
extends "res://entries/my_room/scripts/expedition/cabin/joinery.gd"
## Brass demonstrator on a stump. The small gear changes the angular speeds
## of the arms together. Five planets can be brought to the front by hand.
const BAND := ["giants","brittle","ember","bramble","attlerock"]
const TINT := ["53c9a2","a693d7","e47d3d","a5d6dc","cabcb6"]
const SIZE := [8,6,5,6,5]
const RADIUS := [40,25,16,47,33]
const ZERO := [-0.58,3.05,1.2,3.87,0.53]
var phase := 0.0
var chosen := -1
var angle := 0.0
var goal := 0.0
var turning := false
var close := false
var _step := 0


func crank() -> String:
	chosen=posmod(chosen+1,BAND.size())
	var to_front:float = PI*0.5-ZERO[chosen]-phase
	goal = angle+fposmod(to_front-angle,TAU)
	if goal-angle<1.18:
		goal+=TAU
	turning = true
	return BAND[chosen]


func advance(dt: float, active: bool) -> void:
	# Redraw the little brass model at a modest cadence. It rests when
	# looking through the scope or after a visitor has chosen a position.
	if turning:
		var left := goal-angle
		angle=move_toward(angle,goal,minf(8.0,1.6+left*5.0)*dt)
		turning=angle<goal
	elif chosen<0:
		phase = fposmod(phase+dt*0.085,TAU)
	var step:=floori((angle+phase)*54.0)
	if step!=_step or close!=active:
		close=active
		_step=step
		queue_redraw()


func _draw() -> void:
	# Iron hoops fix the stump to the deck.
	oval(0,-5,43,12,"191321af")
	oval(0,-10,34,11,INK)
	rect(-34,-25,68,16,SEAM)
	for i in 8:
		var x:=-32+i*8
		var rise:=roundi(pow(x/36.0,2.0)*5)
		rect(x,-22-rise,7,18,CEDAR[i%7])
		rect(x+1,-21-rise,1,16,"c97c42")
		rect(x,-9-rise,8,4,IRON)
		rect(x,-9-rise,8,1,"89735e")
		if i%2==0:rivet(x+1,-8-rise)
	oval(0,-27,41,16,"261f2b")
	oval(0,-29,39,15,"b97c45")
	oval(0,-30,36,13,"684130")
	oval(0,-30,31,11,"352a2c")
	for i in 7:
		var a:=Vector2.from_angle(i*TAU/7)
		rect(36*a.x-1,-30+a.y*13,3,2,"f6bd6e")
	# Gear and side crank.
	beam(Vector2(34,-18),Vector2(44,-17),4,IRON)
	oval(42,-17,6,6,SEAM,1)
	oval(42,-17,4,4,GOLD,1)
	var handle := Vector2(42,-17)+Vector2.from_angle(angle*4-1)*9
	beam(Vector2(42,-17),handle,3,PAPER)
	oval(roundi(handle.x),roundi(handle.y),4,4,DARK,1)
	oval(roundi(handle.x),roundi(handle.y-1),3,3,"de8432",1)
	if close or turning:
		glow(handle.x,handle.y,16,14,Color("feb23d80"))
	# The elliptical tracks share the viewing angle of the workbench top.
	var balls := []
	for i in BAND.size():
		var t: float = ZERO[i]+angle+phase
		var x:=roundi(RADIUS[i]*cos(t))
		var y:=roundi(-51+0.36*RADIUS[i]*sin(t))
		balls.append([x,y,i])
		if i in [0,1,3]:
			var pts:=PackedVector2Array()
			for k in 33:
				var r := k*TAU/32
				pts.append(Vector2(roundf(RADIUS[i]*cos(r)),roundf(-51+0.36*RADIUS[i]*sin(r))))
			draw_polyline(pts,Color("eaba6ca1"),1.0)
		beam(Vector2(0,-47),Vector2(x,y+4),2,"9b683b")
		rect(x-1,y,2,6,"dba351")
	oval(0,-30,14,5,"1c2029",1)
	oval(0,-32,11,5,"b57940",1)
	oval(0,-34,8,4,"3c3434",1)
	oval(0,-36,7,3,"ddac51",1)
	rect(-3,-58,6,24,"47312a")
	rect(-1,-56,2,21,GOLD)
	for at in balls:
		if at[1]<-51:_body(at)
	glow(0,-57,34,36,Color("ffa735c1"))
	oval(0,-57,10,10,"e67e28",1)
	oval(-1,-58,8,8,"ffcf55",1)
	oval(-3,-60,5,5,"fff8ad",1)
	for at in balls:
		if at[1]>=-51:_body(at)


func _body(item: Array) -> void:
	var x:int = item[0]
	var y:int = item[1]
	var i:int = item[2]
	var radius:int = SIZE[i]
	if i==chosen:
		glow(x,y,22,22,Color(Color(TINT[i]),0.76))
		rect(x-2,y+radius+4,5,2,"ffdf80")
	oval(x,y,radius+1,radius+1,"201e2b",1)
	oval(x,y,radius,radius,Color(TINT[i]).darkened(0.38).to_html(),1)
	oval(x-1,y-1,radius-1,radius-1,TINT[i],1)
	rect(x-3,y-3,3,2,"fff4bc")
	if i==0:
		rect(x-5,y+2,6,1,"b4ffcf")
		rect(x,y-2,6,1,"40867d")
	if i==1:
		oval(x,y+1,3,3,"47375c",1)
		oval(x,y+1,2,2,"191a2e",1)
	if i==2:
		oval(x+6,y+3,3,3,"f1cc87",1)
