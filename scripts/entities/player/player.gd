extends Node
class_name Player

var texture: Texture = preload("res://sprites/entities/player/player1.png")

onready var main: Node2D = get_parent()
onready var s: Sprite


func _ready():
	draw_self()



# functions
func move_self(x: int, y: int):
	var p = main.find_object_index("p")
	
	var npx = main.from_index_to_xy(p)["x"] + x
	var npy = main.from_index_to_xy(p)["y"] + y
	var np = main.from_xy_to_index(npx, npy)
	
	main.map["entities"][p] = "."
	main.map["entities"][np] = "p"

func draw_self():
	var p = main.find_object_index("p")
	
	var px = main.from_index_to_xy(p)["x"]
	var py = main.from_index_to_xy(p)["y"]
	
	if !get_node_or_null("s"): create_self_sprite()
	
	s.position = Vector2(
		px * Global.TILESIZE,
		py * Global.TILESIZE
	)

func create_self_sprite():
	if get_node_or_null("ps"): return
	
	var nS: Sprite = Sprite.new()
	
	nS.texture = texture
	nS.centered = false
	nS.scale = nS.texture.get_size() / (Vector2.ONE*Global.TILESIZE)
	
	add_child(nS)
	s = nS
	s.name = "s"
