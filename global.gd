# -- Global.gd -- #
extends Node

# info
const TILESIZE: int = 16
const TILESETCOLS_LOC1: int = 9

# modules
var modules: Dictionary = {
	"top": [
		{"name": "Default top", "desc": "+2 distance.", "txtr": Rect2(0, 0, 16, 16),
			"effects": {"effectDistance": 2}, "actions": []},
		{"name": "Cool top", "desc": "+3 distance, +1 reload.", "txtr": Rect2(16, 0, 16, 16),
			"effects": {"effectDistance": 3, "effectReloadingTime": 1}, "actions": []},
		{"name": "Heavy top", "desc": "+1 damage, shorter range.", "txtr": Rect2(32, 0, 16, 16),
			"effects": {"effectDamage": 1, "effectDistance": -1}, "actions": []},
		{"name": "Blast top", "desc": "Projectile explodes on impact. +1 reload.", "txtr": Rect2(48, 0, 16, 16),
			"effects": {"effectReloadingTime": 1}, "actions": [{"type": "blast"}]},
	],
	"handle": [
		{"name": "Default handle", "desc": "Just a handle.", "txtr": Rect2(0, 16, 16, 16),
			"effects": {}, "actions": []},
		{"name": "Recoil handle", "desc": "Pushes you 1 tile.", "txtr": Rect2(16, 16, 16, 16),
			"effects": {}, "actions": [{"type": "recoil", "distance": 1}]},
		{"name": "Strong recoil handle", "desc": "Pushes you 2 tiles.", "txtr": Rect2(32, 16, 16, 16),
			"effects": {}, "actions": [{"type": "recoil", "distance": 2}]},
		{"name": "Rush", "desc": "Swap places with the target.", "txtr": Rect2(48, 16, 16, 16),
			"effects": {}, "actions": [{"type": "swap"}]},
		{"name": "Phantom step", "desc": "Swap with target, then step back 1 tile. +1 reload.", "txtr": Rect2(64, 16, 16, 16),
			"effects": {"effectReloadingTime": 1}, "actions": [{"type": "swap"}, {"type": "recoil", "distance": 1}]},
	],
	"bottom": [
		{"name": "Default bottom", "desc": "Just a bottom.", "txtr": Rect2(0, 32, 16, 16),
			"effects": {}, "actions": []},
		{"name": "Gravity bottom", "desc": "Pulls the target 1 tile closer. +1 damage.", "txtr": Rect2(16, 32, 16, 16),
			"effects": {"effectDamage": 1}, "actions": [{"type": "pull", "distance": 1}]},
		{"name": "Light bottom", "desc": "-1 reload, -1 distance.", "txtr": Rect2(32, 32, 16, 16),
			"effects": {"effectDistance": -1, "effectReloadingTime": -1}, "actions": []},
		{"name": "Freeze bottom", "desc": "Freezes the target for 1 turn. +1 reload.", "txtr": Rect2(64, 32, 16, 16),
			"effects": {"effectReloadingTime": 1}, "actions": [{"type": "stun", "turns": 1}]},
		{"name": "Knockback bottom", "desc": "Knocks the target back 1 tile.", "txtr": Rect2(48, 32, 16, 16),
			"effects": {}, "actions": [{"type": "push"}]},
	],
	"extra": [
		{"name": "Nothing", "desc": "Nothing.", "txtr": Rect2(0, 48, 16, 16),
			"effects": {}, "actions": []},
		{"name": "Power crystal", "desc": "+1 damage, +2 reload.", "txtr": Rect2(16, 48, 16, 16),
			"effects": {"effectDamage": 1, "effectReloadingTime": 2}, "actions": []},
		{"name": "Kickback charm", "desc": "Pushes you 1 tile, -1 reload.", "txtr": Rect2(32, 48, 16, 16),
			"effects": {"effectReloadingTime": -1}, "actions": [{"type": "recoil", "distance": 1}]},
		{"name": "Push crystal", "desc": "Knocks the target back.", "txtr": Rect2(48, 48, 16, 16),
			"effects": {}, "actions": [{"type": "push"}]},
		{"name": "Heavy push crystal", "desc": "Knocks the target back 2 tiles, -1 damage.", "txtr": Rect2(64, 48, 16, 16),
			"effects": {"effectDamage": -1}, "actions": [{"type": "push", "distance": 2}]},
		{"name": "Blast", "desc": "Hits nearby tiles. You too. +1 reload.", "txtr": Rect2(80, 48, 16, 16),
			"effects": {"effectReloadingTime": 1}, "actions": [{"type": "blast"}]},
	],
}

