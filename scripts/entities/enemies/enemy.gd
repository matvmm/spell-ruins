# -- Enemy.gd -- #
extends Node
class_name Enemy

var texture: Texture = preload("res://sprites/tilesets/nulltile.png")
var type: String
var id: int
var speed: int = 1
var health: int = 0
var damage: int = 0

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
	
	if abs(px - ex) <= 1 && abs(py - ey) <= 1:
		attack(Vector2(px - ex, py - ey))
		Global.enemy_moved()
		return
	
	if ex < px: nex = 1
	if ex > px: nex = -1
	if ey < py: ney = 1
	if ey > py: ney = -1
	
	mv.move_self(nex, ney)
	Global.enemy_moved()
	draw_self()

func attack(dir: Vector2):
	tween.interpolate_property(s, "position", s.position, s.position + dir * Global.TILESIZE * 0.5, 0.1, Tween.TRANS_LINEAR)
	tween.interpolate_property(s, "position", s.position + dir * Global.TILESIZE * 0.5, s.position, 0.15, Tween.TRANS_CIRC, Tween.EASE_OUT, 0.1)
	tween.start()
	
	Global.emit_signal("playerDamage")
	Global.player["health"] -= damage

func change_health(change: int):
	health += change
	
	tween.interpolate_property(s, "modulate:a", 0.2, 1.0, 0.2)
	tween.interpolate_property(s, "rotation", 0.5, 0.0, 0.2, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()
	
	if health <= 0: die()

func die():
	randomize()
	var random: int = randi()%1
	if random == 0: drop_item("heal")
	
	for i in main.map["entities"].size():
		if main.map["entities"][i]["id"] == id:
			main.map["entities"].remove(i)
			break
	
	yield(get_tree().create_timer(draw_die()), "timeout")
	
	Global.disconnect("playerMoved", self, "make_move")
	queue_free()

func drop_item(itemTYPE: String):
	var itemID: int = main.map["items"].size()
	var itemPOS = main.find_entity_by_id(id)["pos"].duplicate()
	var item = {"id": itemID, "type": itemTYPE, "pos": itemPOS}
	
	main.map["items"].append(item)
	main.create_item(item)



# drawing
func draw_die():
	var time: float = 0.2
	randomize()
	var randomPOS: Vector2 = Vector2(rand_range(-64.0, 32.0), rand_range(-64.0, 32.0))
	var randomROT: float = rand_range(-0.5, 0.5)
	tween.interpolate_property(s, "scale", s.scale, s.scale+Vector2.ONE*1.5, time, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.interpolate_property(s, "modulate:a", s.modulate.a, 0.0, time)
	tween.interpolate_property(s, "position", s.position, s.position+randomPOS, time, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.interpolate_property(s, "rotation", s.rotation, randomROT, time, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.start()
	
	return time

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
