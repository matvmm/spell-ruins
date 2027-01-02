# -- Trader.gd -- #
extends Node

var type: String
var id: int

onready var main: Node2D = get_tree().current_scene
onready var s: Sprite
onready var tween: Tween


func _ready():
	create_tween()
	create_self_sprite()
	draw_self()
	hello_event()
	
#	Global.connect("playerMoved", self, "make_move")



# logic
func make_move():
	if Global.playerTurn || !main.find_entity_by_id(0) || !main.find_entity_by_id(id): return
	Global.enemy_moved()

func hello_event():
	for i in 10: yield(get_tree(), "idle_frame")
	main.canvaslayer.draw_event('"Hello, traveler.!"', 5.0)



# drawing
func draw_self():
	var entity = main.find_entity_by_id(id)
	if entity == null: return
	
	var pos = entity["pos"]
	
	if !get_node_or_null("s"): create_self_sprite()
	
	tween.interpolate_property(s, "position", s.position, Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE)-s.offset, 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()

func create_self_sprite():
	if get_node_or_null("s"): return
	
	var pos = main.find_entity_by_id(id)["pos"]
	var nS: Sprite = Sprite.new()
	
	nS.texture = Global.entityTranslate["trader"].txtr
	nS.centered = false
	nS.offset = Vector2(-8, -16)
	nS.position = Vector2(pos.x * Global.TILESIZE, pos.y * Global.TILESIZE)-nS.offset
	nS.z_index = 1
	nS.modulate.a = 0.0
	nS.scale = nS.texture.get_size() / (Vector2.ONE*Global.TILESIZE)
	
	add_child(nS)
	s = nS
	s.name = "s"
	
	draw_idle_animation()
	
	var time: float = 0.2
	randomize()
	var randomPOS: Vector2 = Vector2(rand_range(-64.0, 32.0), rand_range(-64.0, 32.0))
	var randomROT: float = rand_range(-0.5, 0.5)
	tween.interpolate_property(s, "scale", s.scale+Vector2.ONE*1.5, s.scale, time, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.interpolate_property(s, "modulate:a", s.modulate.a, 1.0, time)
	tween.interpolate_property(s, "position", s.position+randomPOS, s.position, time, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.interpolate_property(s, "rotation", randomROT, s.rotation, time, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()

func draw_idle_animation():
	var t: Tween = Tween.new()
	add_child(t)
	t.interpolate_property(s, "scale", Vector2(0.90, 1.00), Vector2(1.00, 0.90), 1.5, Tween.TRANS_CIRC, Tween.EASE_IN_OUT)
	t.interpolate_property(s, "scale", Vector2(1.00, 0.90), Vector2(0.90, 1.00), 1.5, Tween.TRANS_CIRC, Tween.EASE_IN_OUT, 0.8)
	t.repeat = true
	t.start()

func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween
