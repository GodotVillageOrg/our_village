extends RefCounted
## The three guests are separate actors from VillagePlayer. Artwork and physical
## feet share a world position. Turning and walking never move the player's body.
const HERO := preload("res://entries/my_room/wings/guild/art/hero.png")
const MILU := preload("res://entries/my_room/wings/guild/art/milu.png")
const CROW := preload("res://entries/my_room/wings/guild/art/bar_raven.png")
const HEADS := preload("res://entries/my_room/wings/guild/art/portraits.png")
const WALKERS := ["hero","milu"]
const PEOPLE := ["hero","milu","karon"]
const CAPTIONS := {"hero":"与金发青年交谈","milu":"与弥露交谈","karon":"问问嘉隆"}
# Every entry is the trimmed frame and the boot contact in the source atlas.
# The crow is pinned to its eye rather than its ever-changing wing-tip box.
const HERO_CELLS := [
	[109,63,203,299,237,357], [501,63,220,305,632,363], [896,63,212,302,1022,360],
	[135,466,166,300,231,762], [522,466,191,296,621,758], [909,466,185,301,1011,762],
	[156,873,172,300,219,1169], [531,872,195,302,612,1170], [934,873,188,303,1008,1172]
]
const MILU_CELLS := [
	[162,65,144,320,234,381],[555,65,143,324,626,385],[947,69,144,320,1017,385],
	[159,474,138,307,230,777],[543,474,163,307,627,777],[938,474,159,305,1020,775],
	[162,883,143,319,234,1198],[554,883,142,319,625,1198],[948,884,143,318,1018,1198]
]
const FLIGHT := [
	[96,468,252,262,298,626],[493,508,269,222,711,626],[876,572,303,159,1127,624],
	[83,959,272,182,298,982],[499,959,266,216,712,982],[902,956,270,150,1120,979]
]
# The paths trace the clear aisles, not shortcuts through the table or stools.
const STOPS := {
	"hero":[Vector2(327,173),Vector2(327,109),Vector2(203,109),Vector2(154,106),
		Vector2(246,106),Vector2(360,100),Vector2(360,171),Vector2(327,173)],
	"milu":[Vector2(551,254),Vector2(551,274),Vector2(456,274),Vector2(414,226),
		Vector2(442,274),Vector2(551,274),Vector2(551,254)]
}
const WAITS := {
	"hero":[8.0,0.0,3.4,5.3,0.0,5.5,0.0,0.0],
	"milu":[14.0,0.0,0.0,5.6,0.0,0.0,0.0]
}
const GAIT := [0,1,0,2]
const FLAPS := [0,1,2,3,4,5,2,1]
var sprites := {}
var bodies := {}
var paths := {}
var waits := {}
var distances := {}
var directions := {}
var poses := {}
var frames := {}
var expressions := {}
var time := 0.0
var crow_anchor := Vector2.ZERO
var attention := ""
var lines := ""
var emote := ""
var _hover_phase := 0.0
var _sidestep := ""
var _destination := Vector2.ZERO
var _mid_speech := false
var _resume := {}


func _build_strip(tex: Texture2D, cells: Array, zoom: float) -> Array:
	var strip := []
	var source:Image = tex.get_image() if DisplayServer.get_name()!="headless" else null
	for c:Array in cells:
		var region := Rect2i(c[0],c[1],c[2],c[3])
		var pivot := Vector2(c[4]-c[0],c[5]-c[1])
		var sprite:Texture2D
		var ratio:=Vector2.ONE
		if source:
			var cut:=source.get_region(region)
			var size:Vector2i=(Vector2(region.size)*zoom/1.5).round()
			cut.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
			# Clear the faint semi-transparent halo so scenery shows between poses.
			for y in size.y:
				for x in size.x:
					var pixel:=cut.get_pixel(x,y)
					pixel.a=smoothstep(0.52,0.88,pixel.a)
					cut.set_pixel(x,y,pixel)
			sprite=ImageTexture.create_from_image(cut)
			ratio=Vector2(size)/Vector2(region.size)
		else:
			var atlas:=AtlasTexture.new()
			atlas.atlas=tex
			atlas.region=region
			sprite=atlas
		var extent:Vector2=(Vector2(region.size)*zoom).round()
		strip.append([sprite,(-pivot*ratio).round(),extent/sprite.get_size()])
	return strip


