extends CanvasLayer

var inspecting: bool = false
var pickedItem: Dictionary = {}
var fadingButtons: bool = false

onready var tween: Tween
onready var left_right = $"left&right"
onready var staff_button = $"left&right/staff_button"
onready var info_button = $"left&right/info_button"
onready var staff_top = $"left&right/staff/top"
onready var staff_handle = $"left&right/staff/handle"
onready var staff_bottom = $"left&right/staff/bottom"
onready var staff_extra = $"left&right/staff/extra"
onready var healthbar = $bottom/health/healthbar
onready var health_label = $bottom/health/health_label
onready var level_label = $top/level/Label
onready var gold_label = $top/gold/Label
onready var info_window = $info_window
onready var info_icon = $info_window/vbox/hbox/icon
onready var info_name_label = $info_window/vbox/hbox/name_label
onready var info_desc_label = $info_window/vbox/desc_label
onready var info_bg = $info_window/bg
onready var bg = $bg
onready var change_module_menu = $change_module_menu
onready var change_module_1 = $change_module_menu/module_1
onready var change_module_2 = $change_module_menu/module_2
onready var game_over_screen = $game_over_screen
onready var new_game_button = $game_over_screen/vbox/new_game_button
onready var main_menu_button = $game_over_screen/vbox/main_menu_button
onready var event_label = $top/eventLabel


func _ready():
	staff_button.connect("pressed", self, "_on_staff_button_pressed")
	info_button.connect("pressed", self, "_on_info_button_pressed")
	Global.connect("playerChangeHealth", self, "draw_health")
	Global.connect("playerDamage", self, "draw_health")
	Global.connect("playerReloaded", self, "_on_player_reloaded")
	Global.connect("playerReloading", self, "_on_player_reloading")
	change_module_menu.hide()
	change_module_1.get_node("bg").connect("pressed", self, "keep_module")
	change_module_2.get_node("bg").connect("pressed", self, "take_module")
	new_game_button.connect("pressed", self, "_on_new_game_button_pressed")
	main_menu_button.connect("pressed", self, "_on_main_menu_button_pressed")
	info_bg.connect("pressed", self, "info_bg_pressed")
	Global.connect("playerGold", self, "draw_gold")
	for i in ["top", "handle", "bottom", "extra"]:
		var button = get_node("left&right/staff/" + i)
		button.connect("pressed", self, "_on_staff_slot_pressed", [i])
	
	create_tween()
	draw_buttons()
	draw_smartphone_top()
	draw_staff()
	draw_health()
	draw_level()
	draw_gold()
#	draw_left_or_right(false)

func _input(event):
	if Input.is_action_just_pressed("INFO"):
		_on_info_button_pressed()



# logic
func _on_new_game_button_pressed():
	Global.fade_screen(0.0, 1.0, "res://scenes/main.tscn")
	
	Global.level = 1
	Global.player = Global.defPlayer.duplicate(true)
	Global.playerTurn = true
	Global.foundedPartsRingOfTheGods = 0

func _on_main_menu_pressed():
	return

func _on_staff_button_pressed():
	Global.emit_signal("playerAttack")

func _on_info_button_pressed():
	info_window.hide()
	bg.hide()
	inspecting = not inspecting
	info_button.modulate = Color(0.5, 0.5, 0.5, 1.00) if inspecting else Color.white

func info_bg_pressed():
	info_window.hide()
	bg.hide()

func _on_staff_slot_pressed(slot: String):
	var module: Dictionary = Global.modules[slot][Global.player["modules"][slot]]
	var titleModule: String = module["name"]
	var descModule: String = module["desc"]
	var txtrModule: Rect2 = module["txtr"]
	draw_info(titleModule, descModule, txtrModule, load("res://sprites/staff/staff1.png"))



# drawing
func draw_smartphone_top():
	level_label.get_parent().get_parent().rect_position.y = 24 if Global.settings["smartphone_top"] else 0

func draw_event(eText: String, eTime: float = 10.0):
	event_label.bbcode_text = "[center]"+eText
	event_label.modulate.a = 0.0
	event_label.show()
	
	tween.interpolate_property(event_label, "modulate:a", event_label.modulate.a, 1.0, 0.5)
	tween.start()
	
	yield(get_tree().create_timer(eTime+0.5), "timeout")
	
	tween.interpolate_property(event_label, "modulate:a", event_label.modulate.a, 0.0, 0.5)
	tween.start()

func _on_player_reloading():
	staff_button.modulate = Color(0.5, 0.5, 0.5, 1.00)
	for i in ["top", "handle", "bottom", "extra"]:
		var button = get_node("left&right/staff/" + i)
		button.modulate = Color(0.5, 0.5, 0.5, 1.00)

func _on_player_reloaded():
	staff_button.modulate = Color.white
	for i in ["top", "handle", "bottom", "extra"]:
		var button = get_node("left&right/staff/" + i)
		button.modulate = Color.white

func draw_info(title: String, desc: String, region: Rect2, atlas: Texture):
	var icon = AtlasTexture.new()
	icon.atlas = atlas
	icon.region = region
	
	info_icon.texture = icon
	info_name_label.text = title
	info_desc_label.text = desc
	info_window.show()
	bg.show()

func show_change_module_menu(item: Dictionary):
	pickedItem = item
	draw_change_module_card(change_module_1, item["slot"], Global.player["modules"][item["slot"]])
	draw_change_module_card(change_module_2, item["slot"], item["index"])
	yield(get_tree(), "idle_frame")
	change_module_menu.show()
	bg.show()

func draw_change_module_card(card: Node, slot: String, index: int):
	var module = Global.modules[slot][index]
	var icon = AtlasTexture.new()
	icon.atlas = staff_top.texture_normal.atlas
	icon.region = module["txtr"]
	card.get_node("vbox/hbox/icon").texture = icon
	card.get_node("vbox/hbox/name_label").text = module["name"]
	card.get_node("vbox/desc_label").text = module["desc"]

func keep_module():
	change_module_menu.hide()
	bg.hide()

func take_module():
	var old = Global.player["modules"][pickedItem["slot"]]
	Global.player["modules"][pickedItem["slot"]] = pickedItem["index"]
	pickedItem["index"] = old
	draw_staff()
	change_module_menu.hide()
	bg.hide()

func draw_staff():
	for i in ["top", "handle", "bottom", "extra"]:
		var button = get_node("left&right/staff/" + i)
		var txtr = Global.modules[i][Global.player["modules"][i]]["txtr"]
		
		if txtr != null:
			button.show()
			button.texture_normal.region = txtr
		else:
			button.hide()

func draw_health():
	var health = clamp(Global.player["health"], 0, Global.player["maxhealth"])
	healthbar.max_value = Global.player["maxhealth"]
	healthbar.value = health
	health_label.text = str(health) + " / " + str(Global.player["maxhealth"])

func draw_level():
	level_label.text = str(Global.level)
func draw_gold():
	gold_label.text = str(Global.player["gold"])

func draw_buttons():
	staff_button.visible = Global.settings["show_staff_button"]
	info_button.visible = Global.settings["show_info_button"]

func draw_left_or_right(leftright: bool = false):
	healthbar.get_parent().set_anchors_preset(Control.PRESET_BOTTOM_LEFT if leftright else Control.PRESET_BOTTOM_RIGHT)
	left_right.set_anchors_preset(Control.PRESET_RIGHT_WIDE if leftright else Control.PRESET_LEFT_WIDE)
	
	left_right.rect_position.x = 204 if leftright else 0
	staff_button.rect_position.x = -32 if leftright else 4
	healthbar.get_parent().rect_position.x = 4 if leftright else 108

func create_tween():
	var nTween: Tween = Tween.new()
	add_child(nTween)
	tween = nTween
