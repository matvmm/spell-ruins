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
		{"name": "Heavy top", "desc": "+1 damage, short range.", "txtr": Rect2(32, 0, 16, 16),
			"effects": {"effectDamage": 1}, "actions": []},
	],
	"handle": [
		{"name": "Default handle", "desc": "Just a handle.", "txtr": Rect2(0, 16, 16, 16),
			"effects": {}, "actions": []},
		{"name": "Recoil handle", "desc": "Pushes you 1 tile.", "txtr": Rect2(16, 16, 16, 16),
			"effects": {}, "actions": [{"type": "recoil", "distance": 1}]},
		{"name": "MEGA Recoil handle", "desc": "Pushes you 2 tiles, +1 damage.", "txtr": Rect2(32, 16, 16, 16),
			"effects": {"effectDamage": 1}, "actions": [{"type": "recoil", "distance": 2}]},
		{"name": "Rush", "desc": "Swap places with the target.", "txtr": Rect2(48, 16, 16, 16),
			"effects": {}, "actions": [{"type": "swap"}]},
	],
	"bottom": [
		{"name": "Default bottom", "desc": "Just a bottom.", "txtr": Rect2(0, 32, 16, 16),
			"effects": {}, "actions": []},
		{"name": "Long bottom", "desc": "+1 distance, +1 reload.", "txtr": Rect2(16, 32, 16, 16),
			"effects": {"effectDistance": 1, "effectReloadingTime": 1}, "actions": []},
		{"name": "Light bottom", "desc": "-1 reload, -1 distance.", "txtr": Rect2(32, 32, 16, 16),
			"effects": {"effectDistance": -1, "effectReloadingTime": -1}, "actions": []},
	],
	"extra": [
		{"name": "Nothing", "desc": "Nothing.", "txtr": Rect2(0, 48, 16, 16),
			"effects": {}, "actions": []},
		{"name": "Power crystal", "desc": "+1 damage, +2 reload.", "txtr": Rect2(16, 48, 16, 16),
			"effects": {"effectDamage": 1, "effectReloadingTime": 2}, "actions": []},
		{"name": "Kickback charm", "desc": "Push 1 tile, -1 reload.", "txtr": Rect2(32, 48, 16, 16),
			"effects": {"effectReloadingTime": -1}, "actions": [{"type": "recoil", "distance": 1}]},
		{"name": "Push crystal", "desc": "Knocks the target back.", "txtr": Rect2(48, 48, 16, 16),
			"effects": {}, "actions": [{"type": "push"}]},
		{"name": "MEGA Push crystal", "desc": "Knocks the target back on 2 tiles! but -1 damage.", "txtr": Rect2(64-48, 48, 16, 16),
			"effects": {}, "actions": [{"type": "push", "distance": 2}]},
		{"name": "Blast", "desc": "Hits nearby tiles. You too.", "txtr": Rect2(80, 48, 16, 16),
			"effects": {}, "actions": [{"type": "blast"}]},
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
	"skeleton": {
		"name": "Skeleton",
		"desc": "Just a skeleton.",
		"txtr": preload("res://sprites/entities/enemies/skeleton1.png"),
		"attacks": [
			{"x": 1, "y": 0}, {"x": -1, "y": 0},
			{"x": 0, "y": 1}, {"x": 0, "y": -1},
		],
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
		"health": 1,
		"damage": 1,
		"speed": 1,
	},
	"mage": {
		"name": "Mage",
		"desc": "Just a mage.",
		"txtr": preload("res://sprites/entities/enemies/bowman1.png"),
		"attacks": [],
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
}

var actionTranslate: Dictionary = {
	"recoil": "apply_recoil",
	"swap": "apply_swap",
	"push": "apply_push",
	"blast": "apply_blast",
}

# player stats
var player: Dictionary = {
	"name": "Anya",
	"health": 5,
	"maxhealth": 5,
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
}

# global stats
var level: int = 1
var loc: int = 1
var playerTurn: bool = true
var enemiesToMove: int = 0
signal playerMoved
signal playerAttack
signal playerDamage
signal playerReloading
signal playerReloaded
signal playerChangeHealth
signal roomClear


func check_location():
	loc = 1+int(level/10)

func generate_map(sx: int = -1, sy: int = -1):
	check_location()
	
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


var shapes: Array = [
	[[0, 0], [0, 1], [1, 1]],
	[[0, 0], [0, 1], [0, 2]],
	[[0, 0], [0, -1], [0, -2]],
	[[-1, 0], [1, 0], [0, 1], [0, -1]],
	[[-1, 0], [1, 0]],
	[[0, 0]],
]
func place_boxes(map: Dictionary):
	var countBoxes: int = 0
	match int(level/5):
		0: countBoxes = 2+randi()%5
		1: countBoxes = 1+randi()%2
		2: countBoxes = 2+randi()%6
		3: countBoxes = 2+randi()%6
		4: countBoxes = 2+randi()%6
		5: countBoxes = 2+randi()%6
	
	for i in countBoxes:
		var x = 1 + randi() % int(map["sx"]/2)
		var y = 2 + randi() % int(map["sy"]/2)
		var shape = shapes[0]
		for p in shape:
			set_box(map, x + p[0], y + p[1])
#			set_box(map, map["sx"] - 1 - x - p[0], y + p[1])
	return map

func place_spikes(map: Dictionary):
	var countSpikes: int = 0
	match int(level/5):
		0: countSpikes = 2+randi()%3
		1: countSpikes = 6+randi()%8
		2: countSpikes = 3+randi()%5
		3: countSpikes = 4+randi()%2
		4: countSpikes = 1+randi()%4
		5: countSpikes = 2+randi()%2
	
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
	var enemyHealth: int = 0
	match int(level/5):
		0: enemyHealth = 3
		1: enemyHealth = 1
		2: enemyHealth = 2
		3: enemyHealth = 1
		4: enemyHealth = 2
		5: enemyHealth = 2
	var countEnemies: int = int(clamp(level/5, 0, 8))
	var index: int = 0
	var totalEnemies: int = 0
	for i in map["map"]:
		if totalEnemies > countEnemies: return map
		
		if !mapCollision[i]:
			randomize()
			var roll: int = randi() % 100
			if roll < 7:
				var enemyID: int = map["entities"].size()
				var types: Array = entityTranslate.keys(); types.erase("player")
				var enemyTYPE: String = types[randi() % types.size()]
				var enemyPOS: Dictionary = {"x": index % map["sx"], "y": int(index / map["sx"])}
				var enemyHEALTH: int = int(entityTranslate[enemyTYPE]["health"]*enemyHealth)
				map["entities"].append({"id": enemyID, "type": enemyTYPE, "health": enemyHEALTH, "pos": enemyPOS})
				totalEnemies += 1
		index+=1
	
	return map



func count_enemies():
	var count = 0
	for i in get_tree().current_scene.map["entities"]:
		if i["type"] != "player":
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