func attach(stage:Node2D) -> void:
	frames.hero=_build_strip(HERO,HERO_CELLS,0.258)
	frames.milu=_build_strip(MILU,MILU_CELLS,0.254)
	frames.karon=_build_strip(CROW,FLIGHT,0.139)
	# Only Milu and Karon have portraits. The proprietor is absent on an
	# ordinary day and the protagonist has no portrait window of his own.
	var source:Image=HEADS.get_image() if DisplayServer.get_name()!="headless" else null
	for id:String in ["milu","karon"]:
		var row: Array[Texture2D]=[]
		for j in 2:
			var region:=Rect2i(43,512*j+3,426,501) if id=="milu" else Rect2i(556,512*j+3,461,501)
			if not source:
				var face:=AtlasTexture.new()
				face.atlas=HEADS
				face.region=region
				row.append(face)
			else:
				var crop:=source.get_region(region)
				crop.resize(108,127,Image.INTERPOLATE_LANCZOS)
				row.append(ImageTexture.create_from_image(crop))
		expressions[id]=row
	sprites={"hero":stage.get_node("Visitor"),"milu":stage.get_node("Desk"),"karon":stage.get_node("Companion")}
	for id:String in PEOPLE:
		var person:Sprite2D=sprites[id]
		person.centered=false
		person.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		poses[id]=-1
		var direction:=CharacterSheet.DIR_RIGHT if id=="hero" else CharacterSheet.DIR_LEFT
		directions[id]=direction
		if id=="karon":
			continue
		distances[id]=0.0
		paths[id]=0
		waits[id]=WAITS[id][0]
		person.position=STOPS[id][0]
		var body:=CharacterBody2D.new()
		body.name="Feet_"+id
		body.position=person.position
		body.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
		body.collision_layer=1
		body.collision_mask=3
		var col:=CollisionShape2D.new()
		var shape:=RectangleShape2D.new()
		shape.size=Vector2(22,16)
		col.shape=shape
		col.position=Vector2(0,-8)
		body.add_child(col)
		stage.add_child(body)
		bodies[id]=body
		_pose(id,0)
	sprites.karon.z_index=3
	crow_anchor=sprites.hero.position+Vector2(55,-6)
	_bird(0.0)


func _pose(id:String, step:int) -> void:
	var person:Sprite2D=sprites[id]
	var dir:int=directions[id]
	var base:=0 if dir==CharacterSheet.DIR_DOWN else (6 if dir==CharacterSheet.DIR_UP else 3)
	var cell:=step if id=="karon" else base+step
	var data:Array=frames[id][cell]
	person.texture=data[0]
	person.offset=data[1]
	var scale: Vector2=data[2]
	person.scale=Vector2(-scale.x if dir==CharacterSheet.DIR_LEFT else scale.x,scale.y)
	poses[id]=cell


func point(id: String) -> Vector2:
	return crow_anchor if id=="karon" else sprites[id].position


func face(id:String, target:Vector2) -> void:
	var diff:=target-point(id)
	if diff.length_squared()<36.0:
		return
	directions[id]=CharacterSheet.dir_from_vector(diff)
	_pose(id,0)


func _bird(dt:float) -> void:
	# Keep the crow by the protagonist's shoulder. Its contact area follows
	# the floor projection, not the tips of the wings or their vertical bob.
	var target:Vector2=point("hero")+Vector2(55,-6)
	crow_anchor=crow_anchor.move_toward(target,dt*140.0)
	var eye_offset:=10 if directions.karon==CharacterSheet.DIR_RIGHT else -10
	var perch:=crow_anchor+Vector2(eye_offset,-57+sin(3.3*time)*3.6+cos(time*6.0)*1.2)
	var bird:Sprite2D=sprites.karon
	bird.position=perch.round()
	_hover_phase+=dt*(14.5 if lines=="karon" else 11.4)
	_pose("karon",FLAPS[int(_hover_phase)%FLAPS.size()])


func _idle(id:String,stage:Node2D) -> void:
	if id=="hero":
		if paths[id]==3:
			face(id,Vector2(96,24))
		elif paths[id]==5:
			face(id,Vector2(360,-8))
		else:
			face(id,point("milu"))
	else:
		face(id,point("hero") if paths[id]==3 else Vector2(427,285))
	if stage.player and stage.visitor_feet().distance_to(point(id))<76.0:
		face(id,stage.visitor_feet())


