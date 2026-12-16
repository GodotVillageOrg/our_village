@tool
extends RefCounted
## Paint used only by the fixed orthographic view. The transparent cells
## keep the original shaded mesh. Coordinates are the 160 × 144 native grid.
## The rigid assembly moves by whole texels. Hardware on the skids has its
## own anchors, so a compressed leg never drags a decal off its hinge.

const SIZE := Vector2i(160,144)
const REST := Vector2i(45,61)
# The 'g' swatch restores the glass under the fine edge of the gasket.
const INK := {
	"g":"ff00ff", "h":"a18876",
	"#":"17192d", "X":"24253a", "x":"353b50", "s":"4b5367", "S":"697991",
	"i":"92a4b4", "I":"c8d5cd", "k":"362333", "K":"54303a",
	"w":"763e32", "W":"965133", "r":"b96033", "R":"d87c3b",
	"b":"b27644", "B":"da9952", "a":"f2b960", "A":"ffda87",
	"l":"fff2b7", "L":"fff6d6", "c":"c6a388", "C":"eed3a4",
	"t":"163345", "u":"225061", "v":"33736e", "V":"599d89",
	"m":"8fd2ac", "M":"b6f9d8", "p":"404569", "P":"717eae", "z":"a4cbf5"
}

var art := Image.create(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
var colors := {}

func _init() -> void:
	for glyph in INK:
		colors[glyph] = Color(INK[glyph])


func stroke(x:int, y:int, row:String) -> void:
	for j in row.length():
		var key := row[j]
		if key != ".":
			art.set_pixel(x+j, y, colors[key])


func strip(x:int, y:int, wide:int, key:String) -> void:
	art.fill_rect(Rect2i(x,y,wide,1),colors[key])


func motif(x:int, y:int, rows:Array) -> void:
	for j in rows.size():
		stroke(x,y+j,rows[j])


func paint(drop:int) -> Texture2D:
	_gear(drop)
	_underside()
	_stores()
	_cabin()
	_engine()
	_half_tones()
	return ImageTexture.create_from_image(art)


func _underside() -> void:
	# Belts frame the three fins of the isolator block. Barely visible,
	# the rear lag sits behind the more prominent amber front pin.
	motif(88,74,[
		".......xxXxxXxx....",
		"......xxxxXXXxxX...",
		".....xXXXxxxXXxxX..",
		"....xxXxxSsssxXxx..",
		"...xxXxSSSSSSxXxx..",
		"..xxxXs#S#S#S#Xxx..",
		".xxxxXs#S#S#S#Xxx..",
		"XxxxxXs#S#S#S#Xxx..",
		"XxxxxXxxssssxxXxx..",
		"XxxxxXXbBBBBbXXxx..",
		"xssxxxXwwwwwwXxxX..",
		"XssxxxxXXXXXXxxxX..",
		"XSSsxxxxxxxxxxXX...",
		".XsssxxxxxXXX......",
		"..XssxxxXX.........",
		"...XxxxXX..........",
		"....XXX............",
	])
	# Recessed pickup well, elliptical steel lip and blue enamel on its near edge.
	motif(69,79,[
		".......xxxxxxx........",
		"....xxsssSSssssxx.....",
		"..xsSiiSssssssssssx...",
		".xsSSSxxXXXXXXXxxSSx..",
		"xSSxXX###########XXsx.",
		"sxx#ppPPPPPPPPPpp##Xx.",
		"XssxppPPPzzzPPPppxxX..",
		"..XSSSSSsssSSSSsssX...",
		".....xxxxxxxxxx.......",
	])
	# Two lift bells at different depths. The left one is tucked under a crossbar.
	_bell(60,84)
	_bell(102,90)
	# Bearing pins on the two ends of the rail.
	for p:Vector2i in [Vector2i(65,79),Vector2i(97,72)]:
		motif(p.x-3,p.y-3,[
			"..XXX..",
			".XBBbx.",
			"xBAKKbx",
			"xBb#kwX",
			"xbbKwKX",
			".XwwwX.",
			"..XXX..",
		])


func _bell(px:int, y:int) -> void:
	motif(px-5,y-5,[
		"..xSSssxx..",
		"..sSssxxX..",
		".XsSSSssxX.",
		".XiissssxX.",
		"xSiiSSsssxX",
		"xX#######XX",
		".XpPPPPppX.",
		"...xxxxx...",
	])


func _stores() -> void:
	# Strapped roll. A short, arcing highlight follows the round end.
	motif(97,22,[
		".......baAaBBBBbbb....",
		"......aABbBRRRRRRbb...",
		".....BaAbwBRRRRRRbwb..",
		"....aABwKBRRRBBrRrKwW.",
		"...aBRwKwRRRRRRrrrKKwK",
		"..BBRwKWrrrrrrrrrrKKwK",
		".BbRrWKWrrrrrrrrrwKwWk",
		".bRrrWKWrrrwwwwwwwKwwk",
		"WrrwwWKWwwwwwwwwwKKwk.",
		".wwwwWKKwwwwwwKKKkkk..",
		"..wwKKkkKKKKkkkxxxx...",
		"....kkXXXXXxxxxxx.....",
	])
	# Brushed-steel exhaust and its deep return shadow.
	motif(118,20,[
		"........xsx.........",
		".......xSiSx........",
		"......sSSiSSx.......",
		".....ICssSSiSSx.....",
		"....xSICssSSiSSx....",
		"....sSsICssSiSSx....",
		"...xSSssICssSSSsx...",
		"...xSSssSICssSSssx..",
		"..xSSssxsSICssssssx.",
		"..xSssxxxsSICssssxx.",
		"..XssxxXxxsSICssxx..",
		"..XxsxXKXxxsSICxx...",
		"...XxXwKXXxxsSxxX...",
		"...XXwwwKXXxssXX....",
		"...KwwwwwKXxxxX.....",
		"...KwwwwwwKXX.......",
		".....KwwwwKK........",
	])
	# The oxygen flask. The warm brass band has one dark edge and an
	# amber glint. The barrel reflects the colder light over the mountains.
	motif(108,37,[
		"..........kkXXXXx......",
		"........kkvvVVVVvtx....",
		"......ttVVVVmmmVVVtK...",
		".....vBkVmmmmVVVVVvkW..",
		"....VVbAbVVVVVVVVVvtK..",
		"...VVvrWbBVVVVVVVVvWK..",
		"..VVVvvKwBVVVVVvvvvvWK.",
		".VVVVvvvwBvvvvvvvvvvWK.",
		".VVVvvvvwBvvvvvvvvvvWK.",
		".VVvvvvuwBvvvvvvvvuuWK.",
		".vvvvvvuWbvvvvvvuuuuWK.",
		".vvvvvuuWbvvvuuuuuuuWK.",
		".vvvuuuuWbuuuuuuuvvtK..",
		".vvuuuuuWbuuuuuvvttK...",
		".uuuuuuuWbuuuvvttk.....",
		".uuuuuuuWbvvvttkk......",
		"..uuuuuuWWttkk.........",
		"....uuutttkk...........",
	])
	motif(117,53,[
		".........bbbb....",
		"......bbBBbbbW...",
		"...bbBBbbbWWWwk..",
		".bBBbbbWWWwwwk...",
		"bbbWWWwwwkkk.....",
		"WWWwwwkkk........",
		"wwkkkk...........",
	])



func _engine() -> void:
	# A folded lip on the bright cowling separates the engine pod from
	# the two colder flasks. The tangent over the aft exhaust is in shadow.
	motif(92,48,[
		".......xxxSSssxX......",
		".....xxKKbbbbbbKx.....",
		"....xSsWWBBBBbbWKx....",
		"...sSICCCCAAAACccKx...",
		"..sICCCLLLCCCCCCccKx..",
		"..sICCLLLLLLCCCCccKx..",
		".sICCCLLLLLLCCCcccbx..",
		".sCCCLLLLLLCCCCccbbx..",
		"xSCCLLLLLLCCCCcccWWK..",
		"xSCCLLLLCCCCcccbbWKX..",
		"xSCCCCCCCCCcccbbWWKX..",
		"xsCCCCCCCCcccbbWKKX...",
		"xsCCCCCCccccbbbWKKX...",
		".xsCCCcccccbbbWKKX....",
		"..xsCccccbbbWWKKX.....",
		"...xsccbbbWWWKKX......",
		"....xxbWWWKKKxx.......",
		".....XXXXXXX..........",
	])
	# Rolled rings are cut at three different angles. A thin band of
	# reflected amber on the back edge of the throat, metal on the brow.
	motif(98,38,[
		"...xxxxx....",
		".xSSSSSSsx..",
		"xSXXXXXXXsx.",
		"xXkkwwwkkXx.",
		"xX#KKKKK#Xx.",
		".XsxxxxxsX..",
		".xSIIISSsx..",
		"..sSSssxx...",
		"..xSsxxxX...",
		"...xssxX....",
		"...XXxxX....",
		"...WbbbW....",
		"...KwwwK....",
	])
	# Cast shadow under the port bell.
	motif(84,61,[
		"....Kxxxxxxxxx.",
		"...Kxxxxxxxxxx.",
		"..Kxxxxxxxxxx..",
		".Kxxxxxxxxxx...",
		".hKKxxxxxxx....",
		"..hKKxxxx......",
	])
	motif(85,53,[
		"....XXX......",
		"..xsiIissxx..",
		".xsXXXSiSSsx.",
		"xSX###XSissx.",
		"xS#Kk##xSSssx",
		"xs#Kwk#XsSSsx",
		"xs#KwK#XxSSsx",
		"xx#KwK#Xxsssx",
		".X#Kwk#XxssxX",
		".X#Kk##Xxssx.",
		".Xx###XxxsxX.",
		"..XsxxXssxx..",
		"...XsssxxX...",
		"....XXXX.....",
	])
	motif(105,55,[
		".....xxxxxx.....",
		"...xsSSiiSSx....",
		"..xsSiIIiSSsx...",
		".xsiISsxXXXxsx..",
		".xSIisX#####Xsx.",
		"xSSisX#kwrrwkXsX",
		"xSSsxX#KwwwWKXsx",
		"xsssxX#kKKKKkXsX",
		"xsssxxX#####XxxX",
		".xxxXxxX###XxsxX",
		".XxxXssxxxxssxX.",
		"..XxxsSSSSSssX..",
		"...XXsSSssxxX...",
		"....XXxxxxxX....",
		"......XXXXX.....",
	])

	# The warm glass sits inside a cold steel yoke bolted into the aft
	# frame. Leave a deep return underneath, clear of the dock railing.
	motif(103,65,[
		"XsSsxX..........",
		"xSiSsX.........X",
		"XsSssxX.......xx",
		"XxsSSxXXXXXXXxXX",
		"XxxsiiSSSSSSssX.",
		"XxxXSXbbbbbXSX..",
		".XXXsKBAAabKsX..",
		"..XXsKAlLlaKxX..",
		"...XsKBAAabKxX..",
		"....XsxwwwwxX...",
		".....XXXXXXX....",
	])


func _cabin() -> void:
	# Gasket, round brass bead, dark backing and enamel. The far collar
	# is foreshortened toward the top of the pressure shell.
	var bead := [49,51,52,53,54,55,55,56,56,57,57,57,58,58,58,58,58,58,58,58,58,57,57,57,56,56,55,55,54,53,52]
	var enamel := "LLLLLLLCCCCCCCCCCCCCCCCccccccccc"
	var band := [82,83,84,85,86,87,87,88,88,89,89,89,90,90,90,90,91]
	for j in band.size():
		var y := j+36
		var tip:int = band[j]
		strip(67,y,tip-67,"L" if j<7 else "C")
		stroke(tip,y,"aRRW" if j<7 else "BRrw")
		if j in [3,4,13,14]:
			stroke(tip+1,y,"bW" if j%2==0 else "aB")
	# Follow the local curvature down to the shaded metal sill.
	for y in range(53,70):
		var edge := 90 if y<=55 else 87
		if y>=66:
			edge=83
		strip(69,y,edge-69,"c" if y>=55 else "C")
		if y<58:
			strip(71,y,67-y,"C")
		if y>=63:
			var start := 80-floori((y-63)*1.5)
			strip(start,y,edge-start,"h")
	for j in bead.size():
		var y := 42+j
		var x: int = bead[j]
		var back: int = x+15
		stroke(x-2,y,"gg")
		strip(x,y,back-x,enamel[j])
		stroke(x,y,"XabK" if j<8 else ("XBWK" if j<18 else "Xbwk"))
		stroke(back-2,y,"BwxXbb" if j<8 else ("bKxXbb" if j<18 else "WkXxWW"))
	# Brass shoe under the rotating fork and a small running light.
	# A little pitched saddle takes the weight of the scanner.
	motif(84,34,[
		".....XXxxxX......",
		"....xsSSSssxXXXXX",
		"...XxxxxxxxXXXXkk",
		"....KKKwwwKKK....",
	])
	motif(58,36,[
		"...bbbbwwW..",
		"..sSssbbbwK.",
		".xssSsxwbwwK",
		"xxsssssXbBwK",
		"xxsSSSssXBwK",
		".XXXXXXXXxXb",
	])
	motif(55,38,[
		"...xxxxx....",
		".XbBBBBbbx..",
		"XBAAlllAAwX.",
		"XbAAllAAabK.",
		".XwwwwwKKk..",
	])
	# A faded wayfinding star on the open enamel panel.
	motif(77,48,[
		"....v....",
		"....v....",
		"...vvv...",
		"..vvVvv..",
		"vvvVCVvvv",
		"..vvVvv..",
		"...vvv...",
		"....v....",
		"....v....",
	])
	# Signal glass has one pixel of quiet enamel beside the climbing cable.
	motif(62,49,[
		"..KK..",
		".KxssK",
		"KxIMmx",
		"XxMmux",
		".KvvK.",
		"..kk..",
	])
	motif(62,63,[
		".KKKK.",
		"KXxxxK",
		"XxAaBx",
		"XxBbbX",
		".XwwX.",
	])
	# Two uninterrupted edges with an ivory relief across the collar.
	for j in range(17,22):
		stroke(52+j,70-j,"CCCC")
	for j in 27:
		stroke(53+j,70-j,"Kk")
	for i in 14:
		strip(53+i*2,71+(1 if i>=7 else 0),2,"K")
	motif(77,41,[
		".xxx.",
		"xSIBx",
		"xBbbX",
		"XbwkX",
		".XXX.",
	])
	motif(49,68,[
		"..xxx..",
		".sSSsx.",
		"xSaBbxX",
		"xsBbwxX",
		".XwwwX.",
		"..XXX..",
	])


func _gear(drop:int) -> void:
	# Calibrated to the projected toe pins and contact points of Frame.FEET.
	# The shoe stays fixed as the upper hull moves. Both bent toes have a
	# steel lip, a darker sole and a bronze bolt in the leather hinge.
	for right in [false,true]:
		var sx := 110 if right else 30
		var sy := (111 if right else 108) - drop
		motif(sx,sy,[
			"..............ssSS..",
			".............sSiISx.",
			".Sx........XssiiSsx.",
			".iSSsx...XxsSSSsssx.",
			".SSssSSSSSSsssssxxX.",
			"..ssssssssssxxxxXX..",
			"...xxxxxxxXXXXXX....",
			"....XXXXXX..........",
			".....###............",
		])
		var toe_x := 117 if right else 41
		var toe_y := (116 if right else 113) - drop
		_bolt(toe_x,toe_y)
		var kx := 108 if right else 51
		var ky := (97 if right else 95) - drop + (1 if drop==2 else 0)

		# Edge-lit damper. A narrow bevel remains visible between the wood
		# and the dark rail behind it, including at the bottom of the stroke.
		for i in 11:
			var dx := floori((i+1)*0.55)
			if right:
				stroke(kx-dx-1,ky-i,"sBbwxss")
			else:
				stroke(kx+dx-5,ky-i,"SiBWwXb")
		# Graduated edges along the wood, then the steel damper at its foot.
		for j in 9:
			var y := ky+j+3
			var dx := floori(0.625*(j+3))
			if right:
				stroke(kx+dx-1,y,"BbbWw" if j<6 else ("BbbWK" if j==6 else "wKKsx"))
			else:
				stroke(kx-dx-3,y,"BbbWWw" if j<6 else ("BBbWWK" if j==6 else "wKKsxx"))
		_bolt(kx,ky)


func _bolt(x:int,y:int) -> void:
	motif(x-3,y-3,[
		"..xxx..",
		".xsssx.",
		"xsKwwKX",
		"xsBabwX",
		"xsbBWKX",
		".XKKkX.",
		"..XXX..",
	])


func _half_tones() -> void:
	# Only the inside corners of bright material. The ink keyline stays solid.
	for at:Vector2i in [Vector2i(54,42), Vector2i(59,48), Vector2i(60,50), Vector2i(61,53)]:
		stroke(at.x,at.y,"c")
