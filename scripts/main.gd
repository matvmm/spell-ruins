# -- Main.gd -- #
extends Node2D

var map: Dictionary
var currentMapIndex: int = -1

var player_script = preload("res://scripts/entities/player/player.gd")
var enemy_script = preload("res://scripts/entities/enemies/enemy.gd")
var trader_script = preload("res://scripts/entities/trader.gd")
var item_script = preload("res://scripts/items/item.gd")
var camera_script = preload("res://scripts/camera.gd")

var canvaslayer_scene = preload("res://scenes/CanvasLayer.tscn")
var particles_scene = preload("res://scenes/particles.tscn")


onready var camera: Camera2D = get_node("camera")
onready var canvaslayer: CanvasLayer = get_node("CavnasLayer")
onready var tween: Tween


func _ready():
	currentMapIndex = pick_random_map_index()
	create_map()
	
	create_objects()
	
	draw_map()
	
	create_tween()
	create_ui()
	create_camera()
	
	Global.connect("roomClear", self, "_on_room_clear")
	
	tween.interpolate_property(camera, "position:y", camera.position.y+16.0, camera.position.y, 1.0, Tween.TRANS_CIRC, Tween.EASE_OUT, 0.2)
	tween.start()
	Global.fade_screen(2.0, 0.0)

func _input(event):
	if event is InputEventMouseButton && event.pressed:
		var gridClick = {
			"x": int(camera.get_global_mouse_position().x/Global.TILESIZE),
			"y": int(camera.get_global_mouse_position().y/Global.TILESIZE),
		}
		
		# example
		if gridClick["x"] == map["entities"][0]["pos"]["x"] && gridClick["y"] == map["entities"][0]["pos"]["y"]:
			return



# other
# logic
func from_index_to_xy(idx: int):
	var x = idx % map["sx"]
	var y = int(idx / map["sx"])
	return {"x": x, "y": y}

func from_xy_to_index(x: int, y: int):
	var idx = y * map["sx"] + x
	return idx

# drawing
func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween



# entities
# logic
func create_objects():
	for i in map["entities"]: create_entity(i)
	for i in map["items"]: create_item(i)

func create_entity(entity: Dictionary):
	var script: Script
	if entity["type"] == "player":
		script = player_script
	elif entity["type"] == "trader":
		script = trader_script
	else:
		script = enemy_script
	
	var Nentity: Node2D = Node2D.new()
	Nentity.set_script(script)
	Nentity.type = entity["type"]
	Nentity.id = entity["id"]
	entity["node"] = Nentity
	if entity.type == "player" || entity.type == "trader":
		add_child(Nentity)
		return
	
	Nentity.health = entity["health"] if entity.has("health") else Global.entityTranslate[entity["type"]]["health"]
	Nentity.damage = Global.entityTranslate[entity["type"]]["damage"]
	Nentity.speed = Global.entityTranslate[entity["type"]]["speed"]
	Nentity.texture = Global.entityTranslate[entity["type"]]["txtr"]
	Nentity.name = Global.entityTranslate[entity["type"]]["name"]
	add_child(Nentity)

func create_item(item: Dictionary):
	var Nitem: Node2D = Node2D.new()
	Nitem.set_script(item_script)
	Nitem.type = item["type"]
	Nitem.id = item["id"]
	if item.has("cost"): Nitem.cost = item["cost"]
	item["node"] = Nitem
	
	add_child(Nitem)

func spawn_module(slot: String, index: int, pos: Dictionary):
	var new_id = 0
	for i in map["items"]:
		new_id = int(max(new_id, i["id"] + 1))
	
	var item = {"id": new_id, "type": "module", "slot": slot, "index": index, "pos": pos.duplicate()}
	map["items"].append(item)
	create_item(item)

func drop_module(pos: Dictionary):
	var options = []
	for slot in ["top", "handle", "bottom", "extra"]:
		for i in Global.modules[slot].size():
			if Global.player["modules"][slot] != i:
				options.append([slot, i])
	
	if options.empty(): return
	
	var pick = options[randi() % options.size()]
	spawn_module(pick[0], pick[1], pos)

func pick_item(pos: Dictionary):
	for i in map["items"]:
		if i["pos"]["x"] == pos["x"] && i["pos"]["y"] == pos["y"]:
			i["node"].use()
			return

func find_entity_by_id(id: int):
	for i in map["entities"]:
		if i["id"] == id:
			return i
	
	return null

func create_ui():
	var cl = canvaslayer_scene.instance()
	add_child(cl)
	canvaslayer = cl

func inspect(pos: Dictionary):
	for i in map["items"]:
		if i["pos"]["x"] != pos["x"] || i["pos"]["y"] != pos["y"]: continue
		
		if i["type"] == "module":
			var module = Global.modules[i["slot"]][i["index"]]
			var atlas = canvaslayer.staff_top.texture_normal.atlas
			canvaslayer.draw_info(module["name"], module["desc"], module["txtr"], atlas)
		else:
			var data = Global.itemTranslate[i["type"]]
			canvaslayer.draw_info(data["name"], data["desc"], data["txtr"], i["node"].texture)
		
		canvaslayer.inspecting = false
		canvaslayer.info_button.modulate = Color.white
		get_tree().set_input_as_handled()
		return



# camera
# logic
func create_camera():
	var c: Camera2D = Camera2D.new()
	
	c.set_script(camera_script)
	c.rotating = true
	
	var room: Vector2 = Vector2(map["sx"], map["sy"]) * Global.TILESIZE
	c.position = room / 2.0
	
	var view: Vector2 = get_viewport_rect().size
	var z: float = max(room.x / view.x, room.y / view.y) * 1.25
	c.zoom = Vector2(z, z)
	c.current = true
	c.name = "camera"
	
	add_child(c)
	camera = c



# map
# logic
func pick_random_map_index():
	randomize()
	return randi() % Global.maps.size()

func create_map():
#	map = Global.maps[currentMapIndex].duplicate(true)
	map = Global.generate_map()

func _on_room_clear():
	var idx = map["map"].find("D")
	if idx == -1: return
	
	map["map"][idx] = "oD"
	draw_map()
	
	if camera: camera.shake(0.75, 1.5)
	for o in ["c", "oD"]:
		var pos_idx: int = map["map"].find(o)
		if pos_idx == -1: continue
		var p = from_index_to_xy(pos_idx)
		
		for i in 3:
			var cr: Sprite = Sprite.new()
			cr.texture = load("res://sprites/other/circle1.png")
			cr.position = Vector2(p["x"], p["y"])*Global.TILESIZE + Vector2.ONE*int(Global.TILESIZE/2)
			cr.modulate.a = 0.0
			cr.scale = Vector2.ZERO
			add_child(cr)
			
			tween.interpolate_property(cr, "scale", Vector2.ZERO, Vector2.ONE*8, 1.5)
			tween.interpolate_property(cr, "modulate:a", 0.0, 1.0, 0.75)
			tween.interpolate_property(cr, "modulate:a", 1.0, 0.0, 0.75, 0.75)
			tween.start()
			get_tree().create_timer(1.6).connect("timeout", cr, "queue_free")
			
			yield(get_tree().create_timer(0.25), "timeout")

func interact_with_object_by_pos(pos: Dictionary):
	if map["map"][from_xy_to_index(pos["x"], pos["y"])] == "oD":
		Global.playerTurn = true
		Global.level += 1
		tween.interpolate_property(camera, "position:y", camera.position.y, camera.position.y-16.0, 0.5, Tween.TRANS_CIRC, Tween.EASE_IN)
		tween.start()
		Global.fade_screen(0.0, 1.0, "res://scenes/main.tscn", 0.5)
	if map["map"][from_xy_to_index(pos["x"], pos["y"])] == "c":
		map["map"][from_xy_to_index(pos["x"], pos["y"])] = "."
		drop_module(pos)
		draw_map()
		return true
	if map["map"][from_xy_to_index(pos["x"], pos["y"])] == "^":
		map["map"][from_xy_to_index(pos["x"], pos["y"])] = "."
		Global.player["health"]-=1
		Global.emit_signal("playerDamage")
		draw_map()

func destroy_object_on_map(pos: Dictionary):
	var mapindex: int = 0
	for i in map["map"]:
		if i == "b":
			if from_xy_to_index(pos["x"], pos["y"]) == mapindex:
				map["map"][mapindex] = "."
				draw_map()
				if camera: camera.shake(1.0, 0.15)
		if i == "D":
			if from_xy_to_index(pos["x"], pos["y"]) == mapindex:
				map["map"][mapindex] = "oD"
				if camera: camera.shake(1.0, 0.15)
				draw_map()
		mapindex+=1

