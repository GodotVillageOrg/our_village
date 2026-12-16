@tool
extends "res://entries/my_room/scripts/expedition/pixels.gd"

@export var air := false
var gaze := 0.0
var halo := 0.0
var time := 0.0
var lift := 0.0
var thrust := 0.0


func _draw() -> void:
	if air:
		_dusk()
		_beacon()
		_pickup(true)
		_banjo()
		_fire()
	else:
		_galaxy()
		draw_set_transform(Vector2(7,0))
		_windsock()
		draw_set_transform(Vector2.ZERO)
		_landing()
		_foot_shadow()



const Courier := preload("res://entries/my_room/scripts/expedition/launch/skiff.gd")
const Pad := preload("res://entries/my_room/scripts/expedition/pier.gd")
var field := 0.72
var guiding := false
var draw_feet := false
var feet := Vector2.ZERO
var in_field := false
var docked := Vector2(-136,644)
var craft_at := Vector2(-136,644)
var stroke := 0.0


func _foot_shadow() -> void:
	if not draw_feet:
		return
	var airborne := maxf(Pad.CENTER.y-feet.y,0.0)
	var contact := 1.0-smoothstep(0.0,62.0,airborne)
	if contact<0.01:
		return
	var x := roundi(feet.x)
	var y := roundi(maxf(Pad.CENTER.y,feet.y)-3.0)
	oval(x,y,roundi(11+contact*8),6,Color(0.04,0.03,0.12,contact*0.34).to_html())
	oval(x,y-1,roundi(6+contact*8),4,Color(0.04,0.03,0.10,contact*0.48).to_html())


func _landing() -> void:
	var a := 1.0 - smoothstep(0.0,145.0,lift)
	if a>0:
		oval(-132,644,88,31,Color(0.046,0.05,0.115,a*0.36).to_html())
		for i in Courier.Frame.FEET.size():
			var pad: Vector2 = docked+Courier.projected(Courier.Frame.FEET[i])
			var joint: Vector2 = docked+Courier.projected(Courier.Frame.JOINTS[i]*Vector3(1,0,1))
			beam(pad,joint,9,Color(0.055,0.03,0.08,a*0.37).to_html())
			var low := 1.0-smoothstep(0.0,49.0,lift)
			oval(int(pad.x),int(pad.y),21,6,Color(0.04,0.04,0.10,0.74*low).to_html())
		glow(-89,633,53,33,Color(1.0,0.51,0.14,0.25*a))
	for i in 4:
		var phase := fposmod(time*1.2-i/6.0,2.0)
		var light := 1.0-smoothstep(0.0,0.66,absf(phase-1))
		var x := -24-23*i
		var y := 730-i*7
		rect(x-5,y-3,10,6,INK)
		rect(x-3,y-2,6,3,"bd7843")
		glow(x,y,22,15,Color(1,0.54,0.15,light*0.46))
		rect(x-3,y-2,6,3,Color(1,0.96,0.72,light).to_html())
	if guiding:
		for i in 3:
			var light := 0.5+0.5*cos(6*time-1.3*i)
			for s: int in [-1,1]:
				var x := -136+s*(15-i*3)
				var y := 710-i*13
				rect(x-3,y-2,7,5,INK)
				rect(x-2,y-1,5,3,Color(0.54,0.85,1.0,0.5+0.5*light).to_html())
				glow(x,y,12,8,Color(0.56,0.65,1.0,0.55*light))
	if thrust>0.0:
		_burn(a)
	elif field>0.0:
		_pickup(false)


