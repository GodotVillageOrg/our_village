@tool
extends "res://entries/my_room/scripts/expedition/pixels.gd"
## Two-pixel joinery shared by cabin furniture and structural timbers.
const SEAM := "241c23"
const DARK := "3b2830"
const IRON := "34343f"
const TEAL := "41716a"
const EDGE := "ae7044"
const GOLD := "edab55"
const PAPER := "efd19a"
const CEDAR := ["744638","885039","734437","985b3b","814839","85523c","6b4238"]
const TRIM := ["b98153","b97b50","d39156","9b613a","c58b59"]


func slab(x: int,y: int,w: int,h: int,fill: String,light: String,shadow: String) -> void:
	rect(x,y,w,h,SEAM)
	rect(x+2,y+1,w-4,h-3,fill)
	rect(x+2,y+1,w-4,2,light)
	rect(x+2,y+h-4,w-4,2,shadow)


func quad(a: Vector2,b: Vector2,c: Vector2,d: Vector2,ink: String) -> void:
	draw_colored_polygon(PackedVector2Array([a,b,c,d]),Color(ink))


func mitre(x: int,y: int,w: int,h: int,s: int,ink: String) -> void:
	var hull := PackedVector2Array([Vector2(x+s,y),Vector2(x+w-s,y),Vector2(x+w,y+s),
		Vector2(x+w,y+h-s),Vector2(x+w-s,y+h),Vector2(x+s,y+h),Vector2(x,y+h-s),Vector2(x,y+s)])
	draw_colored_polygon(hull,Color(ink))


func timber(x: int,y: int,w: int,h: int,tone: String,lip: String) -> void:
	rect(x,y,w,h,SEAM)
	rect(x+2,y+1,w-3,h-2,tone)
	rect(x+2,y+1,w-4,2,lip)
	rect(x+2,y+h-3,w-3,2,"3f1f2260")
	if h<9 or w<28:
		return
	var k := absi(x*37+y*11+w*3)
	for n in 3:
		var span := mini(w/2,6+(k+31*n)%41)
		var u := 5+(k*91+n*53)%(w-10-span)
		var v := 3+(k*17+n*13)%(h-6)
		rect(x+u,y+v,span,1,"ffc07838" if n==0 else "421d2454")
	if k%3==1:
		var u := x+10+k%(w-20)
		rect(u-7,y+h/2,15,2,"552a2857")
		rect(u-3,y+h/2-1,6,4,"3d202559")
		rect(u-1,y+h/2+2,7,1,"faba693d")


func band(x: int,y: int,w: int,h: int) -> void:
	slab(x,y,w,h,"4f4c50","9b8972","353039")
	rect(x+2,y+3,2,h-7,"776960")
	stud(x+w/2-2,y+h/2-2)


func post(x: int,y: int,w: int,h: int) -> void:
	rect(x,y,w,h,SEAM)
	rect(x+2,y+1,w-5,h-2,"6c3931")
	rect(x+3,y+2,4,h-4,"b67748")
	rect(x+5,y+2,5,h-3,"965336")
	rect(x+w-5,y+2,2,h-5,"4c2b29")
	for j in range(0,h-24,33):
		rect(x+w/2+2,y+j+4,1,14,"49242882")
		rect(x+6,y+j+11,1,13,"ffc37952")


func lamp(x:int,y:int,hot := true) -> void:
	# A wire cage around a glass tube. The top ring is dark against either sky or wood.
	oval(x,y-15,5,6,SEAM,1)
	oval(x,y-15,3,4,"80523b",1)
	rect(x-8,y-10,16,22,INK)
	rect(x-5,y-9,10,18,"b34c27")
	rect(x-4,y-8,8,14,"ffb740" if hot else "73adad")
	rect(x-2,y-7,4,12,"fff7ae" if hot else "d8ffe0")
	rect(x-8,y-2,16,1,"7a4d33")
	for v in [-12,7]:
		rect(x-8,y+v,16,4,SEAM)
		rect(x-6,y+v,12,2,"b87743")
	glow(x,y,44,47,Color("ff923755" if hot else "49e2ce48"))


func buckle(x: int,y: int) -> void:
	rect(x-4,y-3,8,6,SEAM)
	rect(x-3,y-2,6,4,GOLD)
	rect(x-1,y-1,3,2,"58302a")


func rivet(x: int,y: int) -> void:
	rect(x-1,y,3,3,"201921")
	rect(x-1,y,2,1,"cf9b62")
