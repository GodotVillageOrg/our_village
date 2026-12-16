extends Node2D
## A connected guild already belongs to the same hand-built floor.
## Upper and lower floors share the original 48-pixel room and door plan.
const PLAN := "res://entries/my_room/planning/house_plan.json"
const DIR := "res://entries/my_room/wings/"
const ENTRY := "res://entries/my_room/entry.tscn"
const ARRIVAL := &"spring_house_arrival"
const INTERACTION := preload("res://shared/interaction/interactive_component.tscn")
const EXHIBIT := preload("res://entries/my_room/wings/exhibit.gd")
const DOOR := preload("res://entries/my_room/scripts/architecture/door_threshold.gd")
const SIGNS := preload("res://entries/my_room/wings/sign.gd")
const CARPENTRY := preload("res://entries/my_room/wings/house.gd")
const LABELS := {
	"scales": "翻开时间簿", "mirror": "照镜子", "reaction": "启动反应仪",
	"card_puzzle": "进入石板残局", "mine": "唤醒矿灵", "pogo": "雨铃练习",
	"encounter": "陪守门人坐一会儿", "portal": "换槽与复位", "watcher": "检查巡夜灯"
}
# Only the approved scripts declare their station list. Restoring an earlier room
# also restores its prompts, so no inert E targets remain after a single-room revert.
const STATIONS := {
	"scales": ["翻开旅簿"],
	"mirror": ["照镜子"],
	"reaction": ["开一轮反应练习", ["shutter",[20,2],"调整百叶"], ["budget",[19,4],"分配两轮筹码"]],
	"card_puzzle": ["入席决斗", ["case",[19,11],"检录卡组"]],
	"mine": ["查验矿脉", ["chest",[2,9],"查看金箱"], ["workbench",[4,2],"修补断梁"]],
	"pogo": ["取底图、羽毛笔或练铃", ["bench",[24,6],"在长椅上歇脚"]],
	"encounter": ["听听守夜人怎么说", ["jukebox",[25,15],"检查唱机"], ["seat",[22,15],"查看空座"]],
	"portal": ["收回方箱并复位", ["send",[4,3],"观察井底"], ["music",[2,12],"调试八音盒"], ["pickup",[8,6],"提放方箱"]],
	"watcher": ["靠近巡夜灯", ["repair",[23,11],"操作交接台"], ["shop",[19,2],"查看奇物账本"]]
}
const PREVIOUS_SPOTS := {
	"mine": [["chest",[2,9],"打开矿箱"]],
	"pogo": [["bench",[24,6],"在长椅上歇脚"]],
	"portal": [["send",[4,3],"投递风箱"],["music",[2,12],"听八音盒"]],
	"watcher": [["repair",[23,11],"操作备件台"]]
}
@export var floor_id := "level_1f"
var floor_height := 864
var rooms := {}
var hud := SIGNS.new()
var routes := {}
var stair_nodes := {}
var _changing := false
var _nav: TileMapLayer
var _occupied := {}


func _ready() -> void:
	y_sort_enabled = true
	_nav = get_parent().get_node("NavLayer")
	hud.name = "Feedback"
	add_child(hud)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PLAN))
	for level: Dictionary in data.levels:
		if level.id == floor_id:
			_build(level)
			break
	if get_tree().get_meta(ARRIVAL, "") == floor_id:
		get_tree().remove_meta(ARRIVAL)
		get_parent().get_node("EntryPoint").position = Vector2(672,-82) if get_parent().has_node("公会酒馆") else Vector2(648,216)


func _rect(nums: Array) -> Rect2i:
	return Rect2i(nums[0],nums[1],nums[2],nums[3])


func _center(nums: Array) -> Vector2:
	return Vector2(nums[0]*48+24,nums[1]*48+24)


