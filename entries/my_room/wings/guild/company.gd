extends RefCounted
## The afternoon of the guild welcome. The visiting villager is a witness,
## never the owner of the lodgings or the childhood memories.
const PAUSE := "pause"
const CHOICE := "choice"
const RECEIPT := "receipt"
const NOTICES := [
	["三只小猪 · 招募", "接委托，也替过路的人打听消息。\n进门往右，找站在吧台前的弥露。", "公会登记处"],
	["后街空屋", "从两家铺子之间穿过，转进后街。\n往左走到头，就是那间空屋。", "房屋登记"],
	["寻人留条", "有人在找一座遭大魔物袭击的村子。\n若还记得当年的事，请把回信交给弥露。", "西信廊"]
]

# [speaker, line, portrait cue]. Spoken dialogue is a village adaptation.
# The silent beats below always belong to the young man, never the visitor.
const INTRO := [
	["milu", "欢迎来三只小猪。\n我是弥露，这里的委托都由我经手。", "smile"],
	["milu", "盖乌说要介绍个新人来。\n原来是那边那个漂亮的金发小伙！", "laugh"],
	["karon", "咳。还有我呢。", "open"],
	["milu", "哎呀！乌鸦真的会说话！", "laugh"],
	["karon", "会。还会问路。\n我们想借这里打听一个人。", "calm"],
	[CHOICE, "他们在找什么人？", "公会能帮上忙吗？"]
]
const NEWS := [
	["karon", "这小子在找一个姑娘。\n她叫阿努莉斯。", "calm"],
	[PAUSE],
	["karon", "还记得有个大得吓人的魔物袭击了村子。\n至于那村子叫什么……", "calm"],
	["milu", "村名想不起来，就从那场袭击问起。\n邻村总会有人听说过吧？", "offer"]
]
const WORK := [
	["milu", "街坊来这里托人办事，外乡人也来。\n要打听远处的消息，正好。", "smile"],
	["karon", "所以，你打算让我们一边替公会跑腿，\n一边找人？", "open"],
	[PAUSE],
	["milu", "有个落脚的地方，总比满世界跑强。\n等有了消息，我也知道往哪儿送呀。", "offer"]
]
const KEY := [
	["milu", "那就说好了。\n来，这个也一并收下吧。", "offer"],
	[RECEIPT, "不明钥匙"],
	["milu", "后街最左边那间屋子，往后归你们住。\n这就是那扇门的钥匙。", "offer"],
	[PAUSE, "surprise"],
	["karon", "……家？\n等等，刚才可没说连房子也给啊！", "open"],
	["milu", "怎么，不喜欢？\n那我可把钥匙收回来了。", "laugh"],
	["karon", "喜欢！喂，你倒是快把它收好啊！", "open"]
]
const HERO := [
	[PAUSE],
	["karon", "他问你，有没有听过一个名字。\n阿努莉斯。", "calm"],
	["karon", "那年村子遭了袭击，他跟她走散了。\n我们找了很久，连村子的名字也没找着。", "calm"],
	[PAUSE],
	["karon", "知道啦。\n他说，就算没听过，也谢谢你肯停下来。", "calm"]
]
const HERO_AFTER := [
	[PAUSE],
	["karon", "他想把这儿也记下来。\n下回有人问路，他总算能指给别人看了。", "calm"]
]
const HERO_HOME := [
	[PAUSE],
	["karon", "他问，要是有人捎来口信，能送到家吗？\n……对了，我们现在有地址了。", "calm"]
]
const BIRD := [
	["karon", "嘉隆。叫我嘉隆就行。", "calm"],
	["karon", "我知道你想问什么。\n乌鸦就不能看书，不能说话了？", "open"],
	["karon", "倒是这小子，跟我一起住了八年，\n到头来要说的话，全落在我头上。", "calm"],
	[PAUSE],
	["karon", "……我又没说不乐意。", "calm"]
]
const BIRD_AGAIN := [
	["karon", "我的名字？在小屋里一本书的封面上看到的。", "calm"],
	["karon", "既然记不起从前叫什么，\n借个贤者的名字也不赖吧。", "open"]
]
const COUNTER_AGAIN := [
	["milu", "钥匙让那孩子收好了。\n你刚才也看见了吧？", "smile"],
	["karon", "他是收好了。\n可这一路上已经摸了好几回口袋了。", "open"],
	["milu", "行啦。等他们安顿好，再来听委托吧。", "laugh"]
]
const REGISTER := [
	["milu", "这本登记委托。\n你是来托我们找人的？", "smile"],
	["milu", "那边那两位也是。\n想听缘由，来跟我聊聊吧。", "offer"]
]
const REGISTER_AFTER := [
	["milu", "今天先让他们去看看新家吧。", "smile"],
	[CHOICE, "再问一次去后街的路", "聊聊刚才没问完的事"]
]
const ROAD := [
	["milu", "出了酒馆，找两家铺子中间那道门。\n穿过去，再一直往左。", "smile"],
	["karon", "这回记清楚了。\n走到尽头，就是我们家。", "calm"]
]
const TABLE := [
	["milu", "西信廊的回信，先搁在这儿。\n等过路的客人坐下来，就能顺便问问。", "smile"],
	["karon", "若有人记得当年遭过袭击的村子，\n哪怕只记得附近的一条河也好。", "calm"],
	["milu", "留下纸条吧。这封信我替你们收着。", "offer"]
]
const TABLE_AFTER := [
	["milu", "信我放好了。\n有消息，西边的信架会给你们留一格。", "smile"]
]
const ALL_PAGES := [INTRO,NEWS,WORK,KEY,HERO,HERO_AFTER,HERO_HOME,BIRD,BIRD_AGAIN,COUNTER_AGAIN,REGISTER,REGISTER_AFTER,ROAD,TABLE,TABLE_AFTER]


static func start(station: String, state: Dictionary) -> Array:
	var lodged:bool=state.get("lodged",false)
	match station:
		"hero":
			if lodged:
				return HERO_HOME.duplicate()
			return (HERO_AFTER if state.get("hero",0)%2 else HERO).duplicate()
		"karon":
			return (BIRD_AGAIN if state.get("karon",0)%2 else BIRD).duplicate()
		"counter","milu":
			var pages: Array=(COUNTER_AGAIN if lodged else INTRO).duplicate()
			if station=="counter" and not lodged:
				pages[0]=["milu","听见啦！老板不在。\n有事找我就好，我叫弥露。","smile"]
			return pages
		"register":
			return (REGISTER_AFTER if lodged else REGISTER).duplicate()
		"letter":
			return (TABLE_AFTER if state.get("letter",0)>0 else TABLE).duplicate()
	return []


static func branch(station: String, option: int, previous: int) -> Array:
	if station in ["counter","milu"]:
		return (NEWS if option==0 else WORK)+KEY
	return ROAD.duplicate() if option==0 else (WORK if previous==0 else NEWS).duplicate()
