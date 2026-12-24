# -- Global.gd -- #
extends Node

# info
const TILESIZE: int = 16
const TILESETCOLS_LOC1: int = 5

# modules
var modules: Dictionary = {
	"top": [
		{
			"name": "Default top",
			"desc": "Just a default top.",
			"txtr": Rect2(0, 0, 16, 16),
			"distance": 3,
			"effects": [],
		},
	],
	"handle": [
		{
			"name": "Default handle",
			"desc": "Just a default handle.",
			"txtr": Rect2(0, 16, 16, 16),
			"effects": [],
		},
	],
	"bottom": [
		{
			"name": "Default bottom",
			"desc": "Just a default bottom.",
			"txtr": Rect2(0, 32, 16, 16),
			"effects": [],
		},
	],
	"extra": [
		
	],
}

# effects
enum topEffects {
	NOTHING,
}
enum handleEffects {
	NOTHING
}
enum bottomEffects {
	NOTHING
}
enum extraEffects  {
	NOTHING
}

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
			{"id": 0, "type": "player", "pos": {"x": 4, "y": 10}},
			{"id": 1, "type": "spider", "pos": {"x": 2, "y": 2}},
			{"id": 3, "type": "skeleton", "pos": {"x": 5, "y": 1}},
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
}
var mapCollision: Dictionary = {
	".": false,
	"#": true,
	",": false,
	"b": true,
	"d": true,
	"D": true,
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

# player stats
var defplayer: Dictionary
var player: Dictionary = {
	"name": "Anya",
	"health": 6,
	"modules": {
		"top"   : 0,
		"handle": 0,
		"bottom": 0,
		"extra" : 0
	}
}

# global stats
var playerTurn: bool = true
var enemiesToMove: int = 0
signal playerMoved
signal playerAttack


func enemy_moved():
	enemiesToMove -= 1
	if enemiesToMove <= 0:
		enemiesToMove = get_tree().current_scene.map["entities"].size()-1
		playerTurn = true

func player_moved():
	playerTurn = false
	emit_signal("playerMoved")
