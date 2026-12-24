# -- Player.gd -- #
extends Node
class_name Player

var texture: Texture = preload("res://sprites/entities/player/player1.png")
var type: String = "player"
var id: int

var movement_script = preload("res://scripts/entities/movement.gd")

onready var main: Node2D = get_parent()
onready var mv: Node2D = get_node_or_null("mv")
onready var s: Sprite
onready var tween: Tween


func _ready():
	create_movement()
	create_tween()
	
	create_self_sprite()
	draw_self()
	
	Global.connect("playerAttack", self, "spell_cast_select")

func _input(event):
	if !Global.playerTurn: return
	
	if Input.is_action_just_pressed("UP"):    move( 0, -1)
	if Input.is_action_just_pressed("DOWN"):  move( 0, +1)
	if Input.is_action_just_pressed("LEFT"):  move(-1,  0)
	if Input.is_action_just_pressed("RIGHT"): move(+1,  0)
	
	if event is InputEventMouseButton && event.pressed:
		var gridClick = {
			"x": int(main.camera.get_global_mouse_position().x/Global.TILESIZE),
			"y": int(main.camera.get_global_mouse_position().y/Global.TILESIZE),
		}
		
		var pos = main.map["entities"][0]["pos"]
		var dx = abs(gridClick["x"] - pos["x"])
		var dy = abs(gridClick["y"] - pos["y"])
		
		if (dx <= 1 && dy <= 1) && !(dx == 0 && dy == 0):
			print("dx: ", dx, ", dy: ", dy)
			
			if gridClick["x"] == pos["x"]-1 && gridClick["y"] == pos["y"]-1: move(-1, -1) # right-up
			elif gridClick["x"] == pos["x"]-1 && gridClick["y"] == pos["y"]+1: move(-1, +1) # right-down
			elif gridClick["x"] == pos["x"]+1 && gridClick["y"] == pos["y"]-1: move(+1, -1) # left-up
			elif gridClick["x"] == pos["x"]+1 && gridClick["y"] == pos["y"]+1: move(+1, +1) # left-down
			
			elif gridClick["x"] == pos["x"]-1: move(-1,  0) # left
			elif gridClick["x"] == pos["x"]+1: move(+1,  0) # right
			elif gridClick["y"] == pos["y"]-1: move( 0, -1) # up
			elif gridClick["y"] == pos["y"]+1: move( 0, +1) # down


# logic
func create_movement():
	var nmv: Node2D = Node2D.new()
	nmv.set_script(movement_script)
	nmv.name = "mv"
	add_child(nmv)
	mv = nmv

func move(x: int ,y: int):
	if !Global.playerTurn: return
	
	mv.move_self(x, y)
	Global.player_moved()
	draw_self()

func spell_cast_select():
	print("d")



# drawing
func draw_self():
	var entity = main.find_entity_by_id(id)
	if entity == null: return
	
	var pos = entity["pos"]
	
	if !get_node_or_null("s"): create_self_sprite()
	
	tween.interpolate_property(s, "position", s.position, Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE), 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()

func create_self_sprite():
	if get_node_or_null("s"): return
	
	var nS: Sprite = Sprite.new()
	
	nS.texture = texture
	nS.centered = false
	nS.z_index = 1
	nS.scale = nS.texture.get_size() / (Vector2.ONE*Global.TILESIZE)
	
	add_child(nS)
	s = nS
	s.name = "s"

func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween
