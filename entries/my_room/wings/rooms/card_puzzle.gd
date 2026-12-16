extends "res://entries/my_room/wings/exhibit.gd"
## 月下第五盏。两位茶客各余 800 LP，仅模拟一个回应窗口。灯数和扣分为本地规则。
## 西柜检录或桌前跳过。翻牌后逆序解链，复盘只读，仪式另用一手示秋牌。
## https://store.steampowered.com/app/1449850/YuGiOh_Master_Duel/
## https://gametips.gg/storage/images/5/guide-images/yu-gi-oh-forbidden-memories-retro-review-introducing-the-hit-tcg-to-the-playstation-embedded-1.webp

const ROOM_EDITION := 3
const INK := "201829"
const LAPIS := "24345b"
const GOLD := "d7a649"
const SUN := "fff1a4"
const BRONZE := "9e522d"
const JADE := "59e6ce"
const CREAM := "f7e7ce"
const SILVER := "c2d7e2"
const NAMES := ["奉茶","双影","添水","煮沸"]
const ZONES := ["主卡组","额外卡组","墓地"]
const ORDER := [0,2,1]
enum View { ROOM, SORT, REPLY, CHAIN, SCORE, REPLAY, RITE }
var view := View.ROOM
var ready_hand: Array[int] = []
var sorted_cards := 0
var cursor := 0
var shake := 0.0
var wing_open := 0.0
var cups := 2
var chosen := 0
var delay := 0.0
var pulse := 0.0
var won := false
var lp := [800,800]
var stack: Array[int] = []
var grave: Array[int] = []
var history: Array[int] = []
var paused := false
var review := 0
var round_over := false

# The display uses a fresh hand. Never change the live graveyard or LP here.
class Ceremony:
	var index := 0
	var marked := 0
	var age := 0.0
	var placed := false
	func levels() -> int:
		return (3 if marked & 4 else 0) + (5 if marked & 8 else 0)
	func confirm() -> String:
		if (marked & 3)!=3:
			return "手里还缺仪式怪兽或对应的仪式魔法。"
		if levels()<8:
			return "祭印未合，素材等级合计至少要有 8。"
		placed = true
		return ""

var rite := Ceremony.new()

func use(id: String) -> void:
	if active:
		if view==View.RITE:
			_confirm_rite()
		else:
			key(KEY_SPACE)
		return
	begin()
	if id=="case":
		view = View.SORT
		cursor = 1
		sorted_cards = 0
		sound("wood",210)
		note("← → 选区　空格归位　Q 跳过检录　Esc 合柜",0)
	elif round_over:
		_score()
	else:
		_ready_cards()
		_start()

func _ready_cards() -> void:
	ready_hand.assign([0,2,3])
	sound("metal",375,0.3)

func _sort_card() -> void:
	if cursor!=ORDER[sorted_cards]:
		shake = 0.35
		sound("wood",135)
		note("这张要放进%s。　← → 换区　空格确认" % ZONES[ORDER[sorted_cards]],0)
		return
	sorted_cards += 1
	shake = 0.0
	if sorted_cards==3:
		_ready_cards()
		view = View.ROOM
		finish()
		note("双翼已展开。带着奉茶、添水、煮沸，到桌子左边按 E。",4)
	else:
		sound("leaf")
		note("第 %d 张　← → 选区　空格归位　Q 跳过" % (sorted_cards+1),0)

func _start() -> void:
	view = View.REPLY
	lp = [800,800]
	round_over = false
	won = false
	stack.assign([ready_hand[0],1])
	history.assign([2])
	grave.clear()
	chosen = 0
	cups = 2
	paused = false
	pulse = 0.4
	sound("leaf")
	note("← 添水 +1　→ 煮沸 +2　空格翻牌　Q 不回应　Esc 离席",0)

func _commit() -> void:
	if chosen:
		stack.append(ready_hand[chosen])
	view = View.CHAIN
	delay = 0.85
	sound("metal",492)
	note("后发先算　空格暂停或继续　暂停后按 → 解一环",0)

func _resolve_one() -> void:
	if view!=View.CHAIN or grave.size()>=stack.size():
		return
	var card := stack[stack.size()-1-grave.size()]
	match card:
		0: cups -= 1
		1: cups *= 2
		2: cups += 1
		3: cups += 2
	grave.append(card)
	history.append(cups)
	delay = 0.85
	pulse = 0.48
	sound("glass",330+grave.size()*110)
	if grave.size()==stack.size():
		won = cups==5
		lp[1 if won else 0] = 0
		round_over = true
		_score()
		sound("chord" if won else "stone",523 if won else 141,0.65)

func _score() -> void:
	view = View.SCORE
	paused = false
	note("空格回看墓地　Q 仪式试演　R 再来一局　Esc 离席",0)

func key(code: Key) -> void:
	var left := code in [KEY_LEFT,KEY_A]
	var right := code in [KEY_RIGHT,KEY_D]
	var ok := code in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
	var direction := int(right)-int(left)
	match view:
		View.SORT:
			if direction:
				cursor = posmod(cursor+direction,3)
				sound("wood")
			elif ok:
				_sort_card()
			elif code==KEY_Q:
				_ready_cards()
				view = View.ROOM
				finish()
				note("已备好教学手牌。到桌子左侧按 E。")
		View.REPLY:
			if direction:
				chosen = 1 if left else 2
				sound("leaf")
			elif code==KEY_Q:
				chosen = 0
				_commit()
			elif ok:
				if chosen:
					_commit()
				else:
					sound("wood",155)
					note("先按 ← 选添水或 → 选煮沸，再按空格。Q 放弃回应。",0)
		View.CHAIN:
			if ok:
				paused = not paused
				note("已暂停　→ 解一环　空格继续" if paused else "后发先算　空格暂停",0)
			elif right and paused:
				_resolve_one()
		View.SCORE:
			if ok:
				review = 0
				view = View.REPLAY
				sound("leaf")
				note("← → 逐张查看公开的结算记录　空格返回",0)
			elif code==KEY_R:
				_start()
			elif code==KEY_Q:
				rite = Ceremony.new()
				view = View.RITE
				_rite_hint()
		View.REPLAY:
			if direction:
				review = posmod(review+direction,history.size())
				sound("leaf")
			elif ok:
				_score()
		View.RITE:
			if code==KEY_Q:
				_score()
			elif code==KEY_R:
				rite = Ceremony.new()
				_rite_hint()
			elif rite.placed or code in [KEY_ENTER,KEY_KP_ENTER]:
				_confirm_rite()
			elif direction:
				rite.index = posmod(rite.index+direction,4)
				sound("wood")
			elif code==KEY_SPACE:
				rite.marked ^= 1 << rite.index
				sound("leaf")
				_rite_hint()

func _rite_hint() -> void:
	note("← → 选牌　空格勾选或撤销　E 召唤　Q 回到残局",0)

func _confirm_rite() -> void:
	if rite.placed:
		_score()
		return
	var problem := rite.confirm()
	if problem.is_empty():
		sound("chord",392,0.92)
		note("纸鹭从手牌升入空位。　R 倒回　Q 回到残局",0)
	else:
		shake = 0.36
		sound("stone",168)
		note(problem+"　空格勾选　E 重试　Q 返回",0)

func tick(dt: float) -> void:
	shake = maxf(0,shake-dt)
	pulse = maxf(0,pulse-dt)
	wing_open = move_toward(wing_open,0.0 if ready_hand.is_empty() else 1.0,dt*2.5)
	if view==View.RITE and rite.placed:
		rite.age += dt
	if view==View.CHAIN and not paused:
		delay -= dt
		if delay<=0:
			_resolve_one()

func cancel() -> void:
	view = View.ROOM
	shake = 0
	rite = Ceremony.new()
	if not round_over:
		stack.clear()
		grave.clear()
		history.clear()
		cups = 2
		chosen = 0
	sound("cloth")

func _gem(x: int, y: int, w: int, h: int, col: String) -> void:
	poly([[x,y-h],[x+w,y],[x,y+h],[x-w,y]],col)

func _wings(x: int, y: int, lit: bool) -> void:
	for d: int in [-1,1]:
		for j in 7:
			var a := d * (12 + j * 8)
			var dy := j * 2
			poly([[x+a,y-dy],[x+a+8*d,y-dy-2],[x+a+13*d,y-dy+6],[x+a+3*d,y+14-dy]],INK)
			l(x+a+4*d,y-dy+1,x+a+8*d,y+7-dy,SUN if lit else "c58d52",4)
			l(x+a+6*d,y-dy+5,x+a+8*d,y+7-dy,JADE if lit else "498296",3)
		l(x+8*d,y-1,x+68*d,y-16,GOLD,3)
	e(x,y,15,12,INK)
	e(x,y,13,10,GOLD)
	e(x,y,10,8,"a93e36")
	_gem(x,y,6,7,SUN if lit else "f47b44")

func _pendant(x: int, y: int) -> void:
	for d: int in [-1,1]:
		for j in 6:
			var a := x + d * (10 + 6*j)
			e(a,y-3-4*j,6,4,"d28a38")
			e(a,y-3-4*j,4,2,INK)
			r(a-3,y-7-4*j,5,1,SUN)
	poly([[x-29,y-4],[x,y-14],[x+29,y-4],[x,y+29]],INK)
	poly([[x-25,y-3],[x,y-11],[x+25,y-3],[x,y+24]],GOLD)
	poly([[x-25,y-3],[x,y+1],[x+25,y-3],[x,y-11]],SUN)
	poly([[x+25,y-3],[x,y+1],[x,y+24]],BRONZE)
	for d: int in [-1,1]:
		l(x+16*d,y-1,x+8*d,y+10,INK,2)
		l(x+13*d,y-6,x+3*d,y-2,BRONZE,2)
	_gem(x,y+5,8,10,INK)
	_gem(x,y+5,5,7,JADE if won else "358a9c")
	r(x-2,y+1,3,4,SUN)

func _relic(x: int, y: int, n: int) -> void:
	# 左起为风冠、莲盏、日轮、坠印、弦琴、沙瓶和羽扇。
	var col := SUN if won else "bf8e4d"
	if won:
		halo(x,y,31,29,"ffb43f77")
	if n == 3:
		_pendant(x,y-2)
		return
	e(x,y-1,19,19,"714536")
	e(x,y,17,18,"15182c")
	r(x-15,y+15,30,5,BRONZE)
	r(x-12,y+15,24,2,col)
	match n:
		0:
			for d: int in [-1,1]:
				poly([[x,y+3],[x+14*d,y-10],[x+9*d,y+9],[x,y+12]],col)
				l(x+4*d,y+4,x+9*d,y-2,BRONZE,2)
			_gem(x,y-4,5,10,SUN)
		1:
			e(x,y,11,6,col)
			r(x-2,y,4,12,col)
			r(x-8,y+10,16,2,col)
			for j in [-8,0,8]:
				_gem(x+j,y-6,4,6,col)
		2:
			e(x,y,11,11,col)
			e(x,y,8,8,LAPIS)
			for j in range(-9,10,9):
				_gem(x+j,y+1,3,6,JADE)
		4:
			for d: int in [-1,1]:
				l(x+d*11,y-9,x+d*7,y+8,col,3)
				l(x+d*7,y+8,x,y+12,col,3)
			l(x-10,y-6,x+10,y-6,SUN,2)
			for j in [-4,0,4]:
				l(x+j,y-6,x+j,y+6,col)
		5:
			r(x-5,y-12,10,11,col)
			e(x,y+3,9,8,col)
			r(x-10,y+1,20,4,BRONZE)
			r(x-8,y-12,16,3,SUN)
		6:
			for j in range(-2,3):
				l(x,y+6,x+j*6,y-12+absi(j)*3,col,3)
			r(x-2,y+5,4,8,SUN)
	_gem(x,y+2,3,4,JADE if won else "277688")

func _brazier(x: int, y: int) -> void:
	var flick := roundi(3.0*sin(8.0*t+x))
	halo(x,y-8,58,56,"ff9e3577")
	e(x,y,15,5,INK)
	e(x,y,12,4,BRONZE)
	poly([[x-9,y],[x-5,y-16],[x,y-10],[x+4,y-24+flick],[x+10,y-1]],"fb8934")
	e(x,y-5,4,7,SUN)
	r(x-12,y+2,24,3,GOLD)
	r(x-5,y+5,10,5,BRONZE)

func paint() -> void:
	# 砂岩接缝在室内结束，西侧门槛与过道均保持净空。
	r(0,0,480,288,"503640")
	for j in 9:
		for i in 10:
			var x := i*48
			var y := j*32
			var tile: String = ["916449","a07153","98684d","9c7256"][(i*5+j*3+i*j)%4]
			r(x+1,y+1,46,30,tile)
			r(x+2,y+2,44,2,"ce956740")
			r(x+6+(i*7+j*4)%22,y+9+j%4*3,9,2,"47323940")
	r(0,0,480,27,"231b3260")
	r(0,0,9,288,"35223366")
	r(464,0,16,288,"35223366")
	r(0,278,480,10,"35223366")
	# 梯形祭毯。两翼的末端和墙上垂下的锁链接续。
	poly([[170,14],[358,14],[404,258],[124,258]],"382337")
	poly([[174,17],[354,17],[398,253],[130,253]],"cd8d4f")
	poly([[178,17],[350,17],[392,249],[136,249]],LAPIS)
	for d: int in [-1,1]:
		l(264+d*79,29,264+d*118,244,"b9834d",2)
		l(264+d*65,29,264+d*104,244,"44718b",2)
		for i in 13:
			_gem(264+d*(74+i*3),39+i*16,5,6,"dda958" if i%2 else "569890")
		for i in 4:
			l(264+d*(27+i*4),43,264+d*(82+i*4),90,"345174",3)
	for x in range(133,399,8):
		r(x,255,4,7 if x%3 else 10,"c89153")
	_wings(264,225,won)
	r(0,-36,480,39,"62403a")
	r(0,-33,480,31,"c18d62")
	r(0,-30,480,24,"1d2846")
	r(0,-4,480,3,GOLD)
	for i in 20:
		r(3+24*i,-28,19,20,"1b223c")
		r(8+24*i,-23,10,2,"9a8253")
		r(11+24*i,-20,4,8,"607889")
	for x in [8,413]:
		r(x,-34,59,40,INK)
		r(x+9,-31,41,32,"996a51")
		r(x+12,-31,15,32,"c4996d")
		r(x+3,-30,53,7,"efba6d")
		r(x+6,-22,47,4,"267986")
		r(x+2,-3,55,7,BRONZE)
		_brazier(x+29,9)
	for i in 7:
		_relic(240+(i-3)*50,-11,i)
	e(264,183,82,11,"1b132484")
	e(363,140,24,8,"1b132484")
	e(95,235,51,8,"1b132484")
	if won:
		halo(245,3,112,55,"fdbf5957")
		for d: int in [-1,1]:
			for j in 11:
				_gem(240+d*(42-j*3),44-j*4,2,2,GOLD)

func _card(x: int, y: int, n: int, lit: bool) -> void:
	var face: String = ["87402e","67456d","236976","9f572a"][n]
	if lit:
		halo(x,y,34,48,"ffb94077")
	r(x-15,y-19,32,42,INK)
	r(x-14,y-18,28,38,SUN if lit else GOLD)
	r(x-12,y-16,24,34,face)
	r(x-10,y-14,20,19,INK)
	match n:
		0:
			e(x,y-5,8,5,GOLD)
			r(x-9,y-10,18,4,SUN)
			r(x-4,y,8,2,GOLD)
		1:
			for j in [-4,4]:
				e(x+j,y-5,5,7,SUN)
				e(x+j+2,y-6,4,6,INK)
		2:
			_gem(x,y-4,6,8,JADE)
			r(x-2,y-4,2,5,SUN)
		3:
			e(x,y-4,7,6,GOLD)
			r(x-4,y-12,8,7,BRONZE)
			r(x-5,y-12,10,2,SUN)
	# 牌面直接刻出数值，识字和听音均非必要。
	var op: String = ["−1","×2","+1","+2"][n]
	label_at(x-8,y+16,op,12,SUN)

# Each side's rows face the opposite chair. The closed halves slide to brass stops.
func _tile(x:int,y:int,zone:int) -> void:
	r(x-6,y-5,12,10,INK)
	r(x-5,y-4,10,8,[BRONZE,"53989a",CREAM][zone])
	if zone==0:
		_gem(x,y,4,3,INK)
	elif zone==1:
		r(x-4,y-3,7,6,LAPIS)
	else:
		r(x-4,y-3,5,3,BRONZE)
		r(x-4,y+1,7,1,INK)

