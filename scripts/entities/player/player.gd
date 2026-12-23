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

func _input(event):
	if !Global.playerTurn: return
	
	if Input.is_action_just_pressed("UP"):
		mv.move_self(type, 0, -1)
		Global.player_moved()
		draw_self()
	if Input.is_action_just_pressed("DOWN"):
		mv.move_self(type, 0, 1)
		Global.player_moved()
		draw_self()
	if Input.is_action_just_pressed("LEFT"):
		mv.move_self(type, -1, 0)
		Global.player_moved()
		draw_self()
	if Input.is_action_just_pressed("RIGHT"):
		mv.move_self(type, 1, 0)
		Global.player_moved()
		draw_self()


# logic
func create_movement():
	var nmv: Node2D = Node2D.new()
	nmv.set_script(movement_script)
	nmv.name = "mv"
	add_child(nmv)
	mv = nmv



# drawing
func draw_self():
	var entity = main.find_entity_by_id(id)
	if entity == null: return
	
	var pos = entity["pos"]
	
	if !get_node_or_null("s"): create_self_sprite()
	
	tween.interpolate_property(s, "position", s.position, Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE), 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()

func create_self_sprite():
	if get_node_or_null("ps"): return
	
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
