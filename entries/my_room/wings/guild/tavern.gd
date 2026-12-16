extends "res://entries/my_room/wings/guild/interior.gd"
## This guild belongs to the north wing of the house. Direct F6 opens just the room.
const ROOM_EDITION := 7
const MEMORY := &"my_room_inn_evening_5"
const AREA := preload("res://shared/interaction/interactive_component.tscn")
const SIGN := preload("res://entries/my_room/wings/sign.gd")
const GuildTheme := preload("res://entries/my_room/wings/guild/guild_theme.gd")
const BY_VOICE := {"milu":354.0,"karon":534.0}
# Two short, original 3/4 tunes. Zero notes are rests, not transport controls.
const RECORDS := [
	[64,67,71,0,69,67,62,66,69,0,67,66,60,64,67,71,69,67,62,0,59,62,64,0,
	 67,71,74,0,72,71,69,67,66,64,62,0,60,64,67,69,66,62,64,0,0,59,62,0],
	[69,0,72,71,69,0,64,0,67,0,69,71,72,0,76,74,72,0,71,0,67,0,64,0,
	 62,64,65,0,69,65,64,67,72,0,71,0,69,64,65,0,67,64,69,0,0,0,64,67]
]
const BASS := [[48,50,45,47,48,43,45,40],[45,40,41,43,38,40,41,45]]
const SONGS := ["雨过石桥","晚归的蓝鸟"]

var routes := {}
var memory: Dictionary
var _lines: Array
var _line := 0
var _skin: GuildTheme
var _advance_pending := false
var _choice_made := -1
var _camera: Camera2D
var _sheet := CharacterSheet.new()
var _melody_clock := 0.0
var _arrived := false
var _prompt_top := false
var _reach_shape: CollisionShape2D
var _accompaniment: Acoustics
var _voice_hits := 0
var _in_room:=false
var _using_guild_camera:=false
var _hall_zoom:=1.0
var _map_layer:TileMapLayer
var _cell_origin:=Vector2i.ZERO


func _ready() -> void:
	super._ready()
	bounds=Plan.SIZE*Plan.TILE
	var wing:=get_node_or_null("../Wing") if on_house_floor else null
	if wing:
		hud=wing.hud
	else:
		hud=SIGN.new()
		hud.name="Feedback"
		add_child(hud)
	if on_house_floor:
		process_physics_priority=1
		$EntryPoint.remove_from_group("entry_point")
		$NavLayer.enabled=false
		_map_layer=get_node("../NavLayer")
		_cell_origin=_map_layer.local_to_map(_map_layer.to_local(global_position))
	else:
		_map_layer=$NavLayer
	memory=get_tree().get_meta(MEMORY,{})
	get_tree().set_meta(MEMORY,memory)
	lodged=memory.get("lodged",false)
	letter_open=memory.get("letter",0)>0
	selected_song=memory.get("song",0)
	var shell:=Node2D.new()
	shell.name="GuildInterior"
	shell.z_index=-9
	shell.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	shell.draw.connect(_draw_part.bind(shell,room_shell))
	add_child(shell)
	for x in Plan.SIZE.x:
		for y in Plan.SIZE.y:
			_map_layer.set_cell(_cell_origin+Vector2i(x,y),0,Vector2i.ZERO)
	for id: String in Plan.BODIES:
		var span: Rect2i=Plan.BODIES[id]
		for x in range(span.position.x,span.end.x):
			for y in range(span.position.y,span.end.y):
				_map_layer.erase_cell(_cell_origin+Vector2i(x,y))
		_solid(Plan.solid(id),id)
		var at:=Plan.sort_point(id)
		if id in ["cabinet","fern","supplies","casks","return_bar"]:
			# Retain full Y sorting, but don't redraw stationary joinery and bottles
			# on each tick of the music, candlelight or typewriter.
			var fixture:=Node2D.new()
			fixture.name=id
			fixture.position=at
			fixture.draw.connect(_draw_part.bind(fixture,item.bind(id)))
			add_child(fixture)
		else:
			add_piece(id,at)
	var w:=bounds.x
	var h:=bounds.y
	for wall: Rect2 in [Rect2(-48,-48,w+96,48),Rect2(-48,0,48,h),
			Rect2(w,0,48,h)]:
		_solid(wall,"edge")
	if on_house_floor:
		_solid(Rect2(-48,h,384,48),"front_left")
		_solid(Rect2(432,h,480,48),"front_right")
	else:
		_solid(Rect2(-48,h,w+96,48),"preview_wall")
	cast.attach(self)
	for id:String in cast.PEOPLE:
		_register(id)
	for id: String in Plan.LABELS:
		_register(id)
	for part in _parts:
		if part.name==&"Foreground":
			part.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	_sync_record_prompt()
	if lodged:
		routes.counter.set_meta("wing_label","按铃找弥露")
	get_viewport().size_changed.connect(_frame_room)