# effect list
#
# effectDistance - add distance to cast spell
# effectDamage - add damage to cast spell
# effectReloading - add reloading time to cast spell

# action list
#
# recoil {distance} - recoil player body

# maps
var maps: Array = [
	{
		"sx": 10, "sy": 12, "loc": 1,
		"map": (
			"# D # # # # # # # #"+
			"# . . . . . . . . #"+
			"# . . . . . . . . #"+
			"# . b b . . b b . #"+
			"# . b . . . . b . #"+
			"# . . . , c . . . #"+
			"# . . . . . . . . #"+
			"# . b . . . . b . #"+
			"# . b b . . b b . #"+
			"# . . . . . . . . #"+
			"# . . . . . . . . #"+
			"# # # # # # d # # #"
			),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 6, "y": 10}},
			{"id": 1, "type": "spider", "pos": {"x": 2, "y": 2}},
			{"id": 2, "type": "spider", "pos": {"x": 7, "y": 2}},
			{"id": 3, "type": "skeleton", "pos": {"x": 4, "y": 4}},
		],
		"items": []
	},
]
var mapsBoss: Array = [
	{
		"sx": 9, "sy": 11, "loc": 1,
		"map": (
			"# # # # D # # # #"+
			"# i . . . . . i #"+
			"# . . . . . . . #"+
			"# . b . . . b . #"+
			"# ^ . . . . . ^ #"+
			"# ^ . . . . . ^ #"+
			"# ^ . . . . . ^ #"+
			"# . b . . . b . #"+
			"# . . . . . . . #"+
			"# i . . . . . i #"+
			"# # # # d # # # #"
		),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 4, "y": 9}},
			{"id": 1, "type": "spidermom", "pos": {"x": 4, "y": 2}},
		],
		"items": [],
	},
]
var mapTrader: Array = [
	{
		"sx": 7, "sy": 9, "loc": 1,
		"map": (
			#0 1 2 3 4 5 6
			"# # # D # # #"+#0
			"# i . . . i #"+#1
			"# . . . . . #"+#2
			"# . . . . . #"+#3
			"# . . . . . #"+#4
			"# . . . . . #"+#5
			"# . . . . . #"+#6
			"# i . . . i #"+#7
			"# # # d # # #" #8
		),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 3, "y": 7}},
			{"id": 1, "type": "trader", "pos": {"x": 3, "y": 4}},
		],
		"items": [],
	},
	{
		"sx": 7, "sy": 9, "loc": 2,
		"map": (
			#0 1 2 3 4 5 6
			"# # # D # # #"+#0
			"# , . . . , #"+#1
			"# . . . . . #"+#2
			"# . . . . . #"+#3
			"# . . . . . #"+#4
			"# . . . . . #"+#5
			"# . . . . . #"+#6
			"# , . . . , #"+#7
			"# # # d # # #" #8
		),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 3, "y": 7}},
			{"id": 1, "type": "trader", "pos": {"x": 3, "y": 4}},
		],
		"items": [],
	},
]