# drawing
func draw_map():
	var m: Dictionary = map
	var ts = load("res://sprites/tilesets/loc1.png")
	
	if m["map"] is String:
		var translatedmap: Array
		for i in m["map"]:
			if i == " ": continue
			translatedmap.append(i)
		m["map"] = translatedmap
	
	remove_decorate()
	if has_node("smap"):
		var oldsmalp: Node2D = get_node("smap")
		remove_child(oldsmalp)
		oldsmalp.queue_free()
	
	var smap: Node2D = Node2D.new()
	smap.name = "smap"
	add_child(smap)
	
	var p: Node2D = particles_scene.instance()
	
	p.z_index = 5
	for i in p.get_children():
		if i.name == "loc"+str(Global.loc):
			i.emission_rect_extents = Vector2(
				m["sx"]*Global.TILESIZE/2,
				m["sy"]*Global.TILESIZE/2
			)
			i.position += Vector2(
				m["sx"]*Global.TILESIZE/2,
				m["sy"]*Global.TILESIZE/2
			)
			i.show()
			continue
		i.queue_free()
	add_child(p)
	
	for x in m["sx"]:
		for y in m["sy"]:
			var idx = from_xy_to_index(x, y)
			
			var s: Sprite = Sprite.new()
			
			s.texture = ts
			s.region_enabled = true
			s.z_index = -1
			s.region_rect = Rect2(
				(Global.mapTranslate.get(m["map"][idx], 0) % Global.TILESETCOLS_LOC1) * Global.TILESIZE,
				(Global.loc-1)*Global.TILESIZE,
#				int(Global.mapTranslate.get(m["map"][idx], 0) / Global.TILESETCOLS_LOC1) * Global.TILESIZE,
				Global.TILESIZE, Global.TILESIZE
			)
			
			s.centered = false
			s.modulate = Color(0.7, 0.7, 0.7, 1.0)
			s.scale = s.region_rect.size / (Vector2.ONE*Global.TILESIZE)
			s.position = Vector2(x*Global.TILESIZE, y*Global.TILESIZE)
			
			smap.add_child(s)
			draw_decorate(idx)

func draw_decorate(index: int):
	var symbol: String = map["map"][index]
	if !Global.mapDecorate[Global.loc-1].has(symbol): return
	
	var dmap: Node2D = Node2D.new()
	dmap.name = "dmap"
	dmap.z_index = 4
	add_child(dmap)
	
	match Global.mapDecorate[Global.loc-1][symbol]:
		"light":
			var l: Sprite = Sprite.new()
			var t: Tween = Tween.new()
			var tt: Tween = Tween.new()
			
			l.texture = load("res://sprites/other/light1.png")
			l.position = Vector2(from_index_to_xy(index)["x"]*Global.TILESIZE+Global.TILESIZE/2, from_index_to_xy(index)["y"]*Global.TILESIZE+Global.TILESIZE/2)
			l.modulate.a = 0.25
			l.scale = Vector2.ONE*4
			
			dmap.add_child(l)
			l.add_child(t)
			l.add_child(tt)
			
			t.interpolate_property(l, "scale", Vector2.ONE*4, Vector2.ONE*3.5, 2.0, Tween.TRANS_CIRC, Tween.EASE_IN_OUT)
			t.interpolate_property(l, "scale", Vector2.ONE*3.5, Vector2.ONE*4, 2.0, Tween.TRANS_CIRC, Tween.EASE_IN_OUT, 2.0)
			t.repeat = true
			t.start()
			
			tt.interpolate_property(l, "modulate:a", 0.05, 0.15, 0.5)
			tt.interpolate_property(l, "modulate:a", 0.15, 0.05, 0.5, Tween.TRANS_LINEAR, Tween.EASE_IN, 0.5)
			tt.repeat = true
			tt.start()

func remove_decorate():
	if has_node("dmap"):
		var olddmalp: Node2D = get_node("dmap")
		remove_child(olddmalp)
		olddmalp.queue_free()
