# -- Movement.gd -- #
extends Node

onready var main: Node2D = get_tree().current_scene
onready var host: Node2D = get_parent()


# logic
func move_self(eName: String, x: int, y: int):
	var entity = main.find_entity_by_id(host.id)
	if entity == null: return
	
	var pos = entity["pos"]
	var npos = {"x": pos.x + x, "y": pos.y + y}
	
	if check_collisions(npos, eName): return
	
	entity["pos"] = npos

func check_collisions(pos: Dictionary, type: String):
	var index = main.from_xy_to_index(pos["x"], pos["y"])
	
	if pos.x < 0 or pos.x >= main.map["sx"] or pos.y < 0 or pos.y >= main.map["sy"]:
		return true
	if Global.mapCollision.get(main.map["map"][index], false):
		return true
	
	if type:
		for i in main.map["entities"]:
			if i["id"] == host.id: continue
			if i["pos"]["x"] == pos["x"] and i["pos"]["y"] == pos["y"]:
				return true
	
	return false
