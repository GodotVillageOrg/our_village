extends "res://entries/my_room/scripts/expedition/cabin/kit.gd"
## An outfit for the existing village player. Walk cadence follows the live
## sprite's sheet column, including the short walk into the transfer well.
var facing := CharacterSheet.DIR_DOWN
var _stride := 0
var _bob := 0


func _process(_dt: float) -> void:
	if not is_visible_in_tree():
		return
	var actor := get_parent() as Sprite2D
	if actor==null:
		return
	var at := actor.frame_coords
	var stride:int = [0,1,1,0,-1,-1][at.x%6] if at.y==2 else 0
	var bob := 1 if stride!=0 or (at.y==1 and at.x%6 in [2,3]) else 0
	if _stride!=stride or _bob!=bob:
		_stride = stride
		_bob = bob
		queue_redraw()


func _draw() -> void:
	var back := facing==CharacterSheet.DIR_UP
	var dir := 0
	if facing==CharacterSheet.DIR_LEFT: dir=-1
	if facing==CharacterSheet.DIR_RIGHT: dir=1
	var t:=_stride
	var h:=-_bob
	oval(0,-2,17,4,"13172475")
	if dir!=0:
		pack(-dir*12,-38+h,true)
		boot(-4-dir*t*4,-3+mini(0,t*4),dir)
		boot(4+dir*t*4,-3+mini(0,-t*4),dir)
	else:
		for k:int in [-1,1]:
			boot(k*8,-3+mini(0,k*t*4),k)
	draw_set_transform(Vector2(dir*2,h-34),0,Vector2(0.92,0.92))
	coat(0,0,dir,back,t*2)
	draw_set_transform(Vector2.ZERO)
	draw_set_transform(Vector2(dir*2,-50+h),0,Vector2(0.91,0.96))
	hood(0,0,dir,back)
	draw_set_transform(Vector2.ZERO)
	if back:
		draw_set_transform(Vector2(0,h-38),0,Vector2(0.9,0.9))
		pack(0,0,true)
		draw_set_transform(Vector2.ZERO)
		rect(-14,h-40,28,8,INK)
		rect(-12,h-39,24,6,"977044")
		rect(-10,h-38,18,2,"b4955b")
		for x in [-9,7]:rect(x,h-40,3,8,"4a332c")
	if dir!=0:
		# The near forearm swings opposite to the front boot.
		var u := -3*dir*t
		mitre(u-6,h-26,13,19,4,SEAM)
		rect(u-4,h-24,9,11,"bc9d72")
		rect(u-4,h-17,9,3,LINING)
		rect(u-3,h-13,8,5,BOOT)
