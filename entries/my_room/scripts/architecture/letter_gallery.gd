@tool
extends Node2D
## Wall-mounted pigeonholes. Only the front approach in the new alcove can
## read them. The same SceneTree memory is used by the guild and this hallway.
const EVENING := &"my_room_inn_evening_5"
const INK := "302333"
var _last := -1
var _player: Node2D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	var area: InteractiveComponent = $Read
	area.set_meta("wing_label", "查看公会信架")
	area.set_meta("wing_room", "gallery")
	var col: CollisionShape2D=area.get_node("CollisionShape2D")
	col.shape=RectangleShape2D.new()
	col.shape.size=Vector2(64,26)
	_update_state()


func _physics_process(_dt:float) -> void:
	if Engine.is_editor_hint():
		return
	if not is_instance_valid(_player):
		_player=get_tree().get_first_node_in_group("player") as Node2D
		if not _player:
			return
	var front:=to_local(_player.global_position).y>=21
	if $Read.enabled!=front:
		$Read.enabled=front
		$Read.get_node("CollisionShape2D").set_deferred("disabled",not front)


func _update_state() -> void:
	var state:Dictionary=get_tree().get_meta(EVENING,{})
	var phase:=2 if state.get("lodged",false) else (1 if state.get("hero",0)>0 else 0)
	if phase!=_last:
		_last=phase
		queue_redraw()


func player_interact(_who: Node2D) -> void:
	if GameShell.is_busy():
		return
	_update_state()
	var notes := [
		"盖乌捎来口信，说路上碰见了一个金发青年，正在打听一座遭过魔物袭击的村庄。若有消息，沿主廊往北，到三只小猪找弥露。",
		"那位青年和一只会说话的乌鸦在找人。若在路上听说过「阿努莉斯」这个名字，请把回信送到三只小猪。",
		"收件处改到后街尽头了。给那位青年和嘉隆的信，交给酒馆的弥露也行。"
	]
	GameShell.say(notes[_last],"公会信架")


func _box(x:int,y:int,w:int,h:int,c:String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(c))


func _draw() -> void:
	# Local (0,0) is the face of the wall, just above its skirting.
	_box(-67,-18,144,40,"26172742")
	_box(-71,-22,142,40,INK)
	_box(-69,-20,138,36,"82503c")
	_box(-67,-18,134,30,"382532")
	_box(-73,-25,146,7,INK)
	_box(-71,-24,142,4,"bb8655")
	for i in range(5):
		var x:=-66+27*i
		_box(x,-17,24,27,"502f33")
		_box(x,-16,24,3,"281b27")
		for j in range(2 if i%2 else 1):
			var y:= -9-i%3*3+6*j
			_box(x+2,y,20,15,INK)
			_box(x+3,y+1,18,13,"f2dcad" if i==2 else "c0a17e")
			draw_line(Vector2(x+3,y+1),Vector2(x+12,y+7),Color("996240"),1.5)
			draw_line(Vector2(x+21,y+1),Vector2(x+12,y+7),Color("996240"),1.5)
			_box(x+10,y+6,4,4,"9b3327" if i==2 else "885338")
		_box(x-2,-17,2,29,"be895c")
	_box(-69,6,138,9,"714432")
	_box(-69,6,138,2,"d8a263")
	for x in range(-57,60,27):
		_box(x,9,9,4,INK)
		_box(x+1,9,7,2,"ccb483")
	if _last==2:
		_box(-6,-4,11,3,"9c382b")
		_box(-2,-7,3,10,"ac4035")
	_box(-73,15,146,5,INK)
	_box(-71,15,142,2,"a67449")
