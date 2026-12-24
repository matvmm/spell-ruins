# -- Movement.gd -- #
extends Node

var speed: int = 1

onready var main: Node2D = get_tree().current_scene
onready var host: Node2D = get_parent()


# logic
func move_self(x: int, y: int):
	var entity = main.find_entity_by_id(host.id)
	if entity == null: return
	
	var pos = entity["pos"]
	var npos = pos
	for i in speed:
		npos = {"x": npos["x"] + x, "y": npos["y"] + y}
	
	if x != 0: if host.has_node("s"): if host.get_node("s") is Sprite:
				host.get_node("s").flip_h = true if x < 0 else false
	
	if check_collisions(npos): return
	
	entity["pos"] = npos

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
