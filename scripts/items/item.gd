extends Node

var texture: Texture = preload("res://sprites/items/items1.png")

var type: String
var id: int

onready var main: Node2D = get_tree().current_scene


func _ready():
	draw_self()



# logic
func use():
	if type == null || id == null: return
	
	match type:
		"heal":
			if Global.player["health"] >= Global.player["maxhealth"]: return
			Global.player["health"] += 1
			Global.emit_signal("playerChangeHealth")
	
	for i in main.map["items"].size():
		if main.map["items"][i]["id"] == id:
			main.map["items"].remove(i)
			break
	queue_free()



# drawing
func draw_self():
	var s: Sprite = Sprite.new()
	var data: Dictionary
	
	for i in main.map["items"].size():
		if main.map["items"][i]["id"] == id:
			data = main.map["items"][i]
			break
	
	s.texture = texture
	s.region_enabled = true
	s.region_rect = Global.itemTranslate[type]["txtr"]
	s.centered = false
	s.z_index = 1
	s.position = Vector2(data["pos"]["x"], data["pos"]["y"]) * Global.TILESIZE
	
	add_child(s)
