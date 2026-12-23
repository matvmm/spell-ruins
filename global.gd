# -- Global.gd -- #
extends Node

# info
const TILESIZE: int = 16
const TILESETCOLS_LOC1: int = 4

# maps
var maps: Array = [
	{   # index: 0
		"sx": 9,
		"sy": 12,
		"loc": 1,
		"map": [
			#0   1   2   3   4   5   6   7   8
			"#","#","#","#",".","#","#","#","#",# 0
			"#",".",".",".",".",".",".",".","#",# 1
			"#",".",",",".","b",".",",",".","#",# 2
			"#",".",".",".",".",".",".",".","#",# 3
			"#",".",".",".","b",".",".",".","#",# 4
			"#","b",".","b",".","b",".","b","#",# 5
			"#",".",".",".","b",".",".",".","#",# 6
			"#",".",".",".",".",".",".",".","#",# 7
			"#",".",".",".","b",".",".",".","#",# 8
			"#",".",",",".",".",".",",",".","#",# 9
			"#",".",".",".",".",".",".",".","#",# 10
			"#","#","#","#",".","#","#","#","#",# 11
		],
		"entities": [
			{"id": 0, "type": "player", "pos": {"x": 4, "y": 11}},
			{"id": 1, "type": "spider", "pos": {"x": 2, "y": 2}},
			{"id": 2, "type": "spider", "pos": {"x": 6, "y": 2}},
			{"id": 3, "type": "skeleton", "pos": {"x": 2, "y": 9}},
			{"id": 4, "type": "skeleton", "pos": {"x": 6, "y": 9}},
		]
	},
#	{   # index: 1
#		"sx": 3,
#		"sy": 3,
#		"loc": 1,
#		"map": [
#			".","#",".",
#			".","#",".",
#			"#","#","#",
#		],
#		"entities": []
#	},
]
var mapTranslate: Dictionary = {
	".": 0,
	"#": 1,
	",": 2,
	"b": 3,
}
var mapCollision: Dictionary = {
	".": false,
	"#": true,
	",": false,
	"b": true,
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
var player: Dictionary = {
	"name": "Anya",
	"health": 6,
}

# global stats
var playerTurn: bool = true
var enemiesToMove: int = 0
signal playerMoved


func enemy_moved():
	enemiesToMove -= 1
	if enemiesToMove <= 0:
		enemiesToMove = get_tree().current_scene.map["entities"].size()-1
		playerTurn = true

func player_moved():
	playerTurn = false
	emit_signal("playerMoved")
