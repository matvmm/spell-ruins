# -- Main.gd -- #
extends Node2D

var map: Dictionary
var currentMapIndex: int = -1

var player_script = preload("res://scripts/entities/player/player.gd")
var enemy_script = preload("res://scripts/entities/enemies/enemy.gd")

var canvaslayer_scene = preload("res://scenes/CanvasLayer.tscn")


onready var camera: Camera2D = get_node("camera")
onready var canvaslayer: CanvasLayer = get_node("CavnasLayer")
onready var tween: Tween


func _ready():
	currentMapIndex = pick_random_map_index()
	create_map()
	
	create_entities()
	
	draw_map()
	
	create_tween()
	create_ui()
	create_camera()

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
func create_entity(script: Script, eName: String):
	var e: Node2D = Node2D.new()
	e.name = eName
	e.set_script(script)
	e.type = eName
	add_child(e)

func create_entities():
	for i in map["entities"]:
		var script: Script
		if i["type"] == "player":
			script = player_script
		else:
			script = enemy_script
		
		var entity: Node2D = Node2D.new()
		entity.set_script(script)
		entity.type = i["type"]
		entity.id = i["id"]
		i["node"] = entity
		if entity.type == "player":
			add_child(entity)
			continue
		
		entity.health = Global.entityTranslate[i["type"]]["health"]
		entity.speed = Global.entityTranslate[i["type"]]["speed"]
		entity.texture = Global.entityTranslate[i["type"]]["txtr"]
		entity.name = Global.entityTranslate[i["type"]]["name"]
		add_child(entity)

func find_entity_by_id(id: int):
	for i in map["entities"]:
		if i["id"] == id:
			return i
	
	return null

func create_ui():
	var cl = canvaslayer_scene.instance()
	add_child(cl)
	canvaslayer = cl



# camera
# logic
func create_camera():
	var m: Dictionary = Global.maps[currentMapIndex]
	var c: Camera2D = Camera2D.new()
	
	c.position = Vector2(m["sx"]/2*Global.TILESIZE, m["sy"]/2*Global.TILESIZE)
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
	map = Global.maps[currentMapIndex]

# drawing
func draw_map():
	var m: Dictionary = Global.maps[currentMapIndex]
	var ts = load("res://sprites/tilesets/loc" + str(m["loc"]) + ".png")
	
	if m["map"] is String:
		var translatedmap: Array
		for i in m["map"]:
			if i == " ": continue
			translatedmap.append(i)
		m["map"] = translatedmap
	
	for x in m["sx"]:
		for y in m["sy"]:
			var idx = from_xy_to_index(x, y)
			
			var s: Sprite = Sprite.new()
			
			s.texture = ts
			s.region_enabled = true
			s.region_rect = Rect2(
				(Global.mapTranslate.get(m["map"][idx], 0) % Global.TILESETCOLS_LOC1) * Global.TILESIZE,
				int(Global.mapTranslate.get(m["map"][idx], 0) / Global.TILESETCOLS_LOC1) * Global.TILESIZE,
				Global.TILESIZE, Global.TILESIZE
			)
			
			s.centered = false
			s.modulate = Color(0.6, 0.6, 0.6, 1.0)
			s.scale = s.region_rect.size / (Vector2.ONE*Global.TILESIZE)
			s.position = Vector2(x*Global.TILESIZE, y*Global.TILESIZE)
			
			add_child(s)
