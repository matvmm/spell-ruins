# -- Global.gd -- #
extends Node

# info
const TILESIZE: int = 16
const TILESETCOLS_LOC1: int = 6

# modules
var modules: Dictionary = {
	"top": [
		{   # index: 0
			"name": "Default top",
			"desc": "Just a default top, gives +2 distance.",
			"txtr": Rect2(0, 0, 16, 16),
			"effects": {
				"effectDistance": +2,
			},
			"actions": []
		},
		{   # index: 1
			"name": "Cool top",
			"desc": "Cool top, gives +4 distance.",
			"txtr": Rect2(16, 0, 16, 16),
			"effects": {
				"effectDistance": +4,
			},
			"actions": []
		},
	],
	"handle": [
		{   # index: 0
			"name": "Default handle",
			"desc": "Just a default handle.",
			"txtr": Rect2(0, 16, 16, 16),
			"effects": {},
			"actions": []
		},
		{   # index: 1
			"name": "Recoil handle",
			"desc": "...",
			"txtr": Rect2(16, 16, 16, 16),
			"effects": {},
			"actions": [
				{"type": "recoil", "distance": 1}
			]
		},
	],
	"bottom": [
		{   # index: 0
			"name": "Default bottom",
			"desc": "Just a default bottom.",
			"txtr": Rect2(0, 32, 16, 16),
			"effects": {},
			"actions": []
		},
	],
	"extra": [
		{   # index: 0
			"name": "Nothing",
			"desc": "Nothing.",
			"txtr": Rect2(0, 48, 16, 16),
			"effects": {},
			"actions": []
		}
	],
}

# effect list
#
# effectDistance - add distance to cast spell
# effectDamage - add damage to cast spell

# action list
#
# recoil {distance} - recoil player body

# maps
var maps: Array = [
	{   # index: 0
		"sx": 9,
		"sy": 12,
		"loc": 1,
		"map": (
			#0 1 2 3 4 5 6 7 8
			"# # # # D # # # #"+#0
			"# . . . . . . . #"+#1
			"# . , . . . , . #"+#2
			"# . . . . . . . #"+#3
			"# . . . . . . . #"+#4
			"# . . b b b . . #"+#5
			"# . . . . . . . #"+#6
			"# . . . . . . . #"+#7
			"# . . . . . . . #"+#8
			"# . , . . . , . #"+#9
			"# . . . . . . . #"+#10
			"# # # # d # # # #" #11
			),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 4, "y": 10}},
			{"id": 1, "type": "spider", "pos": {"x": 2, "y": 2}},
			{"id": 2, "type": "spider", "pos": {"x": 6, "y": 2}},
			{"id": 3, "type": "skeleton", "pos": {"x": 2, "y": 9}},
			{"id": 4, "type": "skeleton", "pos": {"x": 6, "y": 9}},
		]
	},
	{   # index: 1
		"sx": 9,
		"sy": 12,
		"loc": 1,
		"map": (
			#0 1 2 3 4 5 6 7 8
			"# # # # # # # # #"+#0
			"# b . . . . . , #"+#1
			"# . , . . . , . #"+#2
			"# . . . . . . . #"+#3
			"# . . . # b . . #"+#4
			"# . . . # . . . #"+#5
			"# b . . # . . . #"+#6
			"# b . . # , . . #"+#7
			"# . . b # b . . #"+#8
			"# . . . # . , . #"+#9
			"# . . , # . . . #"+#10
			"# # d # # # D # #" #11
			),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 2, "y": 10}},
			{"id": 1, "type": "spider", "pos": {"x": 2, "y": 2}},
			{"id": 3, "type": "skeleton", "pos": {"x": 5, "y": 1}},
		]
	},
	{   # index: 2
		"sx": 7,
		"sy": 13,
		"loc": 1,
		"map": (
			#0 1 2 3 4 5 6
			"# # # D # # #"+#0
			"# b . . . . #"+#1
			"# . . . b . #"+#2
			"# . . , . . #"+#3
			"# # . . . # #"+#4
			"# # . . b # #"+#5
			"# # . . . # #"+#6
			"# # . b . # #"+#7
			"# # . . . # #"+#8
			"# . . . . . #"+#9
			"# . . b b . #"+#10
			"# . . . . . #"+#11
			"# # # d # # #" #12
			),
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 3, "y": 11}},
			{"id": 1, "type": "skeleton", "pos": {"x": 3, "y": 3}},
		],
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
}
var mapCollision: Dictionary = {
	".": false,
	"#": true,
	",": false,
	"b": true,
	"d": true,
	"D": true,
	"oD": false,
}
var entityTranslate: Dictionary = {
	"player": {
		"name": "Player",
	},
	"skeleton": {
		"name": "Skeleton",
		"desc": "Just a skeleton.",
		"txtr": preload("res://sprites/entities/enemies/skeleton1.png"),
		"health": 3,
		"damage": 1,
		"speed": 1,
	},
	"spider": {
		"name": "Spider",
		"desc": "Just a spider.",
		"txtr": preload("res://sprites/entities/enemies/spider1.png"),
		"health": 1,
		"damage": 1,
		"speed": 2,
	},
}

var actionTranslate: Dictionary = {
	"recoil": "apply_recoil",
}

# player stats
var defplayer: Dictionary
var player: Dictionary = {
	"name": "Anya",
	"health": 10,
	"maxhealth": 10,
	"modules": {
		"top"   : 1,
		"handle": 1,
		"bottom": 0,
		"extra" : 0
	},
	"spellDistance": 1,
	"spellDamage": 1,
}

# global stats
var playerTurn: bool = true
var enemiesToMove: int = 0
signal playerMoved
signal playerAttack
signal playerDamage
signal roomClear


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
