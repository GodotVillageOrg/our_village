@tool
extends "res://entries/my_room/scripts/expedition/cabin/kit.gd"
## Full gear when stored. Hooks and empty fittings remain on the frame.
const Cut := preload("res://entries/my_room/scripts/expedition/cabin/clearance.gdshader")
var away := false
var nearby := false


func _ready() -> void:
	var trim:=ShaderMaterial.new()
	trim.shader=Cut
	material=trim


func update_rack(worn: bool, reached: bool, feet:=Vector2(-999,-999)) -> void:
	material.set_shader_parameter("visitor",feet)
	if away == worn and reached == nearby:
		return
	away = worn
	nearby = reached
	queue_redraw()


func _draw() -> void:
	# Roped crossbar with open space behind the fabric. Each end has a
	# sloping brace, two timber shoes and a small iron tie.
	oval(0,-6,70,9,"181626a6")
	for sign_x: int in [-1,1]:
		var brace := Vector2(sign_x*61,-62)
		var end := Vector2(sign_x*34,-87)
		beam(brace,end,9,SEAM)
		beam(brace,end,5,"9d5933")
		beam(brace-Vector2(0,1),end-Vector2(0,1),2,"e6a160")
		beam(Vector2(54*sign_x,-57),Vector2(70*sign_x,-10),3,"ad8649")
		beam(Vector2(60*sign_x,-26),Vector2(36*sign_x,-10),5,"68412c")
	# Broad straps lie behind the jacket and leave daylight at its sides.
	rect(-28,-80,56,55,"1c292a91")
	for x:int in [-68,58]:
		post(x,-86,11,83)
		band(x-1,-77,13,10)
		band(x-1,-24,13,11)
	timber(-69,-93,138,13,"9e5e37","e1a564")
	rect(-64,-81,128,4,SEAM)
	# A short run of painted hazard checks on each end of a well-worn lintel.
	for x:int in [-46,23]:
		for j in 4:
			rect(x+j*6,-90,6,6,"bc5036" if j%2==0 else "efd6a2")
	for u:int in [-65,60]:
		for j in 3:
			beam(Vector2(u+j*3,-94),Vector2(u-3+j*3,-79),3,"6e422a")
			beam(Vector2(u+j*3,-94),Vector2(u-3+j*3,-79),1,"ecc880")
	slab(-17,-95,34,13,"534436","ab834e","322c2b")
	rect(-12,-91,24,5,"ffc15e" if not away else "71dbd4")
	rect(-8,-90,16,3,"fff1bd" if not away else "ccffdf")
	rect(-55,-76,110,4,"231e27")
	rect(-54,-76,108,2,"be8149")
	for x:int in [-42,0,42]:
		rect(x-2,-78,5,10,"8c7952")
		rect(x,-72,3,6,"c39a61")
		rect(x+1,-67,5,2,"827557")
	# The helmet shelf is separate from the radio and the heavy boots.
	timber(23,-32,40,9,"804b31","daa85f")
	timber(-63,-27,42,9,"804b31","ce8f51")
	timber(-65,-17,131,11,"835234","cf8d51")
	for u in [-57,49]:
		band(u,-18,10,13)
	# Rolled trail blanket strapped under the green canisters.
	mitre(-55,-25,32,11,4,"172c30")
	mitre(-54,-24,30,8,3,"428077")
	for u in [-50,-34]:rect(u,-25,4,11,"ae8048")
	# Green medical tin and rolled patch tape stay in the room.
	slab(28,-23,21,10,"5b6748","8c9d65","36453b")
	rect(37,-22,3,7,PAPER)
	rect(35,-20,7,3,PAPER)
	rect(52,-23,7,6,"d78b38")
	rect(53,-22,5,3,"613d36")
	if away:
		# A bare shoulder yoke and a round cradle are visible once borrowed.
		beam(Vector2(-18,-56),Vector2(0,-66),4,"bd8356")
		beam(Vector2(18,-56),Vector2(0,-66),4,"bd8356")
		rect(-17,-57,35,3,"906441")
		oval(43,-37,14,5,"151b26")
		oval(43,-39,10,3,"897456")
		for x in [-51,-36]:
			rect(x,-64,4,31,"252335")
			rect(x,-64,2,27,"927454")
		rect(-54,-46,26,4,"475560")
		buckle(-41,-44)
	else:
		# The four pieces are drawn separately so no cropped remnants can appear.
		pack(-42,-69)
		draw_set_transform(Vector2(0,-67),0.025,Vector2(0.98,1.19))
		coat(0,0)
		draw_set_transform(Vector2.ZERO)
		for side:int in [-1,1]:
			boot(side*9,-20,side)
		draw_set_transform(Vector2(41,-49),-0.07,Vector2(0.74,0.76))
		hood(0,0,0,false,true)
		draw_set_transform(Vector2.ZERO)
	glow(0,-85,58,47,Color("ffbd4933" if not away else "78f6e04a"))
	if nearby:
		glow(41,-53,47,40,Color("ffd17b30" if not away else "67ebcc33"))