func _solid(box: Rect2, id: String) -> void:
	var body:=StaticBody2D.new()
	body.name="Stop_"+id
	body.position=box.get_center()
	var col:=CollisionShape2D.new()
	col.shape=RectangleShape2D.new()
	col.shape.size=box.size
	body.add_child(col)
	add_child(body,true)


func _register(id: String) -> void:
	var target:=AREA.instantiate() as InteractiveComponent
	target.name="Guild_"+id
	target.prompt_text=""
	target.action=InteractiveComponent.Action.EMIT
	var person:bool=cast.PEOPLE.has(id)
	target.position=cast.point(id) if person else Plan.anchor(id)
	target.set_meta("wing_label",cast.CAPTIONS[id] if person else Plan.LABELS[id])
	target.set_meta("wing_room",name)
	var contact:=Rect2(target.position-Vector2(15,54),Vector2(30,43)) if person else Plan.detector(id)
	var shape:=RectangleShape2D.new()
	shape.size=contact.size
	var col:=target.get_node("CollisionShape2D") as CollisionShape2D
	col.shape=shape
	col.position=contact.get_center()-target.position
	add_child(target)
	target.interacted.connect(interact.bind(id))
	routes[id]=target


func configure_player(visitor: VillagePlayer) -> void:
	player=visitor
	_reach_shape=player.get_node("TalkArea/CollisionShape2D")
	_camera=player.get_node("Camera2D") as Camera2D
	_camera.position_smoothing_enabled=false
	_hall_zoom=_camera.zoom.x
	_arrived=true
	if not on_house_floor:
		_camera.top_level=true
		_camera.global_position=Plan.VIEW.get_center()
		_frame_room()
		_enter_guild()
		_camera.reset_smoothing()
		_camera.force_update_scroll()


func _enter_guild() -> void:
	_in_room=true
	memory["visits"]=int(memory.get("visits",0))+1
	_title_time=2.25 if memory.visits==1 else 0.0
	sound("bell",617,0.44,0.19)
	refresh()


func _crossing() -> void:
	var local_y:=visitor_feet().y
	if not _in_room and local_y<379:
		_enter_guild()
	elif _in_room and local_y>400:
		_in_room=false
		_title_time=0
		_song_hint=0
		if playing:
			_stop_record(false)
		_reset_prompt()
		ambience("hearth",0.0)
	# No changes of scene, player position or active-house ticket. The same camera
	# looks up the hallway and comes to rest on the existing oblique composition.
	var blend:=smoothstep(0.0,236.0,554.0-local_y)
	if blend>0.0 or _using_guild_camera:
		_using_guild_camera=blend>0.0
		var rect:=get_viewport_rect().size
		_camera.zoom=Vector2.ONE*lerpf(_hall_zoom,minf(rect.x/Plan.VIEW.size.x,rect.y/Plan.VIEW.size.y),blend)
		_camera.position=(Plan.VIEW.get_center()-visitor_feet())*blend


func _physics_process(dt: float) -> void:
	if not _arrived or not is_instance_valid(_reach_shape):
		return
	if on_house_floor:
		_crossing()
	if not _in_room:
		return
	var focus:=player.talk_target
	var who:String=focus.name.trim_prefix("Guild_") if is_instance_valid(focus) else ""
	cast.step(self,dt,who)
	if active:return
	var side:=absf(_reach_shape.position.x)>0.1
	for id: String in Plan.SEATS:
		var spot: InteractiveComponent=routes[id]
		var on:=Plan.reachable(id,visitor_feet(),side)
		if spot.enabled!=on:
			spot.enabled=on
			spot.get_node("CollisionShape2D").set_deferred("disabled",not on)


func _frame_room() -> void:
	if is_instance_valid(_camera):
		var rect:=get_viewport_rect().size
		if on_house_floor:
			_hall_zoom=clampf(minf(rect.x/736.0,rect.y/448.0),1.0,3.0)
			_camera.zoom=Vector2.ONE*_hall_zoom
			_crossing()
		else:
			_camera.zoom=Vector2.ONE*minf(rect.x/Plan.VIEW.size.x,rect.y/Plan.VIEW.size.y)


func _reset_prompt() -> void:
	if not _prompt_top:return
	var holder:=hud._box.get_parent() as CenterContainer
	holder.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	holder.offset_top=-74
	holder.offset_bottom=-8
	_prompt_top=false


func _open_line() -> void:
	_page=_lines[_line]
	_printed=0
	_page_age=0.0
	_surprised=false
	_choice=0
	var cue:String=_page[2] if _page.size()>=3 else ""
	cast.respond(self,_page[0],cue,_station)
	if _page[0]==Book.RECEIPT:
		if not lodged:
			memory["lodged"]=true
			memory["first_topic"]=_choice_made
			lodged=true
			routes.counter.set_meta("wing_label","按铃找弥露")
		sound("metal",860,0.39,0.29)
	elif _page[0]==Book.CHOICE:
		sound("leaf",240,0.16,0.28)
	elif _page[0]==Book.PAUSE:
		sound("cloth",153,0.25,0.22)
	elif _station=="letter" and _line==0:
		sound("leaf",162,0.19,0.23)
	_present()
	refresh()


func _advance_page() -> void:
	_line+=1
	if _line<_lines.size():
		_open_line()
		return
	memory[_station]=int(memory.get(_station,0))+1
	if _station=="letter":
		letter_open=true
	_close()


func _perform_page(dt: float) -> void:
	_page_age+=dt
	if _page[0]==Book.PAUSE:
		var has_reaction:bool=_page.size()>1 and _page[1]=="surprise"
		if has_reaction and not _surprised and _page_age>=0.89:
			_surprised=true
			sound("glass",870,0.13,0.18)
		if _page_age>=(1.52 if has_reaction else 1.08):
			_advance_page()
		return
	_sync_performance()


func _present() -> void:
	if _page[0]==Book.PAUSE:
		return
	var ui:=get_node_or_null("/root/DialogueUI") as DialogueUI
	if not ui or not ui.has_node("Panel/Margin/Text"):
		push_warning("公会酒馆找不到村庄对话组件。")
		_close()
		return
	var words:String=_page[1]
	if _page[0]==Book.CHOICE:
		words+="\n"+_page[2]
	elif _page[0]==Book.RECEIPT:
		words="金发青年收下了"+words+"。"
	_skin=GuildTheme.new()
	_skin.attach(ui,_draw_guild_ornaments)
	if _page[0]==Book.CHOICE:
		_skin.select_choice(_choice)
	elif _page[0]==Book.RECEIPT:
		_skin.label.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	ui.chars_per_second=1.0/0.043
	ui.closed.connect(_spoken,CONNECT_ONE_SHOT)
	GameShell.say(words)
	if _page[0] in [Book.CHOICE,Book.RECEIPT]:
		ui.skip_typing()
	_position_text()


func _position_text() -> void:
	var view:=get_global_transform_with_canvas().translated_local(panel_offset())
	match _page[0]:
		Book.CHOICE:
			_skin.arrange(view,Rect2(283,-220,298,128),Vector2(16,37),34)
		Book.RECEIPT:
			_skin.arrange(view,Rect2(132,-129,602,118),Vector2(105,33),25)
		_:
			_skin.arrange(view,Rect2(133,-231,598,113),Vector2(159,40),25)


func _draw_guild_ornaments() -> void:
	if _skin==null or _page.is_empty():return
	var saved_ink:=_ink
	_ink=_skin.decoration
	_paint_ornaments()
	_ink=saved_ink


func _spoken() -> void:
	_skin.detach()
	_skin=null
	# Let the village finish closing the previous line before opening the next.
	_advance_pending=true
	_resume_story.call_deferred()


func _resume_story() -> void:
	if not _advance_pending or not active or mode!=Mode.TALK:return
	_advance_pending=false
	_answer()


func _release_text() -> void:
	_advance_pending=false
	if _skin==null:return
	var window:DialogueUI=_skin.ui
	if is_instance_valid(window) and window.closed.is_connected(_spoken):
		window.closed.disconnect(_spoken)
		if window.is_open():window.close()
	_skin.detach()
	_skin=null


func _exit_tree() -> void:
	_release_text()
	super._exit_tree()


func _sync_performance() -> void:
	if _skin==null:return
	_position_text()
	if _page[0] in [Book.CHOICE,Book.RECEIPT]:return
	# Follow the village typewriter for voice and portrait cues. Only the
	# shared Label reveals glyphs, including when the player skips a line.
	var words:String=_page[1]
	var count:int=_skin.label.visible_characters if _skin.ui.is_typing() else words.length()
	if count<=_printed:return
	var jumped:=count>_printed+1
	_printed=count
	var mark:=words[_printed-1]
	if mark in ["。","！","？","…"]:
		_skin.ui.chars_per_second=1.0/0.127
	elif mark in ["，","、","\n"]:
		_skin.ui.chars_per_second=1.0/0.086
	else:
		_skin.ui.chars_per_second=1.0/0.043
		if _printed%2==1 and not jumped:
			var pitch:float=BY_VOICE[_page[0]]
			sound("chord",pitch+(_printed%3)*9,0.054,0.135)
			_voice_hits+=1
	if jumped:sound("wood",207,0.07,0.14)


func _answer() -> void:
	if _page[0]==Book.CHOICE:
		_choice_made=_choice
		_lines.append_array(Book.branch(_station,_choice,int(memory.get("first_topic",0))))
		sound("wood",336,0.12,0.21)
	_advance_page()


func use(id: String) -> void:
	if active:
		key(KEY_SPACE)
		return
	_title_time=0.0
	_song_hint=0.0
	match id:
		"hero","karon","milu","counter","register","letter":
			_station=id
			_lines=Book.start(id,memory)
			_line=0
			_choice_made=-1
			mode=Mode.TALK
			begin()
			if id=="counter":
				_chime=0.43
				sound("bell",991,0.63,0.37)
			else:
				sound("leaf",283,0.19,0.24)
			_open_line()
		"notices":
			_notice=memory.get("paper",0)
			mode=Mode.BOARD_VIEW
			begin()
			sound("leaf")
		"record":
			_toggle_record()
		_:
			if Plan.SEATS.has(id):
				_sit_down(id)


func _input(event: InputEvent) -> void:
	if active and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		_close()
		sound("cloth",214,0.14,0.19)
		get_viewport().set_input_as_handled()
		return
	super._input(event)


func key(code: Key) -> void:
	var ok:=code in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]
	match mode:
		Mode.TALK:
			if ok:
				if _skin!=null:GameShell.advance_dialogue()
				elif not _advance_pending:_answer()
			elif _page[0]==Book.CHOICE and code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_A,KEY_S,KEY_D]:
				_choice=1-_choice
				if _skin!=null:
					_skin.select_choice(_choice)
				sound("wood",360+_choice*55,0.09,0.23)
		Mode.SIT:
			if ok:
				_close()
				sound("wood",210,0.15,0.25)
		Mode.BOARD_VIEW:
			if ok:
				memory["paper"]=_notice
				_close()
			elif code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
				_notice=posmod(_notice+(-1 if code in [KEY_LEFT,KEY_A] else 1),Book.NOTICES.size())
				sound("leaf",298,0.19)


func cancel() -> void:
	_release_text()
	if mode==Mode.SIT:
		_sitter.hide()
		player.get_node("Sprite").show()
	mode=Mode.FREE
	cast.lines=""
	_page=[]
	_station=""


func _close() -> void:
	cancel()
	finish()


func _sit_down(id: String) -> void:
	mode=Mode.SIT
	begin()
	if not _sitter:
		_sitter=Sprite2D.new()
		_sitter.texture=player.sheet
		_sitter.hframes=CharacterSheet.SHEET_COLS
		_sitter.vframes=CharacterSheet.SHEET_ROWS
		_sitter.offset=Vector2(0,-48)
		_sitter.z_index=0
		add_child(_sitter)
	_sitter.position=Plan.sort_point(id)+Vector2(0,1)
	_sitter.offset=Plan.stool_top(id)+Vector2(0,7-48)-_sitter.position
	_seat_direction=Plan.SEATS[id]
	_sitter.frame=_sheet.frame_index("sit",_seat_direction,0)
	player.get_node("Sprite").hide()
	_sitter.show()
	sound("wood",156,0.14,0.25)
	note("E　起身",0)


func _sync_record_prompt() -> void:
	routes.record.set_meta("wing_label","停下唱片" if playing else "播放《"+SONGS[selected_song]+"》")


func _stop_record(select_next: bool) -> void:
	playing=false
	_accompaniment.queue_free()
	_accompaniment=null
	if select_next:
		selected_song=(selected_song+1)%SONGS.size()
		memory["song"]=selected_song
		sound("wood",160,0.13,0.23)
	_sync_record_prompt()


func _toggle_record() -> void:
	if playing:
		_stop_record(true)
	else:
		_accompaniment=Acoustics.new()
		add_child(_accompaniment)
		playing=true
		beat=0
		elapsed=0.0
		_melody_clock=0.0
	_song_hint=2.4
	_sync_record_prompt()


func _music(dt:float) -> void:
	elapsed+=dt
	_melody_clock-=dt
	if _melody_clock>0:
		return
	_melody_clock+=0.235 if selected_song==0 else 0.298
	var melody:int=RECORDS[selected_song][beat]
	var base:int=BASS[selected_song][beat/6]
	if beat%6==0:
		_accompaniment.hit("wood",midi(base),0.54,0.42)
	elif beat%2==0:
		_accompaniment.hit("chord",midi(base+12),0.34,0.16)
	if melody>0:
		_accompaniment.hit("bell" if selected_song==0 else "glass",midi(melody),0.39,0.29 if mode==Mode.TALK else 0.48)
	beat=(beat+1)%RECORDS[selected_song].size()


func midi(value:int) -> float:
	return 440*pow(2.0,(value-69)/12.0)



func tick(dt: float) -> void:
	if not _arrived or not _in_room:
		return
	ambience("hearth",0.13)
	_title_time=maxf(0.0,_title_time-dt)
	_chime=maxf(0.0,_chime-dt)
	_song_hint=maxf(0.0,_song_hint-dt)
	# Escape messages from the shared HUD must never mask the next station.
	var focus:=player.talk_target
	var next: String=focus.name.trim_prefix("Guild_") if is_instance_valid(focus) else ""
	if _waypoint!=next and not active:
		_waypoint=next
		hud.clear_message()
	if playing:
		_music(dt)
	if mode in [Mode.TALK,Mode.BOARD_VIEW]:
		# The player keeps its original physical TalkArea while the idle art looks
		# at the local edge of the desk, not through it toward a distant point.
		var key_:String="notices" if mode==Mode.BOARD_VIEW else _station
		var target:Vector2=cast.point(key_) if cast.PEOPLE.has(key_) else Plan.anchor(key_)
		var delta:=target-(visitor_feet()-Vector2(0,9))
		var facing:=CharacterSheet.dir_from_vector(delta)
		player.get_node("Sprite").frame=_sheet.frame_index("idle",facing,int(t*4)%4)
	_place_prompt()
	if mode==Mode.TALK:
		_perform_page(dt)
	elif mode==Mode.SIT:
		_sitter.frame=_sheet.frame_index("sit",_seat_direction,int(t*4)%6)


func _place_prompt() -> void:
	var top:=visitor_feet().y>300.0
	if top==_prompt_top:
		return
	_prompt_top=top
	var anchor:=hud._box.get_parent() as CenterContainer
	anchor.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
	anchor.offset_top=8 if top else -74
	anchor.offset_bottom=74 if top else -8
