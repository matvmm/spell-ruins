extends Node

var texture: Texture = preload("res://sprites/items/items1.png")

var type: String
var id: int

onready var main: Node2D = get_tree().current_scene
onready var tween: Tween


func _ready():
	create_tween()
	draw_self()



# logic
func use():
	var data: Dictionary
	for i in main.map["items"]:
		if i["id"] == id:
			data = i
			break
	
	if data.empty(): return
	
	match type:
		"heal":
			if Global.player["health"] >= Global.player["maxhealth"]: return
			Global.player["health"] += 1
			Global.emit_signal("playerChangeHealth")
		"module":
			var old = Global.player["modules"][data["slot"]]
			Global.player["modules"][data["slot"]] = data["index"]
			data["index"] = old
			main.canvaslayer.draw_staff()
			return
	
	main.map["items"].erase(data)
	queue_free()



# drawing
func draw_self():
	var s: Sprite = Sprite.new()
	var data: Dictionary
	
	for i in main.map["items"].size():
		if main.map["items"][i]["id"] == id:
			data = main.map["items"][i]
			break
	
	s.texture = texture
	s.region_enabled = true
	s.region_rect = Global.itemTranslate[type]["txtr"]
	s.centered = false
	s.z_index = 1
	s.position = Vector2(data["pos"]["x"], data["pos"]["y"]) * Global.TILESIZE
	
	if type == "module":
		var sbg: Sprite = Sprite.new()
		
		sbg.texture = load("res://sprites/items/sbg1.png")
		sbg.position = s.position+Vector2.ONE*int(Global.TILESIZE/2)
		
		add_child(sbg)
		
		tween.interpolate_property(sbg, "rotation", 0.0, 2.0 if randi()%2 == 0 else -2.0, 2.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(sbg, "scale", Vector2.ZERO, Vector2.ONE*2.0, 2.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(sbg, "modulate:a", sbg.modulate.a, 0.0, 2.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.start()
	
	add_child(s)

func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween
