# -- Main.gd -- #
extends Node2D

var map: Dictionary
var currentMapIndex: int = -1

var player_script = preload("res://scripts/entities/player/player.gd")


onready var tween: Tween


func _ready():
	currentMapIndex = pick_random_map_index()
	create_map()
	
	create_entity(player_script, "p")
	
	draw_map()
	
	create_tween()
	create_camera()

func _input(event):
	if Input.is_action_just_pressed("UP"):
		get_node("p").move_self(0, -1)
		get_node("p").draw_self()



# other
func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween

func from_index_to_xy(idx: int):
	var x = idx % map["sx"]
	var y = int(idx / map["sx"])
	return {"x": x, "y": y}

func from_xy_to_index(x: int, y: int):
	var idx = y * map["sx"] + x
	return idx



# entities
func create_entity(script: Script, eName: String):
	var e: Node2D = Node2D.new()
	e.name = eName
	e.set_script(script)
	add_child(e)

func find_object_index(object: String):
	for y in range(map["sy"]):
		for x in range(map["sx"]):
			var idx = y * map["sx"] + x
			if map["entities"][idx] == object:
				return idx
	
	return null



# camera
func create_camera():
	var m: Dictionary = Global.maps[currentMapIndex]
	var c: Camera2D = Camera2D.new()
	
	c.position = Vector2(m["sx"]/2*Global.TILESIZE, m["sy"]/2*Global.TILESIZE)
	c.current = true
	
	add_child(c)



# map
func pick_random_map_index():
	randomize()
	return randi() % Global.maps.size()

func create_map():
	map = Global.maps[currentMapIndex]

func draw_map():
	var m: Dictionary = Global.maps[currentMapIndex]
	var ts = load("res://sprites/tilesets/loc" + str(m["loc"]) + ".png")
	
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
			s.scale = s.region_rect.size / (Vector2.ONE*Global.TILESIZE)
			s.position = Vector2(x*Global.TILESIZE, y*Global.TILESIZE)
			
			add_child(s)