func _walk(id:String,stage: Node2D, dt:float) -> void:
	var body:CharacterBody2D=bodies[id]
	# Keep both members of the pair in place while a visitor turns to the crow.
	if _resume.has(id) and (id=="milu" or body.position.distance_to(stage.visitor_feet())>89):
		# A courtesy step must never strand the hostess in front of a bar stool.
		# The physical return is interruptible by a passer-by.
		var back:Vector2=_resume[id]-body.position
		if back.length()>0.5 and not body.test_move(body.global_transform,back):
			var step:=back.limit_length(76.0*dt)
			body.move_and_collide(step)
			sprites[id].position=body.position
			distances[id]+=step.length()
			directions[id]=CharacterSheet.dir_from_vector(step)
			_pose(id,GAIT[int(distances[id]/7.5)%GAIT.size()])
			return
		_resume.erase(id)
	if body.position.distance_to(stage.visitor_feet())<80.0 or attention==id or (id=="hero" and attention=="karon"):
		face(id,stage.visitor_feet())
		return
	if waits[id]>0.0:
		waits[id]-=dt
		_idle(id,stage)
		return
	var next: int=(paths[id]+1)%STOPS[id].size()
	var dst: Vector2=STOPS[id][next]
	var delta:Vector2=dst-body.position
	if delta.length()<=1.0:
		paths[id]=next
		waits[id]=WAITS[id][next]
		_idle(id,stage)
		return
	var step:=delta.limit_length(dt*(49.0 if id=="hero" else 43.0))
	var old:=body.position
	var hit:=body.move_and_collide(step)
	sprites[id].position=body.position
	if hit:
		waits[id]=0.3
		_pose(id,0)
		return
	distances[id]+=body.position.distance_to(old)
	directions[id]=CharacterSheet.dir_from_vector(delta)
	_pose(id,GAIT[int(distances[id]/7.5)%GAIT.size()])


func _greet(stage: Node2D,dt:float) -> void:
	# A small, collision-tested side step separates the faces during a close
	# greeting. The player's contact stays latched until the conversation closes.
	if not _mid_speech:
		_mid_speech=true
		var id:String=stage._station
		if not WALKERS.has(id):
			return
		var body:CharacterBody2D=bodies[id]
		var diff:Vector2=stage.visitor_feet()-body.position
		if absf(diff.x)>=35 or absf(diff.y)>67:
			return
		var sign_x:float=-1 if diff.x>=0 else 1
		for aim in [sign_x,-sign_x]:
			var step_x:float=diff.x+aim*42.0
			var goal:=Vector2(step_x,0.0)
			if absf(step_x)<60 and not body.test_move(body.global_transform,goal):
				_sidestep=id
				_destination=body.position+goal
				if not _resume.has(id):
					_resume[id]=body.position
				break
	if _sidestep.is_empty():
		return
	var walker:CharacterBody2D=bodies[_sidestep]
	var shift:Vector2=(_destination-walker.position).limit_length(106.0*dt)
	if shift.length()<0.5 or walker.move_and_collide(shift):
		face(_sidestep,stage.visitor_feet())
		_sidestep=""
		return
	sprites[_sidestep].position=walker.position
	distances[_sidestep]+=shift.length()
	directions[_sidestep]=CharacterSheet.dir_from_vector(shift)
	_pose(_sidestep,GAIT[int(distances[_sidestep]/7.5)%GAIT.size()])


func step(stage: Node2D, dt:float, focus:String) -> void:
	time+=dt
	attention=focus
	if stage.active:
		_greet(stage,dt)
	else:
		_mid_speech=false
		_sidestep=""
		for id:String in WALKERS:
			_walk(id,stage,dt)
		directions.karon=CharacterSheet.DIR_RIGHT if focus=="karon" and stage.visitor_feet().x>crow_anchor.x else CharacterSheet.DIR_LEFT
	_bird(dt)
	if not stage.active:
		for id:String in PEOPLE:
			stage.routes[id].position=point(id)


func respond(stage: Node2D, who:String, expression:String, station:String) -> void:
	lines=who
	emote=expression
	var you:Vector2=stage.visitor_feet()
	if who=="pause":
		face("hero",you if station=="hero" else point("milu"))
		face("milu",point("hero"))
		directions.karon=CharacterSheet.DIR_LEFT
	elif who=="milu":
		face("milu",point("hero") if station in ["hero","karon"] or expression in ["offer","laugh"] else you)
		face("hero",point("milu"))
		directions.karon=CharacterSheet.DIR_RIGHT
	else:
		face("hero",you if station=="hero" else point("karon"))
		face("milu",point("hero"))
		directions.karon=CharacterSheet.DIR_RIGHT if you.x>=crow_anchor.x else CharacterSheet.DIR_LEFT


func portrait(id:String, alternate:bool) -> Texture2D:
	return expressions[id][int(alternate)]
