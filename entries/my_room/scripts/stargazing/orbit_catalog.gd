extends RefCounted
## Orbit data from the room’s star chart prototype.

const MUSIC := {
	"ember": preload("res://entries/my_room/assets/stargazing/audio/ember.mp3"),
	"ash": preload("res://entries/my_room/assets/stargazing/audio/ash.mp3"),
	"timber": preload("res://entries/my_room/assets/stargazing/audio/timber.mp3"),
	"attlerock": preload("res://entries/my_room/assets/stargazing/audio/attlerock.mp3"),
	"brittle": preload("res://entries/my_room/assets/stargazing/audio/brittle.mp3"),
	"giants": preload("res://entries/my_room/assets/stargazing/audio/giants.mp3"),
	"bramble": preload("res://entries/my_room/assets/stargazing/audio/bramble.mp3"),
}

const BODIES := [
	{
		"id": "sun", "name": "太阳", "parent": "", "row": 0,
		"axis": 0, "e": 0, "arg": 0, "m0": 0, "sign": 1,
		"period": 0, "spin": 0, "radius": 0, "symbol": 20,
		"track": "",
	},
	{
		"id": "bary", "name": "沙漏双星质心", "parent": "", "row": -1,
		"axis": 5000.000773355125, "e": 1.7232791090986762e-07, "arg": -0.12647961114051184, "m0": 2.3081406871952845, "sign": 1,
		"period": 111.07, "spin": 0, "radius": 0, "symbol": 0,
		"track": "",
	},
	{
		"id": "ember", "name": "余烬双星", "parent": "bary", "row": 1,
		"axis": 249.99999999989774, "e": 0, "arg": -2.530726791955258, "m0": 0, "sign": -1,
		"period": 55.54, "spin": 0.05, "radius": 170, "symbol": 10,
		"track": "切特 · 鼓",
	},
	{
		"id": "ash", "name": "灰烬双星", "parent": "bary", "row": 2,
		"axis": 249.99999999989774, "e": 0, "arg": 0.6108658616345356, "m0": 0, "sign": -1,
		"period": 55.54, "spin": 0.07, "radius": 170, "symbol": 10,
		"track": "灰烬双星计划",
	},
	{
		"id": "timber", "name": "木炉星", "parent": "", "row": 3,
		"axis": 8593.083783237806, "e": 3.664622877096987e-07, "arg": 0.9470706478276303, "m0": -2.343333727930739, "sign": 1,
		"period": 250.25, "spin": -0.01, "radius": 250, "symbol": 13,
		"track": "木炉星 · Timber Hearth",
	},
	{
		"id": "attlerock", "name": "废岩星", "parent": "timber", "row": 4,
		"axis": 899.9999594544436, "e": 0, "arg": 0.1745325270849826, "m0": 0, "sign": 1,
		"period": 103.24, "spin": 0.06085998941475772, "radius": 100, "symbol": 7,
		"track": "埃斯科 · 口哨",
	},
	{
		"id": "brittle", "name": "碎空星", "parent": "", "row": 5,
		"axis": 11690.88630009881, "e": 4.503748848491879e-07, "arg": -2.815555762328561, "m0": 2.6410223964504755, "sign": 1,
		"period": 397.12, "spin": 0.02, "radius": 300, "symbol": 15,
		"track": "瑞拜克 · 班卓琴",
	},
	{
		"id": "giants", "name": "深巨星", "parent": "", "row": 6,
		"axis": 16457.58973499385, "e": 2.0748125863130635e-07, "arg": -0.5501166191102973, "m0": -0.8112400095791513, "sign": 1,
		"period": 663.28, "spin": 0, "radius": 900, "symbol": 22,
		"track": "加布罗 · 长笛",
	},
	{
		"id": "bramble", "name": "黑棘星", "parent": "", "row": 7,
		"axis": 20000.019628740818, "e": 8.082574466001406e-07, "arg": 1.4696341777903785, "m0": 0.275694367066599, "sign": 1,
		"period": 888.58, "spin": 0, "radius": 650, "symbol": 17,
		"track": "费尔德斯巴 · 口琴",
	},
	{
		"id": "sunstation", "name": "太阳站", "parent": "", "row": 8,
		"axis": 2296.000000000218, "e": 0, "arg": -1.5707967623349663, "m0": 0, "sign": 1,
		"period": 34.56, "spin": 0, "radius": 60, "symbol": 7,
		"track": "",
	},
	{
		"id": "lantern", "name": "空心灯", "parent": "brittle", "row": 9,
		"axis": 1000.0021819996194, "e": 0, "arg": -0.17453236004756034, "m0": 0, "sign": 1,
		"period": 114.71, "spin": -0.2, "radius": 110, "symbol": 7,
		"track": "",
	},
	{
		"id": "cannon", "name": "轨道探测炮", "parent": "giants", "row": 10,
		"axis": 1200.0003531307814, "e": 0, "arg": 2.565634034559914, "m0": 0, "sign": -1,
		"period": 51.09, "spin": 0, "radius": 135, "symbol": 8,
		"track": "",
	},
	{
		"id": "comet", "name": "闯入者", "parent": "", "row": 11,
		"axis": 13246.31, "e": 0.819375087381, "arg": 0, "m0": 3.141592653589793, "sign": -1,
		"period": 478.95, "spin": 0, "radius": 110, "symbol": 8,
		"track": "",
	},
	{
		"id": "whitehole", "name": "白洞", "parent": "", "row": 12,
		"axis": 23000, "e": 0, "arg": 3.141592653589793, "m0": 0, "sign": 1,
		"period": 0, "spin": 0, "radius": 55, "symbol": 7,
		"fixed": [-23000, 0, 0], "track": "",
	},
	{
		"id": "whstation", "name": "白洞站", "parent": "", "row": 13,
		"axis": 22538.185, "e": 0, "arg": 3.141592653589793, "m0": 0, "sign": 1,
		"period": 0, "spin": 0, "radius": 60, "symbol": 6,
		"fixed": [-22538.185, 0, 0], "track": "",
	},
	{
		"id": "deepsat", "name": "深空卫星", "parent": "", "row": 14,
		"axis": 26000, "e": 0, "arg": 0.17453286573199714, "m0": 0, "sign": 1,
		"period": 1317.08, "spin": 0, "radius": 20, "symbol": 6,
		"plane": [[0.9512511838538794, 0.16773119081705756, -0.2588193053921687], [0.2548872355426176, 0.044943631374726505, 0.9659257565446192]], "track": "",
	},
	{
		"id": "shutter", "name": "“天空快门”卫星", "parent": "timber", "row": 15,
		"axis": 350.09976920443694, "e": 0, "arg": -2.967060270543125, "m0": 0, "sign": 1,
		"period": 40.16, "spin": 0, "radius": 8, "symbol": 5,
		"track": "",
	},
]