func _pickup(front: bool) -> void:
	var foot := Pad.CENTER
	var throat := craft_at+Courier.projected(Courier.Frame.HATCH-Vector3.UP*(7.0+stroke))
	var level := field*(1.0-smoothstep(0.01,0.22,thrust))
	if level<0.001 or lift>0:
		return
	if not front:
		glow(foot.x,foot.y,78,34,Color(0.33,0.44,1.0,0.63*level))
		glow(foot.x,foot.y-26,46,58,Color(0.34,0.32,1.0,0.45*level))
		oval(int(foot.x),int(foot.y)-2,20,6,Color(0.77,0.81,1,0.80*level).to_html())
		var band := PackedVector2Array([throat-Vector2(15,0),throat+Vector2(15,0),foot+Vector2(19,0),foot-Vector2(19,0)])
		draw_colored_polygon(band,Color(0.39,0.53,1.0,0.14*level))
		for k in 15:
			var s := fposmod(time*0.81+0.571*k,1.0)
			var here := foot.lerp(throat,s)+Vector2(22*sin(k*17.62+3.11*s),0)
			rect(here.x,here.y,1+k%2,2+k%2,Color(0.79,0.83,1,0.85*level*sin(s*PI)).to_html())
	else:
		glow(throat.x,throat.y,31,14,Color(0.40,0.50,1,0.68*level))
		for i in 3:
			var y := i*2.0-1
			rect(throat.x-13+3*i,throat.y+y,26-6*i,2,Color(0.61,0.77,1,0.78*level).to_html())
	# Spirals ascend into the open well. Separate rear and front halves let
	# the character actually pass through the field while the hull masks them.
	for i in 3:
		var u := fposmod(time*0.71+i/3.0,1.0)
		var strength := (0.42+sin(PI*u)*0.58)*level
		if front and in_field:
			strength *= 0.36
		var here := foot.lerp(throat,u)
		var arc := PackedVector2Array()
		for k in 14:
			var angle := k*PI/13.0+(0.0 if front else PI)
			var radius := 15.5+3.1*sin(3*angle+u*4-time*1.82)
			var ripple := 2.0*sin(5*angle-u*8+time*5.2)
			arc.append((here+Vector2(cos(angle)*radius,4.3*sin(angle)+ripple)).round())
		draw_polyline(arc,Color(0.34,0.25,1.0,strength*0.49),4.0)
		draw_polyline(arc,Color(0.57,0.79,1.0,strength),1.65)


func _burn(a: float) -> void:
	glow(-135,652,149,97,Color(0.27,0.64,1.0,0.47*thrust*a))
	for side: int in [-1,1]:
		var nozzle: Vector3 = Courier.Frame.BELLS[0 if side<0 else 1]
		var at := craft_at+Courier.projected(nozzle-Vector3.UP*stroke)
		var free_length := roundi((96.0+10.0*sin(time*43+side))*thrust)
		var stop := roundi(650-at.y)
		var length := mini(free_length,stop)
		if free_length>stop-5:
			var impact := clampf((free_length-stop+5)*0.06,0.0,1.0)
			glow(at.x,650,51,17,Color(0.5,0.94,1.0,0.86*impact))
			for i in range(-8,9):
				var spread := impact*(1.0-absf(i)*0.116)
				var y := roundi(649-abs(i)*0.58+sin(time*26+i)*1.3)
				rect(at.x+i*3,y,4,3,Color(0.68,0.95,1.0,spread).to_html())
		glow(at.x,at.y+length*0.5,35,1.25*length,Color(0.15,0.66,1.0,0.69))
		for i in range(0,length,2):
			var t := float(i)/length
			var flare := 1.0+0.18*sin(t*24-time*29)
			var w := roundi(pow(1.0-t,0.55)*flare*8.0)
			var x := at.x+roundf(t*(1.2*sin(i*0.2+time*32)+2.6*side))
			rect(x-w-2,at.y+i,2*w+4,2,"3184f4c7")
			rect(x-w,at.y+i,2*w,2,"4ae6ef")
			if t<0.74:
				rect(x-w*0.5,at.y+i,w,2,"f6ffee")
		for i in 15:
			var t := fposmod(time*1.5+i*1.53,1.0)
			var speed := (32+4*i)*side
			var tint := Color(0.72,0.84,0.97,(1-t)*thrust*a*0.56)
			var size := roundi((0.62+t)*8)
			oval(roundi(at.x+t*speed),roundi(651+sin(i*72.0)*24*t+8*t),size,size/2+1,tint.to_html())


func _galaxy() -> void:
	for i in 14:
		var x := -303+(i*177)%271
		var y := 357+(i*71)%83
		var f := pow(maxf(0,sin(time*1.5+2*i)),6.0)
		if f>0.22:
			var light := Color(0.84,0.91,1.0,f).to_html()
			rect(x-2,y,6,2,light)
			rect(x,y-2,2,6,light)
	if fposmod(time,8.0)<0.25:
		glow(-248,403,70,56,Color("80eff828"))


func _beacon() -> void:
	var pulse := smoothstep(0.68,0.95,cos(time*3.2))
	var beacon := craft_at+Courier.projected(Vector3(-49,159-stroke,0))
	glow(beacon.x,beacon.y,14,14,Color(1,0.51,0.20,0.5*pulse))