var mapTranslate: Dictionary = {
	".": 0,
	"#": 1,
	",": 2,
	"b": 3,
	"d": 4,
	"D": 4,
	"oD": 5,
	"c": 6,
	"^": 7,
	"i": 8,
}
var mapCollision: Dictionary = {
	".": false,
	"#": true,
	",": false,
	"b": true,
	"d": true,
	"D": true,
	"oD": false,
	"c": true,
	"^": false,
	"i": true,
}
var mapDecorate: Array = [
	{
		"i": "light",
	},
	{
		",": "light",
	},
]
var entityTranslate: Dictionary = {
	"player": {
		"name": "Player",
	},
	"trader": {
		"name": "Trader",
		"desc": "He paid his debt. Now he collects.",
		"txtr": preload("res://sprites/entities/trader1.png"),
	},
	"skeleton": {
		"name": "Skeleton",
		"desc": "Just a skeleton.",
		"txtr": preload("res://sprites/entities/enemies/skeleton1.png"),
		"attacks": [
			{"x": 1, "y": 0}, {"x": -1, "y": 0},
			{"x": 0, "y": 1}, {"x": 0, "y": -1},
		],
		"loc": [1],
		"health": 1,
		"damage": 1,
		"speed": 1,
	},
	"spider": {
		"name": "Spider",
		"desc": "Just a spider.",
		"txtr": preload("res://sprites/entities/enemies/spider1.png"),
		"attacks": [
			{"x": 1, "y": 1}, {"x": -1, "y": 1},
			{"x": 1, "y": -1}, {"x": -1, "y": -1},
		],
		"loc": [1],
		"health": 1,
		"damage": 1,
		"speed": 2,
	},
	"bowman": {
		"name": "Bowman",
		"desc": "Just a bowman.",
		"txtr": preload("res://sprites/entities/enemies/bowman1.png"),
		"attacks": [
			{"x": 2, "y": 0}, {"x": -2, "y": 0},
			{"x": 0, "y": 2}, {"x": 0, "y": -2},
			{"x": 3, "y": 0}, {"x": -3, "y": 0},
			{"x": 0, "y": 3}, {"x": 0, "y": -3},
			{"x": 4, "y": 0}, {"x": -4, "y": 0},
			{"x": 0, "y": 4}, {"x": 0, "y": -4},
#			{"x": 5, "y": 0}, {"x": -5, "y": 0},
#			{"x": 0, "y": 5}, {"x": 0, "y": -5},
		],
		"loc": [1],
		"health": 1,
		"damage": 1,
		"speed": 1,
	},
	"spidermom": {
		"name": "Spider Mom",
		"desc": "Not just a spider mom.",
		"txtr": preload("res://sprites/entities/enemies/spidermom1.png"),
		"attacks": [],
		"loc": [1],
		"boss": true,
		"spawnEntityType": "spideregg",
		"spawnEntityPos": [
			{"x": -1, "y": 0}, {"x": 1, "y": 0},
			{"x": 0, "y": -1}, {"x": 0, "y": 1},
		],
		"spawnEntityRate": 4,
		"health": 5,
		"damage": 0,
		"speed": 0,
	},
	"spideregg": {
		"name": "Spider egg.",
		"desc": "Will hatch into a spider soon.",
		"txtr": preload("res://sprites/entities/enemies/spideregg1.png"),
		"attacks": [],
		"loc": [2],
		"health": 1,
		"damage": 0,
		"speed": 0,
		"spawnEntityType": "spider",
		"spawnEntityRate": 3,
		"spawnEntityPos": [{"x": 0, "y": 0}],
		"dieAfterSpawn": true,
	},
	"mage": {
		"name": "Mage",
		"desc": "Just a mage.",
		"txtr": preload("res://sprites/entities/enemies/mage1.png"),
		"attacks": [
			[
				{"x": 1, "y": 1}, {"x": 2, "y": 2},
				{"x": -1, "y": 1}, {"x": -2, "y": 2},
				{"x": 1, "y": -1}, {"x": 2, "y": -2},
				{"x": -1, "y": -1}, {"x": -2, "y": -2},
			],
			[
				{"x": 0, "y": 1}, {"x": 0, "y": 2},
				{"x": 1, "y": 0}, {"x": 2, "y": 0},
				{"x": 0, "y": -1}, {"x": 0, "y": -2},
				{"x": -1, "y": 0}, {"x": -2, "y": 0},
			],
		],
		"loc": [2],
		"multipleAttacks": true,
		"health": 1,
		"damage": 1,
		"speed": 1,
	},
	"slime": {
		"name": "Slime",
		"desc": "Splits into slimelets when killed.",
		"txtr": preload("res://sprites/entities/enemies/slime1.png"),
		"attacks": [
			{"x": 1, "y": 0}, {"x": -1, "y": 0},
			{"x": 0, "y": 1}, {"x": 0, "y": -1},
		],
		"loc": [2],
		"health": 1,
		"damage": 1,
		"speed": 1,
		"spawnEntityType": "slimelet",
		"spawnEntityRate": 5,
		"spawnEntityPos": [{"x": 0, "y": 0}],
	},
	"slimelet": {
		"name": "Slimelet",
		"desc": "A tiny slime.",
		"txtr": preload("res://sprites/entities/enemies/slimelet1.png"),
		"attacks": [
#			{"x": 1, "y": 0}, {"x": -1, "y": 0},
#			{"x": 0, "y": 1}, {"x": 0, "y": -1},
		],
		"loc": [],
		"health": 1,
		"damage": 1,
		"speed": 1,
	},
}
var itemTranslate: Dictionary = {
	"heal": {
		"name": "Heal",
		"desc": "Heals you.",
		"txtr": Rect2(0, 0, 16, 16),
	},
	"module": {
		"name": "Module",
		"desc": "Staff module.",
		"txtr": Rect2(16, 0, 16, 16),
	},
	"godcrystal": {
		"name": "God crystal.",
		"desc": "Gives you random power.",
		"txtr": Rect2(32, 0, 16, 16),
	},
}

var actionTranslate: Dictionary = {
	"recoil": "apply_recoil",
	"swap": "apply_swap",
	"push": "apply_push",
	"blast": "apply_blast",
	"stun": "apply_stun",
}

# player stats
var player: Dictionary = {
	"name": "Anya",
	"health": 5,
	"maxhealth": 5,
	"gold": 0,
	"modules": {
		"top"   : 0,
		"handle": 2,
		"bottom": 0,
		"extra" : 0
	},
	"spellDistance": 1,
	"spellDamage": 1,
	"spellReloadingTime": 1,
}
var defPlayer: Dictionary = player.duplicate(true)

# settings
var settings: Dictionary = {
	"show_staff_button": true,
	"show_info_button": false,
	"smartphone_top": false,
}

# global stats
var level: int = 1
var loc: int = 1
var foundedPartsRingOfTheGods: int = 0
var playerTurn: bool = true
var enemiesToMove: int = 0
signal playerMoved
signal playerAttack
signal playerDamage
signal playerReloading
signal playerReloaded
signal playerChangeHealth
signal playerGold
signal roomClear


func check_location():
	loc = 1+int((level-1)/10)

func generate_map(sx: int = -1, sy: int = -1):
	check_location()
	
	if level in [10, 20, 30, 40, 50]:
		return boss_map()
	if level in [5, 15, 25, 35, 45]:
		return trader_map()
	
	randomize()
	if sx < 0: sx = 6 + randi() % 5
	if sy < 0: sy = 8 + randi() % 4
	
	var beginX: int = 1 + randi() % (sx - 2)
	var endX: int = 1 + randi() % (sx - 2)
	
	var map: String = ""
	for y in sy:
		for x in sx:
			if y == 0 && x == endX:
				map += "D"
			elif y == sy-1 && x == beginX:
				map += "d"
			elif y == 0:
				map += "#"
			elif y == sy-1:
				map += "#"
			elif x == 0:
				map += "#"
			elif x == sx-1:
				map += "#"
			else:
				var roll: int = randi() % 100
				if roll < 7:
					map += ","
				else:
					map += "."
	
	var fmap = {
		"sx": sx, "sy": sy, "loc": loc, "map": map,
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": beginX, "y": sy-2}},
		],
		"items": [],
	}
	
	fmap = place_boxes(fmap)
	fmap = place_fire(fmap)
	fmap = place_chest(fmap)
	fmap = place_spikes(fmap)
	fmap = place_enemies(fmap)
	
	return fmap

func boss_map():
	return mapsBoss[loc-1]
func trader_map():
	var map: Dictionary = mapTrader[(loc - 1) % mapTrader.size()].duplicate(true)
	
	var totalItemsID: int = 0
	var healCost: int = int(loc*2.5)
	var moduleCost: int = loc*10
	
	for i in 2:
		map["items"].append(
			{
				"id": totalItemsID,
				"type": "heal",
				"pos": {"x": 1+i, "y": 6}, 
				"cost": healCost
			})
		totalItemsID+=1
	for i in 2:
		map["items"].append(
			{
				"id": totalItemsID,
				"type": "heal",
				"pos": {"x": 4+i, "y": 6}, 
				"cost": healCost
			})
		totalItemsID+=1
	
	var slots: Array = ["extra", "bottom", "handle", "top"]
	for i in slots.size():
		var slot: String = slots[i]
		map["items"].append({
			"id": totalItemsID, "type": "module",
			"slot": slot, "index": randi() % modules[slot].size(),
			"pos": {"x": 1, "y": 2 + i}, "cost": moduleCost,
		})
		totalItemsID += 1
	for i in slots.size():
		var slot: String = slots[i]
		map["items"].append({
			"id": totalItemsID, "type": "module",
			"slot": slot, "index": randi() % modules[slot].size(),
			"pos": {"x": 5, "y": 2 + i}, "cost": moduleCost,
		})
		totalItemsID += 1
	
	return map

var shapes: Array = [
	[[0, 0], [0, 1], [1, 1]],
	[[0, 0], [0, 1], [0, 2]],
	[[0, 0], [0, -1], [0, -2]],
	[[-1, 0], [1, 0], [0, 1], [0, -1]],
	[[-1, 0], [1, 0]],
	[[0, 0]],
	[[2, 0], [-2, 0], [0, 2], [0, -2]],
]
func place_boxes(map: Dictionary):
	var countBoxes: int = 2+randi()%6
	
	for i in countBoxes:
		var x = 1 + randi() % int(map["sx"]/2)
		var y = 2 + randi() % int(map["sy"]/2)
		var shape = shapes[0]
		for p in shape:
			set_box(map, x + p[0], y + p[1])
#			set_box(map, map["sx"] - 1 - x - p[0], y + p[1])
	return map

func place_spikes(map: Dictionary):
	var countSpikes: int = 2+randi()%6
	
	var totalSpikes: int = 0
	while countSpikes > totalSpikes:
		var index: int = 0
		for i in map["map"]:
			if countSpikes <= totalSpikes: return map
			if !mapCollision[i]:
				randomize()
				var roll: int = randi() % 100
				if roll < 6:
					map["map"][index] = "^"
					totalSpikes += 1
			index+=1
	return map

func set_box(map: Dictionary, x: int, y: int):
	var index: int = y * int(map["sx"]) + x
	map["map"] = map["map"].substr(0, index) + "b" + map["map"].substr(index + 1)

func place_chest(map: Dictionary):
	if level % 3 != 0: return map
	
	var free: Array = []
	for index in map["map"].length():
		if !mapCollision[map["map"][index]]:
			free.append(index)
	
	for e in map["entities"]:
		free.erase(int(e["pos"]["y"] * map["sx"] + e["pos"]["x"]))
	
	if !free.empty():
		var index: int = free[randi() % free.size()]
		map["map"] = map["map"].substr(0, index) + "c" + map["map"].substr(index + 1)
	
	return map

func place_fire(map: Dictionary):
	var free: Array = []
	for index in map["map"].length():
		if !mapCollision[map["map"][index]]:
			free.append(index)
	
	for e in map["entities"]:
		free.erase(int(e["pos"]["y"] * map["sx"] + e["pos"]["x"]))
	
	if !free.empty():
		var index: int = free[randi() % free.size()]
		map["map"] = map["map"].substr(0, index) + "i" + map["map"].substr(index + 1)
	
	return map

func place_enemies(map: Dictionary):
	var enemyHealth: int = loc
	var countEnemies: int = int(clamp(1 + int((level-1) %10 /3), 1, 3))
	
	var types: Array = []
	for i in entityTranslate:
		var data: Dictionary = entityTranslate[i]
		if i == "player" || data.has("boss"): continue
		if map["loc"] in data.get("loc", []):
			types.append(i)
	if types.empty(): return map
	
	var free: Array = []
	for i in map["map"].length():
		if mapCollision[map["map"][i]]: continue
		var x: int = i % int(map["sx"])
		var y: int = int(i / map["sx"])
		if max(abs(x - map["entities"][0]["pos"]["x"]), abs(y - map["entities"][0]["pos"]["y"])) <= 2: continue
		free.append({"x": x, "y": y})
	free.shuffle()
	
	for i in int(min(countEnemies, free.size())):
		var enemyTYPE: String = types[randi() % types.size()]
		var enemyHEALTH: int = int(entityTranslate[enemyTYPE]["health"] * enemyHealth)
		map["entities"].append({"id": map["entities"].size(), "type": enemyTYPE, "health": enemyHEALTH, "pos": free[i]})
	
	return map



func count_enemies():
	var count = 0
	for i in get_tree().current_scene.map["entities"]:
		if i["type"] == "player" || i["type"] == "trader":
			continue
		count += 1
	
	if count <= 0:
		emit_signal("roomClear")
	
	return count

func enemy_moved():
	enemiesToMove -= 1
	if enemiesToMove <= 0:
		playerTurn = true

func player_moved():
	enemiesToMove = count_enemies()
	if enemiesToMove <= 0: return
	
	playerTurn = false
	emit_signal("playerMoved")

func fade_screen(from: float, to: float, change_scene_path: String = "none", time: float = 0.5, color: Color = Color.black):
	var fade_colorrect = ColorRect.new()
	fade_colorrect.color = color
	fade_colorrect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_colorrect.set_anchors_preset(Control.PRESET_WIDE)
	
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100
	get_tree().current_scene.add_child(canvas_layer)
	canvas_layer.add_child(fade_colorrect)
	
	var tween = Tween.new()
	fade_colorrect.add_child(tween)
	
	tween.interpolate_property(fade_colorrect, "modulate:a", from, to, time, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	tween.start()
	yield(get_tree().create_timer(time), "timeout")
	
	canvas_layer.queue_free()
	
	if change_scene_path != "none":
		get_tree().change_scene(change_scene_path)