func _table() -> void:
	for xx in [201,310]:
		r(xx,156,16,33,INK)
		r(xx+2,156,12,30,BRONZE)
		r(xx+3,173,9,4,GOLD)
	r(203,92,122,88,INK)
	r(206,156,116,20,"743534")
	for d: int in [-1,1]:
		var x := 264+d*roundi(31+wing_open*6)
		var c := JADE if d<0 else "e39066"
		for offset in [18,14,7]:
			r(x-29,77+offset,58,76,INK)
			r(x-27,79+offset,54,72,BRONZE)
		poly([[x-34,92],[x-22,76],[x+22,76],[x+34,92],[x+34,138],[x+22,154],[x-22,154],[x-34,138]],GOLD)
		r(x-30,90,60,50,INK)
		r(x-24,80,48,70,LAPIS)
		for j in 5:
			for line in 2:
				var u := x+d*(line*15-6)
				var v := 115+(j-2)*13
				r(u-6,v-5,13,11,"16182e")
				r(u-5,v-4,11,9,"404667")
				if line==1 and (j==1 or (d==-1 and j==3)) and not round_over:
					_tile(u,v,0)
		r(x-d*18,86,1,58,c)
		_tile(x+d*22,115+d*15,0)
		_tile(x+d*22,115-d*15,2 if round_over else 1)
		_tile(x-d*20,115+d*16,1)
		for v in [89,141]:
			e(x+d*21,v,4,4,INK)
			e(x+d*21,v,2,2,GOLD)
		_gem(x,115,4,5,c)
	for j in 7:
		var x := 216+16*j
		e(x,164,8 if j==4 else 6,8 if j==4 else 6,SUN if j==4 else INK)
		e(x,164,5,5,JADE if j<cups else "523946")
		if j<cups:
			halo(x,163,14,14,"70ffde70")
			r(x-2,162,4,2,SUN)
	if won:
		halo(264,115,96,64,"ffc3483d")
		_wings(264,77,true)

func item(id: String) -> void:
	match id:
		"card_table":
			_table()
		"chair":
			r(340,83,38,59,INK)
			r(343,89,32,41,BRONZE)
			r(346,96,24,25,"8f3e38")
			r(347,96,22,3,"d86756")
			r(367,70,10,62,GOLD)
			r(369,72,6,58,LAPIS)
			for j in 4:
				_gem(372,79+13*j,4,5,SUN)
		"tea":
			r(49,189,94,47,INK)
			r(52,193,88,39,"773d31")
			r(52,190,88,23,"c68d58")
			r(55,213,82,3,GOLD)
			for i in 3:
				var x := 58+28*i
				r(x,217,20,12,BRONZE)
				r(x+7,220,6,3,GOLD)
				r(x,178,22,23,INK)
				r(x+1,180,20,10,"845348")
				_tile(x+11,197,i)
			e(130,207,9,4,"633449")
			e(130,204,8,4,CREAM)
			e(130,203,6,2,"794132")

func _panel(x:int,y:int,w:int,h:int) -> void:
	r(x+4,y+6,w,h,"2113236a")
	r(x,y,w,h,INK)
	r(x+2,y+2,w-4,h-4,GOLD)
	r(x+4,y+4,w-8,h-8,"151d36")
	r(x+8,y+8,w-16,h-16,LAPIS)
	for a in [x+5,x+w-6]:
		for b in [y+5,y+h-6]:
			_gem(a,b,4,4,JADE)

func _register() -> void:
	_panel(32,14,330,141)
	var j: int = ORDER[sorted_cards]
	label_at(51,41,"检录   %d / 3　　%s" % [sorted_cards+1,["未用的主牌","蓝边额外牌","已用的明牌"][j]],15,SUN)
	for i in 3:
		var x := 93+103*i
		r(x-44,88,86,47,GOLD if i==cursor else INK)
		r(x-42,90,82,43,"452a36" if i==cursor else "1b2038")
		_tile(x,101,i)
		label_at(x-27,124,ZONES[i],13,CREAM)
		if i==cursor:
			var dx := roundi(sin(t*72)*shake*13)
			_tile(x+dx,63,j)
			_gem(x,78,4,4,JADE if shake==0 else "fa825d")

