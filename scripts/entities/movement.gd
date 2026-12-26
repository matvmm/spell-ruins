# -- Movement.gd -- #
extends Node

var speed: int = 1

onready var main: Node2D = get_tree().current_scene
onready var host: Node2D = get_parent()


# logic
func move_self(x: int, y: int):
	var entity = main.find_entity_by_id(host.id)
	if entity == null: return
	
	x *= speed
	y *= speed
	
	var current_pos = entity["pos"]
	
	for i in int(max(abs(x), abs(y))):
		var stepX = int(sign(x)) if i < abs(x) else 0
		var stepY = int(sign(y)) if i < abs(y) else 0
		var options = [
			Vector2(stepX, stepY),
			Vector2(stepX, 0),
			Vector2(0, stepY),
		]
		
		for o in options:
			var next_pos = {
				"x": current_pos["x"] + int(o.x),
				"y": current_pos["y"] + int(o.y)
			}
			if !check_collisions(next_pos, host.id):
				current_pos = next_pos
				break
	
	if x != 0 && host.has_node("s") && host.get_node("s") is Sprite:
		host.get_node("s").flip_h = x < 0
	
	entity["pos"] = current_pos

func check_collisions(pos: Dictionary, id: int = host.id):
	var index = main.from_xy_to_index(pos["x"], pos["y"])
	
	if pos.x < 0 || pos.x >= main.map["sx"] || pos.y < 0 || pos.y >= main.map["sy"]:
		return true
	if Global.mapCollision.get(main.map["map"][index], false):
		return true
	
	if id != null:
		for i in main.map["entities"]:
			if i["id"] == id: continue
			if i["pos"]["x"] == pos["x"] && i["pos"]["y"] == pos["y"]:
				return true
	
	return false
