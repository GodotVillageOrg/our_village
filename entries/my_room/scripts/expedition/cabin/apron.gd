@tool
extends "res://entries/my_room/scripts/expedition/cabin/outcrop.gd"
## Foreground outcrop in front of the cliff. Abrupt breaks in the turf
## cut across long angled strata, with deeper planes fading into night.
const BANK := [
	[0,762],[43,765],[76,756],[134,751],[161,756],[184,765],
	[247,767],[269,758],[325,760],[361,766],[422,765],[455,759],
	[506,764],[542,753],[576,755]
]
const DEPTH := [31,68,94,63,67,40,35,61,74,59,51,89,68,46,30]
const LEDGE := ["28394e","33445a","26364a","334458","273453","39495a"]


func _draw() -> void:
	rect(0,768,576,64,"0f1626")
	for i in 34:
		var a:=(i*257+41)%573
		var b:=812+(i*43)%35
		rect(a,b,1+i%2,1+i%2,"7eadc190")
	for i in BANK.size()-1:
		_block(i)
	# A foreground slope coming in from the west. Several rocks carry
	# enough moss to grow over the silhouettes of the stones behind them.
	crag(59,765,46,33,8,false)
	crag(146,761,36,24,3)
	crag(295,775,77,33,4,false)
	crag(515,767,56,33,7,false)
	crag(521,755,47,30,5)
	for p in [[10,762,21],[55,762,28],[88,759,42],[156,764,23],[218,767,12],
			[317,764,28],[366,768,21],[437,767,16],[482,769,16],[526,756,39]]:
		herbs(p[0],p[1],p[2],p[0]*3+1)
	# Roots descend only on the sheltered faces.
	for loc:Vector2 in [Vector2(98,767),Vector2(128,762),Vector2(246,774),Vector2(446,770),Vector2(536,761)]:
		var steps := 4+int(loc.x)%6
		for j in steps:
			var x:=loc.x+roundf(3.1*sin(0.63*j))
			var y:=loc.y+4*j
			rect(x,y,2,5,"203b37")
			var sign_x:=1 if j%2 else -1
			rect(x+sign_x*3,y,5,3,"345c45")
			rect(x+sign_x*4,y,2,1,"5f8563")
	for i in 38:
		var fade:=smoothstep(0.0,36.0,i)
		rect(0,785+2*i,576,2,Color(0.057,0.086,0.15,fade).to_html())


func _block(i:int) -> void:
	var a:=Vector2(BANK[i][0],BANK[i][1])
	var b:=Vector2(BANK[i+1][0],BANK[i+1][1])
	var da:=Vector2(clampf((285-a.x)*0.100,-16,16),DEPTH[i])
	var db:=Vector2(clampf((285-b.x)*0.100,-16,16),DEPTH[i+1])
	var foot_a:=a+da
	var foot_b:=b+db
	var mid:=a.lerp(b,0.43+0.16*sin(1.4*i))
	var crease:=mid+Vector2(1+i%4,8+i%7)
	var low:=foot_a.lerp(foot_b,0.53)-Vector2(0,6+i%9)
	quad(a,b,foot_b,foot_a,"161d31")
	quad(a,crease,low,foot_a,LEDGE[(i*7)%6])
	quad(crease,b,foot_b,low,"202b41" if i%2 else "1a273e")
	quad(a,b,b+Vector2(0,5),crease,"32484a")
	beam(a,mid,4,MOSS[(i+1)%6])
	beam(mid,b,5,MOSS[i%6])
	beam(crease,crease.lerp(low,0.4),2,"45526a87")
	if i%3==1:
		var arm:=a.lerp(foot_a,0.57)
		beam(arm,arm+Vector2(12,2),3,"171d32")
		beam(arm+Vector2(12,2),arm+Vector2(15,7),2,"182130")
	if b.x-a.x>38:
		var chip:=a.lerp(b,0.33)+Vector2(0,7)
		beam(chip,chip+Vector2(13,1),2,"72878a55")
		beam(chip+Vector2(8,0),chip+Vector2(10,5),2,"51667156")