func _build(level: Dictionary) -> void:
	var ground := floor_id == "level_1f"
	floor_height = int(level.size[1]) * 48
	var frame := CARPENTRY.new()
	frame.name = "Carpentry"
	frame.animated = false
	frame.hud = hud
	frame.level = level
	frame.bounds = Vector2i(1344,floor_height)
	add_child(frame)
	frame.get_node("Ground").z_index = -10 if not ground else -4
	var origins := {}
	for room: Dictionary in level.rooms:
		var box := _rect(room.rect)
		origins[room.id] = box
		if not ground:
			_mark_floor(box)
	if not ground:
		for door: Dictionary in level.doors:
			var aperture := _rect(door.rect)
			_mark_floor(aperture)
			var sill := DOOR.new()
			sill.name = "Sill_" + str(door.rooms[0]) + "_" + str(door.rooms[1])
			sill.direction = 1 if aperture.size.x == 1 else 0
			sill.position = Vector2(aperture.position * 48)
			sill.opening = aperture.size * 48
			sill.z_index = -6
			if floor_id != "level_2f":
				sill.sill_material = 2
			add_child(sill)
		for row in int(level.size[1]):
			var start := -1
			for col in 29:
				if col < 28 and not _occupied.has(Vector2i(col,row)):
					if start < 0:
						start = col
				elif start >= 0:
					var wall := Rect2i(start,row,col-start,1)
					frame.walls.append(wall)
					_solid(wall, "Wall_%d_%d" % [row,start])
					start = -1
	var painters := {}
	for feature: Dictionary in level.features:
		var id: String = feature.id
		if id == "marshmallow":
			continue
		if ground and id=="scales" and get_parent().has_node("公会酒馆"):
			rooms[id]=get_parent().get_node("公会酒馆")
			continue
		var source: GDScript = load(DIR + "rooms/" + id + ".gd")
		var artist: EXHIBIT = source.new()
		var part: Rect2i = origins[feature.room]
		if ground:
			part = Rect2i(14,6,2,1)
		artist.name = id
		artist.position = Vector2(part.position * 48)
		artist.bounds = part.size * 48
		if id in ["portal", "watcher"]:
			artist.bounds.y = 672
		artist.hud = hud
		rooms[id] = artist
		painters[feature.room] = artist
		if id == "portal":
			painters.music = artist
		if id == "watcher":
			painters.repair = artist
		add_child(artist)
		var current := source.get_script_constant_map().has("ROOM_EDITION")
		var stations: Array = STATIONS[id]
		_spot(id, "main", feature.at, stations[0] if current else LABELS[id])
		var extras: Array = stations.slice(1) if current else PREVIOUS_SPOTS.get(id, [])
		for extra: Array in extras:
			_spot(id, extra[0], extra[1], extra[2])
	for prop: Dictionary in level.props:
		if ground and prop.id != "balance":
			continue
		var rect := _rect(prop.rect)
		if prop.get("solid",true) and prop.id != "cube":
			_solid(rect, prop.id.to_pascal_case())
			var artist: EXHIBIT = painters.get(prop.room,frame)
			var feet := Vector2((rect.position.x + rect.size.x*0.5)*48,rect.end.y*48)
			artist.add_piece(prop.id,feet-artist.position)
	for stair: Dictionary in level.stairs:
		_solid(_rect(stair.rect),"Steps_" + stair.to)
		var area := _control("Stair_" + stair.to,stair.approach,stair.label)
		if ground and get_parent().has_node("公会酒馆"):
			area.position.x=(stair.rect[0]+stair.rect[2]*0.5)*48
		area.interacted.connect(_travel.bind(stair.to))
		stair_nodes[stair.to] = area
	frame.refresh()


func _mark_floor(box: Rect2i) -> void:
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			_occupied[Vector2i(x,y)] = true
			_nav.set_cell(Vector2i(x,y),0,Vector2i.ZERO)


func _solid(rect: Rect2i, id: String) -> void:
	var body := StaticBody2D.new()
	body.name = id
	body.position = Vector2(rect.position*48 + rect.size*24)
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(rect.size * 48)
	body.add_child(col)
	add_child(body)
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			_nav.erase_cell(Vector2i(x,y))


func _control(id: String, at: Array, caption: String) -> InteractiveComponent:
	var area := INTERACTION.instantiate() as InteractiveComponent
	area.name = id
	area.action = InteractiveComponent.Action.EMIT
	area.prompt_text = ""
	area.set_meta("wing_label",caption)
	area.position = _center(at) - Vector2(0,38)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(52,62)
	area.get_node("CollisionShape2D").shape = shape
	add_child(area)
	return area


func _spot(room_id: String, action: String, at: Array, caption: String) -> void:
	var id := room_id + "_" + action
	var area := _control(id,at,caption)
	area.set_meta("wing_room",room_id)
	area.interacted.connect(rooms[room_id].interact.bind(action))
	routes[id] = area


func _travel(_who: Node2D, destination: String) -> void:
	if _changing or GameShell.is_busy():
		return
	_changing = true
	_switch.call_deferred(destination)


func _switch(destination: String) -> void:
	var tree := get_tree()
	var path := ENTRY if destination == "level_1f" else DIR + destination.trim_prefix("level_") + ".tscn"
	tree.set_meta(ARRIVAL,destination)
	if tree.change_scene_to_file(path) != OK:
		tree.remove_meta(ARRIVAL)
		_changing = false
		hud.announce("楼梯暂时无法使用", 2.0)