func _fire() -> void:
	glow(144,627,106,80,Color(1.0,0.43,0.08,0.12+0.022*cos(time*5.6)))
	for i in 12:
		var t := fposmod(time*(0.37+(i%5)*0.053)+i*0.471,1.0)
		var x := 144+sin(0.75*i+t*4.1)*(10+14*t)+t*t*13.0
		var y := 632-94*t
		var c := Color(1.0,0.71+0.2*sin(i*2.2),0.28,(1.0-t)*0.92)
		rect(x,y,2,2+i%2,c.to_html())
		if i%3==0:
			c.a *= 0.53
			glow(x,y,6,6,c)
	for i in 5:
		var t := fposmod(time*0.47+i*0.093,1.0)
		var x := 107+sin(t*6+time)*4
		rect(x,611-t*35,3+t*4,4,Color(0.83,0.91,1.0,0.27*(1-t)).to_html())


func _dusk() -> void:
	if gaze<=0.0:
		return
	# Keep the daylight rooms unchanged once the player walks through either
	# opening. In camp the neighbouring walls go into cool half-shadow.
	var tint := Color(0.025,0.043,0.099,0.51*gaze)
	draw_rect(Rect2(0,-32,1296,435),tint)
	for row in 15:
		var edge := tint.a*(1.0-row/15.0)
		rect(0,403+2*row,1296,2,Color(tint,edge).to_html())
	draw_rect(Rect2(576,433,804,399),tint)
	for i in 12:
		var a := tint.a*(1.0-i/12.0)
		rect(240,418+i*8,96,8,Color(tint,a).to_html())
		rect(568-i*8,624,8,96,Color(tint,a).to_html())
	# Warm and cool pools meet in the few empty boards between the doors.
	glow(132,630,167,145,Color(0.91,0.39,0.06,gaze*0.083))
	glow(373,566,98,90,Color(0.15,0.64,0.73,gaze*0.056))


func _windsock() -> void:
	# A cloth windsock flies from the last fencepost on the cliff.
	rect(-25,407,6,168,"171b2d")
	rect(-23,407,2,170,"ad7852")
	for y in [485,541]:
		rect(-26,y,8,4,"e6ad68")
	rect(-26,403,8,7,INK)
	rect(-24,403,4,5,"f9ae53")
	glow(-22,405,14,12,Color("ff9c4550"))
	for i in 17:
		var bend := floori(i*0.47+sin(0.37*i-time*3.5)*i*0.22)
		var x := -30-i*2
		var y := 419+bend
		var w := 8-floori(0.27*i)
		var cream := i%8>=4
		rect(x,y-w-1,2,2*w+2,"202539")
		rect(x,y-w,2,2*w,"fff2c8" if cream else "e36637")
		rect(x,y+1,2,w-1,"c9b898" if cream else "9f4131")
	for sign_y: int in [-1,1]:
		beam(Vector2(-23,419),Vector2(-30,419+8*sign_y),1,"ffc987")


func _banjo() -> void:
	# An instrument against the chair. The little light follows both parts
	# of the duet, never masquerading as another interactable object.
	oval(-206,750,17,5,"11132894")
	beam(Vector2(-211,739),Vector2(-189,700),7,"231c29")
	beam(Vector2(-211,739),Vector2(-189,700),4,"96543a")
	beam(Vector2(-211,739),Vector2(-189,700),2,"db9b57")
	oval(-209,738,13,13,INK,1)
	oval(-209,738,11,11,"bf743d",1)
	oval(-209,737,9,10,"513129",1)
	oval(-209,737,8,8,"eac695",1)
	rect(-213,738,8,2,"8b5435")
	beam(Vector2(-210,741),Vector2(-188,699),1,"713e27")
	rect(-194,698,8,7,"4a2d2f")
	rect(-192,699,6,4,"dd8a40")
	for off in [0,4]:
		rect(-196,702+off,3,2,"f6dc9b")
		rect(-187,699+off,3,2,"f6dc9b")
	if halo>0:
		var t := fposmod(time*0.92,1.0)
		glow(-207,734,42,31,Color(1.0,0.80,0.4,(1.0-t)*0.37))
		if halo>1.0:
			# Firelight rises from different stretches of the handrail in response.
			for i in 14:
				var u := fposmod(i*0.53+time*(0.16+i%3*0.021),1.0)
				var x := -278+i*18+roundf(6*sin(i+4*u))
				var y := 614-194*u
				var tint := Color("ffbf62") if i%2 else Color("8df2df")
				tint.a = (halo-1.0)*sin(u*PI)*0.8
				glow(x,y,12,12,Color(tint,tint.a*0.71))
				rect(x-1,y-1,3,3,tint.to_html())
