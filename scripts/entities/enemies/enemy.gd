# -- Enemy.gd -- #
extends Node
class_name Enemy

var texture: Texture = preload("res://sprites/tilesets/nulltile.png")
var type: String
var id: int
var speed: int = 1
var health: int = 0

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
	
	Global.connect("playerMoved", self, "make_move")


# logic
func create_movement():
	var nmv: Node2D = Node2D.new()
	nmv.set_script(movement_script)
	nmv.name = "mv"
	nmv.speed = speed
	add_child(nmv)
	mv = nmv

func make_move():
	if Global.playerTurn: return
	
	var player_entity = main.find_entity_by_id(0)
	var my_entity = main.find_entity_by_id(id)
	
	if !player_entity || !my_entity: return
	
	var px = player_entity["pos"]["x"]
	var py = player_entity["pos"]["y"]
	var ex = my_entity["pos"]["x"]
	var ey = my_entity["pos"]["y"]
	
	var nex = 0
	var ney = 0
	
	if ex < px: nex = 1
	if ex > px: nex = -1
	if ey < py: ney = 1
	if ey > py: ney = -1
	
	mv.move_self(nex, ney)
	Global.enemy_moved()
	draw_self()

func change_health(change: int):
	health += change
	if health <= 0: die()

func die():
	for i in main.map["entities"].size():
		if main.map["entities"][i]["id"] == id:
			main.map["entities"].remove(i)
			break
	
	Global.disconnect("playerMoved", self, "make_move")
	queue_free()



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
