extends Node

var texture: Texture = preload("res://sprites/items/items1.png")

var type: String
var id: int

onready var main: Node2D = get_tree().current_scene
onready var tween: Tween
onready var s: Sprite


func _ready():
	create_tween()
	draw_self()
	draw_animation()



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
			main.canvaslayer.show_change_module_menu(data)
			return
		"godcrystal":
			Global.player["maxhealth"] = int(Global.player["maxhealth"]*1.5)
			Global.player["health"] = Global.player["maxhealth"]
			Global.emit_signal("playerChangeHealth")
			Global.foundedPartsRingOfTheGods += 1
			main.canvaslayer.draw_event(str(Global.foundedPartsRingOfTheGods) + " out of 5 parts of the Ring of the Gods has been found.")
	
	tween.interpolate_property(s, "modulate:a", s.modulate.a, 0.0, 0.2)
	tween.interpolate_property(s, "position:y", s.position.y, s.position.y-16.0, 0.2)
	tween.start()
	
	yield(get_tree().create_timer(0.2), "timeout")
	main.map["items"].erase(data)
	queue_free()



# drawing
func draw_animation():
	tween.interpolate_property(s, "modulate:a", 0.0, 1.0, 0.75)
	tween.interpolate_property(s, "position:y", s.position.y-16.0, s.position.y, 0.5, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	tween.start()

func draw_self():
	var Ns: Sprite = Sprite.new()
	var data: Dictionary
	
	for i in main.map["items"].size():
		if main.map["items"][i]["id"] == id:
			data = main.map["items"][i]
			break
	
	Ns.texture = texture
	Ns.region_enabled = true
	Ns.region_rect = Global.itemTranslate[type]["txtr"]
	Ns.centered = false
	Ns.name = "s"
	Ns.position = Vector2(data["pos"]["x"], data["pos"]["y"]) * Global.TILESIZE
	
	if type == "module":
		var sbg: Sprite = Sprite.new()
		
		sbg.texture = load("res://sprites/items/sbg1.png")
		sbg.position = Ns.position+Vector2.ONE*int(Global.TILESIZE/2)
		
		add_child(sbg)
		
		tween.interpolate_property(sbg, "rotation", 0.0, 2.0 if randi()%2 == 0 else -2.0, 2.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(sbg, "scale", Vector2.ZERO, Vector2.ONE*2.0, 2.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.interpolate_property(sbg, "modulate:a", sbg.modulate.a, 0.0, 2.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
		tween.start()
	
	add_child(Ns)
	s = Ns

func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween
