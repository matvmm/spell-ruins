# -- Global.gd -- #
extends Node

# info
const TILESIZE: int = 16
const TILESETCOLS_LOC1: int = 7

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
		{   # index: 2
			"name": "MEGA Recoil handle",
			"desc": "......",
			"txtr": Rect2(32, 16, 16, 16),
			"effects": {},
			"actions": [
				{"type": "recoil", "distance": 3}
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
			"# . b b . b b . #"+#5
			"# . b b . b b . #"+#6
			"# . . c . c . . #"+#7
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
		],
		"items":
			[
				{"id": 0, "type": "heal", "pos": {"x": 4, "y": 9}},
			]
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
}

# player stats
var player: Dictionary = {
	"name": "Anya",
	"health": 20,
	"maxhealth": 20,
	"modules": {
		"top"   : 0,
		"handle": 0,
		"bottom": 0,
		"extra" : 0
	},
	"spellDistance": 1,
	"spellDamage": 1,
}
var defPlayer: Dictionary = player.duplicate(true)

# settings
var settings: Dictionary = {
	"show_staff_button": true,
	"show_info_button": true,
}

# global stats
var level: int = 1
var playerTurn: bool = true
var enemiesToMove: int = 0
signal playerMoved
signal playerAttack
signal playerDamage
signal playerChangeHealth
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