func _duel() -> void:
	_panel(194,31,278,225)
	var reprise := view==View.REPLAY
	var move_index := review if reprise else grave.size()
	var count: int = history[move_index]
	var at_end := move_index==stack.size()
	var text := "五盏胜　余灯负"
	if reprise:
		text = "墓地复盘 %d / %d"%[review,stack.size()]
	elif view==View.CHAIN:
		text = "暂停 · 逐环解" if paused else "从右向左解链"
	elif at_end:
		text = "对席归零" if won else "己方归零"
	label_at(283,60,text,13,SUN)
	for i in 2:
		var x := 234+i*198
		var hp: int = lp[i] if at_end else 800
		e(x,63,24,18,BRONZE)
		e(x,63,22,16,INK)
		label_at(x-17,62,"我方" if i==0 else "对席",12,CREAM)
		label_at(x-19,76,"LP %d" % hp,12,JADE if hp>0 else "ff8453")
	for i in 3:
		var x := 241+i*92
		var reveal := i<stack.size()
		var n := stack[i] if reveal else -1
		var z := stack.size()-1-i
		var resolved := reveal and move_index>z
		var lit := reveal and (move_index==z if not reprise else z==move_index-1)
		var y := 117-(5 if lit else 0)
		if reveal:
			_card(x,y,n,lit)
			label_at(x-14,156,NAMES[n],13,CREAM)
			label_at(x-22,174,("墓地 %d"%(z+1)) if resolved else ("连锁 %d"%(i+1)),12,JADE if resolved else GOLD)
			if i>0 and not resolved:
				for j in 6:
					var a := x-70+j*10
					e(a,116,7,4,SILVER if j%2 else GOLD)
					e(a,116,5,2,LAPIS)
		elif view==View.REPLY:
			for j: int in [1,2]:
				var a := x-48+32*j
				if chosen==j:
					_card(a,y-4,1+j,true)
				else:
					r(a-13,y-19,26,39,GOLD)
					r(a-11,y-17,22,35,"653444")
					_gem(a,y,8,14,GOLD)
					_gem(a,y,6,10,INK)
			label_at(x-26,156,"添水 煮沸",12,CREAM)
			label_at(x-24,174,"选一张",13,JADE)
		else:
			label_at(x-15,124,"放弃",13,CREAM)
	for j in 7:
		var xx := 247+j*28
		e(xx,196,11,9,SUN if j==4 else INK)
		e(xx,196,8,6,JADE if j<count else "5c4241")
		if j<count:
			r(xx-4,193,5,2,CREAM)
			if pulse>0:
				halo(xx,196,22,22,"64ecc13f")
	var summary := "两盏起手　恰五则胜　败方扣 800 LP"
	if move_index:
		summary = "%s  %d → %d 盏" % [NAMES[grave[move_index-1]],history[move_index-1],count]
		if at_end:
			summary += "　五印归位" if won else "　灯数不合"
	label_at(217,230,summary,13,SUN)

func _rite() -> void:
	r(-240,-230,960,780,"110c1b9e")
	_panel(46,19,394,221)
	label_at(69,47,"仪式演示　·　夜航纸鹭",16,SUN)
	label_at(299,46,"示例手牌",13,CREAM)
	r(212,65,62,71,GOLD)
	r(214,67,58,67,INK)
	if not rite.placed:
		label_at(231,103,"空位",12,SILVER)
		label_at(67,77,"怪兽与对应魔法",13,CREAM)
		label_at(67,99,"素材至少八级",13,CREAM)
		label_at(308,89,"合计 %d / 8" % rite.levels(),14,JADE if rite.levels()>=8 else GOLD)
		if shake>0:
			l(220,126,233,112,"fd6d48",3)
			l(248,112,262,126,"fd6d48",3)
	else:
		halo(243,94,94,65,"ffd48180")
		var lift := int(8*sin(rite.age*6))
		for d: int in [-1,1]:
			poly([[243,106],[243+d*77,61+lift],[243+d*40,110],[243+d*6,119]],SUN)
			poly([[243,106],[243+d*77,61+lift],[243+d*12,110]],GOLD)
		poly([[238,112],[245,72],[259,78],[248,81],[248,117],[229,128]],CREAM)
		label_at(68,91,"纸鹭入场",15,SUN)
		label_at(307,93,"不扣本局 LP",13,CREAM)
	for i in 4:
		var x := 69+89*i
		var hot := rite.index==i and not rite.placed
		r(x-6,146,81,72,SUN if hot else INK)
		r(x-4,148,77,68,"433353" if hot else "161e35")
		_gem(x+34,165,9,10,JADE if rite.marked & (1<<i) else BRONZE)
		label_at(x+2,192,["仪式纸鹭","折羽仪式","三级素材","五级素材"][i],13,CREAM)
		var pos := ("入场" if i==0 else "墓地") if rite.placed else ("已选" if rite.marked & (1<<i) else "手牌")
		label_at(x+19,209,pos,12,JADE)

func front() -> void:
	match view:
		View.SORT: _register()
		View.RITE: _rite()
		View.REPLY, View.CHAIN, View.SCORE, View.REPLAY: _duel()
